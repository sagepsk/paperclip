# LLM 파운데이션 모델 제공자의 "스택 잠식" 심층 전략 분석

> **핵심 질문**: Anthropic/OpenAI 같은 파운데이션 모델 제공자가 기능을 계속 흡수한다면, 그 위에 얹은 애플리케이션(특히 Paperclip 같은 에이전트 오케스트레이션 제품)은 어디서 생존 가능한 포지션을 찾을 수 있는가?

---

## 한 줄 요약

**우려는 타당합니다. 하지만 "모두 죽는다"가 아니라 명확한 생존/사멸 패턴이 있습니다.** 수평적 래퍼·단순 오케스트레이터는 사라지고, 버티컬·데이터 플라이휠·거버넌스·멀티모델·오픈소스 해자가 있는 제품은 오히려 성장합니다.

> **Foundation Capital의 지도 원칙**:
> *"모델이 더 강해지면 당신 제품이 쓸모없어지는 게 아니라 **더 좋아지도록** 설계하라."*

---

## 1. 우려의 역사적 타당성

지난 3년간 파운데이션 모델 제공자의 스택 흡수 사례는 **구체적이고 반복적**입니다.

### 사라졌거나 위축된 사례
| 제품 | 상황 | 시점 |
|---|---|---|
| **Jasper AI** | 2022년 ARR $75M, 밸류 $1.5B → ChatGPT 이후 매출 전망 30% 하향, 여러 차례 해고, 엔터프라이즈 피벗 | 2023 |
| **Copy.ai** | "Go-to-Market Platform"으로 대대적 피벗, 무료 티어 폐지 | 2024 |
| **GPT 래퍼 수백 개** | Custom GPTs 출시 직후 쓸려나감 | 2023.11 |
| **OpenAI Assistants API** | 자사 API조차 2026.8.26 일몰 → 위에 얹은 툴 재작업 강요 | 2026 |
| **1세대 에이전트 오케스트레이션 프레임워크** | AgentKit, Claude Agent SDK가 "벨로시티" 포지션 탈취 | 2025.10 |

### 주요 잠식 이벤트
- **2023.11 GPT Store**: "나만의 AI 비서" 카테고리 일괄 청소
- **2025.10 OpenAI DevDay**: Apps SDK + AgentKit → "에이전트 스타트업 대거 쓸려나갔다" (PromptHub)
- **2026.4.14 Claude Code Routines**: 애널리스트 평 — *"Anthropic이 스스로 그렇게 부르지 않으면서 오토메이션 플랫폼 기업이 됐다"*

Carta 데이터: **2024년 미국에서만 966개 스타트업 폐업**, "AI 래퍼 시대의 종말" 부고 연속.

---

## 2. 위험 지대 vs 생존 지대

### ❌ 흡수되기 쉬운 것 (위험)
- 단순 프롬프트 래퍼 / 프롬프트 라이브러리
- 범용 에이전트 오케스트레이션 (단순 루프)
- 스케줄/크론 기반 트리거 → **Routines가 정확히 이걸 먹음**
- 모델 공급자의 "데모 프로덕트"와 직접 겹치는 수평 기능
- 고유 데이터 피드백 루프 없는 UX 개선

### ✅ 생존하는 것 (방어 가능)
| 패턴 | 예시 | 모트 |
|---|---|---|
| **버티컬 특화** | Harvey (법률, ARR $100M+), Sierra (고객서비스, 7분기만에 ARR $100M), Hippocratic (의료) | 도메인 전문가, 규제/컴플라이언스, 워크플로우 지식 |
| **데이터 플라이휠** | 제품 사용할수록 누적되는 독점 상호작용 데이터 | Foundation Capital이 "AI 시대 핵심 자산"으로 지목 |
| **덕트테이프 레이어** | 레거시 시스템, 비문서 API, 섀도우 프로세스 | 모델 제공자가 건드릴 수 없는 진흙탕 |
| **오픈소스 커뮤니티 + 셀프호스트** | n8n: 23만+ 유저, 2,200+ 노드, 2025 Series B €55M, ARR 5배 성장 | Routines 출시 이후에도 번성 |
| **엔터프라이즈 컴플라이언스 해자** | SOC 2, GDPR, EU AI Act (2026.8 전면 시행) | 데이터 레지던시, 감사 로그, 권한 분리 |
| **멀티모델 추상화** | Claude/GPT/Gemini 어느 쪽도 갈아끼울 수 있음 | 엔터프라이즈 구매 포인트 |

---

## 3. 2024–2026 최근 사례 (겹침에도 성장)

| 제품 | 경쟁 상황 | 결과 | 비결 |
|---|---|---|---|
| **Cursor (Anysphere)** | GitHub Copilot + Claude Code와 직접 경쟁 | **ARR $500M, 밸류 $29.3B** | IDE UX에 광적 집중, 개발자 워크플로우 깊이 |
| **Windsurf** | OpenAI 인수 무산 후 Cognition AI 편입 | ARR $82M, 350+ 엔터프라이즈 | 저가 + 플로우 상태 UX 포지셔닝 |
| **n8n** | Claude Code Routines 출시 | 여전히 성장 | 오픈소스 + 셀프호스트 차별화 |
| **Perplexity** | Google/OpenAI 검색 겹침 | 광고 포기, "답변 엔진" 브랜드 고수, Comet 브라우저 1M+ 유저 | 신뢰 + 정확성 브랜드 해자 |

