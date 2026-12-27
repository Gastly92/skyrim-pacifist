Scriptname PacifistModeMenuEffectScript extends ActiveMagicEffect
{Attach to the magic effect of the Oath to Take No Life lesser power. Opens the
controller's menu when the player uses the power.}

PacifistModeControllerScript Property Controller Auto
{Fill with PacifistModeQuest.}

Event OnEffectStart(Actor akTarget, Actor akCaster)
	If Controller && akCaster == Game.GetPlayer()
		Controller.OpenMenu()
	EndIf
EndEvent
