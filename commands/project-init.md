---
description: >-
  Create the initial project documents for a project that has none — README.md, ROADMAP.md, docs/product.md,
  docs/design.md, docs/GLOSSARY.md — defining the target outcome, service completion criteria, and milestones
argument-hint: "[프로젝트명 또는 한 줄 설명]"
disable-model-invocation: true
---

프로젝트 이름 또는 한 줄 설명: $ARGUMENTS

## 대상 프로젝트 루트
- 사용자가 알려 준 경로를 쓴다.
- 없으면 작업 디렉토리에서 가장 가까운 `CLAUDE.md`(`~/.claude/CLAUDE.md` 제외), VCS 루트, manifest 순서로 찾고, 셋 다 없으면 사용자에게 묻는다.

## 산출 경로
- 루트의 `README.md`, `ROADMAP.md`, `docs/product.md`, `docs/design.md`, `docs/GLOSSARY.md`를 만들고(정한 용어가 없으면 `docs/GLOSSARY.md`는 제목만 쓰고, `CLAUDE.md` 연결은 `~/.claude/rules/project-docs.md`를 따른다), 하나라도 이미 있으면 아무것도 쓰지 않고 알린다.

## 작성 규칙
- 사실(기술, 명령어, 현재 동작)은 확인한 파일이나 실행 결과로만 적고, 채울 정보가 없는 양식 칸은 뺀다.
- 사용자가 준 기존 문서(기획서·스펙 등)가 있으면 그 내용을 위 문서 중 맞는 곳에 옮긴다.
- 작업 후보는 마일스톤에서 할 일을 이름만 적고, 체크박스·작업 순서·개별 작업의 완료 조건은 넣지 않는다.
- `docs/product.md`에는 사용자 관점(대상 사용자, 핵심 흐름, 기능별 동작, 정책)의 확정된 내용만 담는다.
- `docs/design.md`에는 `~/.claude/rules/project-docs.md`가 정한 기술 결정 중 확정된 것만 담는다.
- 아직 정하지 않았고 결과를 바꿀 쟁점은 `ROADMAP.md` §미결정 사항에 둔다.

## README.md 구조
```markdown
# <프로젝트명>

## 개요
<한 줄 설명, 해결하려는 문제와 대상 사용자>

## 현재 상태

## 사용 방법

## 검증 명령
- `<명령>` — <확인하는 것(build·typecheck·lint·test 중 해당하는 것)>

## 문서
- [ROADMAP.md](./ROADMAP.md)
- [docs/product.md](./docs/product.md)
- [docs/design.md](./docs/design.md)
- [docs/GLOSSARY.md](./docs/GLOSSARY.md)
```

## ROADMAP.md 구조
```markdown
# <프로젝트명> 로드맵

## 최종 결과물
- 대상 사용자:
- 핵심 사용자 가치:
- 완성 상태:

## 서비스 완료 기준
1. <밖에서 확인할 수 있는 완료 조건>

## 마일스톤

### M1. <이 단계에서 완성되는 결과>
- 의존 관계:
- 전환 기준:
- 작업 후보: <이름>

## 보류·제외 범위
<이유와 다시 검토할 조건>

## 미결정 사항
| 항목 | 정할 내용 | 선택지·근거 | 정할 시점 |
|---|---|---|---|
| <쟁점> | <무엇을 정해야 하는지> | <후보와 각각 달라지는 결과> | <M<n> 전, 공개 배포 전 등> |
```

완료하면 프로젝트 루트와 근거, 만든 파일, 정보가 없어 뺀 양식 칸, 기존 문서에서 옮기지 않은 내용과 그 이유를 알린다.
