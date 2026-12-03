@tool
extends ScaffoldedNpc

@export_file("*.tscn") var end_credits_scene_path: String = "res://scenes/ui/end_credits/end_credits.tscn"
@export var required_characters_completed: int = 2
@export var idle_timeline: String = "bartender/idle"

signal ending_triggered(ending_type: String)

var _player: Node = null
var _has_played_post_fight: bool = false
var _ending_in_progress: bool = false

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if WorldManager.instance:
		WorldManager.instance.world_changed.connect(_on_world_changed)

func _on_world_changed(in_2d: bool) -> void:
	if in_2d or _has_played_post_fight:
		return

	if DialogicFlags.has_talked_to(DialogicFlags.Npc.BARTENDER) and DialogicFlags.has_won_fight(DialogicFlags.Npc.RAT):
		_has_played_post_fight = true

		# Wait one frame for the 3D world and player node to fully re-enable
		await get_tree().process_frame
		if _player and _player.has_method("run_locked_dialogue"):
			_player.run_locked_dialogue("bartender/intro", "post_rat_trauma")

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	if _ending_in_progress:
		return

	_player = interactor.player

	if not DialogicFlags.has_talked_to(DialogicFlags.Npc.BARTENDER):
		await _player.run_locked_dialogue("bartender/intro")
		DialogicFlags.set_talked_to(DialogicFlags.Npc.BARTENDER, true)
		WorldManager.set_world_to_2d("rat_fight")
		return

	if not DialogicFlags.has_won_fight(DialogicFlags.Npc.RAT):
		await _player.run_locked_dialogue("bartender/intro", "rat_attack")
		WorldManager.set_world_to_2d("rat_fight")
		return

	var can_trigger_ending: bool = _has_met_ending_requirements()
	var state: String = "idle"
	if can_trigger_ending:
		var empathy_count: int = _get_empathy()
		var apathy_count: int = _get_apathy()
		state = "good" if empathy_count >= apathy_count else "bad"

<<<<<<< HEAD
	# Reset cancellation flag before starting the timeline so a previous choice does not leak
	Dialogic.VAR.set_variable("GLOBAL.FATE_CANCELLED", false)
	Dialogic.VAR.set_variable("GLOBAL.BARTENDER_STATE", state)
	Dialogic.VAR.set_variable("GLOBAL.CAN_DECIDE_FATE", can_trigger_ending)

	# Run the idle timeline so the player can choose "Never mind, actually" or "Decide my fate"
	await _player.run_locked_dialogue(idle_timeline)

	# Stay in the mansion if requirements are not met or if the player picked "Never mind, actually"
	var is_cancelled := bool(Dialogic.VAR.get_variable("GLOBAL.FATE_CANCELLED", false))
	if not can_trigger_ending or is_cancelled:
		Dialogic.VAR.set_variable("GLOBAL.FATE_CANCELLED", false)
		Dialogic.VAR.set_variable("GLOBAL.BARTENDER_STATE", "idle")
		return

	_ending_in_progress = true
	ending_triggered.emit(state)
=======
	Dialogic.VAR.set_variable("GLOBAL.BARTENDER_STATE", state)
	Dialogic.VAR.set_variable("GLOBAL.CAN_DECIDE_FATE", can_trigger_ending)

	# Play the idle timeline first so the player can pick "Never mind, actually." or "Decide my fate"
	await _player.run_locked_dialogue(idle_timeline)

	# Stay in the mansion if ending requirements are not met
	if not can_trigger_ending:
		Dialogic.VAR.set_variable("GLOBAL.BARTENDER_STATE", "idle")
		return

	# Only open credits when the player actually chose the ending path
	var chosen_state := str(Dialogic.VAR.get_variable("GLOBAL.BARTENDER_STATE", "idle"))
	if chosen_state != "good" and chosen_state != "bad":
		return

	_ending_in_progress = true
	ending_triggered.emit(chosen_state)
>>>>>>> 86df20affc0a9a8778efaf5e4451e9a17b8c3580
	_show_end_credits()

func _has_met_ending_requirements() -> bool:
	var completed_count: int = 0
	if _is_overworker_done():
		completed_count += 1
	if _is_singer_done():
		completed_count += 1
	return completed_count >= required_characters_completed

func _is_overworker_done() -> bool:
	var unlocked_talk := bool(Dialogic.VAR.get_variable("OVERWORKER.UNLOCKED_TALK", false))
	var touched := int(Dialogic.VAR.get_variable("OVERWORKER.TOUCH_COUNT", 0)) > 0
	return DialogicFlags.has_talked_to(DialogicFlags.Npc.OVERWORKER) or unlocked_talk or touched

func _is_singer_done() -> bool:
	var intro_done := bool(Dialogic.VAR.get_variable("SINGER.INTRO_DONE", false))
	var room_intro_done := bool(Dialogic.VAR.get_variable("SINGER.ROOM_INTRO_DONE", false))
	return DialogicFlags.has_talked_to(DialogicFlags.Npc.SINGER) or intro_done or room_intro_done

func _get_empathy() -> int:
	return int(Dialogic.VAR.get_variable("GLOBAL.EMPATHY", 0))

func _get_apathy() -> int:
	return int(Dialogic.VAR.get_variable("GLOBAL.APATHY", 0))

func _show_end_credits() -> void:
	if end_credits_scene_path.is_empty():
		push_error("No end_credits_scene_path set on bartender.gd.")
		_ending_in_progress = false
		return

	if not ResourceLoader.exists(end_credits_scene_path):
		push_error("End credits scene not found at path: %s" % end_credits_scene_path)
		_ending_in_progress = false
		return

	var err := get_tree().change_scene_to_file(end_credits_scene_path)
	if err != OK:
		push_error("change_scene_to_file failed with error code: %s" % err)
		_ending_in_progress = false
