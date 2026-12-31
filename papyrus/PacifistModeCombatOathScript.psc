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
Int Property STAGE_WON = 100 AutoReadOnly      ; BrawlQuest: counts the brawl won, then ends it
Int Property MAX_TICKS = 10 AutoReadOnly       ; anything still unfinished after this is given up
Int Property LOST_TICKS = 3 AutoReadOnly       ; ticks a running brawl may be without an opponent

; The mark comes only when the player has talked to the beaten opponent, which
; may be much later, so it is waited for. This outlives the oath: a mark the
; power causes is taken back even if the oath has ended by then.
;
; It is waited for in one brawl only: the one in which YieldOpponent was seen to
; yield. When that brawl ends without a mark, or another one is found in its
; place, the wait is over and any mark is judged.
Bool YieldPending = False ; the opponent was seen to yield to the power, and that
                          ; brawl's mark has not been dealt with yet
Actor YieldOpponent = None ; who yielded, or is being made to
Int YieldEpoch = 0        ; goes up around every take-back. CheckDeeds reads the
                          ; counters again if that happened meanwhile.
Int LostTicks = 0         ; ticks the brawl has been running without an opponent

Bool YieldTrying = False  ; MakeYield is waiting to see the opponent yield
Int TryTicks = 0          ; ticks that has taken

Bool TakingBack = False   ; the mark is being taken back. No check is made.
Int TakeTurn = 0          ; goes up when a take-back starts or is given up. A
                          ; given-up one can no longer change anything.
Int TakeTicks = 0         ; ticks the current take-back has taken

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

Bool Function IsSettling()
	Return TakingBack
EndFunction

Int Function SettleEpoch()
	Return YieldEpoch
EndFunction

; At most about three seconds.
Function WaitUntilSettled()
	Int tries = 0
	While TakingBack && tries < 15
		Utility.Wait(0.2)
		tries += 1
	EndWhile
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
	If !allowed || !IsOathHeld() || YieldPending || YieldTrying
		If NoBrawlMsg
			NoBrawlMsg.Show()
		EndIf
		Return
	EndIf
	YieldTrying = True
	TryTicks = 0
	YieldOpponent = opponent
	opponent.DamageActorValue("Health", health + 10.0)

	; At most about three seconds. Nothing is forgiven unless the yield is seen:
	; without it, a mark that follows is judged like any other.
	Bool yielded = HasYielded(opponent)
	Int tries = 0
	While tries < 15 && !yielded
		Utility.Wait(0.2)
		yielded = HasYielded(opponent)
		tries += 1
	EndWhile
	If yielded && YieldOpponent == opponent
		YieldPending = True
		LostTicks = 0
	EndIf
	YieldTrying = False
	Reschedule()
	Debug.Trace("PacifistMode: " + OathName() + ": peace on " + opponent + ", health was " + health + ", yielded " + yielded + ", brawl stage " + BrawlQuest.GetStage())
	If yielded
		; Only a glow. It is not magic on the opponent, so it is not cheating.
		If PeaceShader
			PeaceShader.Play(opponent, 3.0)
		EndIf
		If YieldedMsg
			YieldedMsg.Show()
		EndIf
	ElseIf NoBrawlMsg
		NoBrawlMsg.Show()
	EndIf
EndFunction

; True when this opponent is down in the brawl that is running, and it has not
; been won yet.
Bool Function HasYielded(Actor akOpponent)
	If FindOpponent() != akOpponent || !akOpponent.IsBleedingOut()
		Return False
	EndIf
	Int stage = BrawlQuest.GetStage()
	Return stage >= STAGE_YIELDED && stage < STAGE_WON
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

; Takes back the mark once it is there, or stops waiting for it.
;
; The brawl quest counts the brawl won and only then ends itself. So once it is
; seen to have ended, its mark is there or will never come.
;
; Known limit, accepted by the maintainer: a mark found after the end is taken to
; be from the watched brawl, but the game does not say whose it is. If scripts
; stalled from before that brawl ended without a mark until another had been won
; and had ended, the other one's mark would be taken back.
Function SettleYield()
	If !YieldPending || TakingBack
		Return
	EndIf
	Int turn = TakeTurn

	; In this order: see above. FindOpponent names someone only while the brawl
	; is running, so the stage read before it is then a running brawl's.
	Bool running = BrawlQuest && BrawlQuest.IsRunning()
	Actor opponent = None
	Int stage = 0
	If running
		stage = BrawlQuest.GetStage()
		opponent = FindOpponent()
	EndIf
	Int won = Game.QueryStat(DeedStat(BRAWL_DEED))

	; The calls above can yield, so check the state again. From here to
	; IncrementStat there are no outside calls.
	If !YieldPending || TakingBack || TakeTurn != turn
		Return
	EndIf
	If running && !opponent
		; Starting up or closing down. Decide on a later tick.
		LostTicks += 1
		If LostTicks >= LOST_TICKS
			EndYield("the opponent is gone")
		EndIf
		Return
	EndIf
	LostTicks = 0
	If running && (opponent != YieldOpponent || stage < STAGE_YIELDED)
		EndYield("another brawl has begun")
		Return
	EndIf
	If won <= 0
		If !running
			EndYield("the brawl ended without a mark")
		EndIf
		Return
	EndIf

	; The wait ends before the counter is touched, so nothing that happens to
	; this thread can lead to a second take-back.
	TakingBack = True
	TakeTicks = 0
	TakeTurn += 1
	turn = TakeTurn
	YieldPending = False
	YieldOpponent = None
	YieldEpoch += 1
	Game.IncrementStat(DeedStat(BRAWL_DEED), -1)
	If TakeTurn == turn
		YieldEpoch += 1
		TakingBack = False
	EndIf
	Debug.Trace("PacifistMode: " + OathName() + ": taken back Brawls Won 1 of " + won + ", brawl running " + running + ", stage " + stage)
EndFunction

; Stops waiting for a mark without taking one back.
Function EndYield(String asWhy)
	YieldPending = False
	YieldOpponent = None
	YieldEpoch += 1
	Debug.Trace("PacifistMode: " + OathName() + ": no mark to take back, " + asWhy)
EndFunction

Function OnTick()
	If TakingBack
		; Normally over well within one tick. If its thread is gone, the oath
		; must not stay unwatched. The mark is not tried again: if it is still
		; there, it is judged.
		TakeTicks += 1
		If TakeTicks >= MAX_TICKS
			TakeTurn += 1
			YieldEpoch += 1
			TakingBack = False
			Debug.Trace("PacifistMode: " + OathName() + ": unfinished take-back given up")
		EndIf
	EndIf
	If YieldTrying
		TryTicks += 1
		If TryTicks >= MAX_TICKS
			YieldTrying = False
			YieldOpponent = None
		EndIf
	EndIf
	SettleYield()
EndFunction

; Keeps ticking after the oath has ended for as long as a mark is waited for.
Function Reschedule()
	Parent.Reschedule()
	If (YieldPending || YieldTrying) && !IsOathHeld()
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
