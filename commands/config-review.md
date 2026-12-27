---
description: >-
  Read-only audit of the global configuration that looks for what to cut while keeping, and closing gaps in, the devices that hold work to its requirements,
  returning edit proposals for approval
argument-hint: "[대상 파일·skill 또는 중점]"
disable-model-invocation: true
disallowed-tools: Write, Edit, NotebookEdit
---

main이 `~/.claude`의 추적 파일(인자가 있으면 그 대상과 서로 참조하는 파일)을 읽고 줄일 것과 막을 빈틈을 제안한다.
점검하는 턴에는 Bash로도 파일을 고치지 않는다.

## 기준
모델이 발전하면 "어떻게 할지"는 줄여도 되지만, 요구사항을 벗어나지 않게 하는 장치는 남기고 빈틈은 막는다.

줄인다.
- 모델이 스스로 하는 절차·방법, 컨텍스트 로딩 지시, 사용자가 고른 것이 아닌 출력·보고 형식
- 다른 곳이나 하네스에 이미 있는 말, 한 번 생긴 사고 때문에 덧붙인 예외·단서
- 역할이 겹치거나 읽는 쪽이 없는 파일·항목·기록
- 결과는 같은데 멈춤·질문·검토·agent 호출을 늘리는 규칙

남긴다.
- 완료 조건·제약·금지 사항을 강제하는 것
- verifier가 구현과 따로, 직접 확인한 근거로 판정하는 구조
- 범위 밖이거나 정해지지 않은 결정에서 멈추는 조건과 재시도 제한
- hook과 검증 스크립트

고친다.
- 서로 부딪히거나 두 가지로 읽히는 문장, 없는 곳을 가리키는 참조, 실제와 다른 `README.md`, 공식 문서에서 없어진 이름

## 제안
- 문장을 지우거나 합치거나 바꿔 쓴다.
- 보강은 남길 장치가 구조상 빠져 있거나 세션 기록·측정에서 뚫린 것이 확인될 때만 제안하고, frontmatter·hook·스크립트로 막거나 기존 문장을 바꿔 쓰는 것을 새 문장보다 먼저 고른다.
- 제안마다 ID, 위치, before/after diff, 줄이거나 바꾸는 이유와 근거(넣은 커밋의 이유, 세션 기록에서 쓰인 흔적, 확인하지 못했으면 추정), 요구사항을 벗어날 위험을 적고, 먼저 손볼 순서로 늘어놓는다.
- 사용자에게 내기 전에 config-reviewer agent에 한 번 검토를 맡겨 그 결과를 붙인다.
- 승인받은 ID만 적용하고, 끊긴 참조를 찾고, 고친 스크립트의 테스트를 돌린다.
- 줄인 뒤 행동이 그대로인지 의심되면 사용자에게 알리고 `~/.claude/tools/measure/`의 `prep.sh`·`run.sh`·`summarize.py`로 전후와 설정 없는 판을, 작업하는 모델에게 보이지 않는 채점 기준으로 비교한다.
  모두 만점이거나 한 판씩뿐이면 차이가 없다고 결론 내리지 않는다.

## 정한 결정
사용자가 정한 것이며 다시 제안하지 않는다.
- 흐름은 spec → 구현 → verify이고, 요구사항은 모두 `spec.md`에 둔다.
- `design.md`는 모듈 경계·저장 형식·외부 계약처럼 나중에 바꾸기 비싼 결정이 있을 때만, `implement.md`는 한 번에 구현하고 검증하기에 너무 크고 feature를 쪼갤 수도 없거나, 사용자가 중간 결과를 보고 다음을 정해야 할 때만 둔다.
- `design.md`·`implement.md`는 analyzer가 쓰고, Phased 구현은 Task 하나든 feature 전체든 implementer가 한다.
- verify는 별도 agent가 하고, Task가 있으면 Task마다 그 변경만 보며, feature 전체 판정과 커밋은 구현이 모두 끝난 뒤 한 번 한다.
- 테스트를 세는 단위는 Task가 아니라 `SPEC §5` 조건이다.
- 외부 시스템 응답 원본은 main checkout 루트의 `.evidence/`에 둔다.
- 문서 자동 검토는 두지 않고, `doc-reviewer`는 사용자가 요청할 때만 쓴다.
- 같은 Task나 feature 전체를 두 번째로 다시 구현하기 전의 원인 분석은 실사용에서 효과를 보고 유지할지 정한다.
- `commit-push`는 기본 브랜치에서 커밋할지 정하지 않는다.
- 언어별 규칙(`rules/go.md`·`csharp.md`·`rust.md`)은 모델이 스스로 지키더라도, `skills/analyze`는 main이 부르지 않더라도 둔다.
