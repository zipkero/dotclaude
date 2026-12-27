---
name: commit-push
description: >-
  Stage, commit, and optionally push the current work with the user's commit message template. Use whenever the user asks to stage, commit, or push
  (e.g. "스테이징/커밋/푸시", "커밋해", "커밋 메시지 추천"), including when the request is mixed into another instruction.
argument-hint: "[제목만]"
---

## 절차
1. `$ARGUMENTS`가 "제목만"이거나 사용자가 메시지 추천만 요청했으면 커밋하지 않고 제목 후보만 낸다.
2. 현재 브랜치와 `git status`를 확인한다.
   사용자가 지정한 브랜치(예: "메인에")와 현재 브랜치가 다르면 멈추고 묻는다.
3. 이번 작업 파일만 스테이징하고, feature 작업인데 `~/.claude/skills/verification/SKILL.md` §feature 커밋의 조건이 덜 찼으면 남은 것을 알리고 그대로 커밋할지 묻는다.
   `CONTEXT.md`는 git이 이미 추적하는 파일일 때만 스테이징한다.
4. §메시지 템플릿으로 커밋한다.
5. 사용자가 푸시까지 요청했으면 현재 브랜치의 upstream으로 푸시한다.

## 메시지 템플릿
```
<제목: 달라지는 동작을 짧은 명사형으로 요약>
```
- 본문은 `~/.claude` 커밋과 feature 마무리 커밋에만 쓴다.
- 본문은 제목 뒤 빈 줄 다음에, diff만 봐서는 알 수 없는 이유·제약·버린 대안을 한 줄에 한 문장씩 쓰고, 바꾼 내용을 다시 설명하지 않는다.
- `Co-Authored-By` 줄은 넣지 않는다.

## 보고
커밋 SHA와 제목, 푸시 여부와 대상 브랜치, 스테이징하지 않은 변경 파일을 적는다.
