extends Control

@export var input: OptionButton

func _enter_tree() -> void:
	assert(input)
	if !OS.is_debug_build(): self.hide()

	input.selected = Settings.skip_button_mode
	input.item_selected.connect(func(v): Settings.skip_button_mode = v as SkipButton.Mode)