**투자자 일관된 관점**: Foundation Capital, Menlo Ventures, NEA, Sequoia — "버티컬 AI가 2025년 이후 진짜 승자".

---

## 4. 생존 전략 프레임워크

Foundation Capital이 제시한 5가지 생존 전략 (현장 검증):

1. **고예외 워크플로우(High-Exception Workflows) 장악** — 범용 모델이 헤매는 엣지케이스 많은 영역 (보험 청구, 법률 서류, 의료 코딩)
2. **모호한 도메인에서 독점 피드백 루프** — 성공 기준이 주관적이어서 커스텀 평가기 필요한 영역
3. **실행 레이어 소유** — 덕트테이프 레이어 (비문서 API, 레거시 SAP, 내부 위키)
4. **도메인 전문가 채용 + 고객 임베딩** — Harvey에 변호사가 직접 피처 설계
5. **빠른 속도 + 디테일 장악** — 모든 엣지케이스 직접 매핑

### 추가 현장 모트
- **오픈소스 커뮤니티 (n8n 모델)**: 노드/스킬/통합 생태계 자체가 해자
- **엔터프라이즈 컴플라이언스 (SOC 2, HIPAA, EU AI Act)**: 파운데이션 공급자가 단기에 못 따라잡는 영역
- **멀티파티 협업**: 권한·워크플로우가 서로 다른 여러 주체가 협업하는 레이어 자체가 네트워크 효과
- **멀티모델 추상화**: Claude/GPT/Gemini 어느 쪽이든 갈아끼울 수 있는 것이 판매 포인트

---

## 5. Paperclip 같은 제품의 방어 가능 포지션

Claude Code Routines/Agent SDK/subagents가 이미 존재하는 상태에서 Paperclip이 **지킬 것 vs 버릴 것**을 명확히 구분:

### 🎯 지켜야 할 것 (Double Down)

1. **멀티 에이전트 "회사 구조" 추상화**
   - Claude Code는 "에이전트(직원)"를, Paperclip은 "회사(고용주)"를 담당
   - Anthropic은 단일 에이전트·단일 태스크 중심, 여러 에이전트 간 역할·예산·KPI·거버넌스는 공급자가 다루기 정치적으로도 기술적으로도 복잡

2. **멀티모델 컨트롤 플레인**
   - Claude, OpenCode, Cursor, Codex를 동시에 "고용"하는 오케스트레이터
   - Anthropic은 당연히 Claude만 고용시킴 → **구조적 이점**

3. **거버넌스·예산·감사 레이어**
   - 누가 어떤 에이전트에 얼마를 쓰게 할지, 권한, 승인
   - 엔터프라이즈 판매 포인트 + Anthropic이 "모든 고객에게" 제공하기 어려운 영역

4. **오픈소스 커뮤니티 해자**
   - 38,000+ GitHub 스타를 한 달 만에 기록한 점은 n8n이 2022–2024년 걸어온 길과 동일
   - 커뮤니티 노드/에이전트/스킬을 빠르게 축적

5. **"사람이 컨트롤 플레인"이라는 UX 철학**
   - Anthropic 방향은 **자율성 극대화**
   - 반대로 "인간 결재·멀티 프로젝트 가시성"은 엔터프라이즈와 1인 창업자 모두에게 필요한 공백

### 🚫 버려야 할 것 (Abandon)

1. **단순 크론/스케줄 실행** — Routines가 이미 점령, 자체 스케줄러 경쟁 금지
2. **Anthropic 전용 전제 기능** — Claude Code만 가정하는 피처는 구조적 위험
3. **단일 에이전트 고급 프롬프트 템플릿** — Skills 스펙이 오픈 표준화됨, 공급자가 먹음
4. **범용 "AI로 뭐든 자동화" 마케팅** — n8n/Zapier/Make가 이미 장악한 수평 시장

---

## 6. 구체 권고 (솔직하게)

### 🚀 바로 실행

1. **포지션을 "에이전트 회사 컨트롤 플레인"으로 선명하게 못박아라.**
   - "n8n + AI"나 "Claude Code보다 좋은 오케스트레이터"가 아니라
   - **"여러 AI 에이전트를 직원처럼 고용·관리하는 조직"**
   - Anthropic/OpenAI가 자사 브랜드 내러티브 때문에 쉽게 카피하기 어려움 (자사 모델 상대화하는 셈)

2. **멀티모델을 마케팅 전면에 내세워라.**
   - "Claude도 GPT도 Gemini도 Codex도 한 회사에서 동시에 고용"
   - **Claude Code Routines가 구조적으로 할 수 없는 것**

