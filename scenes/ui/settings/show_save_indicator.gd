extends Control

@export var input: CheckButton
@export var reset_button: Button

func _enter_tree() -> void:
	assert(input)
	assert(reset_button)

	input.button_pressed = Settings.show_save_indicator
	reset_button.visible = Settings.show_save_indicator != Settings._default_show_save_indicator

	input.toggled.connect(func(v): Settings.show_save_indicator = v)
	reset_button.pressed.connect(func(): Settings.show_save_indicator = Settings._default_show_save_indicator)
	Settings.show_save_indicator_changed.connect(func(v):
		input.button_pressed = v
		reset_button.visible = v != Settings._default_show_save_indicator
	)
