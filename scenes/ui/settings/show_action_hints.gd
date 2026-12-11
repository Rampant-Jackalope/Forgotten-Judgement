extends Control

@export var input: CheckButton
@export var reset_button: Button

func _enter_tree() -> void:
	assert(input)
	assert(reset_button)

	input.button_pressed = Settings.show_action_hints
	reset_button.visible = Settings.show_action_hints != Settings._default_show_action_hints

	input.toggled.connect(func(v): Settings.show_action_hints = v)
	reset_button.pressed.connect(func(): Settings.show_action_hints = Settings._default_show_action_hints)
	Settings.show_action_hints_changed.connect(func(v):
		input.button_pressed = v
		reset_button.visible = v != Settings._default_show_action_hints
	)
