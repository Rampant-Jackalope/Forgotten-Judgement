extends Control

@export var scroll_speed: float = 45.0
@export var start_y_offset: float = 20.0
@export var top_margin: float = 48.0
@export var button_margin: float = 24.0
@export var font_size: int = 32
@export_file("*.tscn") var main_menu_scene_path: String = "res://scenes/ui/main_menu/user_interface.tscn"

@onready var credits_label: Control = get_node_or_null("CreditsLabel")
@onready var quit_button: Button = get_node_or_null("QuitButton")

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Set background to black
	RenderingServer.set_default_clear_color(Color.BLACK)

	var viewport_size := get_viewport_rect().size

	if credits_label != null:
		credits_label.add_theme_font_size_override("font_size", font_size)
		credits_label.add_theme_font_size_override("normal_font_size", font_size)

		var ending_state := str(Dialogic.VAR.get_variable("GLOBAL.BARTENDER_STATE", ""))

		if credits_label is RichTextLabel:
			credits_label.bbcode_enabled = true
			if ending_state == "good":
				credits_label.text += "\n\n[color=green][Ending: Good Ending][/color]"
			elif ending_state == "bad":
				credits_label.text += "\n\n[color=red][Ending: Bad Ending][/color]"
		elif credits_label is Label:
			if ending_state == "good":
				credits_label.text += "\n\n[Ending: Good Ending]"
				credits_label.add_theme_color_override("font_color", Color.GREEN)
			elif ending_state == "bad":
				credits_label.text += "\n\n[Ending: Bad Ending]"
				credits_label.add_theme_color_override("font_color", Color.RED)

		var label_width: float = max(viewport_size.x - 80.0, 400.0)
		var label_height: float = max(viewport_size.y - top_margin - 80.0, 400.0)

		if credits_label is RichTextLabel:
			credits_label.fit_content = false
			credits_label.scroll_active = true

		credits_label.custom_minimum_size = Vector2(label_width, label_height)
		credits_label.size = Vector2(label_width, label_height)
		credits_label.z_index = 10
		credits_label.visible = true
		credits_label.modulate = Color.WHITE
		credits_label.position = Vector2((viewport_size.x - label_width) * 0.5, top_margin)
	else:
		push_error("CreditsLabel not found under EndCredits.")

	if quit_button != null:
		if quit_button.text.is_empty():
			quit_button.text = "Main Menu"
		if quit_button.size.x <= 1.0 or quit_button.size.y <= 1.0:
			quit_button.size = Vector2(140.0, 44.0)

		quit_button.visible = true
		quit_button.disabled = false
		quit_button.z_index = 50
		quit_button.position = Vector2(
			viewport_size.x - quit_button.size.x - button_margin,
			viewport_size.y - quit_button.size.y - button_margin
		)
		quit_button.pressed.connect(_on_quit_pressed)
	else:
		push_warning("QuitButton not found under EndCredits.")

func _on_quit_pressed() -> void:
	if not main_menu_scene_path.is_empty() and ResourceLoader.exists(main_menu_scene_path):
		get_tree().change_scene_to_file(main_menu_scene_path)
	else:
		push_warning("Main menu scene not found at: %s" % main_menu_scene_path)
		get_tree().quit()
