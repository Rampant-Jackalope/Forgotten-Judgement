extends Node3D

@export var interactables: Dictionary[Inspectable, MeshInstance3D]
var highlight_shader: Shader = preload("res://shaders/interactable_highlight.gdshader")

func _ready() -> void:
	assert(highlight_shader != null)
	for inspectable: Inspectable in interactables:
		var mesh = interactables[inspectable]

		var shader_mat: ShaderMaterial = ShaderMaterial.new()
		shader_mat.shader = highlight_shader
		mesh.material_overlay = shader_mat
		inspectable.highlight_on.connect(func():
			mesh.set_instance_shader_parameter("enabled", true)
		)
		inspectable.highlight_off.connect(func():
			mesh.set_instance_shader_parameter("enabled", false)
		)
