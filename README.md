# .claude

Claude Code 개인 설정 저장소.
늘 지키는 규칙은 `CLAUDE.md`에, 단계별 절차는 각 command·skill에 두고, 이 README는 구조·의도와 운영·기계별 설정만 설명한다.

## 의도
- 작업을 검증할 수 있는 단위로 쪼개고, 단위마다 근거를 보고 완료를 판정해 문서에 남긴다.
  세션이 바뀌어도 이어서 할 수 있고, 나중에 다른 사람이 확인할 수 있게 하려는 것이다.
- `features/<feature-dir>/`의 `spec.md`(완료 조건) → `design.md`(설계) → `implement.md`(Task와 검증 조건)가 단계 사이를 잇고, 다음 단계는 대화가 아니라 이 문서들을 읽는다.
- 프로젝트 `docs/`는 지금 유효한 결정만 고쳐 쓰고, 결정의 이력은 git과 결정이 가리키는 `features/` 문서에 맡긴다(`rules/project-docs.md`).
- feature README의 SPEC·DESIGN `[x]`는 문서 작성과 작성 후 검토 통과, Task의 `[x]`는 verify 승인, IMPLEMENT `[x]`는 모든 Task 승인과 `미확인` 해소를 뜻하고, reject는 `/implement-loop`가 아니면 사용자가 판단한다.
- skill은 방법, agent는 대화 맥락 없이 문서와 코드만으로 일하고 판단하게 하려고 따로 떼어 맡기는 실행자, command는 산출물 형식과 사용자가 직접 부르는 절차다(`rules/claude-config-authoring.md`).

## 흐름
- **Phased**: `/spec-init → /design-init → /implement-init → implement → verification`
  문서 단계는 slash command, `implement`·`verification`은 자연어로 부르고, 남은 Task는 `/implement-loop`로 이어서 돌릴 수 있다.
  각 문서 단계는 끝나기 전에 doc-reviewer와 main이 검토하고, 작성 단계 결함이면 그 문서를 쓴 쪽이 한 번 고친다(`rules/feature-docs.md` §작성 후 검토).
  새 프로젝트는 먼저 `/project-init`으로 루트 문서와 마일스톤을 만든다.
- **Per-Request**: `prompt → implement`, `verification`은 사용자가 요청할 때 부르고 feature 문서는 만들지 않는다.
- Phased를 권하는 기준은 `CLAUDE.md` §phase 제어, 지금 어느 쪽인지는 `implement` skill §컨텍스트 로딩이 정하고, `analyze`·`/explain`·`/grill-me`는 어디서든 부른다.

## 구조
| 경로 | 내용 |
|---|---|
| `CLAUDE.md` | 늘 지키는 규칙 |
| `agents/analyzer.md` | 독립 분석, `design.md`·`implement.md` 작성 |
| `agents/implementer.md` | Phased 구현(체크박스는 main이 바꾼다) |
| `agents/verifier.md` | verify 판정만 |
| `agents/doc-reviewer.md` | feature 문서 작성 직후 대화 맥락 없이 검토 |
| `agents/config-reviewer.md` | `config-review` 제안을 대화 맥락 없이 판정 |
| `commands/project-init.md` | 루트 `README.md`·`ROADMAP.md`·`docs/product.md`·`docs/design.md` 생성 |
| `commands/spec-init.md` · `design-init.md` · `implement-init.md` | feature 문서 생성 |
| `commands/implement-loop.md` | 남은 Task 반복 실행 |
| `commands/config-review.md` | 전역 설정 점검 |
| `commands/cross-analyze.md` | N개 agent 교차검증 분석 |
| `commands/context-save.md` · `context-restore.md` | `CONTEXT.md` 저장·복원 |
| `commands/explain.md` | 개념·쓰임·설계 판단 설명 |
| `skills/analyze` | 원인 분석·선택지 비교 |
| `skills/grill-me` | 작업의 빈 곳·문제점을 질문으로 짚어 사용자와 결정을 맞추기 |
| `skills/implement` · `verification` | 구현 / 판정(`main.md`는 위임과 판정 뒤 기록, `evidence.md`는 외부 호출 응답 저장) |
| `skills/commit-push` | 스테이징·커밋·푸시 |
| `rules/` | `paths`에 맞는 파일을 다룰 때 읽는 언어별·문서별 기준 |
| `hooks/block-secret-config.sh` | 비밀값이 든 설정 파일의 내용을 출력할 수 있는 도구 호출을 막는 `PreToolUse` hook(등록은 §기계별 설정) |
| `hooks/config-keys.sh` | 위 hook이 막는 파일에서 값을 가리고 키 구조만 출력하는 스크립트 |
| `tools/diff-suspects.sh` | verify가 diff에서 실패를 가리거나 테스트 입력에서만 다르게 동작하는 변경일 수 있는 줄(종류는 스크립트 머리 주석)을 찾는 스크립트 |
| `hooks/block-secret-config.test.sh` · `tools/diff-suspects.test.sh` | 위 hook과 스크립트의 회귀 테스트(`sh <파일>`로 돌리고, 실패하면 exit 1) |
| `tools/measure/` | `config-review` 적용 전후 판을 Docker 컨테이너에서 돌리는 측정 도구(토큰은 §기계별 설정)와, 판 폴더·실사용 세션 기록의 verifier·doc-reviewer 판정 집계(`review_stats.py`) |

