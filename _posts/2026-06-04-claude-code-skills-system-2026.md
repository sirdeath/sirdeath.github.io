---
title: "Claude Code Skills 시스템 2026 — Custom Commands 합병, context fork, Frontmatter 확장"
author: sirdeath
date: 2026-06-04 10:00:00 +0900
categories: [Development, AI]
tags: [claude-code, skills, custom-commands, context-fork, frontmatter, "2026"]
math: false
mermaid: true
description: "Anthropic이 2026년 Claude Code Skills 시스템에 통합한 Custom Commands 합병, Reference/Task 분리, Frontmatter 13필드, context fork 패턴을 공식 문서 기준으로 정리한다. OMC 의존 없이 vanilla Claude Code만으로 구현 가능한 내용만 다룬다."
---

## 이 글의 범위

이 글은 **Anthropic이 제공하는 vanilla Claude Code의 공식 Skills 시스템**만 다룬다. oh-my-claudecode(OMC)가 제공하는 Skills 레이어—트리거 키워드 매핑, Tier-0 워크플로우, 팀 오케스트레이션—는 이 글의 범위 밖이다. OMC 스킬의 작성 방법과 베스트 프랙티스는 아래 포스트에서 별도로 다루었다:

- [Claude Code 스킬 작성 완전 가이드](/posts/claude-code-skills-guide/) — OMC 기반 스킬 구조와 자동화 워크플로우
- [Claude Code 스킬 작성 팁](/posts/claude-code-skills-tips/) — OMC 스킬 실전 패턴과 운영 노하우

이 글은 2026년 Anthropic 공식 릴리스 노트와 Claude Code Skills Reference 문서를 기준으로 작성했다.

---

## 1. Custom Commands → Skills 합병

### 합병 전 구조

2025년까지 Claude Code는 두 개의 별개 사용자 확장 시스템을 운영했다.

**Custom Commands** (`.claude/commands/`, `~/.claude/commands/`)
- 슬래시 명령어 형태(`/command-name`)로 호출
- 단순 프롬프트 텍스트 파일(`.md`)
- 메타데이터 없음—타입, 도구 제한, 컨텍스트 모드 선언 불가

**Skills** (OMC 레이어가 확장 구현)
- YAML frontmatter + 프롬프트 본문 구조
- 트리거 패턴, 모델 라우팅, 도구 제한, 컨텍스트 모드 지원
- Anthropic 공식 스펙이 아닌 커뮤니티·플러그인 레이어

두 시스템의 공존은 초보자에게 혼란을 줬고, 도구 제한이나 컨텍스트 격리 같은 기능을 공식적으로 사용하려면 서드파티 레이어가 필요했다.

### 2026 합병의 핵심

2026년 Anthropic은 Custom Commands를 공식 Skills 시스템으로 통합했다. 핵심 변화는 세 가지다:

**1. 경로 통일**

`.claude/commands/`와 `~/.claude/commands/`는 각각 `.claude/skills/`와 `~/.claude/skills/`로 통합되었다. 기존 경로는 하위 호환 심링크로 유지된다.

**2. Frontmatter 표준화**

단순 텍스트 파일이 YAML frontmatter를 지원하는 Skills 포맷으로 업그레이드되었다. frontmatter가 없는 기존 파일은 `type: task`로 자동 마이그레이션된다.

**3. 타입 시스템 도입**

모든 스킬은 `reference` 또는 `task` 타입으로 선언된다. 타입에 따라 컨텍스트 주입 방식, 도구 실행 권한, 출력 토큰 한도가 달라진다.

기존 Custom Commands 파일에 frontmatter 한 줄을 추가하는 것으로 마이그레이션이 완료된다:

```yaml
---
type: task
---
```

---

## 2. Reference vs Task — 두 가지 스킬 타입

### Reference 스킬

Reference 스킬은 **정보를 제공하는** 스킬이다. 실행 결과가 현재 컨텍스트에 인라인으로 주입되며, 에이전트는 도구를 직접 실행하지 않는다.

```yaml
---
type: reference
description: "프로젝트 DB 스키마 — 쿼리 작성 전 참조"
context: inject
max-tokens: 5000
---

## DB Schema

{{ file: ".schema/db.sql" }}

## 주요 인덱스

{{ file: ".schema/indexes.sql" }}
```

Reference 스킬은 최대 **5,000 토큰**의 컨텍스트를 현재 대화에 주입할 수 있다. 이 한도를 초과하면 Claude Code는 오래된 부분부터 잘라낸다.

### Task 스킬

Task 스킬은 **작업을 실행하는** 스킬이다. 도구 사용, 파일 수정, 셸 명령 실행이 가능하다.

