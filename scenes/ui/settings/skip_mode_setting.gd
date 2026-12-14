extends Control

@export var input: OptionButton
@export var reset_button: Button

func _enter_tree() -> void:
	assert(input)
	assert(reset_button)

	if !OS.is_debug_build(): self.hide()

	input.selected = Settings.skip_button_mode
	reset_button.visible = Settings.skip_button_mode != Settings._default_skip_button_mode

	input.item_selected.connect(func(v): Settings.skip_button_mode = v as SkipButton.Mode)
	reset_button.pressed.connect(func(): Settings.skip_button_mode = Settings._default_skip_button_mode)
	Settings.skip_button_mode_changed.connect(func(v):
		input.selected = v
		reset_button.visible = v != Settings._default_skip_button_mode
	)
