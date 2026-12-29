Scriptname PacifistModeControllerScript extends Quest
{Pacifist Mode controller. Attach to the start-game-enabled quest PacifistModeQuest.

The player swears the Oath to Take No Life with a lesser power. While the oath holds,
the six kill counters are read with Game.QueryStat. On the first increase the
player is judged and must choose: accept the Divines' judgement and die, or
forsake the oath and live. Vanilla Papyrus only: no SKSE, no native plugins.

While the oath holds the player also has the Oathkeeper's Mercy power. Cast at
a hostile enemy that is down and cannot otherwise die, it finishes that enemy
with a script kill in the player's name and then takes back the one kill count
that added (decision P13 in docs/PROTECTED.md).

This script never touches saves. It reads stats, and changes one in a single
place only: GrantMercy lowers by one the kill counter that its own kill has
just raised, and only when that kill can be told apart from any other. When
in doubt it changes nothing, and the oath judges the count.}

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

Spell Property PacifistModeMercyPower Auto
{Lesser power, shown in game as Oathkeeper's Mercy. Held only while the oath
holds. May be left empty: the oath then works as before, without the power.}

Message Property PacifistModeMercyGrantedMsg Auto
{Corner note (not a message box) shown when mercy was granted. Optional.}

Message Property PacifistModeMercyRefusedMsg Auto
{Corner note (not a message box) shown when the power struck someone it
cannot act on. Optional.}

Float Property PollInterval = 1.0 Auto
{Seconds between checks while the oath holds, or while an accepted
judgement waits for the player to become killable.}

; ---------------------------------------------------------------------------
; Run states
; ---------------------------------------------------------------------------

Int Property RUN_INACTIVE = 0 AutoReadOnly   ; no oath
Int Property RUN_ACTIVE = 1 AutoReadOnly     ; oath holds
Int Property RUN_JUDGED = 2 AutoReadOnly     ; a kill was recorded; awaiting the choice or the death

Int Property MERCY_MAX_TICKS = 10 AutoReadOnly ; a mercy kill still open after this is given up

Int Property RISE_NONE = -1 AutoReadOnly      ; no counter rose
Int Property RISE_UNCLEAR = -2 AutoReadOnly   ; several counters rose and none is known to be the target's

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

; Added with Oathkeeper's Mercy. No initial values, so a save made before
; these existed loads them as False and None.
Bool MercyRunning           ; GrantMercy is running
Bool MercyCounting          ; a mercy kill is being made and its count is not
                            ; yet taken back. CheckCounters stands aside.
Int MercyEpoch              ; goes up when a mercy kill starts or is given up.
                            ; A counter reading that spans a change is not
                            ; used, and a given-up kill can correct nothing.
Int MercyTicks              ; polling ticks the current mercy kill has taken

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
	SyncMercyPower(False)
	Reschedule()
EndEvent

Event OnUpdate()
	; The single polling loop. Reschedule() is the only place that registers.
	If MercyCounting
		; Normally over within a few ticks. If the thread that was doing it
		; is gone, give up without touching any stat, so that the oath is
		; not left unwatched.
		MercyTicks += 1
		If MercyTicks >= MERCY_MAX_TICKS
			AbandonMercy()
		EndIf
	EndIf
	If RunState == RUN_ACTIVE
		CheckCounters()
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
	; A save can be written while a mercy kill is in flight. Its thread is
	; stored in the save with it and carries on from the same line, so
	; nothing is corrected here: this function cannot know how far it got.
	; If the thread does not come back, OnUpdate gives the kill up and any
	; raised counter is judged.
	If !MercyCounting
		MercyRunning = False
	EndIf

	GrantPower()

	SyncMercyPower(False)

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
	If RunState == RUN_ACTIVE || (RunState == RUN_JUDGED && Waiting) || MercyCounting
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
	WaitForMercy()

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
	SyncMercyPower(True)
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
	WaitForMercy()
	CheckCounters()

	If RunState != RUN_ACTIVE
		Return
	EndIf
	RunState = RUN_INACTIVE

	Reschedule()
	SyncMercyPower(False)
	Debug.Trace("PacifistMode: oath forsaken")
	Debug.MessageBox("You have forsaken the Oath to Take No Life. Kills will no longer be judged. You may swear again with this power.")
EndFunction

; ---------------------------------------------------------------------------
; Detection: the first increase over the baseline brings judgement
; ---------------------------------------------------------------------------

