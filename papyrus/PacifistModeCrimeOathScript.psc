Scriptname PacifistModeCrimeOathScript extends PacifistModeOathScript
{The Oath to Commit No Crime. Attach to PacifistModeCrimeQuest.

Theft, horse theft, lockpicking, pickpocketing, assault and murder break it.
Each has a counter of its own, so while the oath holds none has been committed
and any bounty or jail mark on the record is false: a frame-up, a scripted
arrest, or a trespass. Those marks, and trespasses, are taken back to 0.

What the player owes a hold is left alone. The game lowers those numbers itself
when a bounty is paid or dropped.}

Message Property ForgivenMsg Auto
{Corner note (not a message box) shown when marks were taken back. Optional.}

Bool MarksSeen = False  ; the last check found false marks and left them
Bool Forgiving = False  ; TakeBackMarks is running

String Function OathName()
	Return "Oath to Commit No Crime"
EndFunction

; ---------------------------------------------------------------------------
; What breaks the oath. DeedMsgs must be in this order.
; ---------------------------------------------------------------------------

Int Function DeedCount()
	Return 7
EndFunction

String Function DeedStat(Int aiIndex)
	If aiIndex == 0
		Return "Murders"
	ElseIf aiIndex == 1
		Return "Assaults"
	ElseIf aiIndex == 2
		Return "Horses Stolen"
	ElseIf aiIndex == 3
		Return "Pockets Picked"
	ElseIf aiIndex == 4
		Return "Items Pickpocketed"
	ElseIf aiIndex == 5
		Return "Items Stolen"
	EndIf
	Return "Locks Picked"
EndFunction

; ---------------------------------------------------------------------------
; What is taken back while the oath holds
; ---------------------------------------------------------------------------

Int Function MarkCount()
	Return 7
EndFunction

String Function MarkStat(Int aiIndex)
	If aiIndex == 0
		Return "Trespasses"
	ElseIf aiIndex == 1
		Return "Total Lifetime Bounty"
	ElseIf aiIndex == 2
		Return "Largest Bounty"
	ElseIf aiIndex == 3
		Return "Times Jailed"
	ElseIf aiIndex == 4
		Return "Days Jailed"
	ElseIf aiIndex == 5
		Return "Fines Paid"
	EndIf
	Return "Jail Escapes"
EndFunction

Bool Function HasMarks()
	Int i = 0
	While i < MarkCount()
		If Game.QueryStat(MarkStat(i)) != 0
			Return True
		EndIf
		i += 1
	EndWhile
	Return False
EndFunction

; A real crime can raise a bounty a moment before its own counter. So marks are
; taken back only if they are still there one check later, after the deeds have
; been read again and found clean.
Function OnCleanCheck()
	If !HasMarks()
		MarksSeen = False
	ElseIf MarksSeen
		TakeBackMarks()
	Else
		MarksSeen = True
	EndIf
EndFunction

Function TakeBackMarks()
	If Forgiving
		Return
	EndIf
	Forgiving = True
	MarksSeen = False

	String taken = ""
	Int i = 0
	While i < MarkCount() && IsOathHeld()
		; Always by exactly what is there, so the result is 0.
		Int mark = Game.QueryStat(MarkStat(i))
		If mark != 0
			Game.IncrementStat(MarkStat(i), -mark)
			taken += " " + MarkStat(i) + " " + mark + ";"
		EndIf
		i += 1
	EndWhile
	Forgiving = False

	If taken != ""
		Debug.Trace("PacifistMode: " + OathName() + ": taken back" + taken)
		If ForgivenMsg
			ForgivenMsg.Show()
		EndIf
	EndIf
EndFunction

Function OnForsaking()
	; Marks made under the oath do not outlive it.
	TakeBackMarks()
EndFunction

Function OnLoaded()
	Forgiving = False
	MarksSeen = False
EndFunction

; ---------------------------------------------------------------------------
; Swearing
; ---------------------------------------------------------------------------

; The whole Crime page must read 0, and nothing may be owed to any hold.
Bool Function IsRecordClean()
	Return FindDeed() < 0 && !HasMarks() && !OwesBounty()
EndFunction

Bool Function OwesBounty()
	If Game.QueryStat("Eastmarch Bounty") > 0 || Game.QueryStat("Falkreath Bounty") > 0
		Return True
	ElseIf Game.QueryStat("Haafingar Bounty") > 0 || Game.QueryStat("Hjaalmarch Bounty") > 0
		Return True
	ElseIf Game.QueryStat("The Pale Bounty") > 0 || Game.QueryStat("The Reach Bounty") > 0
		Return True
	ElseIf Game.QueryStat("The Rift Bounty") > 0 || Game.QueryStat("Tribal Orcs Bounty") > 0
		Return True
	EndIf
	Return Game.QueryStat("Whiterun Bounty") > 0 || Game.QueryStat("Winterhold Bounty") > 0
EndFunction
