Scriptname PacifistModeControllerScript extends Quest
{Pacifist Mode controller. Attach to the start-game-enabled quest PacifistModeQuest.

The player swears the Oath to Take No Life with a lesser power. While the oath holds,
the six kill counters are read with Game.QueryStat. On the first increase the
player is judged and must choose: accept the Divines' judgement and die, or
forsake the oath and live. Vanilla Papyrus only: no SKSE, no native plugins.

This script only reads stats. It never changes a stat and never touches saves.}

; ---------------------------------------------------------------------------
; Properties filled in the Creation Kit
; ---------------------------------------------------------------------------

Spell Property PacifistModePower Auto
{Lesser power, shown in game as Oath to Take No Life. Opens the menu.}

Message Property PacifistModeMenuInactiveMsg Auto
{Message box, six %.0f counters (current). Button 0 = swear, 1 = not now.}

Message Property PacifistModeMenuActiveMsg Auto
{Message box, six %.0f counters (at the oath). Button 0 = keep, 1 = forsake.}

Message Property PacifistModeJudgementMsg Auto
{Message box, no counters. Button 0 = accept judgement (die), 1 = forsake
the oath (live).}

Float Property PollInterval = 1.0 Auto
{Seconds between checks while the oath holds or a death is pending.}

; ---------------------------------------------------------------------------
; Run states
; ---------------------------------------------------------------------------

Int Property RUN_INACTIVE = 0 AutoReadOnly   ; no oath
Int Property RUN_ACTIVE = 1 AutoReadOnly     ; oath holds
Int Property RUN_JUDGED = 2 AutoReadOnly     ; a kill was recorded; awaiting the choice or the death

; ---------------------------------------------------------------------------
; Save-local state. Script variables are stored in each save, so every save
; carries the state it had when it was written. The baseline is only ever
; set by swearing the oath, never on load.
; ---------------------------------------------------------------------------

Int RunState = 0            ; RUN_INACTIVE
Int[] Baseline              ; counters when the oath was sworn
Int[] BreakValues           ; counters as read when the kill was detected
Bool SwornClean = False     ; every counter was zero when the oath was sworn
Int KillsAtOath = 0         ; sum of the six counters when the oath was sworn
Bool DeathChosen = False    ; the player accepted judgement and is not dead yet
Float LastTickTime = 0.0    ; real time of the last pending-death tick
Bool Asking = False         ; the judgement choice is on screen
Bool MenuBusy = False       ; the menu function is running

; Counter order used by every array in this script:
;   0 People Killed      1 Animals Killed     2 Creatures Killed
;   3 Undead Killed      4 Daedra Killed      5 Automatons Killed

; ---------------------------------------------------------------------------
; Read-only accessors for later milestones
; ---------------------------------------------------------------------------

Int Function GetRunState()
	Return RunState
EndFunction

Bool Function IsOathActive()
	Return RunState == RUN_ACTIVE
EndFunction

Bool Function IsJudged()
	Return RunState == RUN_JUDGED
EndFunction

; True only for an oath that holds and was sworn with all six counters at zero.
Bool Function IsZeroKillRun()
	Return RunState == RUN_ACTIVE && SwornClean
EndFunction

; Total kills on record when the current oath was sworn. 0 means a pure oath.
; Meaningful only while the oath holds.
Int Function GetKillsAtOath()
	Return KillsAtOath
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
	If RunState == RUN_ACTIVE
		CheckCounters()
	ElseIf RunState == RUN_JUDGED && DeathChosen
		; Real time is not stored in saves and keeps running in menus. A gap
		; that is negative or far longer than the interval means a save was
		; probably loaded since the last tick. Then the death is not carried
		; out; the choice is offered again. This backs up HandleGameLoaded in
		; case this tick runs before it. A false alarm only costs a repeat
		; of the question.
		Float t = Utility.GetCurrentRealTime()
		Float gap = t - LastTickTime
		LastTickTime = t
		If gap < 0.0 || gap > PollInterval + 3.0
			DeathChosen = False
			AskJudgement()
		Else
			TrySmite()
		EndIf
	EndIf
	If RunState == RUN_ACTIVE || (RunState == RUN_JUDGED && DeathChosen)
		RegisterForSingleUpdate(PollInterval)
	EndIf
