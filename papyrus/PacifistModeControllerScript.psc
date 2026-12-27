Scriptname PacifistModeControllerScript extends Quest
{Pacifist Mode controller. Attach to the start-game-enabled quest PacifistModeQuest.

The player swears the Oath to Take No Life with a lesser power. While the oath holds,
the six kill counters are read with Game.QueryStat. On the first increase the
player is judged and must choose: accept the Divines' judgement and die, or
forsake the oath and live. Vanilla Papyrus only: no SKSE, no native plugins.

This script only reads stats. It never changes a stat and never touches saves.

EXPERIMENT BUILD (branch experiment/bleedout-finish). NOT FOR MERGE OR RELEASE.
While the oath holds it also watches one hostile actor and, when that actor
is downed, makes one Kill() call on it and reports the six counters before
and after. See the section "Experiment: finish on bleedout".}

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
{Seconds between checks while the oath holds, or while an accepted
judgement waits for the player to become killable.}

; ---------------------------------------------------------------------------
; Run states
; ---------------------------------------------------------------------------

Int Property RUN_INACTIVE = 0 AutoReadOnly   ; no oath
Int Property RUN_ACTIVE = 1 AutoReadOnly     ; oath holds
Int Property RUN_JUDGED = 2 AutoReadOnly     ; a kill was recorded; awaiting the choice or the death

Int Property SMITE_ISSUED = 0 AutoReadOnly    ; Kill() was called
Int Property SMITE_PROTECTED = 1 AutoReadOnly ; not attempted: a protection flag is set
Int Property SMITE_ABORTED = 2 AutoReadOnly   ; not attempted: no approval, wrong state, or already dead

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
Bool Waiting = False        ; judgement was accepted while the player was protected.
                            ; It is not consent: it only makes the loop ask again.
Bool SmiteApproved = False  ; set by an Accept answer and used up at once by
                            ; TrySmite. Cleared first thing on every load.
Bool Asking = False         ; the judgement choice is on screen
Bool MenuBusy = False       ; the menu function is running

; Experiment only. No initial values, so a save made before this build
; loads them as None and False.
Actor TestWatched           ; the one hostile actor being watched
Bool TestFinishTried        ; the single Kill() call on TestWatched was made
Bool TestEssentialNoted     ; "down but Essential" was reported once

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
	Reschedule()
EndEvent

Event OnUpdate()
	; The single polling loop. Reschedule() is the only place that registers.
	If RunState == RUN_ACTIVE
		CheckCounters()
		; Experiment only. Runs after the kill check, and only if the oath
		; still holds after it.
		If RunState == RUN_ACTIVE
			TestScan()
		EndIf
	ElseIf RunState == RUN_JUDGED && Waiting
		; The player accepted judgement while protected. Nothing is done to
		; them from here. When the protection is gone, they are asked again,
		; and only a new answer can lead to a death. A tick restored from a
		; save therefore can only ask, never kill.
		If !IsPlayerProtected() && RunState == RUN_JUDGED && Waiting
			Waiting = False
			AskJudgement()
		EndIf
	EndIf
	Reschedule()
EndEvent

; Called by PacifistModePlayerAliasScript from OnPlayerLoadGame.
Function HandleGameLoaded()
	; Before anything that can yield: no answer survives a load.
	SmiteApproved = False
	Asking = False
	MenuBusy = False

	GrantPower()

	If RunState == RUN_ACTIVE
		; Reconcile against the stored baseline, which is not replaced here.
		; A kill recorded just before the save was written is judged now.
		CheckCounters()
	ElseIf RunState == RUN_JUDGED
		; After a death the game reloads the newest save; if that save killed
		; without asking, it would do so forever. Ask again instead.
		Waiting = False
		AskJudgement()
	EndIf
	Reschedule()
EndFunction

