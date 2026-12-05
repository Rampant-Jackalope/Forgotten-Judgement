extends Node3D

@export var highlight_material: ShaderMaterial

func _ready() -> void:
	assert(highlight_material is ShaderMaterial, "No highlight material assigned")

	for mesh in Util.get_descendants_depthfirst(self, func(v): return v is MeshInstance3D) as Array[MeshInstance3D]:
		mesh.material_overlay = highlight_material

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	interactor.player.run_locked_dialogue("enki/warnings")

func _highlight_on():
	set_highlight(true)

func _highlight_off():
	set_highlight(false)

func set_highlight(enabled: bool):
	for mesh in Util.get_descendants_depthfirst(self, func(v): return v is MeshInstance3D):
		mesh.set_instance_shader_parameter("enabled", enabled)