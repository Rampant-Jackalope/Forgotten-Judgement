@tool
extends "res://scenes/npcs/couple/couple_npc_base.gd"

func _ready() -> void:
	_self = DialogicFlags.Npc.COUPLE_GIRL
	super()

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	self._on_interaction(interactor)

func _run_infer_route(player: Player3D) -> void:
	pass

func _run_direct_route(player: Player3D) -> void:
	pass

func _run_lie_route(player: Player3D) -> void:
	pass
