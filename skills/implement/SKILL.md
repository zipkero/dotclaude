---
name: implement
description: >-
  Execute the next Task from features/[feature-dir]/implement.md, or the whole feature when it has no implement.md. For Per-Request prompts
  without a feature directory, execute the requested change directly.
---

## 컨텍스트 로딩
- 사용자나 위임 프롬프트가 feature·Task를 짚었거나 이 대화에서 다루던 feature(활성 feature)를 이어 가면 Phased, 그 밖에는 Per-Request다.
- Phased는 그 feature의 문서를 기준으로 구현하고, main은 그 문서를 읽고 `시작` 줄(`~/.claude/rules/feature-docs.md`)을 적은 뒤 이를 implementer agent에 맡긴다.
  - implement.md가 있으면 짚은 Task나 첫 `[ ]` Task 하나를, 없으면 feature 전체를 한 번에 구현한다.
- Per-Request는 main이 요청한 변경을 직접 구현하고 `features/`를 만들지 않는다.

## 멈출 때
아래에서는 코드를 쓰기 전에 멈추고, 필요한 결정과 선택지를 알린다.
- 문서나 요청이 정하지 않은 외부 계약을 만들거나 바꿔야 한다.
- 지켜야 할 결정(프로젝트 `docs/design.md`, Phased는 feature design.md의 모듈 경계·의존 방향·불변 조건·외부 계약·`사용자 확정`도)을 바꾸거나 `미정`인 결정을 정해야 한다.
- 범위 밖의 문제 때문에 이번 동작이나 이미 `[x]`인 Task가 깨진다.
- 이 feature를 시작하기 전부터 커밋되지 않은 변경이 있던 파일을 고쳐야 한다.

## 지킬 것
- 지켜야 할 결정이 아닌 설계는 기본안이며, `SPEC §5`와 다른 Task의 `결과`가 그대로 성립하면 바꾸고 `이탈`로 남길 수 있게 결과에 알린다.
- 범위 밖에서 찾은 문제는 고치지 않고 알린다.
- `결과`·`SPEC §5`나 요청한 동작을 확인하는 테스트를 남기고, 고친 버그에는 회귀 테스트를 더한다.
- 남아 있는 동작을 검사하던 테스트를 빼거나, 그 동작이 틀려도 통과하게 바꾸지 않는다.
- 프로젝트 검증 명령(프로젝트 `CLAUDE.md`, 루트 `README.md`, CI 설정에 있는 것)과 바뀐 범위의 테스트를 돌린다.
- Phased에서는 커밋하지 않는다.

## 결과
바꾼 파일, 돌린 검증과 결과, 문서·요청과 다르게 했거나, 문서·요청에 없어 스스로 정한 것과 이유, 되지 않았거나 확인하지 못한 것을 알린다.
Phased에서 구현을 마쳤으면 main이 이어서 `verification`을 부른다.
