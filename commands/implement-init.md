---
description: Create implement.md (execution checklist with per-Task verification criteria) under features/[feature-dir]/ from spec.md and, if present, design.md
argument-hint: "<feature-dir>"
---

`features/<feature-dir>/implement.md`를 쓴다.

Feature directory: $ARGUMENTS

## 쓰는 방법
- main은 spec.md·design.md 승인 전 확인에 `(보류)`가 아닌 항목이 남아 있으면 사용자에게 묻고, 없으면 analyzer agent에 맡긴다.
- implement.md가 이미 있으면 `~/.claude/rules/feature-docs.md` §재작성 시 승인 취소를 따른다.
- analyzer는 spec.md와, 있으면 design.md를 전부 읽고, 아래 경우 쓰지 않고 main에 돌려주며, main이 사용자에게 묻는다.
  - design.md §5에 `채택:` 줄이 없거나 `미정`인 Decision Point가 이 feature의 Task 범위를 가른다.
  - 해석에 따라 Task 범위가 달라진다.
  - `SPEC §5.N` 중 매핑되지 않은 것이 있다.
- 재작성이면 analyzer는 기존 Task의 체크박스와 기록 필드를 옮긴다.

## implement.md 구조
```markdown
# <feature-name> 구현

- [ ] task-<nnn>: <Task 제목>
  - 목적: <이 Task가 만들거나 유지하는, 밖에서 볼 수 있는 동작 한 줄>
  - 접근: <구현 방식 1-2줄>
  - 검증 조건:
    - 결과: <마친 뒤 성립해야 하는 동작·출력·상태 | 목적과 동일>
    - 확인: <테스트 | 실행 | 빌드 | lint | diff | 수동 확인>
  - 의존: <task-<nnn>, … | 없음>
  - 참조: SPEC §5.<N> / SPEC §3 / DESIGN §<N>
```
- 기록 필드(`최근 reject`·`승인 근거`·`사용자 확인`·`검증 조건 변경`)는 main이 구현·검증 중에 참조 아래에 더한다.
- 참조에는 이 Task가 기여하는 `SPEC §5.N`을 하나 이상, `결과`에 spec.md §3의 금지를 넣었으면 `SPEC §3`을, 적용되는 설계가 있으면 `DESIGN §N`을 쓴다.

## Task 나누기
- Task 하나는 verify 한 번으로 판단하는 단위이며, 같은 확인으로 함께 판정할 수 있는 동작은 한 Task로 묶고 실패 원인을 따로 봐야 할 때만 나눈다.
- 동작에 필요한 기반·연결 작업은 빌드·정적 검사로만 확인되더라도 따로 Task로 떼지 않고 그 동작의 Task에 넣는다.
- `확인`은 목적의 동작을 직접 돌려 보는 방법으로 고르고, 빌드·lint·diff만으로 끝내는 건 동작이 바뀌지 않는 Task뿐이다.
- 우리가 정할 수 없는 외부 상태에 따라 결과가 갈리는 실호출은 응답을 해석하는지만 판정하고, 판정 규칙은 고정 입력 테스트로 확인한다.
- 각 `SPEC §5.N`마다 매핑된 Task 중 하나 이상은 `확인`을 저장소에 남는 테스트로 하고, 예외는 아래 수동 확인 대상뿐이다.
- `결과`에는 참조한 `SPEC §5.N`마다, 기대 결과가 서로 다른 입력·상태 중 이 Task의 구현이 틀리면 기대와 어긋나는 것을 spec.md·design.md가 정한 기대 결과와 함께 적는다.
- 문서로 기대 결과가 정해지지 않는 입력·상태는, `SPEC §5.N`이 성립하는지나 spec.md §3·design.md 지켜야 할 결정을 지키는지가 갈리면 선택지와 함께 main에 돌려주고, 아니면 `(구현에서 정한다)`로 남긴다.
- spec.md §3과 design.md 지켜야 할 결정의 금지는, 그 금지를 깨뜨릴 수 있는 코드를 처음 만드는 Task의 `결과`에 그 일이 일어나지 않음을 확인하는 줄로 한 번 넣는다.
- spec.md §3에 사용자가 지정한 검증 방법은 관련 Task의 `확인`에 넣는다.
- 수동 확인은 이 머신에서 돌릴 수 있는 대안 환경(Docker, 사본 실행, 프로젝트 `CLAUDE.md` §검증 환경이 허용한 호출 등)으로도 볼 수 없어 사람이 봐야 하는 것에만 쓴다.
- 회귀 테스트는 기존 동작을 바꾸거나 기존 동작이 의존하는 코드를 고치는 Task의 `확인`에만 넣는다.
- design.md §4의 갱신할 프로젝트 루트 문서는 그 내용이 확정되는 Task의 `결과`에 넣는다.
- 확인만 하는 Task는 여러 Task의 구현을 함께 거치는 e2e 같은 테스트와, 다른 OS·실기기에서 다시 확인하는 경우에만 따로 만든다.
- `의존`에는 동작이 깨지면 이 Task도 다시 판정해야 하는 앞 Task를 적되, 다른 Task를 거쳐 이어지는 것은 뺀다.
- Task는 `의존`에 적은 Task보다 뒤에 놓고, 뒤 Task가 쓰는 데이터는 앞 Task의 `결과`에 적는다.
- ID는 `task-001`부터 문서 전체에서 이어지고, 재작성 때도 뜻이 같은 Task는 ID를 유지하며, 없어진 Task의 번호는 비워 두고 다시 쓰지 않는다.
- 하위 영역이 여럿이면 `## Section: <name>`으로 묶는다.

## 매핑
- 각 `SPEC §5.N`의 모든 문장은, 매핑된 Task들의 목적·검증 조건을 합쳤을 때 동작이 시작되는 조건부터 밖에서 보이는 결과까지 들어 있어야 한다.
- 매핑되지 않은 조건은 main이 새 Task 추가 / §5에서 철회 / §4 제외 범위로 보류 중 무엇으로 할지 사용자에게 묻는다.

## main 마무리
- main은 돌려받은 입력·상태에 대한 사용자 답을 `~/.claude/rules/feature-docs.md` §작성 후 검토 전에 `결과`에 더한다.
- `~/.claude/rules/feature-docs.md` §작성 후 검토를 통과하면 README의 `IMPLEMENT` 체크박스는 그대로 두고(design.md가 없으면 `DESIGN` 줄은 지운다), 작업 히스토리에 `- <yyyy-MM-dd>: IMPLEMENT 체크리스트 작성`을 더한다(재작성이면 `~/.claude/rules/feature-docs.md` §재작성 시 승인 취소).
- 다음 단계는 한 Task씩 `implement`를 부르거나 `/implement-loop <feature-dir>`를 돌리는 것이다.
