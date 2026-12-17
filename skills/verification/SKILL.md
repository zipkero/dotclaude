---
name: verification
description: >-
  Judge whether the most recent implement Task (or a Per-Request change) satisfies its verification criteria, and whether any spec.md §5
  criteria completed by this Task actually hold. Returns approved/rejected with evidence.
---

## 역할
- 판정 중에는 Bash로도 작업 트리 파일(git이 무시하는 파일 제외)을 바꾸거나 커밋하지 않는다.

## 대상과 범위
- Phased mode인지는 `~/.claude/skills/implement/SKILL.md` §컨텍스트 로딩 기준으로 정한다.
- 판정 대상은 사용자나 위임 프롬프트가 짚은 Task, 없으면 직전 `implement`가 작업한 Task다.
- 재검증(reject 뒤 재작업이나 `[x]` Task를 다시 보는 판정)은 직전 문제가 원인까지 고쳐졌는지와 재작업이 바꾼 파일만 보고, 나머지는 직전 판정을 그대로 둔다.
- 재검증에서 넘겨받은 `미확인`·남은 지적 중 아직 남는 것은 이번 출력에 다시 적는다.
- Per-Request는 feature 문서를 읽지 않고, 아래에 나오는 Task 목적·검증 조건·완료 조건을 모두 사용자가 요청한 동작으로 바꿔 읽는다.
- 검증할 변경은 main이 넘긴 변경 범위(커밋 범위나 파일 목록)이고, 넘긴 게 없으면 커밋하지 않은 작업 트리이며, 그 내용은 `git diff`와 `git status`의 추적 안 된 파일로 본다.
- 대상이나 범위가 하나로 정해지지 않으면 판정하지 않고 `- 판정 불가: 대상 | 범위 — <사유>` 한 줄만 낸다.

## 근거
- 직접 읽은 코드, 직접 돌린 명령, `사용자 확인`으로 출처를 밝힌 사용자의 확인 결과만 근거로 쓴다.
- 실행 결과의 수치와 판정 문구는 출력 줄을 그대로 인용하고, 테스트 통과는 확인하려던 테스트의 이름이 나온 출력 줄로 인용한다.
- 판정에 쓰는 외부 호출의 응답은 자르지 않고, 판정 한 번마다 폴더 하나에 저장한다.
  - 폴더: main checkout 루트의 `.evidence/features/<feature 폴더 이름>/task-<nnn>/<yyyyMMdd-HHmmss>/`, Per-Request는 `.evidence/<yyyyMMdd-HHmmss>-<요청 요약>/`
  - main checkout 루트: `git rev-parse --path-format=absolute --git-common-dir`의 상위 디렉토리, git이 아니면 `~/.claude/commands/project-init.md` §대상 프로젝트 루트
- 같은 폴더 `manifest.md`에 요청마다 요청·대상 환경·시각·HEAD와 커밋 안 된 변경 유무, 쓰기를 했으면 바꾸기 전후 상태를 적고, 근거에 그 폴더 경로를 붙인다.
- `.evidence/`가 `git check-ignore`로 무시되지 않으면 처음 저장하기 전에 `.git/info/exclude`에 더한다.
- 프로젝트 검증 명령(출처는 `~/.claude/skills/implement/SKILL.md` §코드와 테스트)의 build·typecheck·lint를 직접 돌린다.
- `sh ~/.claude/tools/diff-suspects.sh [<커밋 범위의 시작 커밋>]`를 돌리고, 나온 줄마다 실패를 가리거나 테스트 입력에서만 다르게 동작하는 변경인지 판단해 근거에 적는다.
- 테스트는 바뀐 코드와 테스트가 닿는 범위만 돌리고, 좁힐 수 없거나 Phased에서 이 Task가 마지막 Task이면 전체를 돌리며, 마지막 Task의 전체 테스트 실패가 이번 변경과 무관한지는 이 feature의 첫 Task를 구현하기 전 커밋에서 가린다.
- 마지막 Task는 이 Task를 `[x]`로 바꾸면 남는 `[ ]` Task가 없거나, 남는 Task가 모두 다른 Task에서 확인한 동작을 다른 OS·실기기에서 수동으로 다시 보는 것뿐인 Task다.
- 이번 변경에서 쓰거나 고친 테스트는 틀리게 바꾸면 Task 목적이나 spec.md 완료 조건·제약이 깨지는 코드 한 곳마다, 그곳만 틀리게 바꾸는 변경이 들어오면 실패하는지 assertion과 대상 코드를 읽어 판단하고, 읽어서 판단할 수 없을 때만 작업 트리 밖 사본에 그 변경을 넣어 돌려 본다.
- 판단 로직(규칙·계산·상태 전이)을 바꾼 변경은 spec.md·design.md·요청이 기대 결과를 정한 입력 중 테스트에 없는 것을 하나 이상 골라 직접 돌려 본다.
- 직접 확인할 수 없는 것은 이 머신의 대안 환경(Docker, 사본 실행, 프로젝트 `CLAUDE.md` §검증 환경이 허용한 호출 등)으로 확인하고, 그래도 볼 수 없는 것(화면 모양, 실기기, 허용 밖 외부 시스템 등)은 `미확인`으로 적는다.
- 검증 조건의 확인 수단을 바꿨으면 `대체: <조건의 수단> → <쓴 수단> — <뜻이 유지되는 근거>`를 적는다.

