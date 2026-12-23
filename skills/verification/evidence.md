# 외부 호출 응답 저장

- 판정에 쓰는 외부 호출의 응답은 자르지 않고, 판정 한 번마다 폴더 하나에 저장한다.
  - 폴더: main checkout 루트의 `.evidence/features/<feature 폴더 이름>/task-<nnn>/<yyyyMMdd-HHmmss>/`, Per-Request는 `.evidence/<yyyyMMdd-HHmmss>-<요청 요약>/`
  - main checkout 루트: `git rev-parse --path-format=absolute --git-common-dir`의 상위 디렉토리, git이 아니면 `~/.claude/commands/project-init.md` §대상 프로젝트 루트
- 같은 폴더 `manifest.md`에 요청마다 요청·대상 환경·시각·HEAD와 커밋 안 된 변경 유무, 쓰기를 했으면 바꾸기 전후 상태를 적고, 근거에 그 폴더 경로를 붙인다.
- `.evidence/`가 `git check-ignore`로 무시되지 않으면 처음 저장하기 전에 `.git/info/exclude`에 더한다.
