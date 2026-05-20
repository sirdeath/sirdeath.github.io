---
title: "MCP Registry & Agentic AI Foundation — 도구 표준화의 1년"
author: sirdeath
date: 2026-06-03 10:00:00 +0900
categories: [AI-Industry, News]
tags: [mcp, ai, agentic-ai, claude, protocol, registry, open-source, linux-foundation, "2025"]
math: false
mermaid: true
description: MCP Registry 프리뷰(2025-09)와 Anthropic의 MCP 기증(2025-12, Linux Foundation 산하 Agentic AI Foundation)으로 변화한 생태계 구조 — 서브레지스트리·중재·거버넌스를 중심으로 정리한다.
---

## 들어가며

Model Context Protocol(MCP)이 처음 공개된 지 1년이 됐다. 초기에는 AI 모델이 외부 도구를 호출하는 방식을 표준화하는 단일 프로토콜로 주목받았다. 그러나 2025년 하반기를 거치며 MCP 생태계는 두 가지 큰 전환을 맞았다.

첫째, **MCP Registry 프리뷰**(2025-09)가 등장하면서 MCP 서버를 발견·검색하는 중앙 인프라가 처음으로 제시됐다.[^registry-intro] 둘째, Anthropic이 MCP를 **Linux Foundation 산하 Agentic AI Foundation(AAIF)**에 **기증(donating)**하면서(2025-12) 프로토콜 거버넌스가 단일 기업 밖으로 이동했다.[^donating]

이 글은 그 두 전환점을 중심으로 Registry 아키텍처·서브레지스트리·중재·거버넌스 구조를 정리한다.

> MCP 서버를 직접 구축하고 Claude Code에 연결하는 실습 내용은 [Claude Code MCP 서버 구축 완전 가이드](/posts/claude-code-mcp-server-guide/)를 참고하라.

---

## 1. MCP Registry 프리뷰 — 서버 발견의 인프라

### 왜 Registry가 필요한가

MCP 프로토콜 자체는 "AI 호스트와 MCP 서버가 어떻게 통신하는가"를 정의한다. 그러나 "어떤 MCP 서버가 존재하는가"를 알 방법이 없었다. GitHub 저장소를 검색하거나, README를 읽거나, 커뮤니티 목록에 의존하는 것이 전부였다.

2025년 9월 8일, MCP 공식 블로그는 **MCP Registry 프리뷰**를 발표했다.[^registry-intro] Registry는 MCP 서버의 메타데이터(이름, 버전, 노출하는 Tools/Resources/Prompts, 전송 방식 등)를 중앙에서 색인하고 API로 제공하는 인프라다.

Registry가 풀려는 문제는 세 가지다:

- **발견(Discovery)**: 어떤 서버가 존재하는지 검색할 수 있어야 한다.
- **검증(Verification)**: 서버 메타데이터가 정확한지, 발행자가 신뢰할 수 있는지 확인할 수 있어야 한다.
- **상호운용성(Interoperability)**: 다양한 호스트(Claude Code, Claude Desktop, 서드파티 클라이언트)가 같은 기준으로 서버 정보를 소비할 수 있어야 한다.

### Registry의 핵심 구조

Registry는 **중앙 레지스트리**와 **서브레지스트리(sub-registry)**로 나뉜다. 중앙 레지스트리는 공식 MCP 서버 목록을 관리하고, sub-registry는 특정 도메인·조직·커뮤니티가 자체 서버 목록을 운영하면서 중앙 레지스트리와 연동하는 구조다.

```mermaid
graph TD
    CR["🗂️ MCP Central Registry"]

    subgraph Sub["Sub-Registries"]
        SR1["🏢 Enterprise Sub-Registry\n사내 MCP 서버 목록"]
        SR2["🔌 Community Sub-Registry\n커뮤니티 서버 목록"]
        SR3["🔧 Vendor Sub-Registry\n벤더 공식 서버 목록"]
    end

    subgraph Servers["MCP Servers"]
        S1["📁 Filesystem Server"]
        S2["🗄️ Database Server"]
        S3["🔍 Search Server"]
        S4["🛠️ Custom Tool Server"]
    end

    subgraph Clients["Hosts / Clients"]
        C1["Claude Code"]
        C2["Claude Desktop"]
        C3["Third-party Client"]
    end

    CR <-->|"Federation"| SR1
    CR <-->|"Federation"| SR2
    CR <-->|"Federation"| SR3

    SR1 --> S1
    SR1 --> S2
    SR2 --> S3
    SR3 --> S4

    C1 -->|"Registry API"| CR
    C2 -->|"Registry API"| CR
    C3 -->|"Registry API"| SR2
```