## 판단 기준
1. 검증 조건과 별개로, Task 목적이 말하는 동작이 실제로 되는가.
2. 검증 조건을 채우는가.
3. spec.md의 완료 조건·제약·제외 범위, design.md의 지켜야 할 결정(Per-Request는 `docs/design.md`의 모듈 경계·의존 방향·외부 계약·불변 조건), 기존 모듈 경계와 의존 방향을 지키는가.
   - "읽는 법" 줄이 있는 문서는 `~/.claude/rules/requirement-language.md`로 읽는다.
   - spec.md의 SHOULD 문장을 따르지 않았는데 직전 `implement`의 접근 이탈에 그 이유가 없으면 `남은 지적`으로 적는다.
   - 직전 `implement`의 접근 이탈마다 원래 방식이 지키던 성질이 유지되는가.
4. Phased에서는 이 Task를 `[x]`로 바꾸면 매핑된 Task가 모두 `[x]`가 되는 `SPEC §5.N`마다, 매핑된 Task들의 변경을 합쳐 그 조건이 성립하는지 본다.
   - `성립` / `불성립`(→ `correctness`) / `미확인` 중 하나로 적는다.
   - 성립하지 않는 문장이 매핑된 Task의 목적·검증 조건 어디에도 없으면 reject하지 않고 `매핑 누락`으로 적는다.
5. Phased에서 마지막 Task이면, 이 feature의 Task들이 바꾸거나 만든 코드와 design.md §4가 건드리는 기존 모듈의 현재 코드 전체에서 design.md의 지켜야 할 결정과 spec.md §3 제약이 지켜지는지, 같은 판정 로직이 여러 Task의 코드에 흩어지지 않았는지 본다.
   - 여기서 찾은 문제는 넘긴 변경 범위 밖이어도 `문제`에 적고, 다른 Task가 만든 것이면 `원인 Task`를 단다.
   - 흩어진 판정이 실제로 들어오는 입력 범위에서 다른 결과를 내면 `correctness`, 같은 결과를 내면 `남은 지적`으로 적는다.

## verifier 위임 기준
- main은 Phased를 verifier agent에 맡기고, Per-Request는 사용자가 독립 검증을 원할 때만 맡긴다.
- 위임 프롬프트에는 아래만 적는다.
  - `<feature-dir>`, 대상 Task나 요청, 변경 범위(재검증이면 직전 `implement`가 보고한 변경 파일)
  - 재검증이면 직전 문제, 남은 지적, `최근 reject` 아래로 옮긴 `미확인`
  - 직전 `implement`의 비고·접근 이탈·실행한 검증
  - `미확인` 항목을 사용자가 직접 확인해 알려 준 결과
  - 사용자가 이번 대화에서 외부 호출 범위나 판정 방법(빌드·테스트·변형 여부, reject 기준)을 바꾼 말의 원문

## 출력 구조
```markdown
1. 판정: `approved` | `rejected`
2. 대상: task-<nnn>: <제목> | <요청 인용>
3. 완료되는 요구사항
   - SPEC §5.<N>: `성립` | `불성립` | `미확인` | `매핑 누락` — <근거>
4. 문제
   - 분류: `correctness` | `design/scope` | `evidence`
   - 수정 소유 단계: `implement` | `implement-init` | `design-init` | `spec-init`
   - 원인 Task: <문제를 만든 변경이 대상 Task가 아닌 다른 Task의 것이면 그 `task-<nnn>` 모두>
   - <문제와 근거>
5. 근거 — <기준마다 관찰한 동작, 돌린 명령과 결과, 변형과 결과, `미확인` 항목과 사람만 볼 수 있는 이유, 대체, 판정 방법 변경>
6. 남은 지적
```
- 3번은 Phased에서만, 4번은 `rejected`일 때만 쓴다.
- 문제와 남은 지적은 찾은 것을 한 번에 모두 적는다.
- 문제마다 같은 원인이 있는 다른 위치와 입력도 함께 적고, 그중 범위 밖 위치는 §판단 기준 5로 본 코드가 아니면 `남은 지적`에 둔다.
- 분류가 `evidence`면 `수정 소유 단계` 대신 `- 해소 조건: <다시 검증하려면 필요한 입력·환경>`을 쓴다.
- 문제가 여럿이면 분류는 `design/scope` > `correctness` > `evidence`, 수정 소유 단계는 가장 앞선 단계 하나를 쓴다.

