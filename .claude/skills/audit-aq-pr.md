---
name: audit-aq-pr
description: AQ가 작성한 블로그 포스트 PR의 환각 패턴(가짜 출처·미허용 외부 인용·임의 수치·영문 직접 인용 fabrication)을 1차 자동 검수하는 스킬. /audit-aq-pr [PR번호]로 호출.
user_invocable: true
---

# AQ PR 환각 자동 검수 스킬

본 블로그(`sirdeath.github.io`)에서 AQ가 만든 블로그 포스트 PR은 작성 단계에서 `write-aq-issue.md` 가드레일을 통과하지만, **출처 환각·임의 수치·미허용 인용**이 여전히 발생한다. 본 스킬은 머지 전에 환각을 1차로 잡아내는 사후 검수 자동화다.

상호 보완:
- `write-aq-issue.md` — *작성을 막는* 사전 가드 (이슈 단계)
- `write-post.md` — 포스트 파일 위치·front matter 규칙
- `audit-aq-pr.md` (본 스킬) — *작성된 글을 잡는* 사후 가드 (PR 단계)

---

## 1. 호출 트리거

- `/audit-aq-pr <PR번호>` (사용자 명시 호출)
- "PR 검수해줘", "환각 체크 좀 해줘", "PR <번호> 봐줘"
- AQ가 PR을 올린 직후, 머지 전 검수가 필요할 때

---

## 2. 절차

### 2.1 PR·이슈 컨텍스트 수집

```bash
# PR 변경 파일 추출
gh pr view <PR번호> --json files,headRefName,body -q '.files[].path' \
  | grep '_posts/'

# 연결된 이슈 번호 추출 (PR 제목 또는 body의 [AQ-#NNN])
gh pr view <PR번호> --json body,title

# 이슈 본문에서 권장 출처 집합 추출 (도메인·URL)
gh issue view <이슈번호> --json body
```

이슈 본문의 *"## 참고 (리서치 소스)"* 섹션에서:
- **A등급 출처 URL 집합** (직접 인용 허용)
- **B등급 출처 URL 집합** (링크·요약만, 직접 인용 금지)

### 2.2 Front matter 검사 (write-post.md 룰)

```bash
git show origin/<PR브랜치>:<파일경로> | sed -n '1,15p'
```

확인:
- [ ] `date` 형식 `YYYY-MM-DD HH:MM:SS +0900` (타임존 필수)
- [ ] `author: sirdeath`
- [ ] `categories` 배열 ≤2
- [ ] 숫자 태그 따옴표 처리 (예: `"2026"`)
- [ ] `math`/`mermaid` 명시 (false 기본)
- [ ] `pin`, `description` 등 v7 신기능 사용 시 적절성

### 2.3 환각 패턴 검사

다음 5종을 각 파일에 대해 실행한다.

**[CHK-1] 영문 큰따옴표 직접 인용 fabrication**

```bash
grep -nE '"[A-Z][a-zA-Z][^"]{15,}"' <파일>
```

- 매칭 결과의 각 인용에 대해, 인접 footnote의 출처가 *A등급*인지 확인
- A등급이 아니면 → 가드레일 §1 위반 의심
- 본문 작성자가 "발췌", "원문 확인 권장" 같은 자기 인지 문구를 적었다면 → 거의 확실한 fabrication

**[CHK-2] Footnote 출처 비일치**

```bash
# PR footnote 정의 추출
grep -nE '\[\^[a-z0-9-]+\]:' <파일>

# 각 footnote의 URL 추출 후 도메인 비교
```

- 각 footnote의 **제목**이 이슈 권장 출처 제목과 substring 매칭되는가
- 각 footnote의 **URL 경로**가 이슈 권장 URL의 경로와 일치하는가 (도메인은 같아도 슬러그가 다르면 환각 의심)
- 매칭 안 됨 → 환각 의심 (특히 *그럴듯한 새 제목 + 짧은 루트 URL* 조합)

