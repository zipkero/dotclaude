---
description: Implement and verify features/[feature-dir]/ to the end, Task by Task when it has implement.md, and stop when a decision needs the user
argument-hint: "<feature-dir>"
disable-model-invocation: true
---

Feature directory: $ARGUMENTS

남은 `[ ]` Task마다 `implement`와 `verification`을 되풀이하고, 모두 `[x]`가 되면 feature 마무리 검증과 커밋까지 한다.
implement.md가 없으면 feature 전체를 한 번에 구현하고 마무리 검증과 커밋까지 한다.
Task의 `미확인`은 모아 두었다가 커밋 전에 한 번에 묻는다.

## 재시도
- 고칠 곳이 모두 `구현`이면 다시 구현하고, `환경`은 main이 갖출 수 있을 때만 갖춰 다시 판정한다.
- 다시 하는 것은 Task마다 2회, 마무리 검증 2회까지다.
- 같은 Task나 feature 전체를 두 번째로 다시 구현하기 전에는 analyzer agent에 reject가 되풀이된 원인을 분석하게 한다.

## 정지
구현이 멈췄거나, 고칠 곳에 `결정`이 있거나, 환경을 갖출 수 없거나, 재시도를 다 썼거나, 원인 분석이 문서를 고쳐야 한다고 보면 멈춘다.

끝나거나 멈추면 완료 조건별 결과, 멈춘 이유와 정할 것, `이탈`, 남은 `미확인`과 위험을 알린다.
