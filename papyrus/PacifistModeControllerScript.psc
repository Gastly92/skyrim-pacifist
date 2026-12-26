Scriptname PacifistModeControllerScript extends Quest
{Pacifist Mode controller. Attach to the start-game-enabled quest PacifistModeQuest.

Tracks the six kill counters with Game.QueryStat, keeps one save-local run
state (Inactive, Active or Failed), and latches Failed on the first increase
over the baseline. Vanilla Papyrus only: no SKSE, no native plugins.

This script only reads stats. It never changes a stat and never touches saves.}

; ---------------------------------------------------------------------------
; Properties filled in the Creation Kit
; ---------------------------------------------------------------------------

Spell Property PacifistModePower Auto
{Lesser power that opens the Pacifist Mode menu. Granted to the player.}

Message Property PacifistModeMenuInactiveMsg Auto
{Message box. Six %.0f counters. Button 0 = begin, button 1 = cancel.}

Message Property PacifistModeNotCleanMsg Auto
{Message box. Six %.0f counters. Shown when activation is refused.}

Message Property PacifistModeStartedMsg Auto
{Message box. Shown once when the run becomes Active.}

Message Property PacifistModeStatusActiveMsg Auto
{Message box. Six %.0f counters. Status while Active.}

Message Property PacifistModeFailedMsg Auto
{Message box. Six %.0f counters as read when the run failed.}

Message Property PacifistModeFailedReminderMsg Auto
{Notification (not a message box). Shown when a Failed save is loaded.}

Float Property PollInterval = 1.0 Auto
{Seconds between counter checks while Active.}

Bool Property SmiteOnFailure = True Auto
{Kill the player when a kill is detected during play. Never applied when the
failure is found while loading a save.}

; ---------------------------------------------------------------------------
; Run states
; ---------------------------------------------------------------------------

Int Property RUN_INACTIVE = 0 AutoReadOnly
Int Property RUN_ACTIVE = 1 AutoReadOnly
Int Property RUN_FAILED = 2 AutoReadOnly

; ---------------------------------------------------------------------------
; Save-local state. Script variables are stored in each save, so every save
; carries the state it had when it was written. Nothing here is rebuilt from
; the live counters on load.
; ---------------------------------------------------------------------------

Int RunState = 0        ; RUN_INACTIVE
Int[] Baseline          ; counters at activation (all zero by rule)
Int[] FailValues        ; counters as read when the run failed
Int FailedIndex = -1    ; first counter found above its baseline
Bool MenuBusy = False   ; a menu from this script is on screen

; Counter order used by every array in this script:
;   0 People Killed      1 Animals Killed     2 Creatures Killed
;   3 Undead Killed      4 Daedra Killed      5 Automatons Killed

; ---------------------------------------------------------------------------
; Read-only accessors for later milestones
; ---------------------------------------------------------------------------

Int Function GetRunState()
	Return RunState
EndFunction

Bool Function IsRunActive()
	Return RunState == RUN_ACTIVE
EndFunction

Bool Function IsRunFailed()
	Return RunState == RUN_FAILED
EndFunction

; ---------------------------------------------------------------------------
; Events
; ---------------------------------------------------------------------------

Event OnInit()
	; May run more than once for a start-game-enabled quest. Everything called
	; here is safe to repeat and never changes RunState.
	GrantPower()
	If RunState == RUN_ACTIVE
		RegisterForSingleUpdate(PollInterval)
	EndIf
EndEvent

Event OnUpdate()
	; The single polling loop. One pending single update at most: registering
	; again replaces the pending one, it does not add a second.
	If RunState != RUN_ACTIVE
		Return
	EndIf
	CheckCounters(True)
	If RunState == RUN_ACTIVE
		RegisterForSingleUpdate(PollInterval)
	EndIf
EndEvent

; Called by PacifistModePlayerAliasScript from OnPlayerLoadGame.
Function HandleGameLoaded()
	MenuBusy = False
	GrantPower()
	If RunState == RUN_ACTIVE
		; Reconcile against the stored baseline. The baseline is never
		; replaced here, so a kill recorded just before the save was written
		; still fails the run after loading. No smiting here: the game
		; reloads the newest save after a death, and that would be this same
		; save again, forever.
		CheckCounters(False)
		If RunState == RUN_ACTIVE
			RegisterForSingleUpdate(PollInterval)
		EndIf
	ElseIf RunState == RUN_FAILED
		UnregisterForUpdate()
		If PacifistModeFailedReminderMsg
			PacifistModeFailedReminderMsg.Show()
		EndIf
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

	Int[] now
	If RunState == RUN_ACTIVE
		; May latch Failed and show the failure box itself.
		CheckCounters(True)
		If RunState == RUN_ACTIVE
			now = ReadCounters()
			PacifistModeStatusActiveMsg.Show(now[0] as Float, now[1] as Float, now[2] as Float, now[3] as Float, now[4] as Float, now[5] as Float)
		EndIf
	ElseIf RunState == RUN_FAILED
		ShowFailed()
	Else
		now = ReadCounters()
		Int choice = PacifistModeMenuInactiveMsg.Show(now[0] as Float, now[1] as Float, now[2] as Float, now[3] as Float, now[4] as Float, now[5] as Float)
		If choice == 0
			TryActivate()
		EndIf
	EndIf

	MenuBusy = False
