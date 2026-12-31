Scriptname PacifistModePeaceEffectScript extends ActiveMagicEffect
{Attach to the magic effect of the Oathkeeper's Peace lesser power, which the
player casts on themselves. The controller decides whether anything happens.}

PacifistModeCombatOathScript Property Controller Auto
{Fill with PacifistModeCombatQuest.}

Event OnEffectStart(Actor akTarget, Actor akCaster)
	If Controller && akCaster == Game.GetPlayer()
		Controller.MakeYield()
	EndIf
EndEvent
