extends Node3D

@export var _planters: Dictionary[Interactable, MeshInstance3D]
@export var highlight_shader: Shader 
@export var death_audio_stream_player: AudioStreamPlayer
@export var hurt_audio_stream_player: AudioStreamPlayer

var _touch_count: int = 0

func _ready() -> void:
	assert(death_audio_stream_player != null)
	assert(highlight_shader != null)
	for planter: Interactable in _planters:
		var mesh = _planters[planter]

		var shader_mat: ShaderMaterial = ShaderMaterial.new()
		shader_mat.shader = highlight_shader
		mesh.material_overlay = shader_mat
		planter.interacted.connect(func(_interactor: Interactor, _pop: Callable):
				_touch_count += 1
				if _touch_count >= 5:
					_touch_count = 0
					death_audio_stream_player.play()
					PlayerPositionMarkers.transition("Generic_Player_Death")
				else:
					hurt_audio_stream_player.play()
					
		)
		planter.highlight_on.connect(func():
			mesh.set_instance_shader_parameter("enabled", true)
		)
		planter.highlight_off.connect(func():
			mesh.set_instance_shader_parameter("enabled", false)
		)