EndEvent

; Called by PacifistModePlayerAliasScript from OnPlayerLoadGame.
Function HandleGameLoaded()
	MenuBusy = False
	GrantPower()

	If RunState == RUN_ACTIVE
		; Reconcile against the stored baseline, which is not replaced here.
		; A kill recorded just before the save was written is judged now.
		CheckCounters()
		If RunState == RUN_ACTIVE
			RegisterForSingleUpdate(PollInterval)
		EndIf
	ElseIf RunState == RUN_JUDGED
		; A chosen death never carries over a load. After a death the game
		; reloads the newest save; if that save killed without asking, it
		; would do so forever. Ask again instead.
		DeathChosen = False
		AskJudgement()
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

	Int[] shown
	Int choice
	If RunState == RUN_ACTIVE
		; May find a kill and ask for the judgement choice itself.
		CheckCounters()
		If RunState == RUN_ACTIVE
			shown = Baseline
			choice = PacifistModeMenuActiveMsg.Show(shown[0] as Float, shown[1] as Float, shown[2] as Float, shown[3] as Float, shown[4] as Float, shown[5] as Float)
			If choice == 1
				Forsake()
			EndIf
		EndIf
	ElseIf RunState == RUN_JUDGED
		; Also lets a player who accepted death, but cannot die yet, change
		; their mind.
		AskJudgement()
	Else
		shown = ReadCounters()
		choice = PacifistModeMenuInactiveMsg.Show(shown[0] as Float, shown[1] as Float, shown[2] as Float, shown[3] as Float, shown[4] as Float, shown[5] as Float)
		If choice == 0
			Swear()
		EndIf
	EndIf

	MenuBusy = False
EndFunction

; ---------------------------------------------------------------------------
; Swearing and forsaking
; ---------------------------------------------------------------------------

Function Swear()
	Int[] now = ReadCounters()

	; From here to the state change there are no calls into other scripts,
	; so no other thread of this script can run in between.
	If RunState != RUN_INACTIVE
		Return
	EndIf

	Int total = 0
	Int i = 0
	While i < 6
		total += now[i]
		i += 1
	EndWhile
	Bool clean = total == 0

	Baseline = now
	KillsAtOath = total
	SwornClean = clean
	DeathChosen = False
	RunState = RUN_ACTIVE

	RegisterForSingleUpdate(PollInterval)
	Debug.Trace("PacifistMode: oath sworn, baseline " + Describe(now))

	String text = ""
	If clean
		text += "You come to this oath with clean hands. No kill is on your record, and yours is a pure oath."
	ElseIf total == 1
		text += "You come to this oath with blood on your hands. 1 kill is on your record. It is not held against the oath, but it is not forgotten."
	Else
		text += "You come to this oath with blood on your hands. " + (total as String) + " kills are on your record. They are not held against the oath, but they are not forgotten."
	EndIf
	text += "\n\nYou have sworn the Oath to Take No Life. While it holds, the Divines will judge you if a kill is recorded as yours. Use this power again to forsake the oath."
	Debug.MessageBox(text)
EndFunction

; Forsaking from the power's menu, while the oath holds.
Function Forsake()
	; A kill made under the oath is judged before the oath can be dropped.
	CheckCounters()

	If RunState != RUN_ACTIVE
		Return
	EndIf
	RunState = RUN_INACTIVE

	UnregisterForUpdate()
	Debug.Trace("PacifistMode: oath forsaken")
	Debug.MessageBox("You have forsaken the Oath to Take No Life. Kills will no longer be judged. You may swear again with this power.")
EndFunction

; ---------------------------------------------------------------------------
; Detection: the first increase over the baseline brings judgement
; ---------------------------------------------------------------------------

