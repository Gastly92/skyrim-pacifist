Scriptname PacifistModePlayerAliasScript extends ReferenceAlias
{Attach to the player alias on each oath's quest. Tells that oath whenever a
save is loaded.}

Event OnPlayerLoadGame()
	PacifistModeOathScript oath = GetOwningQuest() as PacifistModeOathScript
	If oath
		oath.HandleGameLoaded()
	EndIf
EndEvent