Function CheckCounters()
	; While a mercy kill is being made and corrected, the counters are
	; briefly one too high by this script's own doing. Stand aside; the next
	; tick reads them after the correction.
	If RunState != RUN_ACTIVE || MercyCounting
		Return
	EndIf

	; ReadCounters calls into Game, so another thread may have run meanwhile.
	; Check the state again, then decide and latch without any outside call.
	; A mercy kill may even have started and finished during the six reads,
	; so a reading that spans a change of MercyEpoch is taken again.
	Int[] now
	Int epoch
	Bool steady = False
	While !steady
		epoch = MercyEpoch
		now = ReadCounters()
		If RunState != RUN_ACTIVE || MercyCounting
			Return
		EndIf
		steady = MercyEpoch == epoch
	EndWhile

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
	SyncMercyPower(False)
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

; ---------------------------------------------------------------------------
; Oathkeeper's Mercy
; ---------------------------------------------------------------------------

; Called by PacifistModeMercyEffectScript when the power's bolt strikes an
; actor. Acts only while the oath holds, and only on an actor that is hostile
; to the player, down, and not Essential. Such an enemy is being kept alive by
; a protection that only a kill in the player's name gets past (measured on
; 79991ad and 22f3cf4). The kill adds one to a kill counter; that one is taken
; back at once (measured on 2eaa825), so the oath is not broken by it.
;
; It is taken back only if the target is dead, the game names the player as its
; killer, and FindMercyRise can say which counter holds it. Never more than one
; count is taken. If a kill of the player's own lands in the same moment, that
; count is left over after the correction, and CheckCounters judges it.
Function GrantMercy(Actor akTarget)
	If MercyRunning
		Return
	EndIf
	MercyRunning = True

	; A kill the player made is judged first, and ends the oath's powers.
	CheckCounters()

	Actor player = Game.GetPlayer()
	Bool allowed = RunState == RUN_ACTIVE && CanReceiveMercy(akTarget, player)
	Int[] before
	Int kind = -1
	If allowed
		kind = KindOf(akTarget)
		before = ReadCounters()
	EndIf

	; Action boundary. From here to Kill() there are no outside calls, so the
	; state checked here is the state the kill is made under.
	If !allowed || RunState != RUN_ACTIVE || MercyCounting
		MercyRunning = False
		If PacifistModeMercyRefusedMsg
			PacifistModeMercyRefusedMsg.Show()
		EndIf
		Return
	EndIf
	String beforeText = Describe(before)
	MercyEpoch += 1
	Int epoch = MercyEpoch
	MercyTicks = 0
	MercyCounting = True
	akTarget.Kill(player)

	; Wait for the death, at most about three seconds.
	Int tries = 0
	While tries < 15 && !akTarget.IsDead()
		Utility.Wait(0.2)
		tries += 1
	EndWhile
	Bool dead = akTarget.IsDead()
	Actor killer = akTarget.GetKiller()

	; Find the one counter this kill raised, waiting up to about a second
	; for the game to count it.
	Int rise = RISE_NONE
	Int[] seen = before
	If dead && killer == player
		tries = 0
		While tries < 5 && rise == RISE_NONE
			If tries > 0
				Utility.Wait(0.2)
			EndIf
			seen = ReadCounters()
			rise = FindMercyRise(before, seen, kind)
			tries += 1
		EndWhile
	EndIf

	; Take it back, unless this kill was given up in the meantime.
	Bool taken = False
	If rise >= 0 && MercyCounting && MercyEpoch == epoch
		Game.IncrementStat(CounterName(rise), -1)
		taken = True
	EndIf
	If MercyEpoch == epoch
		MercyCounting = False
		MercyRunning = False
	EndIf
	Debug.Trace("PacifistMode: mercy on " + akTarget + ", dead " + dead + ", killer " + killer + ", kind " + kind + ", rise " + rise + ", count taken back " + taken + ", before " + beforeText + "; seen " + Describe(seen))

	If dead
		If PacifistModeMercyGrantedMsg
			PacifistModeMercyGrantedMsg.Show()
		EndIf
	ElseIf PacifistModeMercyRefusedMsg
		PacifistModeMercyRefusedMsg.Show()
	EndIf
EndFunction

