extends AnimatedSprite2D

@export var health: Health
@export_file("*.gdshader") var flash_shader_path: String = "res://shaders/flash.gdshader"
@export var flash_color := Color.WHITE
@export var flash_duration := 0.15

var _tween: Tween

func _ready() -> void:
	assert(health != null)
	assert(ResourceLoader.exists(flash_shader_path), "Flash shader not found: " + flash_shader_path)

	var mat := ShaderMaterial.new()
	mat.shader = load(flash_shader_path) as Shader
	mat.set_shader_parameter("flash_color", flash_color)
	mat.set_shader_parameter("flash_amount", 0.0)
	material = mat

	health.changed.connect(_on_health_changed)

func _on_health_changed(old: int, new: int) -> void:
	if new < old: flash()

func flash() -> void:
	if _tween:
		_tween.kill()
	_set_flash(1.0)
	_tween = create_tween()
	_tween.tween_method(_set_flash, 1.0, 0.0, flash_duration)

func _set_flash(value: float) -> void:
	material.set_shader_parameter("flash_amount", value)