이 구조의 핵심은 **연합(federation)**이다. 모든 서버가 중앙 레지스트리에 직접 등록될 필요 없이, sub-registry가 독립적으로 운영되면서도 중앙과 연동될 수 있다. 사내 전용 MCP 서버를 외부에 노출하지 않으면서도 조직 내 Registry API를 통해 발견하는 구조가 된다.

> **주의**: Registry 프리뷰는 2025-09 기준 Preview 단계였다. API 명세와 sub-registry 연동 방식은 이후 변경됐을 수 있다.
{: .prompt-warning }

---

## 2. MCP 도구 표준화의 1년 — 생태계 현황

2025년 11월 25일, MCP 공식 블로그는 **"One Year of MCP"** 포스트를 발행했다.[^one-year] 프로토콜 공개 1주년을 맞아 생태계가 어느 지점까지 왔는지를 정리한 글이다.

### 주요 확산 영역

**IDE와 코딩 에이전트**: Claude Code, Claude Desktop을 비롯해 다수의 서드파티 AI 코딩 도구가 MCP를 네이티브로 지원하기 시작했다. 개발자가 직접 MCP 서버를 만들어 자신의 워크플로에 통합하는 사례가 늘었다.

**엔터프라이즈 통합**: 사내 데이터 소스(데이터베이스, 문서 시스템, 업무 API)를 MCP 서버로 감싸 AI 에이전트에게 노출하는 패턴이 자리를 잡았다. stdio 기반의 로컬 서버와 Streamable HTTP 기반의 원격 서버 두 가지 형태로 운용된다.

**커뮤니티 서버 생태계**: GitHub에 공개된 오픈소스 MCP 서버가 빠르게 증가했다. 파일시스템, 데이터베이스, 검색, 일정 관리, 코드 실행 등 범용 도구부터 특정 SaaS를 감싸는 서버까지 다양한 서버가 등장했다.

### 표준화가 가져온 변화

1년의 가장 큰 성과는 "AI 에이전트가 도구를 사용하는 방식"의 표준이 생겼다는 점이다. MCP 이전에는 각 AI 플랫폼이 도구 연동 방식을 제각각 정의했다. MCP는 Tools·Resources·Prompts 세 가지 원시 타입과 JSON-RPC 2.0 기반 전송 계층을 표준화함으로써, 한 번 만든 MCP 서버가 여러 호스트에서 동작할 수 있는 기반을 만들었다.

> 프롬프트 인젝션 방어처럼 MCP 생태계 확장과 함께 부각된 보안 문제는 [AI 코딩 에이전트 프롬프트 인젝션 방어](/posts/ai-coding-agent-prompt-injection-defense/)에서 별도로 다뤘다.

---

## 3. Anthropic의 MCP 기증 — Agentic AI Foundation

2025년 12월 9일, Anthropic은 **MCP를 Linux Foundation에 기증(donating)**한다고 발표했다.[^donating] 프로토콜의 거버넌스가 Anthropic 단독 관리에서 업계 공동 거버넌스로 이동하는 전환점이었다.

### Agentic AI Foundation (AAIF)

Linux Foundation은 MCP를 수용하기 위해 **Agentic AI Foundation(AAIF)**을 신설했다. AAIF는 AI 에이전트 관련 오픈소스 프로젝트와 표준을 중립적으로 관리하는 재단이다.

Anthropic의 발표에서 MCP는 AAIF의 **founding projects** 중 하나로 명시됐다. "founding projects"라는 표현은 AAIF 출범 시점부터 포함된 초기 프로젝트를 의미한다.

### 기증의 의미

기증이 실질적으로 의미하는 것은 다음과 같다:

