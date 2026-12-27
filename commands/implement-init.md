---
description: Create implement.md (execution checklist with per-Task verification criteria) under features/[feature-dir]/ from spec.md and, if present, design.md, when the feature is too large to implement and verify in one pass and cannot be split into separate features, or when the user must see intermediate results to decide what comes next
argument-hint: "<feature-dir>"
---

Feature directory: $ARGUMENTS

analyzer agent가 spec.md와 design.md(있으면)를 읽고 `features/<feature-dir>/implement.md`를 쓴다.

## 지킬 것
- `SPEC §5`의 모든 조건이 Task들의 `결과`에 빠짐없이 들어가고, 조건마다 저장소에 남는 테스트로 확인하는 Task가 하나 이상 있다(사람만 볼 수 있는 것은 예외).
- spec.md의 금지, 프로젝트 `docs/design.md`의 결정, feature design.md의 모듈 경계·의존 방향·불변 조건·외부 계약·`사용자 확정` 결정은, 그것을 깨뜨릴 수 있는 코드를 처음 만드는 Task의 `결과`에 넣는다.
- 기대 결과를 문서로 정할 수 없거나 `미정`인 결정이 Task를 가르면 쓰지 않고 main에 돌려주며, main이 사용자에게 묻는다.

## Task 나누기
- 한 번에 구현하고 검증하기에 크거나 사용자가 중간 결과를 보고 다음을 정해야 하는 만큼만 나누고, 나눌 것이 없으면 쓰지 않고 main에 돌려준다.
- 나누는 자리는, 앞 Task까지만 끝난 상태로 써도 아직 없는 기능이 있을 뿐 새 동작과 기존 동작의 결과가 틀리지 않는 곳으로 한다.

## 구조
```markdown
# <feature-name> 구현

- [ ] task-<nnn>: <제목>
  - 목적: <밖에서 볼 수 있는 동작>
  - 접근: <구현 방식>
  - 결과: <마친 뒤 성립해야 하는 동작·상태>
  - 확인: <테스트 | 실행 | 빌드 | 수동 확인>
  - 참조: SPEC §5.<N>, DESIGN §<N>, 의존하는 task-<nnn>
```