; The only function that registers or unregisters the update. It cancels any
; outstanding registration first, then registers again only if the current
; state needs the loop.
Function Reschedule()
	UnregisterForUpdate()
	If RunState == RUN_ACTIVE || (RunState == RUN_JUDGED && Waiting)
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

	Int[] shown
	Int choice
	If RunState == RUN_ACTIVE
		; May find a kill and ask for the judgement choice itself.
		CheckCounters()
		If RunState == RUN_ACTIVE
			; Experiment only: show what the test is watching, then the menu.
			TestReport()
			Utility.Wait(0.1)
			shown = Baseline
			choice = PacifistModeMenuActiveMsg.Show(shown[0] as Float, shown[1] as Float, shown[2] as Float, shown[3] as Float, shown[4] as Float, shown[5] as Float)
			If choice == 1
				Forsake()
			EndIf
		EndIf
	ElseIf RunState == RUN_JUDGED
		; Also lets a player who accepted while protected answer again.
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
	Waiting = False
	SmiteApproved = False
	RunState = RUN_ACTIVE

	Reschedule()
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

	Reschedule()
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
	Waiting = False
	SmiteApproved = False

	Reschedule()
	String slain = DescribeSlain(delta)
	Debug.Trace("PacifistMode: kill detected, slain " + slain + ", counters " + Describe(now))

	Debug.MessageBox("You swore the Oath to Take No Life, and you have slain " + slain + ".\n\nThe Divines have judged you an oathbreaker.")
	; Does not return until the box is closed: time is paused in menus.
	Utility.Wait(0.1)
	AskJudgement()
EndFunction

; The choice: die, or forsake the oath and live. Asked at detection, from the
; power, after every load while RUN_JUDGED, and when protection that blocked
; an accepted judgement is gone. A death only ever follows an Accept answer
; given in this call.
Function AskJudgement()
	If Asking || RunState != RUN_JUDGED
		Return
	EndIf
	; Nothing to ask a dead player: the game is about to reload a save.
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
		Waiting = False
		SmiteApproved = False
		RunState = RUN_INACTIVE
		Reschedule()
		Debug.Trace("PacifistMode: oath forsaken after judgement")
		Debug.MessageBox("You have forsaken the Oath to Take No Life and live on as an oathbreaker. Kills will no longer be judged. You may swear again with this power.")
		Return
	EndIf

	Debug.Trace("PacifistMode: judgement accepted")
	SmiteApproved = True
	Int result = TrySmite()

	If result == SMITE_PROTECTED
		; Not attempted. Wait for the protection to go, then ask again.
		If RunState == RUN_JUDGED
			Waiting = True
			Reschedule()
			Debug.MessageBox("The Divines cannot claim you now. When they can, you will be asked again. You may also use this power to answer sooner.")
		EndIf
	ElseIf result == SMITE_ISSUED
		; Normally the player is dead by now. If not, something this script
		; cannot see blocked the kill. It is not tried again by itself.
		Utility.Wait(2.0)
		If RunState == RUN_JUDGED && !Game.GetPlayer().IsDead()
			Debug.MessageBox("The Divines could not claim you. The death you accepted may still come when the game allows it, and forsaking the oath may not prevent it. Use this power to be asked again.")
		EndIf
	EndIf
EndFunction

; True while a flag this script can read says the player cannot be killed.
Bool Function IsPlayerProtected()
	Actor player = Game.GetPlayer()
	ActorBase playerBase = player.GetActorBase()
	Return player.IsEssential() || player.IsGhost() || playerBase.IsEssential() || playerBase.IsInvulnerable()
EndFunction

; Kills the player once, if an Accept answer has just approved it and no
; readable flag protects them. Never repeats by itself.
Int Function TrySmite()
	Actor player = Game.GetPlayer()
	Bool dead = player.IsDead()
	Bool shielded = IsPlayerProtected()

	; Action boundary. The calls above can yield to other threads of this
	; script. From here to Kill() there are no outside calls, so the state
	; and the approval checked here are the ones the kill is made under.
	If RunState != RUN_JUDGED || !SmiteApproved
		SmiteApproved = False
		Return SMITE_ABORTED
	EndIf
	SmiteApproved = False
	If dead
		Return SMITE_ABORTED
	EndIf
	If shielded
		Return SMITE_PROTECTED
	EndIf

	player.Kill()
	Debug.Trace("PacifistMode: smiting the player")
	Return SMITE_ISSUED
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