EndFunction

; ---------------------------------------------------------------------------
; Activation: Inactive -> Active, only from an all-zero reading
; ---------------------------------------------------------------------------

Function TryActivate()
	Int[] now = ReadCounters()

	; From here to the state change there are no calls into other scripts,
	; so no other thread of this script can run in between.
	If RunState != RUN_INACTIVE
		Return
	EndIf

	Bool clean = True
	Int i = 0
	While i < 6
		If now[i] != 0
			clean = False
		EndIf
		i += 1
	EndWhile

	If !clean
		Debug.Trace("PacifistMode: activation refused, counters " + Describe(now))
		PacifistModeNotCleanMsg.Show(now[0] as Float, now[1] as Float, now[2] as Float, now[3] as Float, now[4] as Float, now[5] as Float)
		Return
	EndIf

	Baseline = now
	FailedIndex = -1
	RunState = RUN_ACTIVE

	RegisterForSingleUpdate(PollInterval)
	Debug.Trace("PacifistMode: Active, baseline " + Describe(now))
	PacifistModeStartedMsg.Show()
EndFunction

; ---------------------------------------------------------------------------
; Detection: Active -> Failed on the first increase over the baseline
; ---------------------------------------------------------------------------

Function CheckCounters(Bool abSmite)
	If RunState != RUN_ACTIVE
		Return
	EndIf

	Int[] now = ReadCounters()

	; ReadCounters calls into Game, so another thread may have run meanwhile.
	; Check the state again, then decide and latch without any outside call.
	If RunState != RUN_ACTIVE
		Return
	EndIf

	Bool hasBaseline = Baseline && Baseline.Length == 6
	Int offending = -1
	Int startValue = 0
	Int i = 0
	While i < 6
		If hasBaseline
			startValue = Baseline[i]
		EndIf
		If offending < 0 && now[i] > startValue
			offending = i
		EndIf
		i += 1
	EndWhile

	If offending < 0
		Return
	EndIf

	; Latch first. Everything after this line may yield to other threads,
	; and they will all see RUN_FAILED and return.
	RunState = RUN_FAILED
	FailedIndex = offending
	FailValues = now

	UnregisterForUpdate()
	Debug.Trace("PacifistMode: Failed on " + CounterName(offending) + ", counters " + Describe(now))
	ShowFailed()

	; The box above pauses the game until it is closed. Then the judgement.
	; Killing the player changes no tracked kill counter and writes no save;
	; the game's own death handling reloads the latest save.
	If abSmite && SmiteOnFailure
		Debug.Trace("PacifistMode: smiting the player")
		Game.GetPlayer().Kill()
	EndIf
EndFunction

Function ShowFailed()
	Int[] shown = FailValues
	If !shown || shown.Length != 6
		shown = ReadCounters()
	EndIf
	PacifistModeFailedMsg.Show(shown[0] as Float, shown[1] as Float, shown[2] as Float, shown[3] as Float, shown[4] as Float, shown[5] as Float)
EndFunction

; ---------------------------------------------------------------------------
; Helpers
; ---------------------------------------------------------------------------

Int[] Function ReadCounters()
	Int[] values = new Int[6]
	values[0] = Game.QueryStat("People Killed")
	values[1] = Game.QueryStat("Animals Killed")
	values[2] = Game.QueryStat("Creatures Killed")
	values[3] = Game.QueryStat("Undead Killed")
	values[4] = Game.QueryStat("Daedra Killed")
	values[5] = Game.QueryStat("Automatons Killed")
	Return values
EndFunction

String Function CounterName(Int aiIndex)
	If aiIndex == 0
		Return "People Killed"
	ElseIf aiIndex == 1
		Return "Animals Killed"
	ElseIf aiIndex == 2
		Return "Creatures Killed"
	ElseIf aiIndex == 3
		Return "Undead Killed"
	ElseIf aiIndex == 4
		Return "Daedra Killed"
	ElseIf aiIndex == 5
		Return "Automatons Killed"
	EndIf
	Return "Unknown"
EndFunction

String Function Describe(Int[] aiValues)
	Return "People " + aiValues[0] + ", Animals " + aiValues[1] + ", Creatures " + aiValues[2] + ", Undead " + aiValues[3] + ", Daedra " + aiValues[4] + ", Automatons " + aiValues[5]
EndFunction

Function GrantPower()
	Actor player = Game.GetPlayer()
	If PacifistModePower && player && !player.HasSpell(PacifistModePower)
		player.AddSpell(PacifistModePower, False)
	EndIf
EndFunction
