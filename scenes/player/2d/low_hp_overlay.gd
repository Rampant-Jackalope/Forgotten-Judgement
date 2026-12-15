extends ColorRect

@export var health: Health
@export_range(0.0, 1.0) var start_threshold := 0.5

var _tween: Tween

func _ready() -> void:
	assert(health != null)
	health.changed.connect(_on_health_changed)
	_set_intensity(_danger_for(health.get_health()))

func _on_health_changed(_old: int, new: int) -> void:
	var target := _danger_for(new)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_intensity, _current_intensity(), target, 0.4)

func _danger_for(hp: int) -> float:
	var ratio := float(hp) / health.max_health
	return clampf(1.0 - ratio / start_threshold, 0.0, 1.0)

func _current_intensity() -> float:
	return material.get_shader_parameter("intensity")

func _set_intensity(value: float) -> void:
	material.set_shader_parameter("intensity", value)
