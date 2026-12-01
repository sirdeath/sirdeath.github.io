---
name: write-post
description: Jekyll Chirpy 블로그 포스트 작성. 이슈 기반 또는 직접 주제 지정으로 포스트를 생성한다.
user_invocable: true
---

# 블로그 포스트 작성 스킬

## 사용법
- `/write-post [주제 또는 이슈번호]` — 주제를 지정하거나 GitHub 이슈 번호를 전달

## 작성 절차

### 1단계: 주제 확인
- 이슈 번호가 주어지면 `gh issue view <번호>`로 이슈 내용을 확인
- 주제만 주어지면 해당 주제로 진행
- 아무것도 없으면 사용자에게 주제를 질문

### 2단계: 파일 생성 전 검증
1. `_posts/` 디렉토리에 동일 slug의 파일이 있는지 확인
2. 오늘 날짜 기준으로 파일명 생성: `YYYY-MM-DD-slug.md`
3. **파일 위치는 반드시 `_posts/` 루트** — 하위 폴더 절대 사용 금지

### 3단계: Front Matter 생성
반드시 아래 형식을 정확히 따른다:

```yaml
---
title: 포스트 제목
author: sirdeath
date: YYYY-MM-DD HH:MM:SS +0900
categories: [Category1, Category2]
tags: [tag1, tag2, tag3]
math: false
mermaid: false
---
```

**체크리스트:**
- [ ] `date`에 타임존 `+0900` 포함 확인
- [ ] `author: sirdeath` 확인
- [ ] `categories` 최대 2개까지만 — 3개 이상 사용 금지 (Chirpy 테마 제한)
- [ ] `tags`에 숫자만으로 된 값 금지 — YAML이 Integer로 파싱하여 Liquid slugify 에러 발생. 숫자 태그 필요시 반드시 따옴표로 감싸기 (예: `"2026"`)
- [ ] `categories`와 `tags`가 배열 `[]` 형식 확인
- [ ] 한국어 날짜 표현(오전/오후 등) 사용하지 않았는지 확인
- [ ] `math`, `mermaid`는 실제 사용 여부에 따라 true/false 설정
- [ ] `categories`·`tags` 는 아래 **분류 목록**에서 고른다

**분류 목록** (2026-11 정리 — 태그 121 → 23 · 카테고리 이름 15 → 8):

| 카테고리 | 쓰는 글 |
|---|---|
| `[Claude Code, 레퍼런스]` | 기능 하나를 깊게 설명하는 가이드 |
| `[Claude Code, 워크플로]` | 여러 기능을 엮어 일하는 방식 |
| `[Claude Code, 사용 후기]` | 써 보고 남기는 평가 |
| `[에이전트 설계]` | 에이전트 구조·패턴·보안·평가 |
| `[도구 비교]` | 도구·요금·방식 비교 |
| `[업계 동향]` | 발표·표준·흐름 정리 |
| `[블로그 운영]` | 이 블로그를 굴리는 기록 |

태그 = 기존 23개를 먼저 쓴다: `claude-code` `ai-agent` `workflow` `oh-my-claudecode` `multi-agent` `anthropic` `comparison` `skills` `mcp` `security` `ai-quartermaster` `ci-cd` `code-review` `context-engineering` `cost-optimization` `cursor` `design-patterns` `evals` `harness` `python` `spec-driven-development` `tech-debt` `vibe-coding`.
새 태그는 **같은 주제 글이 2편 이상 될 때만** 만든다(한 편짜리 태그는 내용 없는 태그 페이지를 하나 더 만든다). 연도(`2026`)·`ai`·`llm`·`productivity` 처럼 모든 글에 해당하는 태그는 달지 않는다.

### 4단계: 콘텐츠 작성
- 한국어로 작성
- `##` 레벨부터 시작 (h1은 title이 자동 렌더링)
- 코드 블록에 언어 지정 (```python, ```javascript 등)
- 이미지 사용 시 `assets/img/posts/` 경로 사용

### 5단계: 작성 후 검증
1. front matter YAML이 유효한지 확인
2. date 형식이 `YYYY-MM-DD HH:MM:SS +0900`인지 재확인
3. 파일이 `_posts/` 루트에 있는지 확인
4. 파일명이 `YYYY-MM-DD-slug.md` 형식인지 확인
5. categories가 2개 이하인지 확인
6. tags에 따옴표 없는 순수 숫자가 없는지 확인
7. `_posts/` 외 작업 중간산물(analysis/, research/ 등) 파일이 포함되지 않았는지 확인

### 6단계: 커밋
- 커밋 메시지 형식: `✨ 새 포스트: {제목}`
- 이슈 기반이면: `✨ 새 포스트: {제목} (#{이슈번호})`
- **포스트 파일만 커밋** — 조사/분석 중간산물은 커밋하지 않음

## 절대 하지 말 것
- `_posts/` 하위에 폴더를 만들어서 포스트 넣기
- `date` 필드에서 `+0900` 타임존 빠뜨리기
- `categories` 3개 이상 사용 (최대 2단계)
- `tags`에 따옴표 없는 숫자 사용 (예: `2026` → `"2026"`)
- `_config.yml` 수정
- `assets/js/dist/`, `jekyll-theme-chirpy.gemspec` 등 빌드 필수 파일 건드리기
- `.github/workflows/` 파일 수정
- `analysis/`, `research/` 등 중간산물 파일을 커밋에 포함
- git push (사용자가 직접 함)