- **명세 소유권 이전**: MCP 프로토콜 명세는 Anthropic이 아닌 AAIF 산하의 공개 거버넌스 프로세스를 통해 발전한다.
- **중립 기반**: Anthropic의 경쟁사를 포함한 모든 기여자가 명세 개발에 동등하게 참여할 수 있다.
- **장기 지속성**: 단일 기업의 전략적 결정에 의해 프로토콜이 폐기되거나 분기되는 위험을 낮춘다.

> Anthropic의 발표 원문은 "donating"이라는 표현을 사용했다. "오픈소스화"나 "이관"과 구분되는 표현으로, 기존 오픈소스 상태에서 거버넌스 주체를 이전하는 행위를 가리킨다.
{: .prompt-info }

### Linux Foundation 모델과의 정합성

Linux Foundation은 Kubernetes(CNCF), Node.js(OpenJS Foundation), GraphQL(GraphQL Foundation) 등 다양한 업계 표준을 중립적으로 관리해온 선례가 있다. MCP를 AAIF에 편입시키는 것은 이 모델을 AI 에이전트 프로토콜 영역에 적용한 사례다.

---

## 4. 생태계 구조 변화 — 서브레지스트리·중재·거버넌스

Registry 등장과 AAIF 설립을 종합하면, MCP 생태계의 구조는 단일 프로토콜 + 단일 관리자에서 **다층 구조**로 이동했다.

### 서브레지스트리의 역할

Sub-registry는 Registry 아키텍처에서 중요한 설계 선택이다. 모든 MCP 서버를 단일 중앙 레지스트리에 등록하면 신뢰 검증·접근 제어·네임스페이스 충돌 등의 문제가 커진다. Sub-registry를 두면:

- **도메인별 분리**: 엔터프라이즈 내부 서버와 공개 서버를 분리 관리할 수 있다.
- **분산 신뢰**: 각 sub-registry가 자체 기준으로 서버를 검증하고, 중앙은 sub-registry 자체를 검증하는 계층 구조가 된다.
- **네임스페이스**: 같은 이름의 서버가 다른 sub-registry에 존재할 수 있다.

### 신뢰 모델 — 사전 네임스페이스 증명 + 사후 community moderation

Registry의 anti-impersonation 모델은 **사전 네임스페이스 소유권 증명(1차 방어선)** + *사후 community moderation*(보조) 두 계층으로 구성된다. 1차 방어선은 npm/PyPI 식의 사후-제거 모델이 아니라 **Go 모듈 프록시의 vanity import path 계열**에 가깝다 — *publish 시점*에 소유권을 강제한다.[^registry-repo]

#### 1차 방어선 — publish 시 소유권 증명

공식 `modelcontextprotocol/registry` README가 명시한 인증 메커니즘 4종:[^registry-repo]

- **GitHub OAuth** — 사용자 로그인 기반 (publish 본인 인증)
- **GitHub OIDC** — GitHub Actions에서 자동 publish 시 토큰 기반
- **DNS verification** — 도메인 소유권 (TXT 레코드 challenge)
- **HTTP verification** — 도메인 소유권 (HTTP challenge)

네임스페이스 형식별 검증 흐름:

| 네임스페이스 형식 | 검증 방식 | 예시 |
|---|---|---|
| `io.github.<user>/<server>` | publish 시 `<user>` 계정/조직 GitHub OAuth 로그인 + push 권한 증명 | `io.github.domdomegg/my-cool-mcp` 발행 시 `domdomegg`로 로그인 필요 |
| 도메인 네임스페이스 (`me.adamjones/<server>` 등) | DNS TXT 또는 HTTP challenge로 도메인 소유권 증명 | `me.adamjones/my-cool-mcp` 발행 시 `adamjones.me` 소유 증명 |

> 제3자 계정·도메인을 도용해 publish 하려 해도 OAuth/DNS 단계에서 자동 차단된다. 이는 본 블로그 [AI 코딩 에이전트 프롬프트 인젝션 방어](/posts/ai-coding-agent-prompt-injection-defense/)에서 다룬 *공급망 신뢰 경계* 논의와 직결된다.
{: .prompt-info }

#### 2차 방어선 — 사후 community moderation

1차 방어선을 통과한 후에도 *서버 동작이 정책 위반*이거나 *권한은 통과했지만 brand confusion이 발생*하는 경우를 위해 사후 중재 메커니즘이 존재한다. 신고 → 메인테이너 검토 → 제거 흐름이며, 이는 *1차 방어선의 보완*이지 *유일한 방어*가 아니다.