**[CHK-3] 이슈에 없는 외부 출처 임의 추가**

```bash
# PR이 사용한 도메인 집합 = footnote 정의 + "참고" 섹션의 외부 링크
# 이슈가 권장한 도메인 집합과 set diff
```

- PR ∖ 이슈 = 작성자가 임의로 추가한 출처
- 추가 출처가 *실재 1차 자료*인지 *fabrication*인지 판단
- 실재해도 가드레일 §3 (존재하지 않는 보고서 인용 금지)의 *정신* — 이슈에 명시되지 않은 출처는 환각 위험 영역

**[CHK-4] 임의 수치 검사**

```bash
grep -nE '[0-9]+\s*(%|배|건|회|명|줄|라인)' <파일>
grep -nE '\$[0-9]+|ACU|/월|/month' <파일>  # 가격
```

각 수치에 대해:
- 인접 footnote가 있는가
- 그 footnote가 *A등급 출처*인가
- 작성자 가이드 수치(예: 골든셋 60%/30%/10% 권장)는 출처 귀속 X면 OK
- *공식 기관에 귀속된 수치*인데 출처 본문에 그 수치가 없으면 → 환각

**[CHK-5] 출처 호응 키워드 검사**

```bash
grep -nE '보고서|Report|Survey|Postmortem|연구|분석' <파일>
```

- 키워드 주변 N글자 안에 출처 매핑이 있는가
- 매핑된 출처가 *실재 가능*한 제목인가 (그럴듯한 새 보고서명 fabrication 검출)
- "공급망 공격", "도구 포이즈닝" 같은 *전문 용어*가 출처에 근거하는지 vs 작성자 일반화인지 구분

**[CHK-6] 공식 API·CLI·라이브러리 인터페이스 환각 검사** ⭐ (2026-05 추가)

PR #118(`direct_prompt`/`custom_instructions`), #120(`type: reference`/`max-tokens`/`{{ git.branch }}`), #122(`specify specify`/`plan`/`tasks` CLI) 같은 *공식 인터페이스 환각* 은 CHK-1~5로 안 잡힌다 — *그럴듯한 새 파라미터·필드·커맨드 이름*을 추측해 만드는 패턴이기 때문.

```bash
# YAML key/CLI flag/Python kwarg/슬래시 커맨드 후보 추출
grep -nE '^\s*[a-z_-]+:|--[a-z-]+|/[a-z][a-z.-]+|\{\{[^}]+\}\}' <파일>
```

각 후보에 대해:
- 인접 footnote가 *공식 docs URL*을 가리키는가
- WebFetch로 그 docs URL을 가져와 *해당 파라미터·필드·커맨드 이름*이 페이지에 실제 존재하는지 확인
- 일치하지 않으면 → CHK-6 위반. *비슷한 이름의 가짜 인터페이스* 환각

특히 의심해야 할 시그널:
- 같은 라이브러리에서 *underscore와 hyphen* 이 혼용된 경우 (예: `direct_prompt` vs `prompt`)
- *기존엔 별도 파라미터였던 것이 v1에서 패스스루로 통합된* 인터페이스 (e.g., `claude_args`)
- *CLI* 와 *슬래시 커맨드* 의 형태 혼동 (e.g., `specify plan` vs `/speckit.plan`)
- *공식에 명시되지 않은 frontmatter 필드* (e.g., `type`, `max-tokens`, `temperature` 같이 자주 환각되는 일반 LLM 파라미터)
- *공식에 없는 템플릿/치환 문법* (e.g., `{{ var }}` 대신 공식은 `` !`<command>` ``)

### 2.4 WebFetch 자동 보강 검사 (CHK-2·CHK-6 강화)

**다음 두 케이스는 *반드시* WebFetch로 보강 검사 — 그 외는 의심 등급 ↑ 항목만**:

