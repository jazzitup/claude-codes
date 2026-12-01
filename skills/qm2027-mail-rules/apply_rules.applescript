-- QM2027 Indico 메일 정리 규칙 적용 (Mail.app)
-- 1) Gmail 라벨 "indico QM2027 acceptance mails"가 있는 계정을 찾는다 (IMAP 메일함으로 보임)
-- 2) Mail.app 규칙 "QM2027 indico mails"가 없으면 만든다 (제목 조건 4개 중 하나 → 그 Gmail 라벨로 이동)
-- 3) 모든 계정의 받은편지함에서 해당 메일을 지금 바로 그 라벨로 옮긴다
-- 실행: osascript apply_rules.applescript   (결과 한 줄 요약을 돌려준다)

property labelName : "indico QM2027 acceptance mails"
property pats : {"Accepted for a Poster Presentation", "Invitation to a Poster Presentation", "Accepted for a Parallel Talk", "Request for a Joint Presentation", "Information for oral presentation speakers"}
property ruleName : "QM2027 indico mails"

with timeout of 3000 seconds
tell application "Mail"
	set dest to missing value
	repeat with a in accounts
		try
			if exists mailbox labelName of a then
				set dest to mailbox labelName of a
				exit repeat
			end if
		end try
	end repeat
	if dest is missing value then return "ERROR: Gmail 라벨 '" & labelName & "'을 Mail.app에서 찾지 못함 (Gmail 계정 IMAP 동기화 확인)"
	set out to "dest=" & (name of account of dest) & "/" & labelName & linefeed

	-- 규칙 만들기 (조건: 제목이 4개 중 하나를 포함 = any condition)
	-- 문구 목록이 바뀌었을 수 있으므로 규칙을 항상 새로 만든다
	if exists rule ruleName then delete rule ruleName
	if true then -- (re)create
		set r to make new rule at end of rules with properties {name:ruleName, all conditions must be met:false, should move message:true, move message:dest, stop evaluating rules:true}
		tell r
			repeat with p in pats
				make new rule condition at end of rule conditions with properties {rule type:subject header, qualifier:does contain value, expression:(p as string)}
			end repeat
		end tell
		set out to out & "rule created" & linefeed
	end if
	set enabled of rule ruleName to true

	-- 지금 받은편지함에 있는 것 옮기기
	set n0 to count of messages of dest
	repeat with a in accounts
		set ibs to {}
		repeat with bn in {"INBOX", "Inbox"}
			try
				if exists mailbox (bn as string) of a then set end of ibs to mailbox (bn as string) of a
			end try
		end repeat
		repeat with ib in ibs
			repeat with p in pats
				set ms to (messages of ib whose subject contains (p as string))
				set k to 0
				repeat with m in ms
					-- 규칙·Gmail 필터가 먼저 옮긴 메일은 사라져 있을 수 있으므로 오류는 건너뛴다
					try
						set s to subject of m
						if s contains "QM2027" or (p as string) is "Information for oral presentation speakers" then
							move m to dest
							set k to k + 1
						end if
					end try
				end repeat
				if k > 0 then set out to out & (name of a) & " / " & p & ": " & k & linefeed
			end repeat
		end repeat
	end repeat
	delay 10
	return out & "label count " & n0 & " -> " & (count of messages of dest)
end tell
end timeout
