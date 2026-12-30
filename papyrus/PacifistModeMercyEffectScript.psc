Scriptname PacifistModeMercyEffectScript extends ActiveMagicEffect
{Attach to the magic effect of the Oathkeeper's Mercy lesser power. When the
bolt strikes an actor, asks the controller to grant mercy to that actor. The
controller decides whether anything happens.}

PacifistModeLifeOathScript Property Controller Auto
{Fill with PacifistModeLifeQuest.}

Event OnEffectStart(Actor akTarget, Actor akCaster)
	If Controller && akCaster == Game.GetPlayer()
		Controller.GrantMercy(akTarget)
	EndIf
EndEvent