**자동 케이스 1 — Footnote URL 200 OK + 제목 일치 (CHK-2 보강)**

각 footnote에 대해:
```
WebFetch(url=<footnote URL>, prompt="이 페이지의 정확한 제목과 게시일을 알려주세요. footnote가 인용할 만한 직접 인용 후보 1~2 문장과 함께. 페이지가 없으면 NOT FOUND.")
```

판정:
- 404 / 403 / NOT FOUND → 🔴 CHK-2 위반
- 리다이렉트 발견 → 🟡 footnote URL을 *리다이렉트 후 URL* 로 정정 권장 (`docs.claude.com → code.claude.com`, `anthropic.com/engineering/X → claude.com/blog/X` 같은 패턴)
- 페이지 제목이 footnote의 *"제목"* 과 substring 매칭 실패 → 🔴 환각 의심

**자동 케이스 2 — 공식 인터페이스 인용 (CHK-6 보강)**

본문이 *공식 docs URL의 footnote*를 인용하면서 *API 파라미터·CLI 옵션·frontmatter 필드·슬래시 커맨드 이름*을 사용한 경우:
```
WebFetch(url=<docs URL>, prompt="이 페이지에서 다음 식별자들의 실재 여부를 확인해 주세요: [PR이 사용한 파라미터/필드/커맨드 목록]. 각각에 대해 (a) 실제 페이지에 등장하는가, (b) 정확한 형태(underscore vs hyphen, CLI vs slash 등)는?")
```

