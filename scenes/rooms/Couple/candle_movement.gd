extends Node3D

@export var candle_light: OmniLight3D
@onready var original_scale = scale
@onready var original_rotation = rotation.z
@onready var original_energy = candle_light.light_energy

var time: float = 0.0

func _ready():
	assert(candle_light != null, "No light assigned")
	time = randf_range(0.0, 10.0)

func _process(delta):
	time += delta

	scale.y = original_scale.y * (1.0 + sin(time * 5.0) * 0.05)
	scale.x = original_scale.x * (1.0 + cos(time * 4.0) * 0.03)

	rotation.z = original_rotation + sin(time * 3.0) * 0.025

	candle_light.light_energy = original_energy + sin(time * 7.0) * 0.04
