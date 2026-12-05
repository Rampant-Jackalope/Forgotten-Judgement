extends Node3D

func _on_exit_door_interacted(_door: Node3D, _interactor: Interactor, _pop: Callable) -> void:
	PlayerPositionMarkers.transition("Enki_Outside")