---
paths:
  - "**/*.go"
---

# Go 작업 기준

## 주석
- doc comment를 쓸 때는 한국어로도 식별자 이름으로 시작해 조사를 붙이고(`// Role은 …`, `// Package llm은 …`), 프로젝트 lint가 이름 뒤 공백을 검사하면 띄운다(`// Role 은 …`).
- struct 필드, `const`·`var` 블록 안 개별 항목, 지역 선언의 주석은 이름으로 시작하지 않아도 된다.

## 동시성
- goroutine을 추가하거나 고칠 때는 언제 끝나는지, 취소는 어떻게 되는지, channel은 누가 닫는지 확인한다.
- `context.Context`가 이미 전달되는 경로에서는 취소와 timeout 전달을 끊지 않는다.