; ---------------------------------------------------------------------------
; Experiment: finish on bleedout. NOT FOR MERGE OR RELEASE.
;
; Question being measured: when an ally has downed a hostile actor that the
; game will not let die, and a script then calls Kill() on it, does any of
; the six kill counters rise?
;
; Called once per tick from OnUpdate while the oath holds. It watches one
; hostile actor at a time. Every step is shown on screen and written to the
; Papyrus log. It changes no flag on any actor or actor base.
; ---------------------------------------------------------------------------

Function TestScan()
	Actor player = Game.GetPlayer()

	; Let go of an actor that is dead, no longer loaded, or no longer hostile.
	; An actor that is down is kept even if the game no longer calls it
	; hostile, because being down is the moment this test waits for.
	If TestWatched
		Bool gone = TestWatched.IsDead()
		If !gone
			gone = !TestWatched.Is3DLoaded()
		EndIf
		If !gone && !TestWatched.IsHostileToActor(player)
			If !TestWatched.IsBleedingOut() && TestWatched.GetActorValue("Health") > 0.0
				gone = True
			EndIf
		EndIf
		If gone
			TestNote("Oath test: stopped watching " + TestWatched.GetFormID() + " (dead, out of range or no longer hostile).")
			TestWatched = None
			TestFinishTried = False
			TestEssentialNoted = False
		EndIf
	EndIf

	; Nothing watched: sample nearby actors for a hostile one.
	If !TestWatched
		Int i = 0
		While i < 8 && !TestWatched
			Actor found = Game.FindRandomActorFromRef(player, 12000.0)
			If found && found != player
				If !found.IsDead() && !found.IsPlayerTeammate() && found.IsHostileToActor(player)
					TestWatched = found
					TestFinishTried = False
					TestEssentialNoted = False
					TestDescribeWatched(found)
				EndIf
			EndIf
			i += 1
		EndWhile
	EndIf

	; Watched actor down: finish it once, unless it is Essential.
	If TestWatched && !TestFinishTried
		Bool bleeding = TestWatched.IsBleedingOut()
		Float health = TestWatched.GetActorValue("Health")
		If bleeding || health <= 0.0
			Bool essential = TestWatched.IsEssential()
			If !essential
				essential = TestWatched.GetActorBase().IsEssential()
			EndIf
			If essential
				If !TestEssentialNoted
					TestEssentialNoted = True
					TestNote("Oath test: enemy is down but Essential. Left alone.")
				EndIf
			ElseIf RunState == RUN_ACTIVE
				TestFinishTried = True
				TestFinish(TestWatched, bleeding, health)
			EndIf
		EndIf
	EndIf
EndFunction

; Reports the flags of a newly watched actor. Reads only.
Function TestDescribeWatched(Actor akTarget)
	ActorBase editorBase = akTarget.GetActorBase()
	ActorBase leveledBase = akTarget.GetLeveledActorBase()
	String text = "Oath test: watching " + akTarget.GetFormID() + ", base " + editorBase.GetFormID() + "."
	text += " Protected " + YesNo(editorBase.IsProtected())
	text += ", Unique " + YesNo(editorBase.IsUnique())
	text += ", Essential " + YesNo(akTarget.IsEssential() || editorBase.IsEssential())
	text += ", leveled copy " + YesNo(editorBase != leveledBase) + "."
	TestNote(text)
	Debug.Trace("PacifistMode: watched actor is " + akTarget + ", base " + editorBase)
EndFunction

