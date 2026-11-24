---
paths:
  - "**/docs/product.md"
  - "**/docs/design.md"
  - "**/docs/design/*.md"
  - "**/docs/GLOSSARY.md"
---

# 프로젝트 문서 작업 기준

- 한국어로 쓰고, 한 줄에 한 문장을 쓴다.
- `docs/product.md`·`docs/design.md`에는 지금 유효한 것만 적고, 바뀌면 그 자리를 고쳐 쓰며, 이전 내용은 git과 `출처`에 맡긴다.
- `docs/design.md`에는 여러 feature가 함께 지킬 모듈 경계·의존 방향·외부 계약·불변 조건만 두고, 한 feature 안에서 끝나는 결정은 그 feature의 design.md에 둔다.
- 결정은 `결정: <지금 유효한 것>. 이유: <한 줄>. 버린 대안: <옵션 — 이유>. 출처: <features/<feature-dir>/design.md §5 | 사용자 확정 <yyyy-MM-dd>>`로 적는다.
- 아직 구현하지 않은 결정은 앞에 `목표 (ROADMAP M<n>):`를 붙이고, 구현한 Task가 문서를 고칠 때 지운다.
- 한 영역을 작업할 때 다른 영역 내용까지 읽게 될 만큼 길어지면 모듈 경계 단위로 `docs/design/<영역>.md`로 나누고, `docs/design.md`에는 전체 구조와 영역별 한 단락과 링크만 남긴다.
- 나눈 페이지는 `docs/design.md`의 일부로 보고, `docs/design.md`를 읽는 작업은 건드리는 영역의 페이지도 읽는다.
- `docs/GLOSSARY.md`에는 이 프로젝트에서 뜻을 정한 용어만 `- **<용어>**: <정의>. 쓰지 않는 말: <동의어>`로 적는다.
- `docs/GLOSSARY.md`를 처음 만들면 프로젝트 `CLAUDE.md`에 `@docs/GLOSSARY.md`를 더한다.