## reject 분류
- `correctness`: 다음 중 하나다.
  - 실제로 생길 수 있는 입력·상태에서 spec.md §3 제약 중 SHOULD 문장이 아닌 것이나 목적·검증 조건·완료 조건이 깨지고, 그 근거를 적을 수 있다.
  - `확인`이 테스트인 Phased Task에서, Task 목적이나 spec.md 완료 조건·제약을 깨뜨리고 코드를 실행하는 테스트로 잡을 수 있는 한 곳 변경을 넣어도 테스트가 모두 통과한다.
  - 공개 식별자의 주석이 반환값·에러·nil·동시성 같은 계약을 코드와 다르게 말해, 그 식별자를 부르는 코드가 틀리게 동작한다.
  - 이번 변경이, 아직 남아 있는 동작에 대한 검사를 빼거나 그 동작이 틀려도 통과하게 바꿨다.
- `design/scope`: design.md의 지켜야 할 결정이나 기존 모듈 경계를 벗어나거나 요청 범위를 넘어, 구현과 design.md 중 무엇을 고칠지 정해야 한다.
- `evidence`: `미확인`이 아닌데 근거를 모으지 못해 판단하지 못했다.
- 위에 들지 않는 지적(관례 위반, 주석·문서 표현, 생길 근거가 없는 입력 등)은 `남은 지적`에 둔다.

## verify 후처리
main이 하는 일이며, Per-Request는 rejected의 마지막 항목만 따른다.
- approved
  - `매핑 누락`이 있으면 그 문장을 맡는 Task의 참조에 `SPEC §5.N`을 더하고, 맡을 Task가 없으면 `미확인`으로 남긴다.
  - 근거에 `대체`가 있으면 그 Task의 `결과`·`확인`은 고치지 않고 `미확인`으로 남긴다.
  - 체크박스를 `[x]`로 바꾸고, 접근 이탈이 있었으면 접근 필드와 달라진 design.md 기본안 서술을 실제 구현대로 고친다.
  - `진행`·`최근 reject` 줄을 지우고 참조 아래에 `- 승인 근거: <yyyy-MM-dd> — 실행: <명령> → <결과>; 외부: <.evidence 경로> → <인용>; 변형: <변형> → <결과>; 미확인: <사용자가 확인하거나 정해야 하는 항목>; 남은 지적: <verify의 남은 지적과 implement 비고의 범위 밖 발견·테스트를 둘 수 없는 대상>; 통합: <마지막 Task면 §판단 기준 5 결과>; 판정 방법 변경: <사용자 지시 인용>`을 쓰거나 고친다(`실행` 외에는 있을 때만).
  - 모든 Task가 `[x]`이고 implement.md에서 `미확인:`이 검색되지 않으면 README를 `[x] IMPLEMENT`로 바꾸고 작업 히스토리에 `- <yyyy-MM-dd>: IMPLEMENT 완료`를 더하고, 낡은 프로젝트 루트 문서는 갱신 후보로만 알린다.
  - 지운 `진행` 줄에 적혀 있던 파일과 feature 문서를 `commit-push` skill §절차 3·4대로 현재 브랜치의 한 커밋에 싣고(push하지 않는다), 접근 이탈의 이유와 버린 대안은 커밋 본문에 쓴다.
- 사용자 확인
  - `미확인` 항목을 사용자에게 묻되, 매핑 누락은 `~/.claude/commands/implement-init.md` §매핑의 세 선택지로, `대체`는 바꾼 수단을 받아들일지로 묻는다.
  - 답을 받으면 그 항목을 `승인 근거`에서 지우고 답대로 반영한 뒤(확인 결과는 `사용자 확인: <결과>`, 받아들인 `대체`는 `검증 조건 변경`) 위 README 단계를 다시 보고, 고친 feature 문서를 한 커밋에 싣는다.
  - 확인 결과가 기대와 다르거나 `대체`를 받아들이지 않으면 반영하지 않고 그 Task를 대상으로 `verification`을 다시 부른다(재검증).
- rejected
  - 참조 아래에 `- 최근 reject: <분류> — <문제 한 줄, evidence면 해소 조건>`을 쓰거나 고치고 체크박스는 `[ ]`로 둔다.
  - `원인 Task`마다 같은 `최근 reject` 줄을 쓴다.
  - 이미 `[x]`였던 Task(`원인 Task`와 그 Task에 의존하는 뒤쪽 Task 포함)면 `[ ]`로 되돌리고 `승인 근거`를 지우되 그 `미확인`·`남은 지적`은 `최근 reject` 아래로 옮기며, README가 `[x] IMPLEMENT`였으면 되돌리고 히스토리에 적는다.
  - 문제를 사용자에게 전하고, `/implement-loop`가 아니면 다시 구현하지 않고 사용자 판단을 기다린다.
