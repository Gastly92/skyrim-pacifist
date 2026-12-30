Scriptname PacifistModeMenuEffectScript extends ActiveMagicEffect
{Attach to the magic effect of each oath's lesser power. Opens that oath's menu
when the player uses the power.}

PacifistModeOathScript Property Controller Auto
{Fill with the oath's quest.}

Event OnEffectStart(Actor akTarget, Actor akCaster)
	If Controller && akCaster == Game.GetPlayer()
		Controller.OpenMenu()
	EndIf
EndEvent
