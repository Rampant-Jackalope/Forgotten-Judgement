@tool
extends ScaffoldedNpc

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	interactor.player.run_locked_dialogue("enki/main")
