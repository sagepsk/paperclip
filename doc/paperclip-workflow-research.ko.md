# Paperclip — 결정론적 워크플로우 & 시각화 심층 조사 보고서

> **핵심 질문**: 반복되는 에이전트 업무를 사용자 승인 후 **결정론적 워크플로우(n8n 스타일)** 로 승격시켜 토큰 비용 없이 재사용할 수 있는가?

---

## 핵심 결론 (TL;DR)

| 질문 | 답 |
|---|---|
| 반복 워크플로우를 결정론적 워크플로우로 "승격"할 수 있나? | **❌ 오늘날의 Paperclip에는 없음** |
| n8n처럼 시각적 편집기가 있나? | **❌ 없음** (`reactflow`, `xyflow` 등 그래프 라이브러리 미포함) |
| 결정론적으로 돌리면 토큰 절약이 맞나? | **✅ 정확히 맞음** — 오히려 현업 권장 패턴 |
| 가능하게 하려면? | 플러그인 잡 사용 (오늘 가능한 차선책) 또는 워크플로우 엔진 기여 (정공법) |

---

## 1. 왜 "아직 없다"가 맞는가

Paperclip은 **에이전트 오케스트레이션 플랫폼**이지 **워크플로우 엔진**이 아닙니다. 현재 세 가지 실행 원시 요소가 있지만, 어느 것도 "LLM 없이 결정론적으로 실행되는 DAG"를 만들 수 없습니다.

### 1.1 라우틴 (Routines) — 크론 트리거, LLM 필수

파일: `server/src/services/routines.ts:686-899`

```
라우틴 트리거 → 이슈 생성 → 에이전트 깨우기 → LLM 호출 (항상)
```

**지원하는 것:**
- 크론 기반 스케줄 또는 웹훅 트리거
- 템플릿 변수 (`text` / `number` / `boolean` / `select`)
- 동시성 정책 (`coalesce_if_active`, `skip_if_active`, `always_enqueue`)
- 요청 ID 기반 멱등성

**지원하지 않는 것:**
- 비-LLM 실행 경로 (반드시 이슈 생성 + 에이전트 호출)
- 다중 스텝 DAG
- 조건 분기 (if/then/else)
- 스텝 간 데이터 전달
- HTTP/Shell 같은 결정론적 스텝 타입

### 1.2 플러그인 잡 (Plugin Jobs) — **유일한 LLM-free 경로**

파일: `packages/db/src/schema/plugin_jobs.ts`, `server/src/services/plugin-job-scheduler.ts`

- 크론 스케줄로 Node.js 코드 실행
- HTTP 호출, 상태 저장, 이벤트 구독 가능
- **LLM 호출 없이 실행 가능** ← 이게 핵심
- 하지만 **코드**이지 DAG가 아님 → 시각 편집 불가
- 이슈/에이전트 모델과 분리되어 있음

### 1.3 하트비트 런 (Heartbeat Runs) — 실행 기록만, 재생 불가

파일: `packages/db/src/schema/heartbeat_runs.ts`

- 로그, 출력, 토큰 사용량은 저장됨
- 하지만 "어떤 액션을 수행했는지"는 구조화된 형태로 저장되지 않음
- **재생(replay) 메커니즘 없음** — 같은 하트비트를 다시 돌리면 LLM이 또 호출됨

---

## 2. UI 시각화는 전혀 없음

`ui/package.json` 확인 결과:

- ✅ `mermaid` — 정적 다이어그램 렌더링은 있음
- ❌ `reactflow` / `@xyflow/react` / `dagre` / `vis-network` — **전부 미설치**

**현재 UI가 시각화하는 것:**
- 라우틴 상세 페이지: 크론 스케줄, 트리거 이력
- 조직도: 계층 트리 (DAG 아님)

노드-엣지 기반 편집기, 워크플로우 캔버스는 **없습니다**.

---

## 3. 토큰 절약 직관의 정당성

LLM을 한 번 호출하면 (input + output + cache) 토큰 비용이 발생합니다. 같은 결정을 매일 반복하는데 매번 LLM에게 같은 판단을 시키는 건 낭비입니다.

### 현재 Paperclip의 토큰 절약 메커니즘