; Makes the one Kill() call and reports the counters before and after.
Function TestFinish(Actor akTarget, Bool abBleeding, Float afHealth)
	String how = "health at zero, no bleedout reported"
	If abBleeding
		how = "in bleedout"
	EndIf

	; Measured on b38badc: a plain Kill() does not kill Alduin while he is
	; Protected and in bleedout. So this build clears Protected on the base
	; at that moment, waits to see whether the allies finish him unaided,
	; calls Kill() only if they do not, and then sets Protected back.
	ActorBase targetBase = akTarget.GetActorBase()
	Int[] before = ReadCounters()
	TestNote("Oath test: enemy down (" + how + ", health " + (afHealth as Int) + "). Clearing Protected.")

	Bool cleared = False
	Bool deadUnaided = False
	Bool killCalled = False
	Bool restored = False

	If targetBase.IsProtected() && !targetBase.IsEssential() && !akTarget.IsEssential()
		targetBase.SetProtected(False)
		cleared = True
	EndIf

	; Step 1: with Protected cleared, do the allies finish him by themselves?
	Utility.Wait(5.0)
	deadUnaided = akTarget.IsDead()

	; Step 2: if not, one Kill() call.
	If !deadUnaided && RunState == RUN_ACTIVE
		akTarget.Kill()
		killCalled = True
		Utility.Wait(1.0)
	EndIf

	Bool dead = akTarget.IsDead()
	Int[] after = ReadCounters()

	; Put Protected back, unless something made the base Essential or
	; Protected again in the meantime. SetProtected(true) would clear Essential.
	If cleared && !targetBase.IsEssential() && !targetBase.IsProtected()
		targetBase.SetProtected(True)
		restored = True
	EndIf

	Bool changed = False
	Int i = 0
	While i < 6
		If after[i] != before[i]
			changed = True
		EndIf
		i += 1
	EndWhile

	String text = "Oath test result\n\n"
	text += "Enemy " + akTarget.GetFormID() + " was down: " + how + ".\n"
	text += "Protected cleared: " + YesNo(cleared) + ".\n"
	text += "Dead 5 seconds later, no kill call: " + YesNo(deadUnaided) + ".\n"
	text += "Kill call made: " + YesNo(killCalled) + ".\n"
	text += "Dead at the end: " + YesNo(dead) + ".\n"
	text += "Protected set back: " + YesNo(restored) + ".\n\n"
	text += "Before: " + Describe(before) + "\n\n"
	text += "After: " + Describe(after) + "\n\n"
	If changed
		text += "A COUNTER CHANGED."
	Else
		text += "No counter changed."
	EndIf

	Debug.Trace("PacifistMode: " + text)
	Debug.MessageBox(text)
EndFunction

; Shown when the power is used while the oath holds: what the test is
; watching right now. Reads only.
Function TestReport()
	Actor target = TestWatched
	String text = "Oath test status\n\n"
	If !target
		text += "Watching: nothing."
	Else
		ActorBase editorBase = target.GetActorBase()
		text += "Watching: " + target.GetFormID() + ", base " + editorBase.GetFormID() + "\n"
		text += "Hostile to you: " + YesNo(target.IsHostileToActor(Game.GetPlayer())) + "\n"
		text += "In bleedout: " + YesNo(target.IsBleedingOut()) + "\n"
		text += "Health: " + (target.GetActorValue("Health") as Int) + "\n"
		text += "Dead: " + YesNo(target.IsDead()) + "\n"
		text += "Protected: " + YesNo(editorBase.IsProtected()) + "\n"
		text += "Unique: " + YesNo(editorBase.IsUnique()) + "\n"
		text += "Essential: " + YesNo(target.IsEssential() || editorBase.IsEssential()) + "\n"
		text += "Kill call already made: " + YesNo(TestFinishTried)
	EndIf
	Debug.Trace("PacifistMode: " + text)
	Debug.MessageBox(text)
EndFunction

Function TestNote(String asText)
	Debug.Notification(asText)
	Debug.Trace("PacifistMode: " + asText)
EndFunction

String Function YesNo(Bool abValue)
	If abValue
		Return "yes"
	EndIf
	Return "no"
EndFunction
