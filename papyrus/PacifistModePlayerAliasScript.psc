Scriptname PacifistModePlayerAliasScript extends ReferenceAlias
{Attach to the player alias on PacifistModeQuest. Asks the controller to
reconcile whenever a save is loaded.}

Event OnPlayerLoadGame()
	PacifistModeControllerScript controller = GetOwningQuest() as PacifistModeControllerScript
	If controller
		controller.HandleGameLoaded()
	EndIf
EndEvent