판정:
- 실재 안 함 → 🔴 CHK-6 위반. 공식 표기로 정정
- 형태 다름 (underscore vs hyphen, CLI vs slash) → 🔴 CHK-6 위반
- 페이지의 *마이그레이션 표/breaking changes 섹션*에 *반대 방향* 으로 명시 → 🔴 CHK-6 위반 (PR #118의 v0/v1 표가 *정반대*로 작성된 패턴)

비용: 자동 케이스 1·2는 *footnote 수 ≤ 10건* 이라 비용 부담 작음. CHK-1·3·4·5의 grep만으로는 *2차 사이클 환각의 절반 이상이 안 잡혔다* — 자동 WebFetch가 필수.

### 2.5 리포트 형식

검수 후 다음 구조로 보고:

```markdown
# /audit-aq-pr <PR번호> 결과

## 메타
- PR: #<번호> (<제목>)
- 연결 이슈: #<이슈>
- 변경 파일: <경로>

## Front matter
| 항목 | 결과 |
|---|---|
| date +0900 | ✅/⚠️ |
| ... | ... |

## 환각 검사
| 검사 | 결과 | 위치 |
|---|---|---|
| CHK-1 영문 인용 | 🟢/🟡/🔴 | line N |
| CHK-2 footnote 비일치 | ... | ... |
| ... | ... | ... |

## 의심 항목 (라인별)
- **line N — [CHK-X] 환각 의심**: <설명>
  - 현재: "..."
  - 정정 제안: "..."

## 권장 조치
- 🔴 즉시 수정 (가드레일 직격 위반): N건
- 🟡 검증 필요 (WebFetch로 1차 확인): N건
- 🟢 통과: ...
```

---

## 3. 검사 카탈로그 — 실제 발견된 패턴

### 패턴 A: 그럴듯한 새 제목 + 짧은 루트 URL
**예** (PR #107):
- PR: SecurityWeek *"Prompt Injection Attacks on AI Coding Assistants Enable Supply Chain Compromise"* + URL `https://www.securityweek.com`
- 실제: *"Claude Code, Gemini CLI, GitHub Copilot Agents Vulnerable to Prompt Injection via Comments"* + 전체 슬러그 URL

→ **루트 도메인만 적힌 footnote는 항상 의심.** 1차 자료는 전체 슬러그 URL을 가진다.

### 패턴 B: 도메인 오타
**예** (PR #107): `scmedia.com` (실제 도메인은 `scworld.com`)
→ DNS 검증 또는 이슈 권장 URL 직접 비교.

### 패턴 C: 본문이 가짜 제목과 호응
**예** (PR #107): footnote는 *"Supply Chain Compromise"*, 본문은 "공급망 공격 시나리오", 섹션은 "공급망 경유 공격"
→ footnote만 정정해도 본문이 가짜 출처와 호응하면 정정 불완전. **본문 키워드까지 재구성** 필요.

### 패턴 D: 미허용 외부 출처 임의 추가
**예** (PR #108): "참고" B등급 섹션에 OpenAI Evals, HELM, Hamel Husain, Brainlid 추가 — 이슈 참고 섹션엔 없던 출처들.
→ 실재해도 가드레일 정신 위반. 이슈 권장값으로 교체.

### 패턴 E: 공식에 없는 수치를 공식 귀속
**예** (PR #110): "Anthropic 공식이 CLAUDE.md 200 라인 권장" — 공식은 *"short and human-readable"·"concise"* 만 명시, 200이라는 숫자 없음.
→ 수치 출처 격하 + 공식 표현 정확 인용.

### 패턴 F: 영문 직접 인용 + 자기 고백 footnote
**예** (PR #99, 이전 세션): `"..." — *Source*` 영문 인용, footnote에 "위 인용은 핵심 요지를 발췌한 것"
→ 작성자가 footnote에 자기 인지 문구를 적었다면 거의 확실한 fabrication.

### 패턴 G: 공식 인터페이스 환각 (2026-05 신규 추가)
**예** (PR #118, GitHub Actions 글):
- PR 본문: 액션 입력 파라미터 표에 `direct_prompt`, `custom_instructions`, `max_turns`, `timeout_minutes` 를 *별도 파라미터*로 명시
- 실제: v1.0 GA는 `prompt` 하나 + `claude_args` 로 모든 CLI 옵션을 통합. `direct_prompt`/`custom_instructions` 는 *v0 베타에서 v1.0에 제거된* 입력이며, 본문이 v0→v1 마이그레이션 표를 *완전히 반대* 로 작성

**예** (PR #120, Skills 글):
- PR 본문: `type: reference`/`task` frontmatter 필드, `context: inject`/`isolated` 값, `max-tokens` 한도, `{{ git.branch }}` 템플릿 변수
- 실제: 공식 frontmatter에 `type`·`max-tokens` 필드는 *존재하지 않음*. `context`는 `fork`만 존재. 동적 치환은 `` !`<command>` `` 백틱 문법

**예** (PR #122, Spec Kit 글):
- PR 본문: `specify specify`, `specify plan`, `specify tasks`, `specify implement` 의 *CLI 커맨드*로 묘사
- 실제: 이들은 모두 *슬래시 커맨드* `/speckit.specify`, `/speckit.plan` 등. `specify` CLI는 `init`·`extension`·`preset` 만 가짐

→ 공통: *비슷한 이름·구조의 가짜 인터페이스* 를 추측해 본문에 도배. CHK-1~5로 안 잡힘. **CHK-6 + 공식 docs WebFetch가 유일한 차단 수단**.

---

## 4. 한계 — 자동 검출 불가 영역

다음은 grep·set diff로 잡히지 않으므로 사람 또는 LLM 판단 필요:

- 본문 *내용*이 출처 글의 *실제 주장*과 일치하는지 (의역 vs 가공)
- 신조어 귀속 정확성 (검색·LLM 호출 필요)
- 본문 주장 자체의 사실성 (CHK-X에 걸리지 않는 단정형 문장)
- 출처 페이지가 *실제로 존재*하는지 (도메인은 맞아도 슬러그 환각 — WebFetch 필요)

→ 본 스킬은 *1차 패스*다. 의심 등급 ↑ 항목은 사람·LLM이 마무리.

---

## 5. PR 정정 워크플로우

본 스킬 결과로 환각이 발견되면:

1. PR 브랜치의 worktree 확인 (`git worktree list`)
2. 해당 worktree에서 직접 수정:
   - footnote 정정 (제목·URL → 이슈 권장값)
   - 본문 호응 키워드 정정 (본문이 가짜 출처와 호응하면 본문도 손봐야 함)
   - 수치 출처 격하 (공식에 없는 수치는 커뮤니티 통념으로)
3. 커밋 메시지 한글:
   - `🐛 환각된 출처 제목·URL 정정 및 본문 출처 일치 재구성`
   - `🐛 [^X] 출처 정정 (이슈 권장 1차 자료로)`
4. PR 브랜치에 푸시 (사용자가 사전 승인한 경우)
5. PR Ready 전환 (`gh pr ready <PR번호>`)

---

## 6. 절대 하지 말 것

- 본 스킬 결과를 그대로 "통과"로 신뢰하기 — 1차 패스일 뿐
- WebFetch로 *모든* 출처 검증 (비용 비효율) — 의심 등급 ↑ 항목만
- 출처 정정 시 footnote만 고치고 본문 호응 키워드는 그대로 두기 (PR #107 패턴)
- 가격·과금 수치를 시점 표기 없이 인용
- 머지 후에야 환각 발견 → PR 단계에서 잡아야 정정 commit 최소화

---

## 7. 참고 기록

이 스킬은 2026-05-17 PR #101~#105(=#106~#110) 5건 일괄 검수 과정에서 도출됐고, 2026-05-19 PR #111~#116(=#117~#122) 6건 사이클에서 **패턴 G·CHK-6** 가 추가됐다.

당시 발견된 환각 누적 카탈로그:
- PR #106 (#101): `[^ce]` URL 누락 + 가짜 제목 — 패턴 A
- PR #107 (#102): SecurityWeek footnote 6건 제목·URL fabrication + 본문이 가짜 제목과 호응 — 패턴 A·B·C
- PR #108 (#103): postmortem URL·제목 환각 + Hamel Husain·Brainlid 미허용 외부 인용 — 패턴 D
- PR #110 (#105): "Anthropic 공식 200 라인 권장"이 공식에 없음 — 패턴 E
- PR #117 (#111): footnote 5개 모두 *URL 누락* + 모델 ID `claude-opus-4-5-20251001`(존재 안 함) + Bash 파라미터 `allowed_commands`(존재 안 함) — 패턴 A·G
- PR #118 (#112): `direct_prompt`/`custom_instructions`/`max_turns`/`timeout_minutes` *공식에 없는 파라미터*, v0→v1 마이그레이션 표가 *완전 반대 방향* — 패턴 G (역대 최악)
- PR #119 (#113): 4개 footnote URL 슬러그 환각, `registry.mcp.so` 도메인 오타 — 패턴 A·B
- PR #120 (#114): `type:reference`·`max-tokens`·`{{ git.branch }}` 등 공식 frontmatter·문법 *대량 fabrication* — 패턴 G (전면 재작성 필요)
- PR #121 (#115): 임의 50–70%대 수치, Diamond 임계값 환각 — 패턴 E
- PR #122 (#116): CLI 커맨드 `specify specify/plan/tasks/implement` 환각 — 패턴 G

**가장 큰 교훈**: 이슈에 *정확한 URL을 명시해도* AQ는 *URL을 재해석/단축*해 환각함 (#119 케이스). 따라서 작성 가드만으론 부족하고:
1. 이슈 단계 — *footnote 슬롯을 완성된 형태로 박아 AQ가 복사하게* (`write-aq-issue` §2.4 갱신)
2. PR 단계 — *CHK-6 + WebFetch 자동 검증* (본 스킬 §2.4 갱신)
3. 머지 단계 — `audit-aq-pr` 통과 전 Ready 전환 금지
