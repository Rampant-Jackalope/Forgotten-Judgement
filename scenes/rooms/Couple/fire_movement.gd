extends Node3D

@export var flames: Array[MeshInstance3D] = []
@export var fire_light: OmniLight3D

var time: float = 0.0

func _ready() -> void:
	assert(fire_light != null, "No light assigned")
	assert(flames.size() > 0, "No flames assigned")

func _process(delta):
	time += delta

	for i in range(flames.size()):
		var phase = time * 4.0 + i * 2.0

		flames[i].scale.y = 1.0 + sin(phase) * 0.08
		flames[i].scale.x = 1.0 + cos(phase) * 0.04
		flames[i].rotation.z = sin(phase) * 0.04

	# Flickering firelight
	fire_light.light_energy = 1.5 + sin(time * 7.0) * 0.15 + sin(time * 13.0) * 0.1