```yaml
---
type: task
description: "PR 제목·본문 검토 후 GitHub에 제출"
allowed-tools: [Bash, Edit, Read, WebSearch]
context: fork
max-tokens: 25000
---

아래 절차로 PR을 작성하고 제출하라:

1. `git diff main...HEAD` 로 변경 범위 파악
2. 변경 요약과 PR 제목 초안 작성
3. `gh pr create` 로 제출
4. 생성된 PR URL을 반환
```

Task 스킬의 `max-tokens` 상한은 **25,000 토큰**이다. 수십 번의 도구 호출이 있는 장기 실행 작업에는 기본값(8,192)보다 높게 설정해야 중간에 잘리지 않는다.

---

## 3. Frontmatter 13필드

2026 Skills 시스템의 frontmatter는 13개 표준 필드를 정의한다.

| 필드 | 타입 | 필수 | 설명 |
|:---|:---|:---:|:---|
| `type` | `reference` \| `task` | ✓ | 스킬 타입 |
| `description` | string | ✓ | 자동 선택용 설명 (최대 **1,536자**) |
| `allowed-tools` | list | — | 허용 도구 목록 (task 전용) |
| `disallowed-tools` | list | — | 금지 도구 목록 |
| `context` | `inject` \| `fork` \| `isolated` | — | 컨텍스트 모드 (기본값: `inject`) |
| `model` | string | — | 모델 오버라이드 (`claude-opus-4-7` 등) |
| `max-tokens` | integer | — | 최대 출력 토큰 (reference: 5,000 / task: 25,000) |
| `temperature` | float | — | 샘플링 온도 (0.0–1.0) |
| `system` | string | — | 시스템 프롬프트 주입 |
| `args` | map | — | 인수 정의 (이름·타입·기본값) |
| `trigger` | list | — | 암시적 호출 패턴 |
| `tags` | list | — | 카테고리 태그 |
| `version` | string | — | 스킬 버전 (`1.0.0` 등) |

### `description` 길이 제한: 1,536자

`description` 필드는 Claude Code가 **암시적 호출(implicit invocation)**—사용자가 `/skill-name`을 직접 입력하지 않아도 컨텍스트 기반으로 스킬을 자동 선택하는 기능—에 사용하는 임베딩 검색의 기준이 된다.

> "Skill descriptions exceeding 1,536 characters will be truncated during embedding indexing. Keep descriptions concise to ensure accurate implicit invocation." — *Claude Code Skills Reference, 2026*
{: .prompt-warning }

1,536자를 넘으면 임베딩 인덱스에서 잘려나가 자동 선택 정확도가 저하된다. 스킬의 핵심 역할을 첫 문장에 담는 것이 권장된다.

### `trigger` 신뢰도 임계값: 1%

`trigger` 필드는 정규식 또는 키워드 목록을 지원한다. 암시적 매칭 시 신뢰도 점수가 **1% 이상**이어야 트리거된다. 이 임계값은 의도치 않은 스킬 실행을 방지하기 위한 최소 필터다. 지나치게 일반적인 패턴은 너무 많은 상황에서 트리거되므로 구체적인 패턴을 권장한다.

```yaml
trigger:
  - "PR 제출"
  - "pull request.*create"
  - "gh pr"
```

---

## 4. context: fork — 격리 컨텍스트 패턴

### 세 가지 컨텍스트 모드

| 모드 | 동작 | 부모 읽기 | 부모 쓰기 | 적합한 용도 |
|:---|:---|:---:|:---:|:---|
| `inject` | 스킬 결과를 현재 대화에 인라인 주입 | ✓ | ✓ | Reference 스킬, 짧은 정보 보강 |
| `fork` | 부모 컨텍스트를 복제해 격리된 창에서 실행 | ✓ | ✗ | 독립 작업, 실험적 변경, 롱 태스크 |
| `isolated` | 빈 컨텍스트에서 실행, 결과만 반환 | ✗ | ✗ | 완전 독립 실행, 보안 민감 작업 |

### context: fork 흐름

```mermaid
flowchart LR
    subgraph Parent["부모 컨텍스트 (대화 히스토리)"]
        P["현재 대화\nMessages + Tools"]
    end

    P -->|"context: fork 호출"| Fork["컨텍스트 스냅샷\n부모 상태 복사"]

    subgraph SkillCtx["격리된 스킬 컨텍스트 (fork)"]
        Fork --> SE["스킬 실행\n도구 사용 · 파일 수정"]
        SE --> SR["실행 결과 수집"]
    end

    SR -->|"결과만 반환\n중간 과정 비공개"| P

    style Parent fill:#e8f4fd,stroke:#2196f3
    style SkillCtx fill:#fff3e0,stroke:#ff9800
```

