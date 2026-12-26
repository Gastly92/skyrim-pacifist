Scriptname PacifistModeControllerScript extends Quest
{Pacifist Mode controller. Attach to the start-game-enabled quest PacifistModeQuest.

The player swears an oath of peace with a lesser power. While the oath holds,
the six kill counters are read with Game.QueryStat; on the first increase the
oath is broken and the player is struck dead. The oath can be forsaken with
the same power. Vanilla Papyrus only: no SKSE, no native plugins.

This script only reads stats. It never changes a stat and never touches saves.}

; ---------------------------------------------------------------------------
; Properties filled in the Creation Kit
; ---------------------------------------------------------------------------

Spell Property PacifistModePower Auto
{Lesser power that opens the Pacifist Mode menu. Granted to the player.}

Message Property PacifistModeMenuInactiveMsg Auto
{Message box, six %.0f counters (current). Button 0 = swear, 1 = not now.}

Message Property PacifistModeMenuActiveMsg Auto
{Message box, six %.0f counters (at the oath). Button 0 = keep, 1 = forsake.}

Message Property PacifistModeMenuBrokenMsg Auto
{Message box, six %.0f counters (when broken). Button 0 = swear anew, 1 = not now.}

Float Property PollInterval = 1.0 Auto
{Seconds between checks while the oath holds or a judgement is pending.}

Bool Property SmiteOnFailure = True Auto
{Kill the player when a kill is detected during play. Never applied when the
broken oath is found while loading a save.}

; ---------------------------------------------------------------------------
; Run states
; ---------------------------------------------------------------------------

Int Property RUN_INACTIVE = 0 AutoReadOnly   ; no oath
Int Property RUN_ACTIVE = 1 AutoReadOnly     ; oath holds
Int Property RUN_BROKEN = 2 AutoReadOnly     ; oath broken by a recorded kill

; ---------------------------------------------------------------------------
; Save-local state. Script variables are stored in each save, so every save
; carries the state it had when it was written. The baseline is only ever
; set by swearing the oath, never on load.
; ---------------------------------------------------------------------------

Int RunState = 0            ; RUN_INACTIVE
Int[] Baseline              ; counters when the oath was sworn
Int[] BreakValues           ; counters as read when the oath broke
Bool SwornClean = False     ; every counter was zero when the oath was sworn
Bool SmitePending = False   ; judged during play, player not dead yet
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

Bool Function IsOathBroken()
	Return RunState == RUN_BROKEN
EndFunction

; True only for an oath that holds and was sworn with all six counters at zero.
Bool Function IsZeroKillRun()
	Return RunState == RUN_ACTIVE && SwornClean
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
	If SmitePending
		TrySmite()
	ElseIf RunState == RUN_ACTIVE
		CheckCounters(True)
	EndIf
	If SmitePending || RunState == RUN_ACTIVE
		RegisterForSingleUpdate(PollInterval)
	EndIf
EndEvent

; Called by PacifistModePlayerAliasScript from OnPlayerLoadGame.
Function HandleGameLoaded()
	MenuBusy = False
	GrantPower()

	; A judgement never carries over a load. After a death the game reloads
	; the newest save; if that save could still kill, it would do so forever.
	SmitePending = False

	If RunState == RUN_ACTIVE
		; Reconcile against the stored baseline, which is not replaced here.
		; A kill recorded just before the save was written breaks the oath
		; now, without a death.
		CheckCounters(False)
		If RunState == RUN_ACTIVE
			RegisterForSingleUpdate(PollInterval)
		EndIf
	ElseIf RunState == RUN_BROKEN
		UnregisterForUpdate()
		Debug.Notification("Pacifist Mode: your oath of peace is broken.")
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
		; May break the oath and show the judgement itself.
		CheckCounters(True)
		If RunState == RUN_ACTIVE
			shown = Baseline
			choice = PacifistModeMenuActiveMsg.Show(shown[0] as Float, shown[1] as Float, shown[2] as Float, shown[3] as Float, shown[4] as Float, shown[5] as Float)
			If choice == 1
				Forsake()
			EndIf
		EndIf
	ElseIf RunState == RUN_BROKEN
		If SmitePending
			Debug.MessageBox("Pacifist Mode\n\nYou broke your oath of peace. The gods' judgement has not reached you yet. It will.")
		Else
			shown = BreakValues
			If !shown || shown.Length != 6
				shown = ReadCounters()
			EndIf
			choice = PacifistModeMenuBrokenMsg.Show(shown[0] as Float, shown[1] as Float, shown[2] as Float, shown[3] as Float, shown[4] as Float, shown[5] as Float)
			If choice == 0
				Swear()
			EndIf
		EndIf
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
	If RunState == RUN_ACTIVE || SmitePending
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

	Baseline = now
	SwornClean = clean
	RunState = RUN_ACTIVE

	RegisterForSingleUpdate(PollInterval)
	Debug.Trace("PacifistMode: oath sworn, baseline " + Describe(now))

	String text = "Pacifist Mode\n\nYou have sworn an oath of peace. While it holds, the gods will strike you dead if a kill is recorded as yours. Use this power again to forsake the oath."
	If clean
		text += "\n\nNo kills are on your record."
	Else
		text += "\n\nThe kills already on your record stay on it, but are not held against this oath."
	EndIf
	Debug.MessageBox(text)
