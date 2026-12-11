extends Control

@export var input: OptionButton
@export var reset_button: Button

func _enter_tree() -> void:
	assert(input)
	assert(reset_button)

	input.selected = Settings.v_sync
	reset_button.visible = Settings.v_sync != Settings._default_v_sync

	input.item_selected.connect(func(v): Settings.v_sync = v)
	reset_button.pressed.connect(func(): Settings.v_sync = Settings._default_v_sync)
	Settings.v_sync_changed.connect(func(v):
		input.selected = v
		reset_button.visible = v != Settings._default_v_sync
	)
