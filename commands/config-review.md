---
description: >-
  Read-only audit of the global configuration that looks for what to cut — duplicated, unnecessary, ambiguous, or conflicting rules,
  misplaced or overlapping file roles, broken references or handoffs, README drift, outdated Claude Code names, and rules that add avoidable work or reject non-defects — returning edit proposals for approval
argument-hint: "[대상 파일·skill 또는 중점]"
disable-model-invocation: true
disallowed-tools: Write, Edit, NotebookEdit
---

main이 전역 설정(`~/.claude`)의 `git ls-files` 추적 파일(인자가 대상을 지정하면 그 대상, 그 대상과 참조를 주고받는 파일, 같은 뜻의 문장이 있는 파일)을 읽고, 그 파일을 읽는 모델이 더 적고 명확한 지침으로 같은 결과를 내도록 고치는 제안을 낸다.
점검하는 턴에는 Bash로도 파일을 고치지 않는다.

## 찾을 것
- 함께 로드되는 곳(같은 파일, `CLAUDE.md`와 command·skill, 하네스 시스템 프롬프트)에 같은 뜻이 또 있는 문장
- 지워도 행동이 달라지지 않는 문장이나 말: 모델이 원래 하는 일, 세기만 올린 경고, 한 번 생긴 사고를 막으려고 덧붙인 단서, 같은 문장의 다른 말이 이미 담은 뜻
- 원칙 하나로 묶을 수 있는 나열·예외·조건
- 두 가지로 읽히거나, 한 번에 읽히지 않거나, 서로 부딪히는 문장
- 한 항목에 이어 써서 일부가 지켜지지 않은 것이 세션 기록으로 확인된 지시, 떼어 놓아 뜻이 바뀐 지시
- 없는 `§`를 가리키거나, 쓰는 쪽과 읽는 쪽(사용자 포함) 중 하나가 없거나 둘의 항목·값이 다른 곳
- 맡은 일이 `rules/claude-config-authoring.md`의 배치 기준과 다르거나 다른 파일과 겹치는 파일
- 실제 동작·파일 구성과 다른 `README.md`
- 공식 문서(`code.claude.com/docs/en/`)나 CHANGELOG에서 없어지거나 이름이 바뀐 모델 값·도구·설정 키·frontmatter 필드
- frontmatter·hook으로 막을 수 있어 글로 둘 필요가 없는 규칙
- 결과는 같은데 멈춤·질문·subagent·산출물을 늘리는 규칙, 결함이 아닌 것으로 reject를 내는 판정 기준

## 제안
- 결함은 문장을 지우거나 합치거나 나누거나 줄이거나 다시 써서 없애고, 문장에 조건·예외·단서를 더하는 제안은 내지 않는다.
- 고친 문장은 조건·범위·주어와 `만`·`아니라`·수량 표현 중 바뀐 것을 대조해 제안에 적는다.
- 발견마다 ID, 위치, before/after diff, 근거(`file:line`, 세션 기록 경로, 공식 문서 위치)를 적는다.
- 문장을 지우거나 뜻을 바꾸는 제안에는, 그 문장을 넣은 커밋 본문(`git log -S`)의 이유가 지금도 유효한지 적는다.
- 사용자에게 내기 전에 config-reviewer agent에 제안 목록과 대상 경로를 한 번 넘기고, 판정마다 원문을 다시 대조해 받아들이거나 반박한 결과와 그 이유를 제안에 붙인다.
- 승인은 ID로 받고, 적용한 뒤 바꾼 이름·`§`·값을 Grep으로 다시 찾는다.
- `<이름>.test.sh`가 있는 스크립트를 고쳤으면 그 테스트를 돌린다.
- 지우자는 근거가 "모델이 원래 한다"뿐인 제안은 승인 전에, 그 밖의 제안은 사용자가 원하면 아래 §측정으로 적용 전후를 비교한다.

## 정한 결정
점검에서 다시 제안하지 않는, 사용자가 정한 것이다.
- main이 verifier 판정을 다시 확인하는 범위는 따로 정하지 않는다.
- `commit-push`에 기본 브랜치에서 커밋할지 정하는 문장을 두지 않는다 — 커밋할 브랜치는 사용자가 요청에서 정한다.
- 테스트를 세는 단위는 Task·문장이 아니라 SPEC §5 조건이고, 조건 안의 경우와 판단 로직 테스트는 그 위에 더한다.
- 외부 시스템 응답 원본은 각 프로젝트 main checkout 루트의 `.evidence/`에 둔다.
- 요구 수준 키워드는 "읽는 법" 줄이 있는 feature spec.md·design.md에만 쓰고, 설정 파일과 `docs/*`에는 쓰지 않으며, 줄이 없는 문서는 사용자가 요청할 때만 옮긴다.
- spec.md §3 제약 위반은 "읽는 법" 줄과 상관없이 `correctness`이고, 이유를 남기지 않은 SHOULD 이탈은 `남은 지적`이다.
- `/implement-loop`는 두 번째로 다시 맡기기 전에 analyzer로 원인을 분석한다 — 실사용에서 효과를 보고 유지할지 정한다.

## 측정
`~/.claude/tools/measure/`로 Docker 컨테이너에서 돌려 이 세션의 `~/.claude`가 섞이지 않게 한다.
1. 토큰은 기계마다 한 번 `claude setup-token`으로 받아 `~/.config/claude/review-token`에 둔다.
2. 이미지 `cr-measure`가 없거나 `claude --version`과 다르면 `docker build --build-arg CLAUDE_VERSION=<버전> -t cr-measure ~/.claude/tools/measure`로 만든다.
3. `sh prep.sh <git-ref|WORKTREE> <폴더>`로 전·후 설정 사본을 만들고, 판마다 `MODEL=<main 모델> sh run.sh <설정 사본> <대상 저장소> <판 폴더> "<과제>"`를 돌린다.
4. `python3 summarize.py <판 폴더>...`(Windows는 `python`)로 결과와 비용을 내고, `CLAUDE.md loaded: False`인 판은 버린다.
5. 판 폴더는 보고한 뒤 지운다.