Function CheckCounters()
	If RunState != RUN_ACTIVE
		Return
	EndIf

	Int[] now = ReadCounters()

	; ReadCounters calls into Game, so another thread may have run meanwhile.
	; Check the state again, then decide and latch without any outside call.
	If RunState != RUN_ACTIVE
		Return
	EndIf

	Bool increased = False
	Int[] delta = new Int[6]
	Int i = 0
	While i < 6
		delta[i] = now[i] - BaselineAt(i)
		If delta[i] > 0
			increased = True
		EndIf
		i += 1
	EndWhile

	If !increased
		Return
	EndIf

	; Latch first. Everything after these lines may yield to other threads,
	; and they will all see RUN_JUDGED and return.
	RunState = RUN_JUDGED
	BreakValues = now
	DeathChosen = False

	UnregisterForUpdate()
	String slain = DescribeSlain(delta)
	Debug.Trace("PacifistMode: kill detected, slain " + slain + ", counters " + Describe(now))

	Debug.MessageBox("You swore the Oath to Take No Life, and you have slain " + slain + ".\n\nThe Divines have judged you an oathbreaker.")
	; Does not return until the box is closed: time is paused in menus.
	Utility.Wait(0.1)
	AskJudgement()
EndFunction

; The choice: die, or forsake the oath and live. Asked at detection, again
; from the power, and again after every load while RUN_JUDGED. Death only
; ever follows an answer given in the current session.
Function AskJudgement()
	If Asking || RunState != RUN_JUDGED
		Return
	EndIf
	; Nothing to ask a dead player: the game is about to reload a save. This
	; also stops the real-time check in OnUpdate from asking again when the
	; game was paused (for example by switching windows) during the death.
	If Game.GetPlayer().IsDead()
		Return
	EndIf
	If Asking || RunState != RUN_JUDGED
		Return
	EndIf
	Asking = True

	Int choice = PacifistModeJudgementMsg.Show()
	Asking = False

	If RunState != RUN_JUDGED
		Return
	EndIf

	If choice == 1
		DeathChosen = False
		RunState = RUN_INACTIVE
		UnregisterForUpdate()
		Debug.Trace("PacifistMode: oath forsaken after judgement")
		Debug.MessageBox("You have forsaken the Oath to Take No Life and live on as an oathbreaker. Kills will no longer be judged. You may swear again with this power.")
	Else
		DeathChosen = True
		LastTickTime = Utility.GetCurrentRealTime()
		Debug.Trace("PacifistMode: judgement accepted")
		TrySmite()
		; If the player could not be killed yet, the loop keeps trying.
		RegisterForSingleUpdate(PollInterval)
	EndIf
EndFunction

; Kills the player if that is possible right now.
Function TrySmite()
	Actor player = Game.GetPlayer()
	If player.IsDead()
		Return
	EndIf

	ActorBase playerBase = player.GetActorBase()
	If playerBase.IsEssential() || playerBase.IsInvulnerable()
		Return
	EndIf

	Debug.Trace("PacifistMode: smiting the player")
	; Kill() only. If it has no effect (protection this script cannot see),
	; the loop tries again, and nothing is left behind if the player forsakes.
	player.Kill()
EndFunction

Int Function BaselineAt(Int aiIndex)
	If Baseline && Baseline.Length == 6
		Return Baseline[aiIndex]
	EndIf
	Return 0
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

; "a person", "2 animals", "a person, an animal" ...
String Function DescribeSlain(Int[] aiDelta)
	String result = ""
	Int i = 0
	While i < 6
		If aiDelta[i] > 0
			If result != ""
				result += ", "
			EndIf
			If aiDelta[i] == 1
				result += SingularName(i)
			Else
				result += (aiDelta[i] as String) + " " + PluralName(i)
			EndIf
		EndIf
		i += 1
	EndWhile
	Return result
EndFunction

String Function SingularName(Int aiIndex)
	If aiIndex == 0
		Return "a person"
	ElseIf aiIndex == 1
		Return "an animal"
	ElseIf aiIndex == 2
		Return "a creature"
	ElseIf aiIndex == 3
		Return "one of the undead"
	ElseIf aiIndex == 4
		Return "a daedra"
	EndIf
	Return "a Dwarven automaton"
EndFunction

String Function PluralName(Int aiIndex)
	If aiIndex == 0
		Return "people"
	ElseIf aiIndex == 1
		Return "animals"
	ElseIf aiIndex == 2
		Return "creatures"
	ElseIf aiIndex == 3
		Return "undead"
	ElseIf aiIndex == 4
		Return "daedra"
	EndIf
	Return "Dwarven automatons"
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
