extends Control

@export var input: OptionButton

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

	if Settings.locale == "auto": input.selected = 0

	input.item_selected.connect(func(id):
		if not locales.has(id): return
		Settings.locale = locales[id]
	)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_populate_items()
