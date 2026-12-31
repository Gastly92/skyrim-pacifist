Scriptname PacifistModeSpeechOathScript extends PacifistModeOathScript
{The Oath to Bend No Will. Attach to PacifistModeSpeechQuest.

Persuading, bribing and intimidating break it. The game counts each of them only
when it succeeds, so a failed attempt does not. The oath has no power of its own
beyond the one that swears it, and takes nothing back.}

String Function OathName()
	Return "Oath to Bend No Will"
EndFunction

; ---------------------------------------------------------------------------
; What breaks the oath. DeedMsgs must be in this order.
; ---------------------------------------------------------------------------

Int Function DeedCount()
	Return 3
EndFunction

String Function DeedStat(Int aiIndex)
	If aiIndex == 0
		Return "Persuasions"
	ElseIf aiIndex == 1
		Return "Bribes"
	EndIf
	Return "Intimidations"
EndFunction
