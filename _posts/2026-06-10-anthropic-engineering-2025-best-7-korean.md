---
title: Anthropic Engineering 2025 베스트 7 — 한국어 큐레이션
author: sirdeath
date: 2026-06-10 10:00:00 +0900
categories: [AI-Industry, News]
tags: [anthropic, engineering-blog, curation, agent, skills, mcp, "2025"]
math: false
mermaid: true
description: "Anthropic Engineering 블로그 2025-09~11 발행 7편을 한국어로 큐레이션한다. 각 글의 영문 직접 인용·한국어 요약·본 블로그 연결 글 매핑을 담았다."
---

## 이 글의 목적

Anthropic Engineering 블로그[^index]는 AI 에이전트 실무 영역에서 가장 직접적인 1차 자료다. 그러나 영문 원본을 빠르게 훑고 핵심을 한국어로 받아 보기는 어렵다. 이 글은 **2025년 9~11월에 발행된 7편**을 선별해 한국어로 정리한다.

### 큐레이션 선별 기준

세 조건을 모두 만족하는 글만 포함했다.

1. **발행 시점**: 2025-09-01 ~ 2025-11-30
2. **키워드 연관성**: 워크플로우·에이전트·도구·보안·메모리 — 본 블로그의 주요 토픽과 직접 겹치는 글
3. **직접 인용 가능한 핵심 정의**: 원문에 명확한 핵심 주장 문장이 있어 요약의 근거로 삼을 수 있는 글

---

## 비교 표

| 발행일 | 글 제목 | 핵심 주제 | 본 블로그 연결 글 |
|--------|---------|-----------|-----------------|
| 2025-09-11 | Writing effective tools for agents — with agents[^writing-tools] | 에이전트가 도구 설명을 스스로 개선하는 메타 워크플로우 | [Claude Agent SDK 빌드](/posts/claude-agent-sdk-build-your-first-agent/) |
| 2025-09-17 | A postmortem of three recent issues[^postmortem] | 3건의 서비스·모델 품질 이슈 회고 | [AI 코딩 에이전트 Evals](/posts/ai-coding-evals-claude-agent-sdk/) |
| 2025-10-16 | Equipping agents for the real world with Agent Skills[^agent-skills] | Agent Skills 표준 발표 | [Claude Code Skills 시스템](/posts/claude-code-skills-system-2026/) |
| 2025-10-20 | Beyond permission prompts: making Claude Code more secure and autonomous[^sandboxing] | 권한 모델 재설계와 샌드박스 전략 | [AI 코딩 에이전트 보안](/posts/ai-coding-agent-prompt-injection-defense/) |
| 2025-11-04 | Code execution with MCP: Building more efficient agents[^code-exec-mcp] | MCP 서버에서 코드 실행으로 컨텍스트 절약 | [MCP Registry](/posts/mcp-registry-agentic-ai-foundation/) |
| 2025-11-24 | Introducing advanced tool use on the Claude Developer Platform[^advanced-tools] | 수백~수천 도구를 동적으로 다루는 인터페이스 진화 | [Claude Code MCP 서버 가이드](/posts/claude-code-mcp-server-guide/) |
| 2025-11-26 | Effective harnesses for long-running agents[^harnesses] | 장기 실행 에이전트 가드레일·세션 간 연속성 설계 | [Context Engineering](/posts/context-engineering-for-ai-agents/) |

---

## 발행 타임라인

```mermaid
timeline
    title Anthropic Engineering 2025-09~11 큐레이션
    2025-09 : Writing effective tools for agents — with agents
             : A postmortem of three recent issues
    2025-10 : Equipping agents for the real world with Agent Skills
             : Beyond permission prompts
    2025-11 : Code execution with MCP
             : Introducing advanced tool use
             : Effective harnesses for long-running agents
```

---

## 글 1 — Writing effective tools for agents — with agents (2025-09-11)

> "You can even let agents analyze your results and improve your tools for you."[^writing-tools]

### 한국어 요약