; True for a living actor, other than the player and their followers, that is
; hostile to the player, is down, and that no flag this script can read makes
; unkillable.
Bool Function CanReceiveMercy(Actor akTarget, Actor akPlayer)
	If !akTarget || akTarget == akPlayer || akTarget.IsDead()
		Return False
	EndIf
	If akTarget.IsPlayerTeammate() || !akTarget.IsHostileToActor(akPlayer)
		Return False
	EndIf
	If !akTarget.IsBleedingOut() && akTarget.GetActorValue("Health") > 0.0
		Return False
	EndIf
	ActorBase targetBase = akTarget.GetActorBase()
	If akTarget.IsEssential() || akTarget.IsGhost() || targetBase.IsEssential() || targetBase.IsInvulnerable()
		Return False
	EndIf
	Return True
EndFunction

; The index of the counter that holds the mercy kill's count.
; One counter rose: that one, by however much. Several rose, because the player
; made another kill in the same moment: the one for the target's own kind.
; Then at least one count is left after the correction, so it is judged.
; RISE_NONE if nothing rose, RISE_UNCLEAR if the target's kind does not settle it.
Int Function FindMercyRise(Int[] aiBefore, Int[] aiAfter, Int aiKind)
	Int found = RISE_NONE
	Int counters = 0
	Int i = 0
	While i < 6
		If aiAfter[i] > aiBefore[i]
			counters += 1
			found = i
		EndIf
		i += 1
	EndWhile
	If counters <= 1
		Return found
	EndIf
	If aiKind >= 0 && aiAfter[aiKind] > aiBefore[aiKind]
		Return aiKind
	EndIf
	Return RISE_UNCLEAR
EndFunction

; Which counter a kill of this actor should raise, from the ActorType keywords
; in Skyrim.esm. Most kinds also carry ActorTypeCreature, so that one counts only
; when it stands alone. -1 if none or several fit (vampires, dremora).
Int Function KindOf(Actor akTarget)
	Int found = -1
	Int matches = 0
	If HasType(akTarget, 0x00013794)     ; ActorTypeNPC
		found = 0
		matches += 1
	EndIf
	If HasType(akTarget, 0x00013798)     ; ActorTypeAnimal
		found = 1
		matches += 1
	EndIf
	If HasType(akTarget, 0x00013796)     ; ActorTypeUndead
		found = 3
		matches += 1
	EndIf
	If HasType(akTarget, 0x00013797)     ; ActorTypeDaedra
		found = 4
		matches += 1
	EndIf
	If HasType(akTarget, 0x0001397A)     ; ActorTypeDwarven
		found = 5
		matches += 1
	EndIf
	If matches == 1
		Return found
	EndIf
	If matches == 0 && HasType(akTarget, 0x00013795)     ; ActorTypeCreature
		Return 2
	EndIf
	Return -1
EndFunction

Bool Function HasType(Actor akTarget, Int aiKeywordID)
	Keyword type = Game.GetForm(aiKeywordID) as Keyword
	Return type && akTarget.HasKeyword(type)
EndFunction

; Gives up a mercy kill whose thread has not finished. Changes no stat. If the
; thread turns up later, the new MercyEpoch keeps it from correcting anything.
Function AbandonMercy()
	MercyEpoch += 1
	MercyCounting = False
	MercyRunning = False
	MercyTicks = 0
	Debug.Trace("PacifistMode: unfinished mercy given up, nothing taken back")
EndFunction

; Lets a mercy kill in flight finish before the menu reads or changes the oath.
; Bounded: OnUpdate gives an unfinished one up after MERCY_MAX_TICKS.
Function WaitForMercy()
	Int tries = 0
	While MercyCounting && tries < 75
		Utility.Wait(0.2)
		tries += 1
	EndWhile
EndFunction

; Gives the mercy power while the oath holds and takes it away otherwise.
Function SyncMercyPower(Bool abAnnounce)
	Actor player = Game.GetPlayer()
	If !PacifistModeMercyPower || !player
		Return
	EndIf
	Bool has = player.HasSpell(PacifistModeMercyPower)
	If RunState == RUN_ACTIVE
		If !has
			player.AddSpell(PacifistModeMercyPower, abAnnounce)
		EndIf
	ElseIf has
		player.RemoveSpell(PacifistModeMercyPower)
	EndIf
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
	EndIf
	Return "Automatons Killed"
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

; "a person", "2 animals", "an animal and one of the undead",
; "a person, 2 animals and a daedra" ...
String Function DescribeSlain(Int[] aiDelta)
	Int left = 0
	Int i = 0
	While i < 6
		If aiDelta[i] > 0
			left += 1
		EndIf
		i += 1
	EndWhile

	String result = ""
	i = 0
	While i < 6
		If aiDelta[i] > 0
			left -= 1
			If result != ""
				If left == 0
					result += " and "
				Else
					result += ", "
				EndIf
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
