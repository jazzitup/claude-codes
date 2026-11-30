---
name: qm2027-mail-rules
description: >-
  QM2027 Indico 메일("[Indico] QM2027 — Abstract #N Accepted for a Parallel Talk / Accepted for a Poster Presentation /
  Invitation to a Poster Presentation / Request for a Joint Presentation", "Information for oral presentation speakers")과 그 답장을 Gmail 라벨
  "indico QM2027 acceptance mails"로 모은다. Gmail 서버 필터는 이미 있지만, poster 메일처럼 CERN(Exchange) 주소로만
  오는 메일은 Gmail 필터가 못 잡으므로 Mail.app 규칙을 만들고 받은편지함에 쌓인 것을 지금 바로 옮긴다.
  컴퓨터마다 Mail.app 규칙이 따로라서 새 컴퓨터에서 한 번 실행해야 한다. 'QM2027 메일 rule 적용해', '필터 다시 적용해',
  'indico 메일 폴더로 옮겨', '이 컴퓨터에도 QM2027 메일 규칙 걸어' 요청 시 사용.
user-invocable: true
---

# QM2027 Indico 메일 → Gmail 라벨 정리

## 배경 (2026-11-25~12-01 설정)
- 목적지: Gmail(개인 gmail 계정)의 라벨 **`indico QM2027 acceptance mails`**. 이 라벨 하나에 모두 모은다.
- **Gmail 서버 필터**(설정 > 필터, 이미 등록됨, 컴퓨터와 무관): 제목이 아래 중 하나면 받은편지함 건너뛰기 + 위 라벨.
  - `subject:("Accepted for a Parallel Talk") QM2027`
  - `subject:("Request for a Joint Presentation") QM2027`
  - `subject:("Accepted for a Poster Presentation") QM2027`
  - `subject:("Invitation to a Poster Presentation") QM2027` (2026-12-01 추가)
  - `subject:("Information for oral presentation speakers")`
- **문제**: Indico가 poster acceptance 등을 CERN 주소(CC)로만 보내는 경우가 있어 Gmail에 아예 안 온다.
  이 메일은 CERN Exchange 받은편지함(Mail.app)에만 있으므로 Gmail 필터가 적용되지 않는다.
- 2026-12-01: "Abstract #N: Invitation to a Poster Presentation" 메일이 CERN 받은편지함에 1,374통 쌓였다. 문구가 달라서 규칙에 안 걸렸기 때문에 `pats`에 추가했다. 같은 날 Gmail 서버 필터에도 추가했다. 이 메일은 사무국 경유로 Gmail에도 온다.
- **해결**: Mail.app 규칙 **`QM2027 indico mails`**를 만든다. `pats`의 제목 문구 중 하나를 포함하면 Gmail 라벨 메일함으로 이동한다.
  Mail.app은 Gmail 라벨을 IMAP 메일함으로 보여 주므로, 거기로 옮기면 Gmail에서 그 라벨이 붙는다.
  Mail.app 규칙은 **그 컴퓨터에서 Mail.app이 켜져 있을 때만** 동작하고 컴퓨터 간에 동기화되지 않는다.

## 실행
```bash
osascript ~/.claude/skills/qm2027-mail-rules/apply_rules.applescript
```
스크립트가 하는 일:
1. 모든 계정에서 `indico QM2027 acceptance mails` 메일함(= Gmail 라벨)을 찾는다. 없으면 ERROR를 내고 멈춘다.
   이 경우 Mail.app의 Gmail 계정 동기화를 확인한다.
2. 규칙 `QM2027 indico mails`를 매번 지우고 새로 만들어 켠다(조건: 제목이 `pats` 문구 중 하나 포함, 동작: 라벨로 이동). 문구 목록이 바뀌어도 반영된다.
3. 모든 계정의 `INBOX`/`Inbox`에서 해당 메일을 지금 바로 옮긴다.
   "Information for oral presentation speakers"를 뺀 나머지 3개는 제목에 `QM2027`이 있을 때만 옮긴다. 답장(Re:)도 제목이 유지되면 포함된다.
4. 계정·문구별로 옮긴 개수와 라벨 메일 수의 변화를 출력한다.

- 수천 통을 옮기면 AppleEvent가 시간 초과된다. 스크립트는 `with timeout of 3000 seconds`로 감싸 두었다. Mail.app이 동기화 중(CPU 100%)이면 더 느리다.

## 확인
- Gmail MCP로 `in:inbox subject:"Poster Presentation" QM2027`처럼 검색해서 0건인지 본다.
  Gmail 검색 색인은 몇 분 늦을 수 있다.
- 옮긴 개수와 라벨 메일 수 증가가 다를 수 있다. 같은 메일이 Gmail과 CERN 두 곳에 있던 경우다.

## 주의
- 메일을 지우지 않는다. 옮기기만 한다.
- 새 Indico 메일 종류(예: "Accepted for a Flash Talk")가 생기면 두 곳에 문구를 추가한다.
  - 이 파일과 스크립트의 `pats`
  - Gmail 서버 필터(Chrome으로 Gmail 설정 > 필터. 체크박스는 JS로 클릭해야 대화상자가 안 닫힘)
- 이미 만든 규칙에 조건을 더하려면 Mail.app 설정 > 규칙에서 지우고 스크립트를 다시 돌린다.
- 작업 후 QM2027 폴더의 `QM2027_work_log.md`에 기록한다.
- 공개 저장소이므로 메일 주소·본문을 이 파일에 적지 않는다.
