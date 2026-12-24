---
description: Run features/[feature-dir]/implement.md Tasks in a loop - implement, verify, advance, and stop when a decision needs the user
argument-hint: "<feature-dir>"
disable-model-invocation: true
---

Feature directory: $ARGUMENTS

## 역할
- main이 `implement` → `verification` → `~/.claude/skills/verification/main.md` §verify 후처리를 반복하고, 문서는 그 후처리와 `~/.claude/skills/implement/SKILL.md` §완료가 고치는 것 말고는 만들거나 고치지 않는다.

## 루프
1. 위에서부터 이번 루프에서 미루지 않은 첫 `[ ]` Task를 잡고, 없으면 끝낸다.
   `확인`이 다른 Task에서 이미 확인한 동작을 다른 OS·실기기에서 수동으로 다시 보는 것뿐인 Task는 미뤄 두고 §보고에 모은다.
2. `implement`를 돌린다.
3. `verification`을 돌린다.
4. `approved`면 후처리를 하고 1로 돌아가며, 후처리의 사용자 확인은 묻지 않고 §보고로 미룬다.
   `rejected`면 후처리를 하고 §재시도로 간다.

## 재시도
- `원인 Task`가 없는 `evidence`면 다시 구현하지 않고, main이 해소 조건의 입력·환경을 갖춰 §루프 3단계부터 다시 한다(Task당 최대 2회).
- 분류가 `correctness`이고 `수정 소유 단계`가 `implement`이며 `원인 Task`가 없으면 §루프 2단계부터 다시 맡긴다(Task당 최대 2회, 위 횟수와 따로 센다).
- 두 번째로 다시 맡기기 전에는 analyzer agent에 `<feature-dir>`, `task-<nnn>`, 지금까지의 reject 문제 전부, 변경 파일을 넘겨 reject가 되풀이된 원인을 분석하게 한다.
  결론이 구현을 고치는 것이면 implementer에 넘기고, 문서를 고쳐야 한다는 것이면 다시 맡기지 않고 멈춘다.

## 정지
`blocked`, `판정 불가`, §재시도에 들지 않는 reject, 재시도 횟수 소진, 원인 분석이 문서를 고쳐야 한다고 본 reject, 해소 조건을 갖출 수 없는 `evidence`에서 멈추고 §보고를 낸다.

## 보고
§루프 1에서 잡을 Task가 없어 끝났으면 아래 종료 요약을 먼저 쓴다.
종료 요약은 implement.md·design.md·커밋 본문과 이번 루프의 implement·verify 결과에서 모은다.
- 동작 — `SPEC §5.N`마다 성립 여부와 확인한 방법(`승인 근거` 인용)
- 구조 — 구현된 design.md §1·§2의 요지와 링크
- AI가 정한 결정 — 접근 이탈마다 결정, 이유, 버린 대안, `file:line`
- 검증 — 마지막 Task verify의 전체 테스트와 통합 판정(`~/.claude/skills/verification/SKILL.md` §판단 기준 5) 결과

그 뒤에 아래 항목을 쓴다.
1. 이번 루프에서 `[x]`가 된 Task
2. 멈춘 Task, 멈춘 이유와 근거, `원인 Task`로 `[ ]`로 되돌린 Task, 검증받지 않은 채 남은 변경 파일
3. Task별 재시도 횟수와 verify가 낸 문제 한 줄, 원인 분석을 했으면 그 결론 한 줄
4. 다음 할 일 — 고쳐야 할 문서(`수정 소유 단계`가 있으면 그 단계)나 사용자가 정할 것
5. 잔여 위험 — 미룬 수동 확인, implement.md의 `미확인`·`남은 지적`·`검증 조건 변경`, 이번 루프 verify의 그 밖의 남은 지적, 테스트를 둘 수 없었던 대상, 범위 밖 발견, 문서 갱신 후보
6. 규칙 후보 — 같은 원인의 문제가 다시 나왔거나 결함이 아닌데 reject가 났으면, `~/.claude/rules/claude-config-authoring.md`의 원인 구분에 따른 안

없는 항목은 뺀다.
