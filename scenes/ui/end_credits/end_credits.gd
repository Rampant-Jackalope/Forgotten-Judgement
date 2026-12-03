extends Control

@export var good_ending_color: Color = Color(0.2, 0.9, 0.35, 1.0)
@export var bad_ending_color: Color = Color(0.95, 0.25, 0.25, 1.0)
@export var default_ending_color: Color = Color.WHITE
@export var main_menu_scene: PackedScene = preload("res://scenes/ui/main_menu/user_interface.tscn")
@export var scroll_speed: float = 45.0
@export var ending_title_label_path: NodePath = ^"EndingTitleLabel"
@export var credits_label_path: NodePath = ^"CreditsLabel"
@export var background_rect_path: NodePath = ^"ColorRect"
@export var quit_button_path: NodePath = ^"QuitButton"

@onready var ending_title_label: Label = get_node_or_null(ending_title_label_path) as Label
@onready var credits_label: Label = get_node_or_null(credits_label_path) as Label
@onready var background_rect: ColorRect = get_node_or_null(background_rect_path) as ColorRect
@onready var quit_button: BaseButton = get_node_or_null(quit_button_path) as BaseButton

func _ready() -> void:
	_show_mouse_cursor()
	_apply_ending_banner()
	_ensure_full_screen_background()
	_setup_quit_button()
	if not get_viewport().size_changed.is_connected(_ensure_full_screen_background):
		get_viewport().size_changed.connect(_ensure_full_screen_background)

func _process(delta: float) -> void:
	if credits_label == null:
		return

	credits_label.position.y -= scroll_speed * delta
	if credits_label.position.y + credits_label.size.y < 0.0:
		credits_label.position.y = get_viewport_rect().size.y

func _show_mouse_cursor() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _apply_ending_banner() -> void:
	var ending_state := _read_bartender_state()
	var title_text := _pick_ending_text(ending_state)
	var color := _pick_ending_color(ending_state)

	if ending_title_label != null:
		ending_title_label.text = title_text
		ending_title_label.add_theme_color_override("font_color", color)
		return

	if credits_label != null:
		credits_label.add_theme_color_override("font_color", color)

func _read_bartender_state() -> String:
	if not _has_dialogic():
		return ""
	return str(Dialogic.VAR.get_variable("GLOBAL.BARTENDER_STATE", "")).to_lower()

func _has_dialogic() -> bool:
	return Engine.has_singleton("Dialogic") or get_node_or_null("/root/Dialogic") != null

func _pick_ending_text(ending_state: String) -> String:
	match ending_state:
		"good":
			return "Congratz on gettin the good ending!"
		"bad":
			return "Oh no, you got the bad ending"
		_:
			return ""

func _pick_ending_color(ending_state: String) -> Color:
	match ending_state:
		"good":
			return good_ending_color
		"bad":
			return bad_ending_color
		_:
			return default_ending_color

func _ensure_full_screen_background() -> void:
	if background_rect == null:
		return

	background_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background_rect.position = Vector2.ZERO
	background_rect.size = get_viewport_rect().size

func _setup_quit_button() -> void:
	assert(quit_button != null, "QuitButton not found under EndCredits.")
	if not quit_button.pressed.is_connected(_on_quit_pressed):
		quit_button.pressed.connect(_on_quit_pressed)

func _on_quit_pressed() -> void:
	if main_menu_scene == null:
		push_error("No main_menu_scene assigned on end_credits.gd.")
		return

	var err := get_tree().change_scene_to_packed(main_menu_scene)
	if err != OK:
		push_error("change_scene_to_packed failed with error code: %s" % err)
