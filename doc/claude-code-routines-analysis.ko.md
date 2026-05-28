# Claude Code Routines 심층 분석

> **발표일**: 2026년 4월 14일
> **공식 블로그**: https://claude.com/blog/introducing-routines-in-claude-code
> **공식 문서**: https://code.claude.com/docs/en/routines
> **상태**: Research Preview (Beta header 필수)

---

## 한 줄 요약

**"저장된 Claude Code 설정(프롬프트 + 저장소 + 커넥터)을 패키징하여 Anthropic 클라우드에서 자동 실행하는 클라우드 기반 자동화 프레임워크."** 사용자의 머신이 꺼져 있어도 실행되며, 스케줄/API/GitHub 이벤트로 트리거됩니다.

---

## 1. 정의와 핵심 특징

- Anthropic 관리 **클라우드 인프라**에서 실행 (로컬 실행 아님)
- **완전 자동 실행** — 실행 중 수동 승인 프롬프트 없음
- **계정별 독립** — 팀 공유 불가
- **플랜 요구사항**: Pro, Max, Team, Enterprise (Claude Code on the web 활성화 필수)

---

## 2. 트리거 메커니즘 (3가지, 조합 가능)

### 2.1 Schedule Trigger (스케줄)

- **사전 설정**: Hourly, Daily, Weekdays, Weekly
- **커스텀 Cron**: CLI `/schedule update`로 5필드 cron 표현식
- **최소 간격**: **1시간** (분 단위 폴링 불가)
- **시간대**: 사용자 로컬 타임존 자동 변환

```
*/5 * * * *     = 5분마다 (허용되지 않음, 최소 1시간)
0 * * * *       = 매시간 정각
0 9 * * 1-5     = 평일 오전 9시
```

### 2.2 API Trigger (주문형 HTTP)

고유 HTTP 엔드포인트 + Bearer 토큰 기반 실행.

```bash
curl -X POST https://api.anthropic.com/v1/claude_code/routines/trig_01ABC.../fire \
  -H "Authorization: Bearer sk-ant-oat01-xxxxx" \
  -H "anthropic-beta: experimental-cc-routine-2026-04-01" \
  -d '{"text": "Sentry alert SEN-4521 fired in prod"}'
```

응답으로 세션 URL 반환 → 실시간 모니터링 가능:

```json
{
  "type": "routine_fire",
  "claude_code_session_id": "session_01HJKLM...",
  "claude_code_session_url": "https://claude.ai/code/session_01HJKLM..."
}
```

### 2.3 GitHub Event Trigger

- **지원 이벤트**: Pull Request, Release
- **PR 필터**: Author, Title, Body, Base/Head branch, Labels, Is draft, Is merged
- **정규식 지원**: `matches regex` 연산자
- **필요 조건**: Claude GitHub App 설치
- **제한**: 미리보기 기간 중 시간당 이벤트 상한선

---

## 3. 실행 모델

**핵심**: 각 routine은 **전체 Claude Code 세션**으로 실행됨 — LLM이 **매 실행마다** 호출됩니다.

가능한 작업:
- 쉘 명령어 실행
- 저장소의 커밋된 skills 사용
- MCP 커넥터 호출 (Slack, Linear, Google Drive, 커스텀 MCP 서버)
- 코드 변경 → `claude/` 접두사 브랜치로 푸시 (기본) 또는 모든 브랜치 (옵션)
- 자동 PR 생성

**불가능한 작업**:
- 결정론 코드만 단독 실행 (항상 LLM 세션 부팅)
- 팀 공유
- 분 단위 트리거

---

## 4. 실행 위치

**Anthropic 관리 클라우드**:
- 사용자 머신 꺼짐 상관없이 실행
- 7일 이상 지속 가능
- **Cloud Environment** 설정:
  - **Network Access**: 인터넷 접근 수준 제어
  - **Environment Variables**: API 키, 토큰 등 시크릿
  - **Setup Script**: 의존성 설치 (결과 캐시됨)

---

## 5. 생성 방식

1. **Web UI** (주요): https://claude.ai/code/routines → New routine
2. **CLI** (`/schedule` 명령어, 스케줄 트리거만):
   ```
   /schedule daily PR review at 9am
   /schedule list
   /schedule update <routine-id>
   /schedule run <routine-id>
   ```
3. **Desktop App**: Schedule 페이지 → New task → New remote task

**시각 편집기 없음** — 프롬프트 기반 + 폼 기반.

---

## 6. 타 도구와의 비교

### vs. Cron + Shell Script

| 특성 | Cron + Shell | Claude Code Routine |
|---|---|---|
| 인프라 관리 | 사용자 책임 | Anthropic 관리 |
| AI 능력 | 없음 | LLM 매 실행마다 |
| 최소 간격 | 1분 | **1시간** |
| 비용 | 인프라 | **API 토큰 (가변)** |

### vs. n8n / Zapier / Make

