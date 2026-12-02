@tool
extends ScaffoldedNpc

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	if !DialogicFlags.has_talked_to(DialogicFlags.Npc.COUPLE_GIRL):
		if DialogicFlags.has_talked_to(DialogicFlags.Npc.COUPLE_GUY):
			interactor.player.run_locked_dialogue("couple/girl/intro_second")
		else:
			interactor.player.run_locked_dialogue("couple/girl/intro_first")

	interactor.player.run_locked_dialogue("couple/girl/idle")
