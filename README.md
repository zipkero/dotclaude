# .claude

Claude Code 개인 설정 저장소.
늘 지키는 규칙은 `CLAUDE.md`에, 단계별 절차는 각 command·skill에 두고, 이 README는 구조와 의도만 설명한다.

## 의도
- 작업을 검증할 수 있는 단위로 쪼개고, 단위마다 근거를 보고 완료를 판정해 문서에 남긴다.
  세션이 바뀌어도 이어서 할 수 있고, 나중에 다른 사람이 확인할 수 있게 하려는 것이다.
- `features/<feature-dir>/`의 `spec.md`(완료 조건) → `design.md`(설계) → `implement.md`(Task와 검증 조건)가 단계 사이를 잇고, 다음 단계는 대화가 아니라 이 문서들을 읽는다.
- 프로젝트 `docs/`는 지금 유효한 결정만 고쳐 쓰고, 결정의 이력은 git과 결정이 가리키는 `features/` 문서에 맡긴다(`rules/project-docs.md`).
- feature README의 SPEC·DESIGN `[x]`는 문서 작성과 작성 후 검토 통과, Task의 `[x]`는 verify 승인, IMPLEMENT `[x]`는 모든 Task 승인과 `미확인` 해소를 뜻하고, reject는 `/implement-loop`가 아니면 사용자가 판단한다.
- skill은 방법, agent는 컨텍스트를 아끼려고 따로 떼어 맡기는 실행자, command는 산출물 형식과 사용자가 직접 부르는 절차다(`rules/claude-config-authoring.md`).

## 흐름
- **Phased**: `/spec-init → /design-init → /implement-init → implement → verify`
  문서 단계는 slash command, `implement`·`verify`는 자연어로 부르고, 남은 Task는 `/implement-loop`로 이어서 돌릴 수 있다.
  각 문서 단계는 끝나기 전에 doc-reviewer와 main이 검토하고, 작성 단계 결함이면 작성자가 최대 2회 고친다(`rules/feature-docs.md` §작성 후 검토).
  새 프로젝트는 먼저 `/project-init`으로 루트 문서와 마일스톤을 만든다.
- **Per-Request**: `prompt → implement`, `verify`는 사용자가 요청할 때 부르고 feature 문서는 만들지 않는다.
- Phased를 권하는 기준은 `CLAUDE.md` §phase 제어, 지금 어느 쪽인지는 `implement` skill §컨텍스트 로딩이 정하고, `analyze`·`explain`은 어디서든 부른다.

## 구조
| 경로 | 내용 |
|---|---|
| `CLAUDE.md` | 늘 지키는 규칙 |
| `agents/analyzer.md` | 독립 분석, `design.md`·`implement.md` 작성 |
| `agents/implementer.md` | Phased 구현(체크박스는 main이 바꾼다) |
| `agents/verifier.md` | verify 판정만 |
| `agents/doc-reviewer.md` | feature 문서 작성·직접 수정 직후 대화 맥락 없이 검토 |
| `commands/project-init.md` | 루트 `README.md`·`ROADMAP.md`·`docs/product.md`·`docs/design.md` 생성 |
| `commands/spec-init.md` · `design-init.md` · `implement-init.md` | feature 문서 생성 |
| `commands/implement-loop.md` | 남은 Task 반복 실행 |
| `commands/config-review.md` | 전역 설정 점검 |
| `commands/cross-analyze.md` | N개 agent 교차검증 분석 |
| `commands/context-save.md` · `context-restore.md` | `CONTEXT.md` 저장·복원 |
| `skills/analyze` · `explain` | 원인 분석·선택지 비교 / 동작 설명 |
| `skills/implement` · `verify` | 구현 / 판정과 판정 뒤 기록 |
| `skills/commit-push` | 스테이징·커밋·푸시 |
| `rules/` | `paths`에 맞는 파일에 Read·Write·Edit를 쓰면 로드되고, 쓰기 전에는 `CLAUDE.md` §범위에 따라 직접 읽는 언어별·문서별 기준 |
| `tools/measure/` | `config-review` 적용 전후 판을 Docker 컨테이너에서 돌리는 측정 도구(토큰은 §기계별 설정) |

## 운영 메모
- `project-init`·`implement-loop`·`config-review`·`cross-analyze`는 `disable-model-invocation: true`라 사용자가 직접 부를 때만 돈다.
- `context-restore`·`cross-analyze`·`config-review`는 `disallowed-tools`로 쓰기 도구를 막지만 Bash와 subagent에는 걸리지 않으므로 본문에도 적는다.
- `rules/`는 작업 디렉토리 안 파일에만 걸리고, `paths` 외 필드는 무시되어 `paths` 대신 `globs`를 쓰면 항상 로드된다(공식 문서 memory §Rule frontmatter reference).
- `.gitignore`는 허용 목록 방식이며 `features/`, 세션 데이터, credential, 기계마다 다른 `settings.json`은 추적하지 않는다.
- 외부 시스템 호출 범위는 각 프로젝트 `CLAUDE.md`의 `## 검증 환경`에 허용 대상과 읽기·쓰기 범위로 적고, 그 밖의 운영 데이터 조회·쓰기·비용이 생기는 호출은 먼저 묻는다(`CLAUDE.md` §범위).
- verify가 판정에 쓴 응답 원본은 main checkout 루트의 `.evidence/`에 남기고 `.git/info/exclude`로 커밋에서 빼며, 자동으로 지워지지 않는다.
- 응답 길이는 output style `Concise`가 맡는다.

## 기계별 설정
`settings.json`과 토큰은 추적하지 않으므로, 새 기계에서 아래를 한 번 한다.
- `settings.json`에 `"outputStyle": "Concise"`를 둔다.
- `settings.json`에 `"attribution": {"commit": ""}`를 둔다. 이 설정이 있으면 하네스가 커밋 메시지에 `Co-Authored-By` 줄을 넣으라고 지시하지 않는다(`commit-push` §메시지 템플릿).
- 모든 세션에 걸 hook이 있으면 `settings.json`에 등록한다(`rules/claude-config-authoring.md`).
- `config-review` 측정을 돌릴 기계는 `claude setup-token`으로 받은 토큰을 `~/.config/claude/review-token`에 저장한다.