## 운영 메모
- `project-init`·`implement-loop`·`config-review`·`cross-analyze`·`explain`·`grill-me`는 `disable-model-invocation: true`라 사용자가 직접 부를 때만 돈다.
- `context-restore`·`cross-analyze`·`config-review`·`explain`은 `disallowed-tools`로 쓰기 도구를 막지만 Bash와 subagent에는 걸리지 않으므로 본문에도 적는다.
- `rules/`는 작업 디렉토리 안 파일에만 걸리고, `paths` 외 필드는 무시되어 `paths` 대신 `globs`를 쓰면 항상 로드된다(공식 문서 memory §Rule frontmatter reference).
- `.gitignore`는 허용 목록 방식이며 `features/`, 세션 데이터, credential, 기계마다 다른 `settings.json`은 추적하지 않는다.
- 외부 시스템 호출 범위는 각 프로젝트 `CLAUDE.md`의 `## 검증 환경`에 적는다.
- verify가 판정에 쓴 응답 원본은 main checkout 루트의 `.evidence/`에 남기고 `.git/info/exclude`로 커밋에서 빼며, 자동으로 지워지지 않는다.

## 설정 점검
`/config-review`는 아래 영역을 순서대로 하나씩 인자로 넘겨 돌린다.
영역은 §흐름의 단계 순서로 묶었고, 영역 경계를 넘는 참조는 `config-review`가 대상과 참조를 주고받는 파일까지 함께 읽어 다룬다.

| 순서 | 영역 | 인자 |
|---|---|---|
| 1 | 문서 단계(`/project-init` → `/spec-init` → `/design-init` → `/implement-init`) | `commands/project-init.md commands/spec-init.md commands/design-init.md commands/implement-init.md rules/project-docs.md rules/feature-docs.md rules/requirement-language.md agents/analyzer.md agents/doc-reviewer.md` |
| 2 | 실행 단계(implement → verification → 커밋, `/implement-loop`) | `skills/implement skills/verification skills/commit-push agents/implementer.md agents/verifier.md commands/implement-loop.md rules/code-common.md rules/go.md rules/csharp.md rules/rust.md tools/diff-suspects.sh tools/diff-suspects.test.sh` |
| 3 | 세션 이어가기·분석 | `commands/context-save.md commands/context-restore.md commands/cross-analyze.md commands/explain.md skills/analyze skills/grill-me` |
| 4 | 설정 관리 | `CLAUDE.md rules/claude-config-authoring.md commands/config-review.md agents/config-reviewer.md hooks tools/measure README.md` |

- 앞 영역에서 고친 내용이 뒤 영역의 비교 기준이 되고, `README.md`는 앞 영역의 변경을 반영하도록 마지막에 본다.
- `CLAUDE.md`는 다른 영역에서도 비교 대상으로 함께 읽힌다.
- 파일을 더하거나 옮기면 이 표도 고친다.

## 기계별 설정
`settings.json`과 토큰은 추적하지 않으므로, 새 기계에서 아래를 한 번 한다.
- `settings.json`에 `"outputStyle": "Concise"`를 둔다.
- `settings.json`에 `"attribution": {"commit": ""}`를 둔다(하네스가 `Co-Authored-By` 줄을 요구하지 않게).
- Windows에서는 `settings.json`의 `env`에 `"PYTHONUTF8": "1"`을 둔다(Python 기본 출력이 cp949라 한글이나 기호를 출력하다 실패하지 않게).
- `settings.json`의 `hooks.PreToolUse` 배열에 아래 항목을 더하고 `jq`를 설치한다(`jq`가 없으면 hook이 Bash·PowerShell·Grep·Read 호출을 모두 막는다).
  ```json
  {
    "matcher": "Bash|PowerShell|Grep|Read",
    "hooks": [
      {"type": "command", "command": "sh \"$HOME/.claude/hooks/block-secret-config.sh\"", "timeout": 10, "onFailure": "block"}
    ]
  }
  ```
- `settings.json`의 `permissions.deny`에 `Read(//**/.env)`, `Read(//**/.env.local)`, `Read(//**/.env.*.local)`, `Read(//**/.env.production)`, `Read(//**/.env.staging)`, `Read(//**/review-token)`, `Read(//**/*.pem)`, `Read(//**/appsettings*.json)`, `Read(//**/worker.config*.json)`, `Read(//**/ServiceExchange*.json)`, `Read(//**/[Ww]eb*.config)`를 둔다(hook은 파일 이름 없이 폴더를 훑는 Grep을 보지 않는다).
- `config-review` 측정을 돌릴 기계는 `claude setup-token`으로 받은 토큰을 `~/.config/claude/review-token`에 저장한다.