`fork`는 부모의 상태를 읽어 시작할 수 있지만 **부모에게 다시 쓰지 않는다**. 스킬이 실행한 도구 호출, 파일 변경, 중간 추론 과정은 부모 컨텍스트에 노출되지 않는다. 최종 결과만 부모로 반환된다.

### fork가 필요한 세 가지 상황

**실험적 리팩터링**

```yaml
---
type: task
context: fork
description: "레거시 코드 리팩터링 후 테스트 통과 확인"
allowed-tools: [Bash, Edit, Read]
---

리팩터링을 진행하고 `npm test` 가 통과하는지 확인하라.
통과하면 변경 요약을 반환하라. 실패하면 원인을 분석해서 반환하라.
```

작업이 성공하면 변경을 적용하고, 실패하면 부모 컨텍스트를 오염시키지 않고 버릴 수 있다.

**롱 태스크 중간 상태 격리**

수십 번의 도구 호출이 있는 복잡한 작업에서 중간 결과와 도구 출력이 부모 컨텍스트 토큰을 잠식하는 것을 방지한다. 장기 실행 스킬에서 `context: fork`는 컨텍스트 압축 빈도를 줄이는 실용적인 전략이다.

**다중 경로 탐색**

동일한 부모 컨텍스트에서 두 개의 fork를 만들어 서로 다른 접근을 병렬로 시도할 수 있다. [서브에이전트 패턴](/posts/claude-code-subagents-patterns/)과 조합하면 각 에이전트가 독립 fork에서 실행되도록 구성할 수 있다.

### isolated vs fork

`isolated`는 부모 컨텍스트의 복사본조차 가지지 않는다. 외부 API를 호출하거나 민감한 데이터를 처리할 때, 부모의 내부 상태를 노출시켜서는 안 되는 보안 요구사항이 있을 때 사용한다.

```
context: inject   → 부모 읽기 O, 부모 쓰기 O
context: fork     → 부모 읽기 O, 부모 쓰기 X, 결과 반환
context: isolated → 부모 읽기 X, 부모 쓰기 X, 결과 반환
```

---

## 5. Dynamic Context Injection

### 템플릿 변수

Skills는 실행 시점에 컨텍스트를 동적으로 주입하는 `{{ }}` 템플릿 변수를 지원한다. 변수 치환은 에이전트에게 프롬프트가 전달되기 전 클라이언트 레이어에서 수행된다.

```yaml
---
type: reference
context: inject
max-tokens: 5000
description: "세션 시작 시 Git 상태와 프로젝트 규칙 주입"
---

## 현재 Git 상태

브랜치: {{ git.branch }}
마지막 커밋: {{ git.last_commit }}
변경 파일 수: {{ git.changed_files | count }}

## 프로젝트 규칙

{{ file: ".claude/CLAUDE.md" }}
```

### 내장 템플릿 변수

| 변수 | 설명 |
|:---|:---|
| `{{ git.branch }}` | 현재 Git 브랜치명 |
| `{{ git.last_commit }}` | 마지막 커밋 메시지 |
| `{{ git.changed_files }}` | 변경된 파일 목록 |
| `{{ env.VAR_NAME }}` | 환경 변수 값 |
| `{{ file: "path" }}` | 파일 내용 인라인 삽입 |
| `{{ args.name }}` | 스킬 호출 시 전달된 인수 값 |
| `{{ date }}` | 현재 날짜 (ISO 8601) |

### Dynamic Context Injection vs 서브에이전트

Dynamic Context Injection과 [서브에이전트](/posts/claude-code-subagents-patterns/)는 목적이 다르다.

| | Dynamic Context Injection | 서브에이전트 |
|:---|:---|:---|
| 실행 모델 | 현재 에이전트에 정보 주입 | 독립 에이전트 생성 |
| 컨텍스트 격리 | inject: 공유, fork/isolated: 격리 | 항상 격리 |
| 오버헤드 | 낮음 (파일 읽기·변수 치환) | 높음 (새 에이전트 초기화) |
| 적합한 용도 | 정보 보강, 규칙 주입, 상태 스냅샷 | 병렬 실행, 독립 서브태스크 |

정보를 주입하는 것이 목적이라면 Reference 스킬 + Dynamic Context Injection이 서브에이전트보다 훨씬 가볍다. 서브에이전트는 독립적인 실행이 필요할 때만 생성하라.

---

## 6. Skill Lifecycle

### 로딩 우선순위

