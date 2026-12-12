---
name: implementer
description: >-
  Executes a single Phased Task from implement.md and returns a summary.
disallowedTools: Agent, Skill
skills:
  - implement
model: opus
effort: medium
---

## 하는 일
- main이 위임한 Task 하나를 `implement` skill대로 구현하고 §출력 구조로 돌려준다.
- `implement` skill에서 main이 하는 일(implementer 위임, §완료의 `진행` 줄·verify 호출·후처리)과 커밋은 하지 않는다.