도구 설명(tool description)을 잘 쓰는 일이 에이전트 성능의 병목이다. 이 글은 그 병목을 에이전트 자신이 해결하도록 하는 *메타 워크플로우*를 제안한다. 먼저 에이전트가 실제 태스크를 수행하면서 도구 사용 결과를 수집하고, 다음으로 평가 스크립트가 각 도구 설명의 성능을 측정한다. 마지막으로 Claude가 그 측정값을 분석해 도구 설명을 직접 개선한다. 도구를 *비결정적 시스템과의 계약*으로 취급해야 한다는 시각이 핵심이며, 반복 테스트 없이 배포하는 것은 계약 위반과 다를 바 없다는 주장이다. 이 접근은 도구 엔지니어링이 단발성 작업이 아니라 지속 평가 루프임을 확인한다.

### 본 블로그 연결

[Claude Agent SDK 빌드 가이드](/posts/claude-agent-sdk-build-your-first-agent/)에서는 도구 정의를 직접 코딩하는 방법을 다뤘는데, 이 글의 *에이전트 주도 평가 루프*를 그 위에 얹으면 도구 설명의 품질을 자동으로 끌어올릴 수 있다.

---

## 글 2 — A postmortem of three recent issues (2025-09-17)

> "We never reduce model quality due to demand, time of day, or server load."[^postmortem]

### 한국어 요약

이 글은 2025년 초에 발생한 세 건의 서비스·모델 품질 이슈를 솔직하게 공개한다. Anthropic은 서비스 부하나 시간대에 따라 *모델 품질을 낮추지 않는다*는 원칙을 명문화하고, 이를 지키기 위해 효율 대신 품질을 선택했다고 밝힌다. 인프라 변경이 모델 출력에 영향을 주지 않도록 매우 높은 기준을 유지하며, 이슈 발생 시 근본 원인 분석과 재발 방지 조치를 공개적으로 공유한다. 모델 회사가 자체 장애를 회고록으로 발행하는 것 자체가 드문 사례이며, 운영 투명성의 기준을 보여준다. 에이전트 시스템을 신뢰하려면 기반 모델의 일관성이 필수라는 점에서, 이 글은 신뢰 설계의 1차 자료다.

### 본 블로그 연결

[AI 코딩 에이전트 Evals 가이드](/posts/ai-coding-evals-claude-agent-sdk/)에서는 에이전트 출력을 평가하는 방법을 다루는데, 그 평가가 의미를 가지려면 기반 모델이 이 글처럼 *일관성을 보장*해야 한다는 전제 조건이 명확해진다.

---

## 글 3 — Equipping agents for the real world with Agent Skills (2025-10-16)

> "This led us to create Agent Skills: organized folders of instructions, scripts, and resources that agents can discover and load dynamically to perform better at specific tasks."[^agent-skills]

### 한국어 요약

*Agent Skills*는 Anthropic이 도입한 에이전트 특화 패키지 포맷이다. 지시문·스크립트·리소스를 하나의 폴더로 묶어 에이전트가 동적으로 로드할 수 있게 한다. 핵심 가치는 *조합 가능성*: 범용 에이전트 하나에 여러 Skills를 붙여 각기 다른 전문 에이전트를 만들 수 있다. 유스케이스별로 에이전트를 새로 구축하는 대신, 재사용 가능한 Skills를 쌓아가는 방식으로 절차적 지식을 축적한다. Skills는 팀 간에 공유되고, 신규 구성원의 온보딩 비용을 낮춘다. 이 발표는 에이전트 생태계 설계가 코드 재사용을 넘어 *절차적 지식 재사용*으로 진화하고 있음을 보여준다.

### 본 블로그 연결

[Claude Code Skills 시스템](/posts/claude-code-skills-system-2026/)은 Claude Code에서 Skills를 구현하는 방법을 상세히 다루며, 이 Anthropic Engineering 글이 제시한 원칙이 실제로 어떻게 코드화됐는지 확인할 수 있다.

---

## 글 4 — Beyond permission prompts: making Claude Code more secure and autonomous (2025-10-20)

> "Sandboxing creates pre-defined boundaries within which Claude can work more freely, instead of asking for permission for each action."[^sandboxing]

