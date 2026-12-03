# 테마 업그레이드 체크리스트 — jekyll-theme-chirpy 덮어쓰기·사본·플러그인 목록

이 블로그는 `jekyll-theme-chirpy`(gem, `Gemfile` `~> 7.6`, 지금 7.6.0) 위에 아래 파일들을 얹는다.
테마 판을 올릴 때(dependabot PR 포함) 이 표를 위에서 아래로 훑는다.
`docs/` 는 `_config.yml` `exclude` 에 들어 있어 사이트에 나가지 않는다.

> 새 덮어쓰기·사본·플러그인을 만들면 이 표에 한 줄을 더한다. 표에 없는 덮어쓰기는 업그레이드 때 조용히 깨진다.

## 0. 준비

```bash
OLD=$(bundle exec ruby -e 'puts Gem::Specification.find_by_name("jekyll-theme-chirpy").gem_dir')  # 올리기 전
# Gemfile 판 올리고 bundle update jekyll-theme-chirpy 뒤
NEW=$(bundle exec ruby -e 'puts Gem::Specification.find_by_name("jekyll-theme-chirpy").gem_dir')
diff -ru "$OLD" "$NEW" --exclude='*.min.*' --exclude=dist | less   # 테마 쪽 변경 전체
```

## 1. 테마 파일 사본 — 테마 새 판으로 다시 복사하고 "바꾼 곳"만 다시 넣는다

같은 경로 파일이 레포에 있으면 테마 파일 대신 쓰인다. 사본은 테마 쪽 변경을 자동으로 못 받는다.

| 레포 파일 | 테마 원본 | 바꾼 곳(머리 주석에도 있다) |
|---|---|---|
| `_layouts/default.html` | `_layouts/default.html` | `<body>` 첫 줄 건너뛰기 링크(`.skip-link` → `#main`), `<main>` 에 `id="main" tabindex="-1"` |
| `_layouts/home.html` | `_layouts/home.html` | 1쪽 머리말 `.home-intro`(제목 = 페이지 h1, tagline) · 2쪽 이후 숨김 h1 · 카드 제목 `h1` → `h2` |
| `_includes/sidebar.html` | `_includes/sidebar.html` | 아바타 `alt`(`홈으로 — {{ site.title \| escape }} 병 모노그램`) 한 곳 |
| `_includes/post-nav.html` | `_includes/post-nav.html` | 이전/다음 `aria-label` 에 글 제목 포함 · 버튼 위 라벨은 `data-label`(테마 CSS 가 `attr(aria-label)` 을 찍기 때문 — §3 의 scss 규칙과 짝) · 링크 없는 비활성 div 엔 `aria-label` 을 두지 않는다 |
| `_includes/pageviews/goatcounter.html` | `_includes/pageviews/goatcounter.html` | 조회 실패·이상 응답이면 조회수 표시를 숨긴다(테마는 실패 시 `1` 표시) |
| `assets/feed.xml` | `assets/feed.xml` | 실을 글 수 `limit: 5` → `site.feed.posts_limit`(기본 20) |
| `assets/404.html` | `assets/404.html` | 한국어 제목 + 홈·아카이브·연재 3링크 |
| `assets/img/favicons/*`(8개) | `assets/img/favicons/*` | 우리 파비콘 이미지 — 테마 `_includes/favicons.html` 이 가리키는 파일 이름이 바뀌거나 늘면 맞춰 만든다(`site.webmanifest` 는 테마 것을 쓴다) |
| `assets/css/jekyll-theme-chirpy.scss` | `assets/css/jekyll-theme-chirpy.scss` | **머리(`@use 'abstracts/variables' with (...)` · `@use 'main…'`)는 테마 판을 따른다** — 단 `with` 안의 `$font-family-base`·`$font-family-heading` 두 줄은 우리 것(Pretendard)이라 테마 머리를 옮긴 뒤 다시 넣는다. 그 아래는 전부 우리 스타일(§3) |

## 2. 테마 데이터 덮어쓰기 — 바꿀 키만 둔다(깊은 병합)

| 레포 파일 | 키 | 확인할 것 |
|---|---|---|
| `_data/locales/ko-KR.yml` | `layout.post`(글) · `meta`(푸터) · `post.written_by` · `post.read_time.prompt` | 테마 `_data/locales/ko-KR.yml` 에서 키 이름이 그대로인지 |
| `_data/origin/cors.yml` | `webfonts`(테마 Lato·Source Sans Pro → JetBrains Mono CSS) | 테마 `head.html` 이 아직 `site.data.origin[type].webfonts` 를 쓰는지 · 키 이름이 그대로인지 |

