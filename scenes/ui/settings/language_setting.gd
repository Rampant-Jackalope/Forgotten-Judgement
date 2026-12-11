extends Control

@export var input: OptionButton
@export var reset_button: Button

var locales: Dictionary[int, String]

func _populate_items():
	input.clear()
	input.add_item(tr("language.automatic"), 0)
	locales[0] = "auto"
	for translation in TranslationServer.get_translations():
		var current_index = input.item_count
		input.add_item(translation.get_message("language.self"))
		locales[current_index] = translation.locale
		if Settings.locale == translation.locale: input.selected = current_index

func _enter_tree() -> void:
	assert(input)
	assert(reset_button)

	if Settings.locale == "auto": input.selected = 0
	reset_button.visible = Settings.locale != Settings._default_locale

	input.item_selected.connect(func(id):
		if not locales.has(id): return
		Settings.locale = locales[id]
	)
	reset_button.pressed.connect(func(): Settings.locale = Settings._default_locale)
	Settings.locale_changed.connect(func(v):
		input.selected = locales.find_key(v)
		reset_button.visible = v != Settings._default_locale
	)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_populate_items()
