---
paths:
  - "**/*.rs"
---

# Rust 작업 기준

## 주석
- 공개 함수에 문서화 주석을 쓸 때는 `Result`를 돌려주면 `# Errors`, panic할 수 있으면 `# Panics`, `unsafe fn`이면 `# Safety` 절에 그 조건을 적는다.
- 다른 코드 항목은 `` [`Name`] `` intra-doc link로 가리킨다.