## 3. 테마 마크업·클래스·변수에 기대는 우리 코드 — 테마가 바꾸면 조용히 효과가 사라진다

| 레포 파일 | 기대는 테마 쪽 | 깨지면 보이는 것 |
|---|---|---|
| `_includes/metadata-hook.html` | 테마 `head.html` 이 `{% include metadata-hook.html %}` 를 부른다 | 네이버 인증 메타·피드 자동 발견 링크·Pretendard 웹폰트가 빠진다 |
| `_plugins/a11y-render.rb` | `head.html` viewport 메타의 `user-scalable=no` 문구 · `refactor-content.html` 의 `<a href="#…" class="anchor text-muted">` | 확대 금지가 되살아나거나 제목 앵커가 탭 순서에 다시 들어간다(빌드 로그에 `a11y-render:` 경고 — §4 점검) |
| `_plugins/seo-meta.rb` | 홈 `<title>`·`og:title`·`twitter:title` 메타 형식 · 글 JSON-LD `<script type="application/ld+json">` · 탭 문서가 `tabs` 컬렉션 | 자리를 못 찾으면 빌드 로그에 `seo-meta:` 경고 |
| `_plugins/series.rb` + `_includes/series-nav.html` | 글 본문 영역 `<div class="content">` · 홈 카드 `class="post-preview…"` 안 `<div class="card-body d-flex flex-column">` · 연재 탭 제목은 로케일 `tabs[제목]` | 연재 안내·홈 카드 꼬리표가 빠진다(자리 못 찾으면 경고) |
| `_plugins/posts-lastmod-hook.rb` | 테마가 `page.last_modified_at` 으로 "업데이트" 날짜·사이드바 "최근 업데이트"를 그린다 | 업데이트 표기 순서가 흐트러진다. 메타 키를 새로 쓰면 `META_KEYS` 에 더한다 |
| `assets/css/jekyll-theme-chirpy.scss` 의 우리 규칙 | `data-bs-theme`·`--menu-*`·`--highlight-*` 등 테마 CSS 변수 · `$font-family-base/heading` 변수(`with` 로 Pretendard 지정) · `.post-navigation .btn::before`(라벨 `content`) · `#post-list .card-wrapper .post-preview`·`.card-title`·`#sidebar .site-subtitle` 등 선택자 | 색·글꼴·홈 카드 모양이 테마 기본으로 돌아간다 |
| `_tabs/*.md`·`index.html` | 테마 starter 파일 형식(레이아웃 이름 `home`·`archives`·`categories`·`tags`·`page`) | 탭 페이지가 빈다 |

## 4. 올린 뒤 점검(로컬 production 빌드 기준)

```bash
JEKYLL_ENV=production bundle exec jekyll build 2>&1 | grep -E 'seo-meta:|series:|lastmod:|a11y-render:'   # 우리 플러그인 경고 — 올리기 전 빌드와 비교(글 본문의 Liquid Warning 은 테마와 무관한 기존 경고)
grep -c 'user-scalable=no' _site/index.html                                  # 0 이어야 한다
grep -o 'class="anchor text-muted">' _site/posts/*/index.html | wc -l          # 0 이어야 한다(전부 aria-hidden 이 붙음)
grep -o 'class="anchor text-muted" aria-hidden="true" tabindex="-1">' _site/posts/*/index.html | wc -l   # 0 보다 커야 한다(위 0 이 '앵커가 사라져서'가 아님을 확인)
grep -c 'class="skip-link"' _site/index.html                                  # 1
grep -o '<h1' _site/index.html | wc -l                                         # 1
grep -o 'fonts.googleapis.com/css2?family=[^"&]*' _site/index.html            # JetBrains+Mono 하나만
bundle exec htmlproofer _site --disable-external
```

화면 확인: 홈·글(연재 글 끝 포함)·연재 탭·404 를 라이트·다크 × 넓은 화면·390px 으로 이전 판과 나란히 본다.

## 5. 다른 브랜치에서 들어올 것(이 문서를 쓴 2026-12-03 기준 main 미머지)

`feature/BW-45-links`(43e06a8)가 아래를 더한다 — 머지되면 §3 표로 옮긴다.

- `_plugins/stale-notice.rb` + `_includes/stale-notice.html` — 게시 180일 지난 글 본문(`<div class="content">`) 맨 앞에 고지. `series.rb` 와 같은 3단계 훅이고 `priority :low` 로 연재 안내 뒤에 돈다.
- `_plugins/posts-lastmod-hook.rb` — 커밋 메시지에 `[lastmod-skip]` 이 든 커밋은 업데이트로 치지 않는다.
