Scriptname PacifistModeCombatOathScript extends PacifistModeOathScript
{The Oath to Relish No Victory. Attach to PacifistModeCombatQuest.

Brawls won, critical strikes, sneak attacks, backstabs and disarming break it.
Ordinary blows do not: the game keeps no count of them.

While the oath holds the player also has the Oathkeeper's Peace power. Used in
an agreed brawl, it brings the opponent to their knees without a blow. The game
then counts a brawl won, and this script takes back that one mark. It never
takes back a brawl won any other way.}

Spell Property PeacePower Auto
{Lesser power, shown in game as Oathkeeper's Peace. Held only while the oath
holds. May be left empty: the oath then works without the power.}

Quest Property BrawlQuest Auto
{DGIntimidateQuest in Skyrim.esm. It runs every ordinary brawl.}

Message Property YieldedMsg Auto
{Corner note (not a message box) shown when the opponent yields. Optional.}

Message Property NoBrawlMsg Auto
{Corner note (not a message box) shown when there is no one to yield. Optional.}

EffectShader Property PeaceShader Auto
{Glow shown on the opponent when they yield. Optional. The glow on the player
belongs to the power itself and shows every time it is used.}

Int Property BRAWL_DEED = 4 AutoReadOnly       ; Brawls Won in DeedStat, the last one
Int Property OPPONENT_ALIAS = 0 AutoReadOnly   ; the opponent's alias on BrawlQuest
Int Property STAGE_FIGHT = 10 AutoReadOnly     ; BrawlQuest: the fight is on
Int Property STAGE_YIELDED = 15 AutoReadOnly   ; BrawlQuest: the opponent is down
Int Property SETTLE_MAX_TICKS = 10 AutoReadOnly ; a settling still open after this is given up
Int Property QUIET_TICKS = 3 AutoReadOnly      ; ticks to wait for a mark once the brawl is over

; The mark comes only when the player has talked to the beaten opponent, which
; may be much later, so it is waited for. This outlives the oath: a mark the
; power causes is taken back even if the oath has ended by then.
Bool YieldPending = False ; the power ended the current brawl and its mark has
                          ; not been taken back yet
Int YieldEpoch = 0        ; goes up when YieldPending ends. CheckDeeds reads the
                          ; counters again if that happened meanwhile.
Int QuietTicks = 0        ; ticks since that brawl ended without a mark

Bool Settling = False     ; SettleYield is running, perhaps on a thread that a
                          ; loaded save has brought back
Int SettleTurn = 0        ; goes up when a settling starts or is given up. A
                          ; given-up one can no longer change anything.
Int SettleTicks = 0       ; polling ticks the current settling has taken

String Function OathName()
	Return "Oath to Relish No Victory"
EndFunction

; ---------------------------------------------------------------------------
; What breaks the oath. DeedMsgs must be in this order. A backstab may raise
; Sneak Attacks and Critical Strikes too, so the more exact name comes first.
; ---------------------------------------------------------------------------

Int Function DeedCount()
	Return 5
EndFunction

String Function DeedStat(Int aiIndex)
	If aiIndex == 0
		Return "Backstabs"
	ElseIf aiIndex == 1
		Return "Sneak Attacks"
	ElseIf aiIndex == 2
		Return "Critical Strikes"
	ElseIf aiIndex == 3
		Return "Weapons Disarmed"
	EndIf
	Return "Brawls Won"
EndFunction

; The one mark the power causes is not a deed. Any other brawl won still is.
Int Function FindDeed()
	Int deed = Parent.FindDeed()
	If deed == BRAWL_DEED
		Int won = Game.QueryStat(DeedStat(BRAWL_DEED))
		If won == 1 && YieldPending
			Return -1
		EndIf
	EndIf
	Return deed
EndFunction

Int Function SettleEpoch()
	Return YieldEpoch
EndFunction

; ---------------------------------------------------------------------------
; Oathkeeper's Peace
; ---------------------------------------------------------------------------

