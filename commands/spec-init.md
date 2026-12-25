---
description: Create spec.md (requirements + completion criteria) under features/[feature-dir]/
argument-hint: "<feature-name | feature-dir>"
---

Feature name: $ARGUMENTS

main이 `features/<feature-dir>/spec.md`를 쓴다.
`features/`는 프로젝트 루트(`~/.claude/commands/project-init.md` §대상 프로젝트 루트) 바로 아래이고, 폴더 이름은 `<yyyyMMdd>-<nnn>-<feature-name>`이며, 이미 있는 feature면 그 폴더를 쓴다.

## 지킬 것
- 문서에 확정으로 적혔거나 사용자가 확정한 것만 요구사항으로 쓰고, 정해지지 않은 것은 묻는다.
- 이 문서만 읽어도 알 수 있게, 다른 문서에 있는 관련 동작·제약을 옮겨 적는다.
- 구현 방법은 사용자가 확정한 것만 §3 제약에 쓴다.
- §5에는 목표를 이뤘는지 판정하는 조건만 두고, 바뀌면 안 되는 기존 동작은 §3에 둔다.

## 구조
```markdown
# <feature-name> 명세

## 1. 범위
<다루는 영역, 조사를 시작할 파일과 참고 문서>

## 2. 목표
<왜 필요하고 사용자에게 어떤 결과를 주는지>

## 3. 제약
<꼭 지켜야 하는 것, 금지 사항, 사용자가 지정한 검증 방법>

## 4. 제외 범위

## 5. 완료 조건
1. <조건에서 밖에서 확인할 수 있는 동작>
```
