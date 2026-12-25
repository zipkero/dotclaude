---
description: Create implement.md (execution checklist with per-Task verification criteria) under features/[feature-dir]/ from spec.md and, if present, design.md
argument-hint: "<feature-dir>"
---

Feature directory: $ARGUMENTS

analyzer agent가 spec.md와 design.md(있으면)를 읽고 `features/<feature-dir>/implement.md`를 쓴다.

## 지킬 것
- `SPEC §5`의 모든 조건이 Task들의 `결과`에 빠짐없이 들어가고, 조건마다 저장소에 남는 테스트로 확인하는 Task가 하나 이상 있다(사람만 볼 수 있는 것은 예외).
- spec.md의 금지와 design.md의 지켜야 할 결정은, 그것을 깨뜨릴 수 있는 코드를 처음 만드는 Task의 `결과`에 넣는다.
- 기대 결과를 문서로 정할 수 없거나 `미정`인 결정이 Task를 가르면 쓰지 않고 main에 돌려주며, main이 사용자에게 묻는다.

## Task 나누기
Task 하나는 따로 구현하고 따로 판정할 수 있는 동작이며, 기반 작업은 그것을 쓰는 동작의 Task에 넣고, 의존하는 Task보다 뒤에 둔다.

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

구현하면서 main이 아래만 더한다.
- 제목 아래(첫 Task를 맡기기 전): `시작: <HEAD>; 기존 변경: <이 feature 문서 말고 커밋되지 않은 파일 | 없음>` — 기존 변경이 있으면 그대로 두고 사용자에게 알린다.
- Task 아래: `검증: <approved | rejected> — <근거나 문제 한 줄>; 미확인: <있을 때만>`, `이탈: <문서와 다르게 정한 것> — <이유, 버린 대안>`
- 제목 아래(마무리 검증 뒤): `마무리 검증: <approved | rejected> — <근거나 문제 한 줄>`