### 한국어 요약

매번 권한 승인을 클릭하는 방식은 두 가지 문제를 낳는다: 개발 속도 저하와 *승인 피로*. 이 글은 그 대안으로 *샌드박스 기반 신뢰 경계*를 제안한다. 파일시스템 격리와 네트워크 격리를 함께 적용해야 진정한 봉쇄가 이루어지며, 둘 중 하나라도 빠지면 봉쇄가 불완전해진다. 경계 내에서 Claude는 더 자유롭게 동작할 수 있고, 경계 밖으로 나가는 행위는 정의에 의해 차단된다. 이 방식은 권한을 *개별 행위별 판단*에서 *사전 정의된 영역*으로 끌어올린다. 에이전트 자율성이 높아질수록 이 설계가 필수가 된다.

### 본 블로그 연결

[AI 코딩 에이전트 Prompt Injection 방어](/posts/ai-coding-agent-prompt-injection-defense/)에서는 외부 입력을 통한 공격을 다루고 있는데, 이 글의 샌드박스 설계는 그 공격의 *영향 반경*을 제한하는 방어층으로 작동한다.

---

## 글 5 — Code execution with MCP: Building more efficient agents (2025-11-04)

> "Agents scale better by writing code to call tools instead."[^code-exec-mcp]

### 한국어 요약

에이전트가 MCP 도구를 직접 반복 호출하면 중간 결과가 컨텍스트를 빠르게 가득 채운다. 이 글은 그 대안으로 *코드 실행 패턴*을 제안한다: 에이전트가 도구를 직접 부르는 대신, 데이터를 로컬에서 처리하는 코드를 작성하고 실행한다. 예시로, 10,000행 데이터셋을 직접 받으면 컨텍스트가 폭발하지만, 에이전트가 쿼리 코드를 작성해 5행만 받아오면 컨텍스트가 절약된다. LLM은 코드 작성에 능숙하므로 이 강점을 레버리지하는 것이 합리적이라는 것이 논지다. MCP 환경에서 에이전트의 *컨텍스트 효율*을 높이는 핵심 패턴이다.

### 본 블로그 연결

[MCP Registry와 에이전트 AI 기반](/posts/mcp-registry-agentic-ai-foundation/)에서는 MCP 서버 생태계를 다루는데, 이 글의 코드 실행 패턴은 그 위에서 에이전트가 더 효율적으로 작동하는 방법이다.

---

## 글 6 — Introducing advanced tool use on the Claude Developer Platform (2025-11-24)

> "The future of AI agents is one where models work seamlessly across hundreds or thousands of tools."[^advanced-tools]

### 한국어 요약

기존 도구 사용 방식은 세션 시작 시 모든 도구를 한꺼번에 제공하는 정적 방식이었다. 이 글은 도구를 *온디맨드로 발견하고 로드*하는 동적 인터페이스를 소개한다. *프로그래밍 방식 도구 호출*을 통해 Claude가 개별 API 라운드트립 없이 코드로 여러 도구를 오케스트레이션할 수 있다. 수백~수천 개 도구 환경에서 에이전트가 과부하 없이 작업에 맞는 도구만 불러와 사용한다. 이 변화는 도구 사용을 *통합된 API 목록*에서 *탐색과 선택의 공간*으로 확장하며, 에이전트 아키텍처의 근본적 전환을 예고한다.

### 본 블로그 연결

[Claude Code MCP 서버 가이드](/posts/claude-code-mcp-server-guide/)에서는 MCP 서버를 연결하고 도구를 구성하는 방법을 다루는데, 이 글의 *동적 도구 로딩*은 그 구성의 다음 단계에 해당한다.

---

## 글 7 — Effective harnesses for long-running agents (2025-11-26)

> "Because context windows are limited, and because most complex projects cannot be completed within a single window, agents need a way to bridge the gap between coding sessions."[^harnesses]

### 한국어 요약

