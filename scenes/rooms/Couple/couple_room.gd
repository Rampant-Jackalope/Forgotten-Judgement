extends Node3D

func _on_callback_door_interacted(_door: Node3D, interactor: Interactor, _pop: Callable) -> void:
	PlayerPositionMarkers.transition("Couple_Outside")

	if Dialogic.VAR.COUPLE.FIGHT_IN_PROGRESS:
		interactor.player.run_locked_dialogue("misc-popups", "couple_fight_on_entry")
