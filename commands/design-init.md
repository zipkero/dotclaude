---
description: Create design.md (design decisions) under features/[feature-dir]/ from spec.md, when the feature has decisions that are expensive to change later, such as module boundaries, storage formats, or external contracts
argument-hint: "<feature-dir>"
---

Feature directory: $ARGUMENTS

analyzer agent가 spec.md와 코드를 읽고 `features/<feature-dir>/design.md`를 쓴다.

## 지킬 것
- 요구사항을 더하거나 약하게 바꾸지 않는다.
- spec.md에 모순이 있거나, 외부 계약·사용자가 보는 동작을 spec.md로 정할 수 없으면 쓰지 않고 main에 돌려주며, main이 사용자에게 묻는다.
- 나중에 바꾸기 비싼 결정은 기존 구조를 그대로 쓰는 안과 비교한다.
- Task 목록과 세부 코딩은 쓰지 않는다.

## 구조
```markdown
# <feature-name> 설계

## 1. 구조
<모듈 경계, 의존 방향, 불변 조건>

## 2. 데이터 흐름
<진입점부터 결과까지, 실패 경로>

## 3. 인터페이스
<외부 계약>

## 4. 영향 범위
<건드리는 기존 모듈, 깨지는 호환성, 갱신할 프로젝트 문서>

## 5. 결정
- <결정>: <채택 | 미정>. <이유와 버린 대안>. <사용자가 정했으면 `사용자 확정`>
```
