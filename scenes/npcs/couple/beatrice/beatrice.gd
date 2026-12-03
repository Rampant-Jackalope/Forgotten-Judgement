@tool
extends "res://scenes/npcs/couple/couple_npc_base.gd"

func _ready() -> void:
	_self = DialogicFlags.Npc.COUPLE_GIRL
	super()

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	self._on_interaction(interactor)

func _partner() -> DialogicFlags.Npc:
	return DialogicFlags.Npc.COUPLE_GUY

func _get_timeline_prefix() -> String:
	return "couple/girl/"
