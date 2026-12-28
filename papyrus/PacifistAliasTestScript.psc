Scriptname PacifistAliasTestScript extends Quest
{EXPERIMENT ONLY. NOT FOR MERGE OR RELEASE. Not part of PacifistMode.esp.

Attach to the start-game-enabled quest PacifistAliasTestQuest in the
throwaway plugin PacifistAliasTest.esp. That quest has one reference alias,
the first one created (alias ID 0), with Optional and Protected ticked and
no reference filled.

Question being measured: when an actor is Protected through a quest alias
and someone other than the player has put it in bleedout, can a vanilla
script call finish it, and do any of the player's statistics move?

It forces one nearby hostile actor into the alias, waits for it to be
downed, then tries two calls in turn, stopping at the first that kills:
  1. Kill naming another nearby actor as the killer
  2. Kill naming the enemy itself as the killer
(the build at 79991ad tried script damage, a deferred kill and Kill(player);
see docs/PROTECTED.md, P10, for what those did) and shows the statistics before and after each. It runs once per load of a
save: to repeat, load the save again. Run it on a save with no oath sworn,
so the PacifistMode controller is not also acting.}

Bool Busy            ; a tick is running
Bool Finished        ; the sequence has run; nothing more is done
Bool Tried           ; the sequence was started on the current target
Bool WarnedNoAlias   ; "alias not found" was shown once
Int Reminder         ; ticks since the last reminder note
Int Held             ; ticks the current target has been held

; Order used by every statistics array in this script:
;   0 People Killed   1 Animals Killed   2 Creatures Killed
;   3 Undead Killed   4 Daedra Killed    5 Automatons Killed
;   6 Murders         7 Assaults         8 Total Lifetime Bounty

Event OnInit()
	RegisterForSingleUpdate(2.0)
EndEvent

Event OnUpdate()
	If !Busy && !Finished
		Busy = True
		Tick()
		Busy = False
	EndIf
	If !Finished
		RegisterForSingleUpdate(1.0)
	EndIf
EndEvent

Function Tick()
	ReferenceAlias slot = GetAlias(0) as ReferenceAlias
	If !slot
		If !WarnedNoAlias
			WarnedNoAlias = True
			Note("Alias test: alias 0 not found on the test quest.")
		EndIf
		Return
	EndIf

	Actor player = Game.GetPlayer()
	Actor target = slot.GetActorRef()

	If !target
		; Pick one hostile actor that has no protection of its own, so that
		; the alias is the only thing protecting it.
		Int i = 0
		While i < 8 && !target
			Actor found = Game.FindRandomActorFromRef(player, 4000.0)
			If found && found != player
				; Must be attacking the player. IsHostileToActor alone is true
				; for a hare that is nowhere near a fight (seen on 732681f).
				If !found.IsDead() && !found.IsPlayerTeammate() && found.IsHostileToActor(player) && found.GetCombatTarget() == player
					ActorBase foundBase = found.GetActorBase()
					If !found.IsEssential() && !foundBase.IsEssential() && !foundBase.IsProtected()
						target = found
					EndIf
				EndIf
			EndIf
			i += 1
		EndWhile
		If target
			slot.ForceRefTo(target)
			Tried = False
			Held = 0
			Note("Alias test: enemy " + target.GetFormID() + " is now quest-protected. Do not hit it. Let others bring it down.")
		EndIf
		Return
	EndIf

	If target.IsDead()
		; Died before the sequence ran: most likely the player killed it.
		slot.Clear()
		Tried = False
		Note("Alias test: the protected enemy is dead. Looking for another.")
		Return
	EndIf

	If !target.Is3DLoaded()
		slot.Clear()
		Tried = False
		Note("Alias test: the enemy is out of range. Looking for another.")
		Return
	EndIf

	If !Tried
		Bool bleeding = target.IsBleedingOut()
		Float health = target.GetActorValue("Health")

		; Let go of a target that is not in a fight and not down, so a
		; wrong pick (or one saved in an earlier run) does not hold the slot.
		If !bleeding && health > 0.0 && !target.IsInCombat()
			slot.Clear()
			Note("Alias test: enemy " + target.GetFormID() + " is not fighting. Released; looking for another.")
			Return
		EndIf

		; Remind every few seconds which enemy is protected.
		Reminder += 1
		If Reminder >= 8
			Reminder = 0
			Note("Alias test: enemy " + target.GetFormID() + " is quest-protected, health " + (health as Int) + ". Do not hit it.")
		EndIf

		; No ally to down it (a bandit camp has none): after about ten
		; seconds the test downs it itself with script damage, which
		; 79991ad showed does not kill an alias-protected actor.
		Held += 1
		; Switched off in the protect-only build: others must down it.
		If False && !bleeding && health > 0.0 && Held >= 10
			Note("Alias test: downing the enemy by script.")
			target.DamageActorValue("Health", 100000.0)
			Utility.Wait(2.0)
			bleeding = target.IsBleedingOut()
			health = target.GetActorValue("Health")
			If target.IsDead()
				slot.Clear()
				Held = 0
				Note("Alias test: script damage killed it. No result. Looking for another.")
				Return
			EndIf
		EndIf

		; Protect-only build: the rig keeps the enemy protected and does
		; nothing else. Finishing it is left to Oathkeeper's Mercy.
		If bleeding || health <= 0.0
			Tried = True
			Note("Alias test: the protected enemy is down. Use Oathkeeper's Mercy on it.")
		EndIf
	EndIf