#### Sub-registry의 신뢰 위임 — 남은 빈칸

sub-registry가 public Registry로부터 패키지를 미러링할 때 두 가지 선택지가 있다:

1. **위임 신뢰** — 원본 Registry의 네임스페이스 검증 결과를 그대로 신뢰
2. **자체 재검증** — sub-registry 자체 정책으로 다시 검증

2026-05 현재 OpenAPI 스펙은 이 부분을 *명시적으로 정의하지 않은 빈칸*이다. 엔터프라이즈 sub-registry 운영자는 *어느 모델을 채택할지*를 자체 결정해야 하며, 이는 *Prompt Injection 글*의 신뢰 경계 논의와 같은 영역이다.

#### 양 계층 정리

| 층위 | 대상 | 시점 | 책임 주체 |
|------|------|------|---------|
| 1차 — publish 게이트 | 네임스페이스 소유권 증명 | 사전 (publish 시점) | Registry 자체 (자동) |
| 2차 — community moderation | 동작·정책 위반 | 사후 | 메인테이너 + 커뮤니티 |
| 3차 — sub-registry 재검증 | 미러링된 패키지의 자체 정책 | 미러링 시점 | Sub-registry 운영자 (선택) |

### 거버넌스 변화

```mermaid
graph LR
    subgraph Before["2024 — MCP 공개 시점"]
        A1["Anthropic"] -->|"단독 관리"| P1["MCP 명세"]
        P1 --> S1["MCP Servers"]
    end

    subgraph After["2025-12 — AAIF 설립 후"]
        direction TB
        A2["Anthropic\n(founding member)"] --> AAIF["Agentic AI Foundation\nLinux Foundation 산하"]
        B2["기타 기여자"] --> AAIF
        AAIF -->|"거버넌스"| P2["MCP 명세"]
        P2 --> R2["MCP Registry"]
        R2 --> SR["Sub-Registries"]
        SR --> S2["MCP Servers"]
    end
```

거버넌스 이동의 실질적 효과는 시간이 지나면서 드러날 것이다. 중립 재단 모델이 표준화 속도를 높이는지, 아니면 다자간 협의 과정이 속도를 늦추는지는 현재 시점에서 단정하기 이르다.

---

## 5. Registry API 활용

MCP Registry는 API를 통해 서버 목록을 조회하고 검색할 수 있다.[^registry-api] 기본 구조는 REST 방식이며, 주요 엔드포인트는 다음과 같다.

### 서버 목록 조회

```bash
# 전체 서버 목록 (페이지네이션)
GET /v0/servers

# 특정 서버 상세 조회
GET /v0/servers/{id}
```

응답에는 서버 이름, 버전, 노출하는 Tools/Resources/Prompts 목록, 전송 방식(stdio/HTTP), 발행자 정보, 라이선스 등의 메타데이터가 포함된다.

### 클라이언트 통합 패턴

```python
import httpx

REGISTRY_BASE = "https://registry.modelcontextprotocol.io/v0"

def search_mcp_servers(query: str) -> list[dict]:
    resp = httpx.get(f"{REGISTRY_BASE}/servers", params={"q": query})
    resp.raise_for_status()
    return resp.json()["servers"]

servers = search_mcp_servers("filesystem")
for server in servers:
    print(server["name"], server["version"])
```

> Registry API의 엔드포인트·응답 구조는 Preview 단계 이후 변경됐을 수 있다. 실제 통합 전에 공식 API 문서를 확인하라.
{: .prompt-warning }

### Sub-registry API

Sub-registry는 중앙 Registry와 동일한 API 명세를 구현한다. 클라이언트는 `REGISTRY_BASE` URL만 sub-registry의 엔드포인트로 바꾸면 동일한 코드로 사내 Registry를 조회할 수 있다.

---

## 6. 이 변화가 실무에 의미하는 것

Registry와 AAIF가 등장했다고 해서 오늘 당장 기존 MCP 서버를 다시 작성해야 하는 것은 아니다. 기존에 작성한 MCP 서버는 그대로 동작한다. 그러나 중장기적으로 몇 가지 실무적 함의가 있다.

