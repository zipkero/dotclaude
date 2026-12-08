---
name: implement
description: >-
  Execute the next Task from features/[feature-dir]/implement.md. For Per-Request prompts without a feature directory, execute the requested change
  directly.
---

## 컨텍스트 로딩
`$ARGUMENTS`·사용자·위임 프롬프트가 feature나 Task를 짚었거나, 이 대화의 init command나 `/context-restore`가 잡은 feature를 이어 가는 요청이면 Phased mode이고, 그 feature를 활성 feature라고 한다.
그 밖에는 Per-Request mode이며, `features/`를 만들지 않고 요청한 변경을 한다.

Phased mode에서는:
1. implement.md, design.md, spec.md를 읽는다.
2. 위임 프롬프트나 사용자가 짚은 Task, 없으면 위에서부터 첫 `[ ]` Task를 잡아 목적·접근·검증 조건·최근 reject를 기준으로 삼는다.
3. 이미 목적과 검증 조건이 만족되면 코드를 고치지 않고 그렇다고 적는다.

## 범위 원칙
Per-Request에서는 아래의 design.md를 요청 내용이나 `docs/design.md`로, '지켜야 할 결정'을 `docs/design.md`의 모듈 경계·의존 방향·외부 계약·불변 조건으로 바꿔 읽는다.
아래에서 멈출 때 Phased는 `blocked`로 알린다.
- design.md가 정하지 않은 외부 계약을 만들거나 바꿔야 하거나, design.md의 지켜야 할 결정을 바꾸거나 §5의 정해지지 않은 Decision Point를 정해야 하면 코드를 쓰기 전에 멈추고 묻는다.
- 범위 밖에서 발견한 문제는 고치지도 피해 가는 코드를 쓰지도 않고 비고에 적되, 이번 동작이나 이미 `[x]`인 Task가 그 문제로 깨지면 멈추고 묻는다.

## implementer 위임 기준
main은 Phased를 implementer agent에 맡기고, Per-Request는 직접 구현한다.
이 대화에서 Task를 처음 위임하기 전에 한 번만, `features/<feature-dir>/` 밖에 커밋 안 된 변경이 있으면 커밋·stash·그대로 두기 중 무엇을 할지 사용자에게 묻는다.
위임 프롬프트에는 `<feature-dir>`, 대상 `task-<nnn>`, 재작업이면 직전 verify의 문제 항목과 그 판정이 쓴 변형, 사용자가 이번 대화에서 프로젝트 `CLAUDE.md` §검증 환경과 다르게 정한 외부 호출 범위, 사용자가 구현·검증 방법을 바꾸라고 직접 한 지시의 인용만 적는다.

## 코드와 테스트
- 테스트는 Phased에서는 `확인`이 테스트인 Task의 `결과`를 확인하는 만큼, Per-Request에서는 요청한 것과 핵심 동작을 확인하는 만큼 쓴다.
- 고친 버그에는 그 원인으로 깨지던 입력들에 회귀 테스트를, 기능 테스트로는 모든 경우를 볼 수 없는 판단 로직(규칙·계산·상태 전이)에는 그 로직을 직접 부르는 테스트를 더한다.
- Phased 테스트는 `결과`가 말하는 대상마다, 그 대상만 깨뜨리는 변경(검사·분기·진입점 연결 하나를 지우는 것 등)이 들어오면 실패하게 쓴다.
- 테스트를 둘 수 없는 대상은 이유와 함께 비고에 적는다.
- 두 구현이 같은 판정을 내려야 하면 판정 코드를 한 곳으로 모으고, 모을 수 없으면 실제로 들어오는 입력 범위에서 두 결과를 비교해 그 범위를 비고에 적는다.
- 결과를 내기 전에 마지막 코드 상태에서 한 번, 프로젝트 검증 명령(프로젝트 `CLAUDE.md`, 루트 `README.md` §검증 명령, CI 설정에 있는 것) 중 이번 변경(재작업이면 재작업이 바꾼 파일)이 닿는 층의 build·typecheck·lint와, 그 층에서 바뀐 코드와 테스트가 닿는 범위의 테스트를 돌린다.
- 층은 프로젝트 검증 명령이 정한 바뀐 경로별 명령으로 정하고, 그것이 없거나 거기 없는 경로가 바뀌었으면 모든 명령을 닿는 층으로 본다.
- 대상만 깨뜨리는 변경을 실제로 넣어 보는 변형 실행은 verify에 맡기되, 재작업이면 직전 verify가 적은 변형만 다시 넣어 고친 테스트가 실패하는지 본다.
- 리팩터링이나 공유 코드 수정처럼 바뀌면 안 되는 기존 동작을 건드렸는데 테스트가 그 동작을 덮지 않으면, 바꾸기 전 코드를 작업 트리 밖 사본(`git worktree add`·임시 디렉토리)으로 두고 같은 입력(경계 입력 포함)을 양쪽에 넣어 결과를 비교한다.
- 실패나 verify 지적이 있으면 목적에 비추어 틀린 쪽(코드나 테스트)을 고치되, 아직 남아 있는 동작을 검사하던 테스트는 빼거나 그 동작이 틀려도 통과하게 바꾸지 않는다.

## 출력 구조
없는 항목은 뺀다.
1. 상태(Phased만) — `completed` 또는 `blocked`
   `blocked`면 막힌 이유와 필요한 결정을 선택지·근거와 함께 적는다.
2. 대상 — `task-<nnn>` 제목이나 사용자 요청 인용.
3. 변경 내용 — 무엇을 바꿨는지 글로, 고친 파일 경로와 새로 만든 이름.
4. 비고 — 요청·Task 목적 중 되지 않는 것과 이유, 범위 밖 발견, 확인 못 한 것.
5. 접근 이탈 — Task 접근·design.md 기본안·요청과 다르게 정했거나 이들이 정하지 않아 직접 정한 것(범위 안 리팩터링 포함), 이유와 버린 대안, 원래 방식이 지키던 성질이 유지되는 근거, `file:line`
   문서는 고치지 않고 여기에만 적는다.
6. 실행한 검증 — 돌린 명령과 결과, 확인 수단을 바꿨으면 `대체: <조건의 수단> → <쓴 수단> — <이유>`, Phased에서 `확인`이 테스트면 대상마다 §코드와 테스트의 기준을 채우는 테스트(`파일:이름`, 여러 대상이 한 테스트를 가리켜도 된다).

## 완료
main이 하는 일이다.
- Phased에서는 결과를 받으면 대상 Task 참조 아래에 `- 진행: <yyyy-MM-dd> <completed|blocked> — <`git status`로 본 `features/<feature-dir>/` 밖 변경 파일 중 위임 전에 그대로 두기로 한 것을 뺀 전체>; <접근 이탈이나 막힌 이유 한 줄>`을 쓰거나 고친다.
- `completed`면 같은 턴에 `verify`를 부르고(사용자가 빼 달라고 했으면 권하기만 한다), `blocked`면 막힌 이유와 선택지를 사용자에게 묻는다.
- verify 뒤 기록은 `~/.claude/skills/verify/SKILL.md` §verify 후처리를 따른다.
- Per-Request에서 사용자가 `docs/design.md`의 결정을 바꾸거나 여러 feature가 지킬 새 결정을 확정했으면, 같은 변경에서 `docs/design.md`를 고친다.
