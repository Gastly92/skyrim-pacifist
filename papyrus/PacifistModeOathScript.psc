Scriptname PacifistModeOathScript extends Quest Hidden
{The part every Pacifist Mode oath shares. Do not attach this script itself:
attach one that extends it, such as PacifistModeControllerScript (take no
life) or PacifistModeCrimeOathScript (commit no crime), one quest per oath.

An oath names the counters it forbids, its "deeds". It can be sworn only while
all of them read 0. While it holds they are read with Game.QueryStat, and the
first one above 0 breaks the oath: the player is told what they did and dies.
A save in which the oath is already broken never kills when it is loaded. The
oath has simply ended there. Vanilla Papyrus only.

This script never changes a counter and never touches saves.}

; ---------------------------------------------------------------------------
; Properties, filled in the plugin for each oath
; ---------------------------------------------------------------------------

Spell Property OathPower Auto
{Lesser power that opens this oath's menu.}

Message Property SwearMsg Auto
{Box: no oath, clean record. Button 0 = swear, 1 = not now.}

Message Property HoldsMsg Auto
{Box: the oath holds. Button 0 = keep, 1 = forsake.}

Message Property SwornMsg Auto
{Box, one button: the oath has just been sworn.}

Message Property ForsakenMsg Auto
{Box, one button: the oath has just been forsaken.}

Message Property MarkedMsg Auto
{Box, one button: the oath is refused, because the record is not clean.}

Message Property BrokenMsg Auto
{Box, one button: the oath was broken earlier.}

Message Property UnclaimedMsg Auto
{Box, one button: the oath is broken, but the player could not be killed.}

Message[] Property DeedMsgs Auto
{Boxes, one button each: the judgement, one for each deed, in DeedStat order.}

Float Property PollInterval = 1.0 Auto
{Seconds between checks while the oath holds.}

; ---------------------------------------------------------------------------
; States
; ---------------------------------------------------------------------------

Int Property OATH_NONE = 0 AutoReadOnly     ; not sworn, or forsaken
Int Property OATH_HOLDS = 1 AutoReadOnly    ; sworn and unbroken
Int Property OATH_JUDGED = 2 AutoReadOnly   ; broken just now; the judgement is being carried out
Int Property OATH_BROKEN = 3 AutoReadOnly   ; broken, and over

; Script variables are stored in each save, so a save carries the state it had
; when it was written.
Int RunState = 0        ; OATH_NONE
Bool MenuBusy = False   ; the menu function is running
Bool FreshLoad = False  ; a save was loaded and no full check has passed since.
                        ; A deed found now was done before the save was made.

Int Function GetRunState()
	Return RunState
EndFunction

Bool Function IsOathHeld()
	Return RunState == OATH_HOLDS
EndFunction

; ---------------------------------------------------------------------------
; What each oath supplies
; ---------------------------------------------------------------------------

String Function OathName()
	Return "oath"
EndFunction

; How many counters the oath forbids, and their names as Game.QueryStat knows
; them. When one act raises several, the first in this order is the one named.
Int Function DeedCount()
	Return 0
EndFunction

String Function DeedStat(Int aiIndex)
	Return ""
EndFunction

; True when the oath may be sworn.
Bool Function IsRecordClean()
	Return FindDeed() < 0
EndFunction

; Runs after every check that found no deed, while the oath holds.
Function OnCleanCheck()
EndFunction

; Runs when the player forsakes an unbroken oath, before it ends.
Function OnForsaking()
EndFunction

; Runs first on every tick and on every load.
Function OnTick()
EndFunction

Function OnLoaded()
EndFunction

; For an oath whose own script briefly raises a counter. While IsSettling is
; true no check is made, and a reading that spans a change of SettleEpoch is
; taken again.
Bool Function IsSettling()
	Return False
EndFunction

Int Function SettleEpoch()
	Return 0
EndFunction

Function WaitUntilSettled()
EndFunction

; Gives the powers that fit the state and takes away the others.
Function SyncPowers(Bool abAnnounce)
	Actor player = Game.GetPlayer()
	If OathPower && player && !player.HasSpell(OathPower)
		player.AddSpell(OathPower, False)
	EndIf
EndFunction

; ---------------------------------------------------------------------------
; Events
; ---------------------------------------------------------------------------

Event OnInit()
	; May run more than once for a start-game-enabled quest. Safe to repeat.
	SyncPowers(False)
	Reschedule()
EndEvent

Event OnUpdate()
	OnTick()
	CheckDeeds()
	Reschedule()
EndEvent

; Called by PacifistModePlayerAliasScript from OnPlayerLoadGame.
Function HandleGameLoaded()
	; Before anything that can yield.
	MenuBusy = False
	FreshLoad = True
	Bool ended = RunState == OATH_JUDGED
	If ended
		; Saved between the deed and the death. The thread that was carrying
		; out the judgement is in the save too; it stops when it sees this.
		RunState = OATH_BROKEN
	EndIf

	OnLoaded()
	SyncPowers(False)
	If ended
		Debug.Trace("PacifistMode: " + OathName() + ": loaded a save with the oath broken")
		BrokenMsg.Show()
	Else
		CheckDeeds()
	EndIf
	Reschedule()
EndFunction

; The only function that registers or unregisters the update.
Function Reschedule()
	UnregisterForUpdate()
	If RunState == OATH_HOLDS || IsSettling()
		RegisterForSingleUpdate(PollInterval)
	EndIf
EndFunction

; ---------------------------------------------------------------------------
; Menu, opened by the lesser power
; ---------------------------------------------------------------------------

Function OpenMenu()
	If MenuBusy
		Return
	EndIf
	MenuBusy = True
	WaitUntilSettled()

	; May find a deed and carry out the judgement itself.
	CheckDeeds()
	If RunState == OATH_HOLDS
		If HoldsMsg.Show() == 1
			Forsake()
		EndIf
	ElseIf RunState != OATH_JUDGED
		If IsRecordClean()
			If SwearMsg.Show() == 0
				Swear()
			EndIf
		ElseIf RunState == OATH_BROKEN
			BrokenMsg.Show()
		Else
			MarkedMsg.Show()
		EndIf
	EndIf

	MenuBusy = False
EndFunction

Function Swear()
	Bool clean = IsRecordClean()
	; From here to the state change there are no calls into other scripts, so
	; no other thread of this script can run in between.
	If !clean || RunState == OATH_HOLDS || RunState == OATH_JUDGED
		Return
	EndIf
	RunState = OATH_HOLDS
	FreshLoad = False

	Reschedule()
	SyncPowers(True)
	Debug.Trace("PacifistMode: " + OathName() + ": sworn")
	SwornMsg.Show()
EndFunction

Function Forsake()
	; A deed done under the oath is judged before the oath can be dropped.
	WaitUntilSettled()
	CheckDeeds()
	If RunState != OATH_HOLDS
		Return
	EndIf
	OnForsaking()
	If RunState != OATH_HOLDS
		Return
	EndIf
	RunState = OATH_NONE

	Reschedule()
	SyncPowers(False)
	Debug.Trace("PacifistMode: " + OathName() + ": forsaken")
	ForsakenMsg.Show()
EndFunction

; ---------------------------------------------------------------------------
; Detection and judgement
; ---------------------------------------------------------------------------

; Index of the first deed on record, or -1.
Int Function FindDeed()
	Int count = DeedCount()
	Int i = 0
	While i < count
		If Game.QueryStat(DeedStat(i)) > 0
			Return i
		EndIf
		i += 1
	EndWhile
	Return -1
EndFunction

Function CheckDeeds()
	If RunState != OATH_HOLDS || IsSettling()
		Return
	EndIf

	; FindDeed calls into Game, so another thread may run meanwhile. Check the
	; state again, then latch without any outside call.
	Int deed
	Int epoch
	Bool steady = False
	While !steady
		epoch = SettleEpoch()
		deed = FindDeed()
		If RunState != OATH_HOLDS || IsSettling()
			Return
		EndIf
		steady = SettleEpoch() == epoch
	EndWhile

	If deed < 0
		FreshLoad = False
		OnCleanCheck()
		Return
	EndIf

	; Latch first. Every other thread will now see that the oath is over.
	RunState = OATH_JUDGED
	Debug.Trace("PacifistMode: " + OathName() + ": broken, " + DeedStat(deed) + ", on load " + FreshLoad)
	If FreshLoad
		; Done before this save was made. Killing for it here would kill again
		; after every reload of the same save.
		EndBroken(BrokenMsg)
	Else
		Judge(deed)
	EndIf
EndFunction

Function Judge(Int aiDeed)
	Reschedule()
	SyncPowers(False)

	; If a tick stored in a save got here before HandleGameLoaded, this lets
	; that function run first and end the oath without a death.
	Utility.Wait(0.5)
	Actor player = Game.GetPlayer()
	If RunState != OATH_JUDGED || player.IsDead()
		Return
	EndIf

	; Returns when the only button is pressed.
	DeedMsgs[aiDeed].Show()
	Utility.Wait(0.1)

	Bool dead = player.IsDead()
	Bool shielded = IsPlayerProtected(player)
	; Action boundary: no outside calls between this check and the kill.
	If RunState != OATH_JUDGED || dead
		Return
	EndIf
	If !shielded
		player.Kill()
		Debug.Trace("PacifistMode: " + OathName() + ": the player is struck down")
		Utility.Wait(2.0)
		If RunState != OATH_JUDGED || player.IsDead()
			Return
		EndIf
	EndIf
	; The game does not let the player die now. It is not tried again: the
	; oath is over all the same.
	EndBroken(UnclaimedMsg)
EndFunction

Function EndBroken(Message akNotice)
	RunState = OATH_BROKEN
	FreshLoad = False
	Reschedule()
	SyncPowers(False)
	akNotice.Show()
EndFunction

; True while a flag this script can read says the player cannot be killed.
Bool Function IsPlayerProtected(Actor akPlayer)
	ActorBase playerBase = akPlayer.GetActorBase()
	Return akPlayer.IsEssential() || akPlayer.IsGhost() || playerBase.IsEssential() || playerBase.IsInvulnerable()
EndFunction
