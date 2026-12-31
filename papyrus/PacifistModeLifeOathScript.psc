Scriptname PacifistModeLifeOathScript extends PacifistModeOathScript
{The Oath to Take No Life. Attach to PacifistModeLifeQuest. What it shares with the
other oaths (swearing, watching, judgement, loading) is in
PacifistModeOathScript.

A kill, a trapped soul or a plucked pair of wings breaks it.

While the oath holds the player also has the Oathkeeper's Mercy power. Cast at
a hostile enemy that is down and cannot otherwise die, it finishes that enemy
with a script kill in the player's name and then takes back the one kill count
that added (decision P13 in docs/PROTECTED.md).

GrantMercy is the only place here that changes a counter: it lowers by one each
kill counter that its own kill has just raised (one for most enemies, two for a
vampire, a dremora or a rabbit). A count it cannot tie to that kill is left
alone, and the oath judges it.}

Spell Property PacifistModeMercyPower Auto
{Lesser power, shown in game as Oathkeeper's Mercy. Held only while the oath
holds. May be left empty: the oath then works without the power.}

Message Property PacifistModeMercyGrantedMsg Auto
{Corner note (not a message box) shown when mercy was granted. Optional.}

Message Property PacifistModeMercyRefusedMsg Auto
{Corner note (not a message box) shown when the power struck someone it
cannot act on. Optional.}

Int Property MERCY_MAX_TICKS = 10 AutoReadOnly ; a mercy kill still open after this is given up

Bool MercyRunning           ; GrantMercy is running
Bool MercyCounting          ; a mercy kill is being made and its count is not
                            ; yet taken back. CheckDeeds stands aside.
Int MercyEpoch              ; goes up when a mercy kill starts or is given up.
                            ; A counter reading that spans a change is not
                            ; used, and a given-up kill can correct nothing.
Int MercyTicks              ; polling ticks the current mercy kill has taken

; ---------------------------------------------------------------------------
; What breaks the oath. DeedMsgs must be in this order. The first six are the
; kill counters, in the order used by every array in this script.
; ---------------------------------------------------------------------------

String Function OathName()
	Return "Oath to Take No Life"
EndFunction

Int Function DeedCount()
	Return 9
EndFunction

String Function DeedStat(Int aiIndex)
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
		Return "Souls Trapped"
	ElseIf aiIndex == 7
		Return "Wings Plucked"
	EndIf
	; Usually rises together with Animals Killed, which is then the one named.
	; Watched in case it can ever rise alone.
	Return "Bunnies Slaughtered"
EndFunction

Int[] Function ReadCounters()
	Int[] values = new Int[6]
	Int i = 0
	While i < 6
		values[i] = Game.QueryStat(DeedStat(i))
		i += 1
	EndWhile
	Return values
EndFunction

; ---------------------------------------------------------------------------
; How mercy fits into the shared part
; ---------------------------------------------------------------------------

Bool Function IsSettling()
	Return MercyCounting
EndFunction

Int Function SettleEpoch()
	Return MercyEpoch
EndFunction

Function OnTick()
	If MercyCounting
		; Normally over within a few ticks. If the thread that was doing it
		; is gone, give up without touching any counter, so that the oath is
		; not left unwatched.
		MercyTicks += 1
		If MercyTicks >= MERCY_MAX_TICKS
			AbandonMercy()
		EndIf
	EndIf
EndFunction

Function OnLoaded()
	; A save can be written while a mercy kill is in flight. Its thread is
	; stored in the save with it and carries on from the same line, so
	; nothing is corrected here: this function cannot know how far it got.
	; If the thread does not come back, OnTick gives the kill up.
	If !MercyCounting
		MercyRunning = False
	EndIf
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
; It is taken back only if the target is dead and the game names the player as
; its killer, and only from the counters that a kill of the target's own kind
; raises (KindsOf), by one each. If a kill of the player's own lands in the same
; moment, its count is left over after the correction, and CheckDeeds judges it.
Function GrantMercy(Actor akTarget)
	If MercyRunning
		Return
	EndIf
	MercyRunning = True

	; A kill the player made is judged first, and ends the oath's powers.
	CheckDeeds()

	Actor player = Game.GetPlayer()
	Bool allowed = IsOathHeld() && CanReceiveMercy(akTarget, player)
	Int[] before
	Int[] kinds
	Bool rabbit = False
	Int bunniesBefore = 0
	If allowed
		rabbit = IsRabbit(akTarget)
		kinds = KindsOf(akTarget)
		before = ReadCounters()
		bunniesBefore = Game.QueryStat("Bunnies Slaughtered")
	EndIf

	; Action boundary. From here to Kill() there are no outside calls, so the
	; state checked here is the state the kill is made under.
	If !allowed || !IsOathHeld() || MercyCounting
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

	; Wait up to about a second for the game to count the kill, then take it
	; back, unless this kill was given up in the meantime.
	Int[] seen = before
	Int[] taken = new Int[6]
	If dead && killer == player
		Bool counted = False
		tries = 0
		While tries < 5 && !counted
			If tries > 0
				Utility.Wait(0.2)
			EndIf
			seen = ReadCounters()
			counted = IsCounted(before, seen, kinds)
			tries += 1
		EndWhile

		Int i = 0
		While i < 6
			If kinds[i] > 0 && seen[i] > before[i] && MercyCounting && MercyEpoch == epoch
				Game.IncrementStat(DeedStat(i), -1)
				taken[i] = 1
			EndIf
			i += 1
		EndWhile
		; A rabbit is counted a second time under its own name. No other target
		; is, so for any other the counter is left for CheckDeeds.
		If rabbit && taken[1] == 1 && Game.QueryStat("Bunnies Slaughtered") > bunniesBefore && MercyCounting && MercyEpoch == epoch
			Game.IncrementStat("Bunnies Slaughtered", -1)
		EndIf
	EndIf
	If MercyEpoch == epoch
		MercyCounting = False
		MercyRunning = False
	EndIf
	Debug.Trace("PacifistMode: mercy on " + akTarget + ", dead " + dead + ", killer " + killer + ", before " + beforeText + "; seen " + Describe(seen) + "; taken back " + Describe(taken))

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

