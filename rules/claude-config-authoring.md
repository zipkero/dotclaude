---
paths:
  - "**/CLAUDE.md"
  - "**/rules/*.md"
  - "**/agents/*.md"
  - "**/commands/*.md"
  - "**/skills/**/*.md"
  - "**/hooks/*.sh"
---

# Claude Code 설정 파일 작성 기준

- 본문은 한국어, frontmatter `name`·`description`은 영어로 쓰고, Markdown은 한 줄에 한 문장을 쓴다.
- 새로 쓰거나 뜻을 고치는 지시는 따로 어길 수 있으면 항목을 나누고, 경계·예외·대신 할 행동처럼 떼면 뜻이 바뀌는 것은 한 항목에 둔다.
- 모델이 원래 하는 일은 지시로 쓰지 않고, 한 원칙에서 나오는 나열·예외는 그 원칙 한 문장으로 쓴다.
- 일하는 방법은 skill, 따로 떼어 맡기는 실행자는 agent, 산출물 형식과 사용자가 직접 부르는 절차는 command에 둔다.
- agent는 `skills:`로 짝 skill을 불러오고, 그 skill의 절차를 agent 본문에 다시 적지 않는다.
- 판단만 하는 agent·command·skill은 Bash로도 작업 트리 파일(git이 무시하는 파일 제외)을 고치지 않는다고 본문이나 짝 skill에 적고, agent와 판단 뒤 턴이 끝나는 command는 `disallowedTools`·`disallowed-tools`로도 쓰기 도구를 막는다.
- 실패를 보고 규칙을 바꾸려면 원인이 규칙이 없어서인지, 잘못 쓰여서인지, 지켜지지 않아서인지 먼저 가린다.
- 함께 로드되는 파일에 같은 뜻의 문장이 없을 때만 새 규칙을 내고, 잘못 쓰였으면 그 규칙을 지우거나 다시 쓰며, 지켜지지 않으면 문구 대신 frontmatter·hook·`effort`를 바꾸거나 그대로 두고, 경고·단서·조건은 어느 문장에도 덧붙이지 않는다.
- 특정 agent에만 걸 hook은 그 agent frontmatter `hooks:`에 `sh "$HOME/.claude/hooks/<이름>.sh"`와 `onFailure: block`으로 두고, 모든 세션에 걸 hook만 기계마다 `settings.json`에 등록한다.
- `~/.claude/hooks/` 스크립트는 macOS와 Windows Git Bash의 `sh`에서 함께 돌도록 POSIX sh와 POSIX 옵션으로 쓰고, POSIX 밖의 명령은 `jq`와 `git`만 쓴다.
- `jq` 출력은 Windows에서 줄 끝에 `\r`이 붙으므로 `tr -d '\r'`를 거쳐 비교한다.
