# Paperclip 심층 조사 보고서

> 한 줄 정의: **여러 AI 에이전트를 하나의 "회사"처럼 운영할 수 있게 해주는 오케스트레이션 플랫폼**

---

## 목차

1. [Paperclip이란 무엇인가](#1-paperclip이란-무엇인가)
2. [핵심 도메인 모델](#2-핵심-도메인-모델)
3. [아키텍처](#3-아키텍처)
4. [에이전트 실행 흐름 (하트비트)](#4-에이전트-실행-흐름-하트비트)
5. [배포 모드](#5-배포-모드)
6. ["Agent Companies" — 회사 패키지 개념](#6-agent-companies--회사-패키지-개념)
7. [데이터 저장 구조](#7-데이터-저장-구조)
8. [실전 활용 시나리오](#8-실전-활용-시나리오)
9. [정리](#9-정리)

---

## 1. Paperclip이란 무엇인가

- **공식 비유** (README): *"OpenClaw가 직원이라면, Paperclip은 회사다"*
- 1명의 운영자가 여러 AI 회사를 하나의 배포에서 관리
- **대상 사용자**: 자율 AI 비즈니스를 꾸리는 창업자, 소규모 팀, AI 자동화 운영자

### 해결하는 문제

| 문제 | Paperclip의 해결 |
|---|---|
| Claude Code 탭 20개 열고 혼란 | 티켓 기반 업무 배정 |
| 재부팅하면 컨텍스트 증발 | 세션/히스토리 DB 영속화 |
| 토큰 비용이 블랙박스 | 에이전트별 월간 예산과 하드 스톱 |
| 누가 무슨 결정을 내렸는지 불명확 | 이사회 승인 + 활동 감사 로그 |
| 실수로 같은 작업을 2명이 함 | 이슈 원자적 체크아웃 |

---

## 2. 핵심 도메인 모델

**Company(회사)** 가 최상위 객체이고, 모든 것이 회사 범위(company-scoped)입니다.

```
Company (미션, 목표)
 ├─ Agents (조직도, reports_to)
 ├─ Projects
 │   └─ Issues (에이전트에 할당되는 작업 티켓)
 │       └─ Heartbeat Runs (실행 이력)
 ├─ Goals (미션을 세분화)
 ├─ Routines (크론 형태의 정기 실행)
 ├─ Budgets / Cost Events (에이전트별 토큰 소비)
 ├─ Approvals (이사회 승인 게이트)
 └─ Plugins (이벤트 기반 확장)
```

주요 엔티티 정의: `packages/db/src/schema/index.ts`

| 엔티티 | 역할 |
|---|---|
| `companies` | 미션/목표를 가진 최상위 조직 컨테이너 |
| `agents` | AI 직원 (어댑터 타입 + 구성) |
| `projects` | 회사 하위의 대형 작업 컨테이너 |
| `goals` | 회사 미션을 계층적으로 분해 |
| `issues` | 에이전트 또는 사람에게 할당되는 업무 티켓 |
| `heartbeat_runs` | 에이전트가 호출될 때마다의 실행 기록 |
| `execution_workspaces` | 에이전트가 코드를 실행하는 Git 저장소/워크트리 |
| `budgets` / `cost_events` | 토큰 소비 추적과 월간 한도 |
| `approvals` | 이사회 거버넌스 게이트 (예: 새 에이전트 채용) |
| `routines` | 스케줄된 트리거 (크론 형태) |
| `agent_task_sessions` | 하트비트 간 지속되는 세션 상태 |
| `plugins` | 서드파티 확장 런타임 |

---

## 3. 아키텍처

### 3.1 구성 요소

| 디렉터리 | 역할 |
|---|---|
| `server/` | Node.js REST API + WebSocket (`:3100`) |
| `ui/` | React + Vite 대시보드 (서버가 함께 서빙) |
| `cli/` | `paperclipai` CLI (onboard, auth bootstrap-ceo, allowed-hostname 등) |
| `packages/db/` | Drizzle ORM + Postgres 스키마 |
| `packages/adapters/*` | 에이전트 실행 런타임 모듈 |
| `packages/plugins/sdk/` | 플러그인 SDK |

### 3.2 어댑터 (Adapter)

**"어떻게 에이전트를 실행할 것인가"를 정의하는 플러그인** — Paperclip은 실행 방식을 강제하지 않습니다.

| 어댑터 | 동작 방식 |
|---|---|
| `claude-local` | `claude` CLI 프로세스 spawn |
| `codex-local` | Codex CLI spawn |
| `cursor-local` | Cursor 에이전트 |
| `gemini-local` | Gemini 모델 |
| `opencode-local` | Open Code 러너 |
| `pi-local` | PI (Protocol Interface) |
| `openclaw-gateway` | 외부 OpenClaw 인스턴스로 HTTP 웹훅 |

새 어댑터를 직접 만들 수도 있습니다 (HTTP 웹훅만 받으면 됨).

어댑터 인터페이스:
```ts
execute(context: AdapterExecutionContext): Promise<AdapterExecutionResult>
// returns: { status, transcript, modelUsed, exitCode, sessionCodec }
```

주요 파일: `packages/adapters/claude-local/src/index.ts`, `server/src/adapters/registry.ts`

### 3.3 플러그인 (Plugin)

- 워커 프로세스에서 격리 실행, JSON-RPC로 호스트와 통신
- 이벤트 훅 (`issue.created`), 잡(job), 웹훅 등록 가능
- SDK: `packages/plugins/sdk/`

### 3.4 서버 핵심 서비스

`server/src/services/` 안의 주요 파일:

- `heartbeat.ts` — 에이전트 실행 오케스트레이션 코어
- `issues.ts` — 작업 라이프사이클 (체크아웃, 상태, 할당)
- `agents.ts` — 에이전트 CRUD와 어댑터 관리
- `workspace-runtime.ts` — Git 워크트리 재료화, 실행 환경 관리
- `budgets.ts` — 비용 추적, 하드 스톱 강제
- `plugin-*.ts` — 플러그인 시스템 (설정, 라이프사이클, 잡 스케줄링)

---

## 4. 에이전트 실행 흐름 (하트비트)

**하트비트(Heartbeat)** = 에이전트가 "깨어나서 한 턴 일하는" 실행 단위

```
① 라우틴/이벤트 트리거
    ↓
② heartbeatService.invokeAgent(agentId)
    ↓
③ 할당된 이슈 원자적 체크아웃 (checkoutRunId 세팅 → 중복 실행 방지)
    ↓
④ 워크스페이스 재료화 (git worktree 생성, PAPERCLIP_WORKSPACE_* env 주입)
    ↓
⑤ 어댑터 호출 (ex: claude CLI spawn)
    ↓
⑥ 스트리밍 로그 → WebSocket으로 UI 실시간 반영
    ↓
⑦ 결과를 heartbeat_runs 기록 + 이슈 댓글로 투고
    ↓
⑧ 토큰 사용량 → cost_events → 예산 초과 시 자동 일시정지
```

### 하트비트 모드

1. **시간 기반** (라우틴): 크론 스타일 스케줄. `routineRuns` 테이블에 실행 기록
2. **이벤트 기반**: 이슈 할당, @멘션, 작업 업데이트 → 깨우기 요청 전송
3. **수동 트리거**: 이사회가 수동으로 실행 시작

### 지연된 깨우기 (Deferred wakeup)

에이전트가 이미 실행 중이면 깨우기 요청이 `agent_wakeup_requests`에 저장되고, 다음 하트비트에서 처리됩니다.

### 주요 파일

- `server/src/services/heartbeat.ts` — 오케스트레이션 코어
- `server/src/services/workspace-runtime.ts` — git worktree 관리
- `server/src/services/issues.ts` — 원자적 체크아웃 로직
- `doc/execution-semantics.md` — 단일 담당자 모델 + 원자적 체크아웃 규칙

---

## 5. 배포 모드

| 모드 | 인증 | 바인딩 | 사용 상황 |
|---|---|---|---|
| `local_trusted` | 없음 | loopback (127.0.0.1) | 혼자 로컬 개발 |
| `authenticated` + `private` | 로그인 필요 | lan/tailnet | 사내 네트워크 (현재 우리 구성) |
| `authenticated` + `public` | 로그인 필요 | loopback (리버스 프록시 뒤) | 공개 인터넷 |

### 바인딩 옵션 (`server.bind`)

- `loopback` — `127.0.0.1:3100`만 리스닝
- `lan` — `0.0.0.0:3100` (모든 인터페이스)
- `tailnet` — 감지된 Tailscale IP만 리스닝
- `custom` — 명시적 호스트/포트

참고: `doc/DEPLOYMENT-MODES.md`

---

## 6. "Agent Companies" — 회사 패키지 개념

`agentcompanies/v1` 스펙을 따르는 YAML 패키지로 **회사 조직 전체를 export/import** 가능:

```yaml
schema: agentcompanies/v1
kind: company
slug: startup-inc
name: Startup Inc.
version: 1.0.0
includes:
  - ./agents/cto/AGENTS.md
  - ./agents/marketer/AGENTS.md
  - ./skills/onboarding/SKILL.md
requirements:
  secrets:
    - ANTHROPIC_API_KEY
```

### 특징

- 한 번 만든 "스타트업 주식회사" 템플릿을 여러 Paperclip 인스턴스에 순식간에 재생성
- `/skills/company-creator` 스킬이 대화형으로 설계를 도와줌
  - **from scratch**: 비전·필요 에이전트·워크플로우를 인터뷰
  - **from repo**: GitHub/로컬 레포를 분석하여 에이전트·스킬을 자동 추론
- `companies.sh`가 export/import 시 시크릿 스크러빙과 충돌 처리를 수행

참고: `doc/AGENTCOMPANIES_SPEC_INVENTORY.md`, `.agents/skills/company-creator/`

---

## 7. 데이터 저장 구조

### 파일시스템 레이아웃 (컨테이너 기준)

```
/paperclip/instances/default/
├── config.json              ← 서버 설정
├── db/                      ← 임베디드 Postgres (모든 엔티티)
├── companies/<company-id>/
│   ├── agents/<agent-id>/
│   │   └── instructions/AGENTS.md   ← 에이전트 역할 정의
│   └── claude-prompt-cache/         ← Claude 프롬프트 캐시
├── data/
│   ├── run-logs/            ← 하트비트 실행 로그
│   ├── backups/             ← 매시간 DB 백업 (7일 보관)
│   └── storage/             ← 파일 첨부 (local_disk provider)
├── logs/                    ← 서버 로그
└── secrets/                 ← 암호화된 시크릿
```

호스트 경로: `/home/sagepsk/paperclip/data/docker-paperclip/` (볼륨 마운트)

### 데이터베이스 옵션

1. **Embedded PostgreSQL** (기본, zero-config): `~/.paperclip/instances/default/db/`
2. **Docker Postgres**: `docker compose up` (포트 5432)
3. **Hosted PostgreSQL**: Supabase, AWS RDS 등

환경 변수: `DATABASE_URL`. 없으면 임베디드 사용.

### 파일 스토리지

- **로컬 기본**: `~/.paperclip/instances/default/data/storage` (`local_disk` 프로바이더)
- **프로덕션**: S3 호환 오브젝트 스토리지 (`s3` 프로바이더)

---

## 8. 실전 활용 시나리오

### A. 쇼핑몰 운영 자동화
- `StoreOps (Cafe24 Shopping Mall Operator)` 같은 에이전트로 Cafe24 관리 자동화
- 상품 관리자, 창고 관리자, 콘텐츠, 마케팅 등을 에이전트로 추가해 역할 분담
- 예산을 걸어두고 월간 토큰 소비 한도 설정
- 이사회 승인: 결제 게이트웨이 변경 같은 민감 작업은 승인 필요

### B. 소프트웨어 개발팀 자동화
- CTO, 백엔드 개발자, 프론트 개발자, QA를 Claude/Codex 어댑터로 생성
- GitHub 이슈와 연동 (이슈 생성 시 자동 할당 → 브랜치 생성 → PR)
- workspace-runtime이 git worktree를 자동 관리하여 동시 작업 충돌 없음

### C. 조사/리서치 팀
- 스케줄된 라우틴으로 매일 시장 동향 조사
- 결과를 이슈 댓글로 누적 → 주간 리포트 자동 생성

### D. 회사 패키지 공유
- 한 번 구축한 조직을 export 해서 다른 사람에게 배포
- 창업 컨설팅, 교육용 템플릿 등으로 재사용

---

## 9. 정리

**Paperclip은 에이전트 하나하나를 똑똑하게 만드는 게 아니라, 여러 에이전트를 "조직"으로 엮어서 협업·책임·비용을 관리 가능한 단위로 만드는 플랫폼**입니다.

| Paperclip 용어 | 회사 비유 |
|---|---|
| 에이전트 | 직원 |
| 이슈 | 업무 티켓 |
| 라우틴 | 근무 스케줄 |
| 예산 | 월급/경비 |
| 이사회 승인 | 결재 |
| 어댑터 | "어떤 종류의 직원인가" (Claude vs Codex vs 커스텀) |
| 플러그인 | 사내 자동화 툴 |
| 회사 패키지 | 프랜차이즈 매뉴얼 |

---

## 참고 파일 (깊이 들어가고 싶다면)

- `doc/PRODUCT.md` — 제품 정의
- `doc/SPEC-implementation.md` — V1 계약
- `doc/DEPLOYMENT-MODES.md` — 인증 모드
- `doc/execution-semantics.md` — 원자적 체크아웃 규칙
- `doc/DATABASE.md` — DB 스키마/마이그레이션
- `doc/DOCKER.md` — Docker 배포 가이드
- `server/src/services/heartbeat.ts` — 오케스트레이션 코어
- `server/src/services/workspace-runtime.ts` — 워크스페이스 전략
- `packages/db/src/schema/index.ts` — 도메인 모델
- `packages/adapters/claude-local/src/index.ts` — 어댑터 계약