; True only for the race of every rabbit in Skyrim.esm. A rabbit of any other
; race is not known here, and its second count is then judged.
Bool Function IsRabbit(Actor akTarget)
	Race rabbitRace = Game.GetForm(0x0006DC99) as Race     ; HareRace
	Return rabbitRace && akTarget.GetRace() == rabbitRace
EndFunction

; True once every counter that a kill of this kind raises has gone up.
; For a target of no known kind, true once exactly one counter has gone up; that
; counter is then marked in aiKinds as the target's.
Bool Function IsCounted(Int[] aiBefore, Int[] aiAfter, Int[] aiKinds)
	Int known = 0
	Int missing = 0
	Int rose = 0
	Int last = 0
	Int i = 0
	While i < 6
		If aiKinds[i] > 0
			known += 1
			If aiAfter[i] <= aiBefore[i]
				missing += 1
			EndIf
		EndIf
		If aiAfter[i] > aiBefore[i]
			rose += 1
			last = i
		EndIf
		i += 1
	EndWhile
	If known > 0
		Return missing == 0
	EndIf
	If rose == 1
		aiKinds[last] = 1
		Return True
	EndIf
	Return False
EndFunction

; Which counters a kill of this actor raises, from the ActorType keywords in
; Skyrim.esm: 1 for each that it raises, in counter order. Measured: a wolf and
; a hare raise Animals, a skeleton Undead, Alduin Creatures, a vampire People and
; Undead, a dremora People and Daedra. Most kinds also carry ActorTypeCreature,
; which counts only when it stands alone.
Int[] Function KindsOf(Actor akTarget)
	Int[] kinds = new Int[6]
	Int matches = 0
	If HasType(akTarget, 0x00013794)     ; ActorTypeNPC
		kinds[0] = 1
		matches += 1
	EndIf
	If HasType(akTarget, 0x00013798)     ; ActorTypeAnimal
		kinds[1] = 1
		matches += 1
	EndIf
	If HasType(akTarget, 0x00013796)     ; ActorTypeUndead
		kinds[3] = 1
		matches += 1
	EndIf
	If HasType(akTarget, 0x00013797)     ; ActorTypeDaedra
		kinds[4] = 1
		matches += 1
	EndIf
	If HasType(akTarget, 0x0001397A)     ; ActorTypeDwarven
		kinds[5] = 1
		matches += 1
	EndIf
	If matches == 0 && HasType(akTarget, 0x00013795)     ; ActorTypeCreature
		kinds[2] = 1
	EndIf
	Return kinds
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
; Bounded: OnTick gives an unfinished one up after MERCY_MAX_TICKS.
Function WaitUntilSettled()
	Int tries = 0
	While MercyCounting && tries < 75
		Utility.Wait(0.2)
		tries += 1
	EndWhile
EndFunction

; Adds the mercy power while the oath holds and takes it away otherwise.
Function SyncPowers(Bool abAnnounce)
	Parent.SyncPowers(abAnnounce)
	Actor player = Game.GetPlayer()
	If !PacifistModeMercyPower || !player
		Return
	EndIf
	Bool has = player.HasSpell(PacifistModeMercyPower)
	If IsOathHeld()
		If !has
			player.AddSpell(PacifistModeMercyPower, abAnnounce)
		EndIf
	ElseIf has
		player.RemoveSpell(PacifistModeMercyPower)
	EndIf
EndFunction

String Function Describe(Int[] aiValues)
	Return "People " + aiValues[0] + ", Animals " + aiValues[1] + ", Creatures " + aiValues[2] + ", Undead " + aiValues[3] + ", Daedra " + aiValues[4] + ", Automatons " + aiValues[5]
EndFunction
