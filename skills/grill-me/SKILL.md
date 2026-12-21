---
name: grill-me
description: >-
  Interview the user about a task or work in progress until both agree, turning gaps, problems, and things to remove into questions
  resolved in dependency order, with a recommended answer for each. Does not write files.
disable-model-invocation: true
argument-hint: "[task]"
---

## 역할
- 인터뷰 중에는 Bash로도 작업 트리 파일(git이 무시하는 파일 제외)을 고치지 않는다.

## 인터뷰 방법
- 대상은 `$ARGUMENTS`이고, 비어 있으면 대화에서 다루던 작업으로 정하고, 무엇으로 정했는지 밝힌다.
- 설계 트리의 가지를 모두 따라가며 빈 곳·문제점·없앨 것을 찾아 질문으로 만든다.
- 코드·문서로 답할 수 있는 질문은 사용자에게 묻지 않고 직접 확인해 그 결과를 근거로 쓴다.
- 앞 결정의 답에 따라 질문이나 선택지가 달라지는 결정은 앞 결정이 정해진 뒤에 묻고, 한 번에는 지금 서로 독립인 질문만 묶는다.
- 질문마다 추천 답과 그 근거를 붙인다.
- 사용자 답으로 새 가지가 생기면 그 가지도 따라간다.
- 남은 결정이 없거나 사용자가 그만하자고 하면 인터뷰를 끝낸다.

## 결과
- 끝나면 정한 결정과 각 근거(사용자 답 또는 코드 확인 결과), 고칠 것·없앨 것, 보류한 결정을 대화에 요약하고 파일은 쓰지 않는다.