| 특성 | n8n/Zapier | Claude Code Routine |
|---|---|---|
| 시각 에디터 | 강함 (노드 그래프) | **없음** (프롬프트) |
| 사전 빌드 인테그레이션 | 100+ | MCP 커넥터 |
| 코드 실행 | 제한적 | 전체 Claude Code 세션 |
| GitHub 통합 | 약함 | **네이티브** |
| 학습곡선 | 낮음 | 중간 (프롬프트 작성) |

### vs. GitHub Actions

| 특성 | GitHub Actions | Claude Code Routine |
|---|---|---|
| 트리거 | Workflow 이벤트 | Schedule/API/GitHub **조합** |
| AI 능력 | 없음 | **LLM 네이티브** |
| 비용 | 분 단위 | API 토큰 |

### vs. Paperclip Routines

| 특성 | Paperclip Routines | Claude Code Routine |
|---|---|---|
| **목적** | Agent company 자동화 | 개인/개발자 코드 자동화 |
| **트리거** | Cron → Issue → Agent wake | Schedule/API/GitHub |
| **실행 모델** | 전용 Agent 세션 (+메모리) | Claude Code 세션 (매번 신규) |
| **거버넌스** | 이사회 승인, 예산, 감사 로그 | 사용자 계정 범위 |
| **팀 공유** | 가능 | **불가** |
| **상태 유지** | 다중 에이전트 메모리 | 세션별 독립 |

**결론**: Claude Code Routine은 **개인 개발자의 반복 작업 자동화**. Paperclip Routines는 **회사 규모의 에이전트 조율**. 다른 생태계.

---

## 7. 새로운 기본 개념 (Primitives)

1. **Cloud Routine UUID** (`routine_01ABC...`) — 고유 식별자, API 라우팅
2. **Per-Routine Bearer Token** — 범위 제한, 회전/취소 가능
3. **Cloud Environment** — 네트워크/변수/셋업 스크립트 독립 정의, 캐싱 지원
4. **GitHub Webhook Integration** — Claude GitHub App 기반, regex 필터링
5. **Session Reuse** — API 응답으로 세션 URL, 실시간 모니터링

---

## 8. 토큰 경제

**매 실행마다 API 토큰 소비**:
- 입력: 프롬프트 + 저장소 이력 + 컨텍스트
- 출력: routine 응답/생성 코드

**사용량 관리**:
- 실시간 확인: https://claude.ai/settings/usage
- **일일 routine 실행 상한**: 15회 (무료 한도 포함)
- 초과 시: "Extra usage" 활성화 → 메터링 과금

**비용 비교**:
- Cron + shell: 인프라 비용 (고정)
- Claude Code Routine: **per-execution API 토큰** (가변)
- Paperclip routines: Agent 메모리 + API 토큰

---

## 9. 권한 및 안전

### 자동 실행 모드
- Permission prompt **없음** — 완전 자동
- 범위 통제 수단: 저장소 + 브랜치 정책, 클라우드 환경, 커넥터 선택

### 계정 신원
모든 행동이 **사용자 신원**으로 실행:
- GitHub 커밋/PR → 사용자 이름
- Slack 메시지 → 연결된 사용자 계정
- Linear 티켓 → 연결된 사용자

**→ Routine 행동에 대한 감시 책임은 사용자에게 있음**

### 파괴적 작업 제어
- **기본값**: `claude/` 접두사 브랜치만 푸시 (실수 방지)
- **옵션**: "Allow unrestricted branch pushes" (신중히 사용)

### 환경 변수 보안
- Secrets를 환경 변수로 저장 → 런타임에서만 접근, 로그에 인쇄되지 않음

---

## 10. 공식 참고자료

1. [Claude Code Blog - Introducing Routines](https://claude.com/blog/introducing-routines-in-claude-code) — 발표 글
2. [Claude Code Docs - Automate work with routines](https://code.claude.com/docs/en/routines) — 완전 스펙
3. [Claude Code Docs - Run prompts on a schedule](https://code.claude.com/docs/en/scheduled-tasks) — `/loop` vs Desktop tasks vs Routines 비교
4. [Platform API - Trigger a routine via API](https://platform.claude.com/docs/en/api/claude-code/routines-fire) — API 전체 스펙

**Research Preview**: API 형태, 한계, 동작이 변경 가능. Beta header `experimental-cc-routine-2026-04-01` 필수. 최신 2개 헤더 버전 호환.

---

## 최종 평가 (Paperclip 관점)

✅ **이상적인 사용**: PR 리뷰, 이슈 트리아지, 배포 검증, 문서 동기화 (개인 개발자 자동화)
❌ **부적합**: 복잡한 다단계 워크플로우, 낮은 레이턴시 (1시간 최소), 팀 공유, 회사 거버넌스

**Paperclip과의 관계**:
- **직접 잠식 위협은 낮음** — Paperclip은 회사 규모 에이전트 조율 + 이사회/예산/감사 거버넌스
- Claude Code Routine은 개인 개발자의 반복 작업 자동화
- 오히려 **보완 관계** 가능성 — Paperclip의 에이전트가 Claude Code Routine을 호출하는 구조도 설계 가능