**서버 등록 고려**: 공개 목적의 MCP 서버라면 Registry에 등록하는 것이 발견 가능성을 높이는 경로가 된다. 등록 절차와 검증 기준은 Registry 운영 정책에 따라 다르다.

**Sub-registry 운용 검토**: 사내에서 다수의 MCP 서버를 운용하는 조직이라면, 자체 sub-registry를 두어 서버 목록을 중앙에서 관리하는 것이 운용 효율을 높인다. 중앙 Registry에 연동하지 않아도 조직 내 발견 인프라로 충분히 유용하다.

**거버넌스 동향 주시**: MCP 명세가 AAIF 프로세스를 통해 발전하면서 새로운 원시 타입이나 전송 방식이 추가될 수 있다. 공식 명세 저장소와 AAIF 채널을 모니터링하면 변경에 앞서 대응할 수 있다.

> CLAUDE.md·AGENTS.md를 통해 에이전트에게 MCP 서버 활용 방식을 지시하는 패턴은 [CLAUDE.md · AGENTS.md 설계 패턴](/posts/claude-md-agents-md-design-patterns/)에서 다뤘다.

---

## 마무리

MCP가 걸어온 1년은 "단일 기업의 프로토콜 제안"에서 "업계 공동 거버넌스 표준"으로의 전환이었다. Registry 프리뷰로 서버 발견 인프라가 생겼고, AAIF 설립으로 명세의 거버넌스 주체가 분산됐다. Sub-registry와 연합 구조는 엔터프라이즈 내부 사용과 퍼블릭 생태계 양쪽에 실용적인 경로를 제시한다.

프로토콜이 얼마나 넓게 확산될지, AAIF가 거버넌스를 얼마나 효과적으로 운영할지는 현재 시점에서 단정하기 이르다. 다만 표준 거버넌스가 단일 기업 밖으로 이동했다는 사실 자체는 생태계 참여자에게 의미 있는 신호다.

---

## 참고

### A등급 (본문 직접 인용 출처)

[^registry-intro]: MCP Official Blog, *"Introducing the MCP Registry"*, 2025-09-08. <https://blog.modelcontextprotocol.io/posts/2025-09-08-mcp-registry-preview/>

[^one-year]: MCP Official Blog, *"One Year of MCP: November 2025 Spec Release"*, 2025-11-25. <https://blog.modelcontextprotocol.io/posts/2025-11-25-first-mcp-anniversary/>

[^donating]: Anthropic, *"Donating the Model Context Protocol and establishing the Agentic AI Foundation"*, 2025-12-09. <https://www.anthropic.com/news/donating-the-model-context-protocol-and-establishing-of-the-agentic-ai-foundation>

[^registry-api]: MCP Registry. <https://registry.modelcontextprotocol.io>

[^registry-repo]: `modelcontextprotocol/registry` 공식 저장소. <https://github.com/modelcontextprotocol/registry>. 인증 방식(GitHub OAuth·OIDC·DNS·HTTP) 및 네임스페이스 형식(`io.github.<user>/<server>`, 도메인 네임스페이스) 명세 출처. 2026-05-20 ALEF 봇 댓글이 본 글 §4의 사후-중재 위주 서술을 보강하도록 지적한 사실 검증 출처(이슈 #113 참조).

### B등급 (방향성 참고용, 본문 직접 인용 없음)

- [Claude Code MCP 서버 구축 완전 가이드](/posts/claude-code-mcp-server-guide/) — MCP 서버 구현·보안·전송 방식 비교
- [AI 코딩 에이전트 프롬프트 인젝션 방어](/posts/ai-coding-agent-prompt-injection-defense/) — MCP 생태계 확장에 따른 보안 문제
- [CLAUDE.md · AGENTS.md 설계 패턴](/posts/claude-md-agents-md-design-patterns/) — 에이전트에게 MCP 활용 방식 지시하기

---

*관련 글:*
- [Claude Code MCP 서버 구축 완전 가이드 — 외부 도구 통합과 보안](/posts/claude-code-mcp-server-guide/)
- [AI 코딩 에이전트 프롬프트 인젝션 방어 — 신뢰 경계와 가드레일](/posts/ai-coding-agent-prompt-injection-defense/)
- [CLAUDE.md · AGENTS.md 설계 패턴 — 200 라인 원칙과 모듈화](/posts/claude-md-agents-md-design-patterns/)