| 메커니즘 | 파일 | 효과 |
|---|---|---|
| 프롬프트 캐싱 | `packages/adapters/claude-local/src/server/prompt-cache.ts` | 캐시 히트 시 10배 저렴 (그래도 LLM은 돌음) |
| 세션 재개 | `server/src/services/heartbeat.ts` | 컨텍스트 재로딩 방지 |
| 예산 강제 | `server/src/services/budgets.ts` | 초과 지출 차단 |
| 라우틴 coalescing | `routines.ts:756-773` | 중복 트리거 병합 |

**모두 "비용을 0으로 만들지 못함"** — 그저 줄일 뿐입니다. 결정론 실행이 되면 **비용이 진짜 0** (전기료 제외).

---

## 4. 지금 당장 할 수 있는 현실적 방법

### 방법 A: 플러그인 잡으로 결정론적 워크플로우 만들기 (추천)

```typescript
// my-workflow-plugin/src/worker.ts
ctx.jobs.register("cafe24-daily-report", async (job) => {
  const orders = await ctx.http.get("https://cafe24.api/...");
  const summary = aggregateOrders(orders);  // LLM 없음
  await ctx.http.post("https://hooks.slack.com/...", { body: summary });
  await ctx.state.set("lastReportAt", new Date());
});
```

- **장점**: 오늘 바로 가능, 토큰 0, 버전 관리 가능
- **단점**: 코드 필요, UI에서 시각 편집 불가, 이슈 타임라인과 통합 안 됨

### 방법 B: 하이브리드 — 에이전트가 "저장된 스킬"을 호출

에이전트를 LLM으로 한 번만 호출해 스킬 선택 → 스킬 내부에서 결정론 로직 실행. 최소한의 라우팅 판단만 LLM.

### 방법 C: "승격" 기능을 직접 기여 (정공법)

필요한 작업:
1. **워크플로우 스텝 타입 스키마** (HTTP / Shell / Conditional / Map / Branch)
2. **결정론 실행 엔진** — `server/src/services/workflow-executor.ts` 신설
3. **시각 편집기** — `reactflow` 도입, `ui/src/pages/WorkflowEditor.tsx`
4. **액션 레코더** — 하트비트 로그 파싱 → 스텝 시퀀스 → 사용자 승인 UI

예상 규모: MVP 기준 **3-4개월** (엔지니어 1명 풀타임).

---

## 5. 로드맵 상태

`doc/plans/` 전수 검색 결과:

- ✅ 토큰 최적화 계획 존재 (`2026-03-13-TOKEN-OPTIMIZATION-PLAN.md`) — 프롬프트 캐시/세션 재사용 중심, 워크플로우 승격 언급 없음
- ✅ 에이전트 eval 프레임워크 존재 — **테스트용 eval 케이스** 승격이지 결정론 워크플로우가 아님
- ❌ "n8n" / "visual workflow" / "promote to workflow" 검색 결과 **0건**

즉 **공식 로드맵에도 이 기능은 없음** — 기여한다면 독창적 기능.

---

## 6. 최종 권장사항

| 우선순위 | 행동 | 투자 |
|---|---|---|
| 1 (즉시) | 플러그인 잡으로 반복 결정론 작업 추출 | 1-2일 |
| 2 (단기) | 라우틴으로 사건 기반 트리거를 묶기 | 1주 |
| 3 (장기) | 워크플로우 엔진을 upstream에 기여 | 3-4개월 |

---

## 기능 존재 유무 요약표

| 기능 | 오늘? | 위치 | LLM 토큰? |
|---|---|---|---|
| 크론 스케줄 작업 | ✓ | Routines | **예, 항상** |
| 웹훅 트리거 | ✓ | Routines | **예, 항상** |
| 템플릿 변수 | ✓ | Routines | **예, 항상** |
| 플러그인 스케줄 잡 | ✓ | Plugin SDK | **아니오** |
| 다중 스텝 DAG | ✗ | — | — |
| 시각 워크플로우 편집기 | ✗ | — | — |
| 액션 재생 | ✗ | — | — |
| 비-LLM 스텝 실행 | ✗ | — | — |
| 조건 분기 | ✗ | — | — |
| HTTP 스텝 타입 | ✗ | — | — |
| Shell 명령 스텝 | ✗ | — | — |

---

**결론**: 아키텍처 공백은 명확하다. Paperclip은 **에이전트 조정과 작업 관리**에 최적화되어 있고, **결정론 워크플로우 오케스트레이션** (n8n/Zapier의 영역)은 비어 있다. 공백을 채우려면 워크플로우 스텝 추상화와 실행 엔진 구축이 필요하지만, 기술적으로 해결 가능한 작업이다.