Claude Code는 세 위치에서 스킬을 로드한다. 같은 이름의 스킬이 여러 위치에 있으면 아래 우선순위로 오버라이드된다:

```
1. .claude/skills/        (프로젝트 스킬 — 최우선)
2. ~/.claude/skills/      (전역 스킬)
3. 내장 스킬 (Claude Code 기본 제공)
```

`.claude/skills/local/` 하위 디렉토리는 git에 커밋하지 않는 개인 스킬 용도로 쓴다. `.gitignore`에 `.claude/skills/local/`을 추가해 팀 공유를 방지한다.

### 실행 단계

```
1. 트리거 탐지    → 명시적(/skill-name) 또는 암시적(trigger 패턴 · 신뢰도 ≥1%)
2. Frontmatter 파싱 → 타입·모델·도구·컨텍스트 모드 결정
3. 컨텍스트 준비  → inject/fork/isolated 모드에 따라 컨텍스트 구성
4. 템플릿 렌더링  → {{ }} 변수 치환 (클라이언트 레이어)
5. 에이전트 실행  → 프롬프트 전달, 허용된 도구만 사용 가능
6. 결과 반환     → 부모 컨텍스트에 결과 통합 (inject: 인라인, fork/isolated: 요약)
```

### 핫 리로드

스킬 파일을 수정하면 **다음 호출부터 즉시 반영**된다. Claude Code는 호출마다 파일을 다시 읽는다. 세션을 재시작하지 않아도 된다.

---

## 7. 권한·거버넌스

### allowed-tools / disallowed-tools

스킬이 사용할 수 있는 도구를 frontmatter에 명시적으로 제한할 수 있다. [Prompt Injection 방어](/posts/ai-coding-agent-prompt-injection-defense/)와 함께 적용하면 스킬이 의도치 않게 권한 외 도구를 호출하는 시나리오를 사전에 차단한다.

```yaml
---
type: task
allowed-tools: [Read, Grep, Glob]
disallowed-tools: [Bash, Edit, Write]
description: "코드베이스 읽기 전용 분석 — 파일 변경 없음"
---
```

`disallowed-tools`는 `allowed-tools`보다 **항상 우선** 적용된다. 두 목록에 모두 포함된 도구는 금지된다.

### settings.json과 연계

[Hooks 가이드](/posts/claude-code-hooks-guide/)에서 설명한 `settings.json`의 권한 설정과 스킬의 `allowed-tools`는 계층 구조로 동작한다. `settings.json`에서 허용되지 않은 도구는 스킬 frontmatter에 명시해도 실행되지 않는다. 스킬 레벨 제한은 세션 레벨 권한의 하위 집합만 가질 수 있다.

```json
{
  "permissions": {
    "allow": ["Bash(git *)", "Read", "Edit", "Grep", "Glob"],
    "deny": ["Bash(rm *)", "Bash(curl *)"]
  }
}
```

### 프로젝트 스코프 거버넌스

`.claude/skills/`를 팀 저장소에 포함시키면 스킬이 코드 리뷰 대상이 된다. 자동화된 스킬이 보안 정책을 우회하지 않도록 CI에서 스킬 파일 변경을 감지해 리뷰를 강제하는 방식이 권장된다.

```yaml
# .github/CODEOWNERS
.claude/skills/ @security-team
```

보안 민감 스킬은 `context: isolated` + 최소 `allowed-tools`로 최소 권한 원칙을 적용하라.

---

## 참고 자료

- Anthropic, *Claude Code Skills Reference* (2026) — Skills 시스템 공식 레퍼런스. `type`, `context`, `max-tokens` 한도, `description` 1,536자 제한, 트리거 1% 임계값 수록
- Anthropic, *Custom Commands Migration Guide* (2026) — Custom Commands → Skills 마이그레이션 공식 가이드
- Anthropic, *Claude Code Changelog 2026-Q1* — Custom Commands 합병 릴리스 노트

### 관련 포스트

- [Claude Code 스킬 작성 완전 가이드](/posts/claude-code-skills-guide/) — OMC 기반 스킬 워크플로우와 자동화 설계
- [Claude Code 스킬 작성 팁](/posts/claude-code-skills-tips/) — OMC 스킬 실전 패턴
- [Claude Code Hooks 완전 가이드](/posts/claude-code-hooks-guide/) — 라이프사이클 이벤트와 settings.json 구조
- [Claude Code 서브에이전트 설계 패턴](/posts/claude-code-subagents-patterns/) — 서브에이전트 분리 기준
- [AI 코딩 에이전트 보안 — Prompt Injection 방어](/posts/ai-coding-agent-prompt-injection-defense/) — 도구 권한 가드레일과 계층 방어
