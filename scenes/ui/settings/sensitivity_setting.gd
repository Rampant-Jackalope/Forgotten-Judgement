extends Control

@export var input: SpinBox
@export var reset_button: Button

func _enter_tree() -> void:
	assert(input)
	assert(reset_button)

	input.value = Settings.sensitivity
	reset_button.visible = Settings.sensitivity != Settings._default_sensitivity

	input.value_changed.connect(func(v): Settings.sensitivity = v)
	reset_button.pressed.connect(func(): Settings.sensitivity = Settings._default_sensitivity)
	Settings.sensitivity_changed.connect(func(v):
		input.value = v
		reset_button.visible = v != Settings._default_sensitivity
	)
