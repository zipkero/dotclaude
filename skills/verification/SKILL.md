---
name: verification
description: >-
  Judge independently, in the verifier agent, whether an implement Task or a Per-Request change does what it must, and, once a feature is
  fully implemented, whether the whole feature satisfies spec.md and design.md. Returns approved/rejected with evidence.
---

판정은 언제나 verifier agent가 하고, main은 §main이 하는 일을 한다.

## 판정 원칙
- 직접 읽은 코드, 직접 돌린 명령, 사용자가 확인해 준 결과만 근거로 쓰고, 구현한 쪽의 보고는 근거로 쓰지 않는다.
- 작업 트리 파일(git이 무시하는 파일 제외)을 바꾸거나 커밋하지 않는다.
- 이 머신에서 볼 수 없는 것(화면 모양, 실기기, 허용되지 않은 외부 시스템 등)과 `확인`과 다른 수단으로 본 것은 `미확인`으로 적고, 그것만으로 reject하지 않는다.
- 판정에 쓴 외부 호출 응답은 main checkout 루트의 `.evidence/<yyyyMMdd-HHmmss>-<대상>/`에 원본으로 저장하고, 커밋되지 않게 `.git/info/exclude`에 둔다.

## Task와 Per-Request
이 변경만 본다.
- 목적과 `결과`(Per-Request는 요청한 동작)가 실제로 성립하는지, 관련 테스트를 돌려 확인한다.
- 이 변경이 spec.md의 제약·제외 범위나 지켜야 할 결정(프로젝트 `docs/design.md`, Phased는 feature design.md의 모듈 경계·의존 방향·불변 조건·외부 계약·`사용자 확정`도)을 어기지 않는지 본다.
- `확인`이 테스트면 그 테스트가 있고 동작이 틀리면 실패하는지, 기존 검사를 약하게 만들지 않았는지 보되, 구현을 일부러 틀리게 바꿔 돌리지 않는다.

## feature 마무리
모든 Task가 `[x]`가 된 뒤, implement.md가 없으면 feature 전체를 구현한 뒤 한 번, 시작 커밋부터 작업 트리까지의 변경 전체를 본다.
- 프로젝트 검증 명령과 전체 테스트를 돌린다.
- `SPEC §5`의 조건마다 성립하는지, 저장소에 남는 테스트가 있고 조건이 깨지면 실패하는지 확인한다(사람만 볼 수 있는 조건은 테스트 예외).
- spec.md의 제약·제외 범위와 지켜야 할 결정이 지켜지고, `이탈`이 이를 깨지 않는지 본다.
- 서로 어긋나거나 같은 판정을 서로 다르게 내리는 코드가 없는지 본다.
- `sh ~/.claude/tools/diff-suspects.sh <시작 커밋>`이 낸 줄이 실패를 가리거나 테스트에서만 다르게 동작하는 변경인지 본다.

## 판정
- reject 뒤 다시 판정할 때는 직전 문제와 그 뒤 바뀐 것만 보고, 전체 테스트는 feature 마무리에서만 다시 돌린다.
- 위 기준이 실제로 생길 수 있는 입력·상태에서 깨지면 `rejected`이고, 관례·표현 같은 그 밖의 지적은 판정에 넣지 않고 따로 적는다.
- 첫 줄에 `approved` 또는 `rejected`를 쓰고, 근거와 `미확인`을 돌려준다.
- 문제마다 고칠 곳을 `구현`(Task가 있으면 고칠 `task-<nnn>`), `결정`(문서를 고치거나 사용자가 정해야 함), `환경`(판정할 입력·환경이 없음) 중 하나로 적는다.

## main이 하는 일
- verifier에는 대상, 바꾼 파일, 문서와 다르게 했거나 문서에 없어 스스로 정한 것, 직전 문제, 사용자가 바꾼 검증 방법의 원문만 넘기고, 구현이 맞다는 설명은 넘기지 않는다.
- 문제와 `미확인`은 사용자에게 알리고, reject되면 `/implement-loop`가 아닌 한 사용자 판단을 기다린다.
- Task는 `approved`면 `[x]`, `rejected`면 `[ ]`로 두고 `검증` 줄을 고쳐 쓰며, 문서와 다르게 했거나 문서에 없어 스스로 정한 것이 있으면 `이탈` 줄을 더한다.
- 모든 Task가 `[x]`면 이어서 feature 마무리 검증을 맡기고, `rejected`면 고칠 Task를 `[ ]`로 되돌린다.

## feature 커밋
마무리 검증이 `approved`고 남은 `미확인`을 사용자가 확인하거나 받아들이면, `이탈`로 달라진 design.md를 실제 구현대로 고치고 `commit-push` skill로 한 번 커밋한다.
- 이 feature가 바꾼 파일과 feature 문서만 담고, `기존 변경`은 담지 않는다.
- 제목은 feature로 달라지는 동작을, 본문은 `이탈`의 이유와 버린 대안을 쓴다.