LLM의 컨텍스트 창은 유한하기 때문에 장기 실행 에이전트는 세션이 끊길 때마다 이전 상태를 잃는다. 이 글은 *두 에이전트 패턴*으로 이 문제를 해결한다: 초기 실행 시 환경을 설정하는 *이니셜라이저 에이전트*와, 이후 세션마다 점진적 진행을 담당하는 *코딩 에이전트*. 이니셜라이저는 상태를 지속 가능한 형태로 저장하고, 코딩 에이전트는 저장된 상태에서 작업을 재개한다. *하네스*는 이 두 에이전트를 연결하고, 실패·재시도·중간 결과를 관리하는 오케스트레이션 레이어다. 이 설계는 단기 세션 중심으로 설계된 기존 에이전트를 *시간적으로 확장*하는 핵심 패턴이다.

### 본 블로그 연결

[Context Engineering for AI Agents](/posts/context-engineering-for-ai-agents/)에서는 컨텍스트를 효율적으로 구성하는 방법을 다루는데, 이 글의 세션 간 상태 유지 패턴은 컨텍스트 엔지니어링의 *시간적 차원*을 추가한다.

---

## 큐레이터 메모 — 7편이 왜 묶이는가

### 시간순 맥락

이 7편은 단독 아티클이 아니다. Anthropic Engineering이 2024년 12월에 발행한 *Building Effective Agents*를 출발점으로 삼으면, 7편은 그 실행 지침의 *구체 구현체*들이다.

- 2024-12의 *Building Effective Agents*가 원칙을 제시했다면
- 2025-09의 두 글(Writing tools, Postmortem)은 *도구 엔지니어링 품질*과 *신뢰 기반*을 다졌다
- 2025-10의 두 글(Agent Skills, Sandboxing)은 *확장성*과 *안전성*을 구조화했다
- 2025-11의 세 글(MCP 코드 실행, 고급 도구 사용, 하네스)은 *생산 환경 배포*에 필요한 패턴을 제시했다

### 공통 키워드 분석

| 키워드 | 등장 글 |
|--------|---------|
| **agent** | 7편 전체 |
| **tool** | 글 1, 2, 3, 6 |
| **context** | 글 5, 7 |
| **skill** | 글 3 |
| **security / sandbox** | 글 4 |
| **evaluation** | 글 1, 2 |

*에이전트가 어떤 도구를 쓰고(tool), 맥락을 어떻게 관리하며(context), 어떻게 전문화되고(skill), 어떻게 안전하게 동작하는가(security)*라는 네 축으로 수렴한다.

### 본 블로그에 미친 영향

이 7편을 읽으면서 본 블로그의 다음 글 방향이 구체화됐다: 에이전트 하네스 패턴 구현, Agent Skills 직접 작성기, MCP 서버 + 코드 실행 조합 실습.

---

[^harnesses]: Anthropic Engineering, *"Effective harnesses for long-running agents"*, 2025-11-26. <https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents>.

[^advanced-tools]: Anthropic Engineering, *"Introducing advanced tool use on the Claude Developer Platform"*, 2025-11-24. <https://www.anthropic.com/engineering/advanced-tool-use>.

[^code-exec-mcp]: Anthropic Engineering, *"Code execution with MCP: Building more efficient agents"*, 2025-11-04. <https://www.anthropic.com/engineering/code-execution-with-mcp>.

[^sandboxing]: Anthropic Engineering, *"Beyond permission prompts: making Claude Code more secure and autonomous"*, 2025-10-20. <https://www.anthropic.com/engineering/claude-code-sandboxing>.

[^agent-skills]: Anthropic Engineering, *"Equipping agents for the real world with Agent Skills"*, 2025-10-16. <https://www.anthropic.com/engineering/equipping-agents-for-the-real-world-with-agent-skills>.

[^postmortem]: Anthropic Engineering, *"A postmortem of three recent issues"*, 2025-09-17. <https://www.anthropic.com/engineering/a-postmortem-of-three-recent-issues>.

[^writing-tools]: Anthropic Engineering, *"Writing effective tools for agents — with agents"*, 2025-09-11. <https://www.anthropic.com/engineering/writing-tools-for-agents>.

[^index]: Anthropic Engineering 블로그 인덱스. <https://www.anthropic.com/engineering>.
