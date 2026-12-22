---
description: >-
  Run N (3-5, default 3) independent agents on the same question and cross-verify their reports into a read-only consensus summary.
argument-hint: "[N(3~5)] <질문>"
disable-model-invocation: true
disallowed-tools: Write, Edit, NotebookEdit, AskUserQuestion
---

Scope: $ARGUMENTS

## 역할
- 한 질문을 N개 agent가 같은 프롬프트로 따로 분석하고, main이 교차검증해 하나의 결론으로 합친다.
- main은 Bash로도 작업 트리 파일(git이 무시하는 파일 제외)을 고치지 않는다.

## 절차
1. 맨 앞이 정수면 N(3~5, 범위 밖이면 가까운 값으로 맞추고 알린다), 없으면 N=3이고, 대상이 비어 있으면 대화의 최근 미해결 질문을 잡아 알린다.
2. 질문, 꼭 답할 하위 질문, 핵심 파일 절대경로와 아래 규칙을 담은 프롬프트 하나로 `general-purpose` subagent N개를 띄운다.
   - 사용자의 목적과 이미 정한 결정을 적고, 이미 정한 결정과 충돌하는 사실은 결함이 아니라 사용자 결정 사항으로 적게 한다.
   - 주장마다 직접 읽은 `file:line`이나 직접 돌린 명령·조회와 그 결과를 붙인다.
   - Bash로도 작업 트리 파일(git이 무시하는 파일 제외)과 데이터를 바꾸지 않는다.
   - 결론을 먼저 쓰고, 확인한 사실과 추정을 나누며, 추정에는 확인할 방법을 붙인다.
   - 질문의 답이나 다음 행동을 바꾸지 않는 지적은 쓰지 않는다.
3. 결과가 모이면, 질문의 답이나 다음 행동을 바꾸는 주장은 몇 agent가 합의했든 main이 파일을 직접 열거나 명령을 돌려 확인한다.

## 출력 구조
````markdown
# <대상> — N개 agent 교차검증

## 결론
- 질문에 대한 답과, 고칠 것·사용자가 정할 것의 건수.

## 고칠 것
- 영향이 큰 순서로 번호를 붙이고, 항목마다 상황 → 지금 규칙·코드(`file:line`) → 그대로 두면 생기는 결과 → 고칠 방향을 쓰며, 끝에 `M/N` 합의와 main이 확인한 파일이나 명령을 붙인다.

## 사용자가 정할 것
- 사용자가 정할 항목(이미 정한 결정과 충돌하는 사실 포함)마다 확인한 사실, 선택지마다 달라지는 결과, 선택지(권장 표시)를 쓴다.

## 확인이 더 필요한 것
- 확정하지 못한 추정과, 확정하는 방법.

## 교차검증 메모
- agent 사이에 의견이 갈려 위 항목의 결론을 바꾼 곳과, 그렇게 판정한 근거.
````
