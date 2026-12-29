Scriptname PacifistAliasTestScript extends Quest
{EXPERIMENT ONLY. NOT FOR MERGE OR RELEASE. Not part of PacifistMode.esp.

Attach to the start-game-enabled quest PacifistAliasTestQuest in the
throwaway plugin PacifistAliasTest.esp. That quest has one reference alias,
the first one created (alias ID 0), with Optional and Protected ticked and
no reference filled.

It keeps one nearby hostile actor Protected through the alias until someone
else has put it in bleedout. The player then uses Oathkeeper's Mercy on it.

This build has two tests (M6 in docs/MERCY.md). Which one runs depends on the
player when the protected enemy goes down:

- Crouching: a real kill in the same moment. A harmless skeleton is placed
  beside the player and killed in the player's name the instant the mercy
  kills the enemy. The oath must judge the player for the skeleton only.
- Standing: a save in the middle of a mercy. The instant the mercy kills the
  enemy, the game is asked for a new save. Loading that save must not judge
  the player, and the kill counters must end where they started.

It changes no statistic itself, but the skeleton is a real kill: never save
after that test. It runs once per load. Results go to the script log.}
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

		If bleeding || health <= 0.0
			Tried = True
			Finished = True
			If player.IsSneaking()
				RunSameMoment(target, player)
			Else
				RunMidSave(target)
			EndIf
		EndIf
	EndIf
EndFunction

Function RunSameMoment(Actor akTarget, Actor akPlayer)
	; 0002D1DE EncSkeleton01Melee1H (undead; the wolf is an animal)
	String kind = "skeleton"
	Int victimID = 0x0002D1DE

	Actor victim = akPlayer.PlaceAtMe(Game.GetForm(victimID)) as Actor
	If !victim
		Note("Same-moment test: could not place the " + kind + ". No result; load the save again.")
		Return
	EndIf
	; Harmless, still, and nobody's enemy.
	victim.RemoveFromAllFactions()
	victim.SetActorValue("Aggression", 0.0)
	victim.StopCombat()
	victim.SetUnconscious(True)

	Int[] s0 = ReadStats()
	Note("Same-moment test: " + kind + " ready. Use Oathkeeper's Mercy on the kneeling enemy now.")

	; Watch closely, with no pause, so that the second kill lands while the
	; controller is still correcting the first. Gives up after two minutes.
	Float limit = Utility.GetCurrentRealTime() + 120.0
	Int looks = 0
	While !akTarget.IsDead() && Utility.GetCurrentRealTime() < limit
		looks += 1
	EndWhile
	If !akTarget.IsDead()
		Note("Same-moment test: no mercy in two minutes. No result; load the save again.")
		Return
	EndIf
	If victim.IsDead()
		Note("Same-moment test: the " + kind + " was already dead. No result; load the save again.")
		Return
	EndIf
	victim.Kill(akPlayer)

	Float killedAt = Utility.GetCurrentRealTime()
	Bool victimDead = victim.IsDead()
	Int[] s1 = ReadStats()
	Debug.Trace("PacifistAliasTest: same-moment test, " + kind + " killed in the player's name at " + killedAt + ", dead " + YesNo(victimDead) + ". Straight after: " + Diff(s0, s1))
	Utility.Wait(6.0)
	Int[] s2 = ReadStats()
	Debug.Trace("PacifistAliasTest: same-moment test, six seconds later: " + Diff(s0, s2))
EndFunction
; Everything after RequestSave runs twice: once in this game, and again when the
; new save is loaded, because the save stores this script where it stood. If the
; controller's "mercy on" line also appears again after loading, the save was
; made while the mercy was still being corrected, which is the case wanted.
Function RunMidSave(Actor akTarget)
	Int[] s0 = ReadStats()
	Note("Mid-save test: ready. Use Oathkeeper's Mercy on the kneeling enemy now.")

	Float limit = Utility.GetCurrentRealTime() + 120.0
	Int looks = 0
	While !akTarget.IsDead() && Utility.GetCurrentRealTime() < limit
		looks += 1
	EndWhile
	If !akTarget.IsDead()
		Note("Mid-save test: no mercy in two minutes. No result; load the save again.")
		Return
	EndIf
	Game.RequestSave()
	Debug.Trace("PacifistAliasTest: mid-save test, save requested. " + Diff(s0, ReadStats()))
	Utility.Wait(12.0)
	Debug.Trace("PacifistAliasTest: mid-save test, twelve seconds later: " + Diff(s0, ReadStats()) + " Oath state " + OathState() + ".")
	Note("Mid-save test: finished. Oath state " + OathState() + ".")
EndFunction

; Asks the PacifistMode controller (quest 000D64 in PacifistMode.esp).
String Function OathState()
	PacifistModeControllerScript controller = Game.GetFormFromFile(0x00000D64, "PacifistMode.esp") as PacifistModeControllerScript
	If !controller
		Return "unknown"
	ElseIf controller.IsOathActive()
		Return "holds"
	ElseIf controller.IsJudged()
		Return "judged"
	EndIf
	Return "none"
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