EndFunction

Function RunSequence(Actor akTarget, Actor akPlayer, Bool abBleeding, Float afHealth)
	Note("Alias test: enemy is down (bleedout " + YesNo(abBleeding) + ", health " + (afHealth as Int) + "). Kill, then undo the count. Wait ten seconds for the box.")

	; Measured on 79991ad: script damage and a deferred kill did not kill an
	; alias-protected wolf; Kill(player) did, and Animals Killed rose. This
	; build never names the player. It tries Kill naming another actor.

	; Find someone else nearby to name as the killer.
	Actor other = None
	Int i = 0
	While i < 12 && !other
		Actor found = Game.FindRandomActorFromRef(akTarget, 3000.0)
		If found && found != akPlayer && found != akTarget && !found.IsDead()
			other = found
		EndIf
		i += 1
	EndWhile

	Int[] s0 = ReadStats()

	; Measured on 22f3cf4: Kill naming a bystander or the actor itself did
	; not kill. This build tests the maintainer's idea: Kill(player), then
	; take back whatever the statistics gained with IncrementStat and a
	; negative amount. THIS BUILD CHANGES STATISTICS. Never save after it.

	; 1. Script kill that names the player.
	akTarget.Kill(akPlayer)
	Utility.Wait(2.0)
	Bool dead1 = akTarget.IsDead()
	Int[] s1 = ReadStats()

	; 2. Take back each gain in the six kill counters only. Murders,
	; Assaults and bounty are reported, not touched.
	Int undone = 0
	Int k = 0
	While k < 6
		If s1[k] > s0[k]
			Game.IncrementStat(StatName(k), s0[k] - s1[k])
			undone += 1
		EndIf
		k += 1
	EndWhile
	Utility.Wait(1.0)
	Int[] s2 = ReadStats()

	; 3. Read once more a little later, in case the game counts late.
	Utility.Wait(4.0)
	Int[] s3 = ReadStats()

	String text = "Alias test result 4\n\n"
	text += "Enemy " + akTarget.GetFormID() + " (base " + akTarget.GetActorBase().GetFormID() + "), Protected by quest alias only.\n"
	text += "Down: bleedout " + YesNo(abBleeding) + ", health " + (afHealth as Int) + ".\n\n"
	text += "1. Kill naming you: dead " + YesNo(dead1) + ". " + Diff(s0, s1) + "\n\n"
	text += "2. Took back " + undone + " kill counter(s). Compared with the start: " + Diff(s0, s2) + "\n\n"
	text += "3. Five seconds later, compared with the start: " + Diff(s0, s3) + "\n\n"
	text += "Do not save this game."

	Debug.Trace("PacifistAliasTest: " + text)
	Debug.MessageBox(text)
EndFunction

Int[] Function ReadStats()
	Int[] values = new Int[9]
	values[0] = Game.QueryStat("People Killed")
	values[1] = Game.QueryStat("Animals Killed")
	values[2] = Game.QueryStat("Creatures Killed")
	values[3] = Game.QueryStat("Undead Killed")
	values[4] = Game.QueryStat("Daedra Killed")
	values[5] = Game.QueryStat("Automatons Killed")
	values[6] = Game.QueryStat("Murders")
	values[7] = Game.QueryStat("Assaults")
	values[8] = Game.QueryStat("Total Lifetime Bounty")
	Return values
EndFunction

; "No statistic changed." or "CHANGED: Animals Killed 0 to 1."
String Function Diff(Int[] aiBefore, Int[] aiAfter)
	String result = ""
	Int i = 0
	While i < 9
		If aiAfter[i] != aiBefore[i]
			If result != ""
				result += ", "
			EndIf
			result += StatName(i) + " " + aiBefore[i] + " to " + aiAfter[i]
		EndIf
		i += 1
	EndWhile
	If result == ""
		Return "No statistic changed."
	EndIf
	Return "CHANGED: " + result + "."
EndFunction

String Function StatName(Int aiIndex)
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
	ElseIf aiIndex == 6
		Return "Murders"
	ElseIf aiIndex == 7
		Return "Assaults"
	EndIf
	Return "Total Lifetime Bounty"
EndFunction

Function Note(String asText)
	Debug.Notification(asText)
	Debug.Trace("PacifistAliasTest: " + asText)
EndFunction

String Function YesNo(Bool abValue)
	If abValue
		Return "yes"
	EndIf
	Return "no"
EndFunction
