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
downed, then tries three calls in turn, stopping at the first that kills:
  1. script damage (DamageActorValue)
  2. a deferred kill (StartDeferredKill, damage, EndDeferredKill)
  3. Kill(player)
and shows the statistics before and after each. It runs once per load of a
save: to repeat, load the save again. Run it on a save with no oath sworn,
so the PacifistMode controller is not also acting.}

Bool Busy            ; a tick is running
Bool Finished        ; the sequence has run; nothing more is done
Bool Tried           ; the sequence was started on the current target
Bool WarnedNoAlias   ; "alias not found" was shown once
Int Reminder         ; ticks since the last reminder note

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
			Note("Alias test: enemy " + target.GetFormID() + " is now quest-protected. Do not hit it. Let others bring it down.")
		EndIf
		Return
	EndIf

	If target.IsDead()
		; Died before the sequence ran: most likely the player killed it.
		slot.Clear()
		Tried = False
		Note("Alias test: the enemy died before it was downed. Looking for another.")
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

		If bleeding || health <= 0.0
			Tried = True
			RunSequence(target, player, bleeding, health)
			Finished = True
		EndIf
	EndIf
EndFunction

Function RunSequence(Actor akTarget, Actor akPlayer, Bool abBleeding, Float afHealth)
	Note("Alias test: enemy is down (bleedout " + YesNo(abBleeding) + ", health " + (afHealth as Int) + "). Trying three calls. Wait for the box.")

	Int[] s0 = ReadStats()

	; 1. Script damage. No attacker is named.
	akTarget.DamageActorValue("Health", 100000.0)
	Utility.Wait(2.0)
	Bool dead1 = akTarget.IsDead()
	Int[] s1 = ReadStats()

	; 2. Deferred kill: hold the death, damage, release it.
	Bool dead2 = dead1
	If !dead1
		akTarget.StartDeferredKill()
		Utility.Wait(0.5)
		akTarget.DamageActorValue("Health", 100000.0)
		Utility.Wait(0.5)
		akTarget.EndDeferredKill()
		Utility.Wait(2.0)
		dead2 = akTarget.IsDead()
	EndIf
	Int[] s2 = ReadStats()

	; 3. Script kill that names the player as the killer.
	Bool dead3 = dead2
	If !dead2
		akTarget.Kill(akPlayer)
		Utility.Wait(2.0)
		dead3 = akTarget.IsDead()
	EndIf
	Int[] s3 = ReadStats()

	String text = "Alias test result\n\n"
	text += "Enemy " + akTarget.GetFormID() + ", Protected by quest alias only.\n"
	text += "Down: bleedout " + YesNo(abBleeding) + ", health " + (afHealth as Int) + ".\n\n"
	text += "1. Script damage: dead " + YesNo(dead1) + ". " + Diff(s0, s1) + "\n\n"
	If dead1
		text += "2. Deferred kill: not tried.\n\n"
	Else
		text += "2. Deferred kill: dead " + YesNo(dead2) + ". " + Diff(s1, s2) + "\n\n"
	EndIf
	If dead2
		text += "3. Kill naming you: not tried.\n\n"
	Else
		text += "3. Kill naming you: dead " + YesNo(dead3) + ". " + Diff(s2, s3) + "\n\n"
	EndIf
	text += "Overall: " + Diff(s0, s3)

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