; Called by PacifistModePeaceEffectScript when the player uses the power. The
; power is cast on the player, never on the opponent: the game ends a brawl as
; cheating when the player's magic touches the opponent.
;
; During a brawl the game makes the opponent Essential, so losing all health
; brings them to their knees and cannot kill them. That is also how a brawl is
; won by hand, so everything after it is the game's own. If they are not
; Essential, nothing is done.
Function MakeYield()
	; A deed already done is judged first, and ends the oath's powers.
	CheckDeeds()

	Actor opponent = FindOpponent()
	Float health = 0.0
	If opponent
		health = opponent.GetActorValue("Health")
	EndIf
	Bool allowed = opponent && health > 0.0 && CanYield(opponent)

	; Action boundary: no outside calls between this check and the blow.
	If !allowed || !IsOathHeld() || YieldPending
		If NoBrawlMsg
			NoBrawlMsg.Show()
		EndIf
		Return
	EndIf
	YieldPending = True
	QuietTicks = 0
	opponent.DamageActorValue("Health", health + 10.0)

	; At most about three seconds.
	Int tries = 0
	While tries < 15 && BrawlQuest.GetStage() < STAGE_YIELDED
		Utility.Wait(0.2)
		tries += 1
	EndWhile
	Bool yielded = BrawlQuest.GetStage() >= STAGE_YIELDED
	Debug.Trace("PacifistMode: " + OathName() + ": peace on " + opponent + ", health was " + health + ", yielded " + yielded + ", brawl stage " + BrawlQuest.GetStage())
	If yielded
		; Only a glow. It is not magic on the opponent, so it is not cheating.
		If PeaceShader
			PeaceShader.Play(opponent, 3.0)
		EndIf
		If YieldedMsg
			YieldedMsg.Show()
		EndIf
	EndIf
EndFunction

; The opponent in a brawl that is being fought now, or None.
Actor Function FindOpponent()
	If !BrawlQuest || !BrawlQuest.IsRunning()
		Return None
	EndIf
	ReferenceAlias slot = BrawlQuest.GetAlias(OPPONENT_ALIAS) as ReferenceAlias
	If !slot
		Return None
	EndIf
	Return slot.GetActorReference()
EndFunction

; False once the opponent is down, so a brawl won by hand stays won by hand.
Bool Function CanYield(Actor akOpponent)
	If akOpponent.IsDead() || akOpponent.IsBleedingOut() || !akOpponent.IsEssential()
		Return False
	EndIf
	Int stage = BrawlQuest.GetStage()
	Return stage >= STAGE_FIGHT && stage < STAGE_YIELDED
EndFunction

; Takes back the mark once it is there. If the brawl ends without one, stops
; waiting for it.
Function SettleYield()
	If !YieldPending || Settling
		Return
	EndIf
	Settling = True
	SettleTicks = 0
	SettleTurn += 1
	Int turn = SettleTurn

	Bool open = BrawlQuest && BrawlQuest.IsRunning()
	Int won = Game.QueryStat(DeedStat(BRAWL_DEED))
	; The calls above can yield, so check that this is still the only one
	; running before using what they returned.
	If SettleTurn != turn
		Return
	EndIf
	If won > 0
		Game.IncrementStat(DeedStat(BRAWL_DEED), -1)
		If SettleTurn == turn
			EndYield()
		EndIf
		Debug.Trace("PacifistMode: " + OathName() + ": taken back Brawls Won 1 of " + won)
	ElseIf open
		QuietTicks = 0
	Else
		QuietTicks += 1
		If QuietTicks >= QUIET_TICKS
			EndYield()
			Debug.Trace("PacifistMode: " + OathName() + ": the brawl ended without a mark")
		EndIf
	EndIf
	If SettleTurn == turn
		Settling = False
	EndIf
EndFunction

Function EndYield()
	YieldPending = False
	YieldEpoch += 1
EndFunction

Function OnTick()
	If Settling
		; Normally over well within one tick. If its thread is gone, give it up
		; so that the mark can still be taken back.
		SettleTicks += 1
		If SettleTicks < SETTLE_MAX_TICKS
			Return
		EndIf
		SettleTurn += 1
		Settling = False
		Debug.Trace("PacifistMode: " + OathName() + ": unfinished settling given up")
	EndIf
	SettleYield()
EndFunction

; Keeps ticking after the oath has ended for as long as a mark is waited for.
Function Reschedule()
	Parent.Reschedule()
	If YieldPending && !IsOathHeld()
		RegisterForSingleUpdate(PollInterval)
	EndIf
EndFunction

; Adds the power while the oath holds and takes it away otherwise.
Function SyncPowers(Bool abAnnounce)
	Parent.SyncPowers(abAnnounce)
	Actor player = Game.GetPlayer()
	If !PeacePower || !player
		Return
	EndIf
	Bool has = player.HasSpell(PeacePower)
	If IsOathHeld()
		If !has
			player.AddSpell(PeacePower, abAnnounce)
		EndIf
	ElseIf has
		player.RemoveSpell(PeacePower)
	EndIf
EndFunction