EndFunction

Function Forsake()
	; A kill made under the oath is judged before the oath can be dropped.
	CheckCounters(True)

	If RunState != RUN_ACTIVE
		Return
	EndIf
	RunState = RUN_INACTIVE

	UnregisterForUpdate()
	Debug.Trace("PacifistMode: oath forsaken")
	Debug.MessageBox("Pacifist Mode\n\nYou have forsaken your oath of peace. Kills will no longer be judged. You may swear again with this power.")
EndFunction

; ---------------------------------------------------------------------------
; Detection: the oath breaks on the first increase over the baseline
; ---------------------------------------------------------------------------

; abLive is True when called during play and False when called while loading
; a save. Only a live detection can lead to the player's death.
Function CheckCounters(Bool abLive)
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
	Bool increased = False
	Int startValue = 0
	Int[] delta = new Int[6]
	Int i = 0
	While i < 6
		If hasBaseline
			startValue = Baseline[i]
		EndIf
		delta[i] = now[i] - startValue
		If delta[i] > 0
			increased = True
		EndIf
		i += 1
	EndWhile

	If !increased
		Return
	EndIf

	; Latch first. Everything after these lines may yield to other threads,
	; and they will all see RUN_BROKEN and return.
	Bool smite = abLive && SmiteOnFailure
	RunState = RUN_BROKEN
	BreakValues = now
	SmitePending = smite

	String slain = DescribeSlain(delta)
	Debug.Trace("PacifistMode: oath broken, slain " + slain + ", counters " + Describe(now) + ", live " + abLive)

	If smite
		Debug.MessageBox("Pacifist Mode\n\nYou swore an oath of peace, and you have slain " + slain + ".\n\nThe gods have judged you. For breaking your oath, they strike you down.")
		; Does not return until the box is closed: time is paused in menus.
		Utility.Wait(0.1)
		TrySmite()
		; If the player could not be killed yet, the loop keeps trying.
		RegisterForSingleUpdate(PollInterval)
	ElseIf abLive
		UnregisterForUpdate()
		Debug.MessageBox("Pacifist Mode\n\nYou swore an oath of peace, and you have slain " + slain + ".\n\nYour oath is broken.")
	Else
		UnregisterForUpdate()
		Debug.MessageBox("Pacifist Mode\n\nYou swore an oath of peace, and before this save was made you had slain " + slain + ".\n\nYour oath is broken. The gods' judgement does not follow you here. Use the Pacifist Mode power if you wish to swear again.")
	EndIf
EndFunction

; Kills the player if that is possible right now. SmitePending stays set
; until the player is seen dead or a save is loaded.
Function TrySmite()
	Actor player = Game.GetPlayer()
	If player.IsDead()
		SmitePending = False
		Return
	EndIf

	ActorBase playerBase = player.GetActorBase()
	If playerBase.IsEssential() || playerBase.IsInvulnerable()
		Return
	EndIf

	Debug.Trace("PacifistMode: smiting the player")
	player.Kill()
	If !player.IsDead()
		player.DamageActorValue("Health", 1000000.0)
	EndIf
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