3. **커뮤니티 노드/에이전트 마켓플레이스를 최우선 투자 대상으로.**
   - n8n이 2,200+ 커뮤니티 노드로 방어한 모델
   - 38K 스타를 유료/무료 에이전트 템플릿 마켓으로 전환, **6–12개월 안에**

4. **엔터프라이즈 거버넌스를 지금 구축하라.**
   - SOC 2 Type II, SAML/SSO, 감사 로그, 예산 상한, 승인 워크플로우
   - **EU AI Act 전면 시행 (2026년 8월)을 마케팅 드라이버로**

5. **하나의 버티컬 쇼케이스를 만들어라.**
   - "Paperclip for Dev Agencies" 같은 사전 구성 회사 템플릿
   - 한국 시장이라면 **법률·세무·에이전시·이커머스 CS** 중 하나부터 깊게

### 🧘 신경 끄기

- Claude Code가 다음 DevDay에서 뭘 발표할지 매일 걱정
- "스케줄러 기능"을 Routines보다 좋게 만들기
- 단일 모델에 최적화된 프롬프트 튜닝 경쟁
- 수평적 자동화 시장(Zapier/n8n 영역) 정면 승부

---

## 냉정한 현실 & 역설적 기회

Foundation Capital, Menlo, NEA 모두 동의:

> **"12개월 안에 방어 가능한 포지션을 잡지 못한 AI 스타트업은 2026년에 사라진다"**

하지만 이 말은 "에이전트 회사를 운영한다는 메타 레이어"가 죽는다는 뜻이 아닙니다 — **오히려 모델이 강해질수록 더 많은 에이전트를, 더 복잡한 구성으로, 더 많은 예산으로 운영하는 회사가 늘어납니다**. 바로 그 지점에 Paperclip이 있어야 합니다.

### 매주 자문해야 할 단 하나의 질문

**"모델이 좋아질수록 Paperclip의 가치가 올라가는 구조인가?"**

답이 "예"라면, **걱정 대신 출하(shipping)하세요**.

---

## 참고 자료

### 전략 프레임워크
- [When model providers eat everything — Foundation Capital](https://foundationcapital.com/ideas/when-model-providers-eat-everything-a-survival-guide-for-service-as-software-startups)
- [How AI Companies Will Build Real Defensibility — NFX](https://www.nfx.com/post/ai-defensibility)
- [State of Consumer AI 2025 — a16z](https://a16z.com/state-of-consumer-ai-2025-product-hits-misses-and-whats-next/)
- [Tomorrow's Titans: Vertical AI — NEA](https://www.nea.com/blog/tomorrows-titans-vertical-ai)
- [Vertical AI Agents Will Dominate 2025 — AIM Media](https://aimmediahouse.com/ai-startups/vertical-ai-agents-will-dominate-2025)

### 사례 연구
- [Claude Code Routines vs n8n — MindStudio](https://www.mindstudio.ai/blog/claude-code-routines-vs-n8n)
- [Claude Code Routines launch coverage — Winbuzzer](https://winbuzzer.com/2026/04/16/anthropic-claude-code-routines-scheduled-ai-automation-xcxwbn/)
- [Anthropic adds routines to redesigned Claude Code — 9to5Mac](https://9to5mac.com/2026/04/14/anthropic-adds-repeatable-routines-feature-to-claude-code-heres-how-it-works/)
- [OpenAI DevDay 2025 Roundup — PromptHub](https://www.prompthub.us/blog/openai-devday-2025-roundup-apps-agents-and-the-new-ai-stack)
- [Jasper Cuts Internal Valuation — Maginative](https://www.maginative.com/article/jasper-cuts-internal-valuation-as-ai-growth-slows/)
- [The Graveyard of AI Startups — DEV Community](https://dev.to/dev_tips/the-graveyard-of-ai-startups-startups-that-forgot-to-build-real-value-5ad9)
- [OpenAI GPT store killed wrapper market — Fast Company](https://www.fastcompany.com/90991188/openais-gpt-store-might-not-have-killed-the-company-but-it-could-still-threaten-ai-startups)
- [Agent Skills: Anthropic's Next Bid — The New Stack](https://thenewstack.io/agent-skills-anthropics-next-bid-to-define-ai-standards/)
- [AI Startups Face 12-Month Survival Window — TechBuzz](https://www.techbuzz.ai/articles/ai-startups-face-12-month-survival-window-as-foundation-models-close-in)
- [n8n raises $60M Series B — TechCrunch](https://techcrunch.com/2025/03/24/fair-code-pioneer-n8n-raises-60m-for-ai-powered-workflow-automation/)
- [Perplexity walks away from ads — TechSpot](https://www.techspot.com/news/111374-perplexity-walks-away-ads-differentiate-openai-google.html)
- [Paperclip: The Open-Source Platform — Medium](https://medium.com/@creativeaininja/paperclip-the-open-source-platform-turning-ai-agents-into-an-actual-company-7348015c5bf7)
- [Paperclip CEO on Building Zero-Human Companies — StartupHub](https://www.startuphub.ai/ai-news/artificial-intelligence/2026/paperclip-ceo-on-building-zero-human-companies)
