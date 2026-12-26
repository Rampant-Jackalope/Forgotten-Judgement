@tool
extends ScaffoldedNpc

@export var end_credits_scene: PackedScene
@export var required_characters_completed: int = 2
@export var idle_timeline: String = "bartender/idle"

signal ending_triggered(ending_type: String)

var _player: Node = null
var _has_played_post_fight: bool = false
var _ending_in_progress: bool = false

func _ready() -> void:
	if Engine.is_editor_hint(): return
	if WorldManager.instance:
		WorldManager.instance.world_changed.connect(_on_world_changed)

func _on_world_changed(in_2d: bool) -> void:
	if in_2d or _has_played_post_fight: return
	if WorldManager.previous_2d_world != "rat_fight": return

	if DialogicFlags.has_talked_to(DialogicFlags.Npc.BARTENDER) and DialogicFlags.has_won_fight(DialogicFlags.Npc.RAT):
		_has_played_post_fight = true

		# Wait one frame for the 3D world and player node to fully re-enable
		await get_tree().process_frame
		if _player and _player.has_method("run_locked_dialogue"):
			_player.run_locked_dialogue("bartender/intro", "post_rat_trauma")

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	if _ending_in_progress: return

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
	var state: String = _resolve_ending_state()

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
	_show_end_credits()

func _has_met_ending_requirements() -> bool:
	var completed_count: int = 0
	if _is_overworker_done():
		completed_count += 1
	if _is_singer_done():
		completed_count += 1
	return completed_count >= required_characters_completed

func _is_overworker_done() -> bool:
	if DialogicFlags.has_reached_happy_ending(DialogicFlags.Npc.OVERWORKER):
		return true
	var unlocked_talk := bool(Dialogic.VAR.get_variable("OVERWORKER.UNLOCKED_TALK", false))
	var touched := int(Dialogic.VAR.get_variable("OVERWORKER.TOUCH_COUNT", 0)) > 0
	return unlocked_talk or touched

func _is_singer_done() -> bool:
	if DialogicFlags.has_reached_happy_ending(DialogicFlags.Npc.SINGER):
		return true
	var intro_done := bool(Dialogic.VAR.get_variable("SINGER.INTRO_DONE", false))
	var room_intro_done := bool(Dialogic.VAR.get_variable("SINGER.ROOM_INTRO_DONE", false))
	return intro_done or room_intro_done

func _resolve_ending_state() -> String:
	var empathy_count: int = _get_empathy()
	var apathy_count: int = _get_apathy()
	if empathy_count >= apathy_count:
		return "good"
	return "bad"

func _get_empathy() -> int:
	return int(Dialogic.VAR.get_variable("GLOBAL.EMPATHY", 0))

func _get_apathy() -> int:
	return int(Dialogic.VAR.get_variable("GLOBAL.APATHY", 0))

func _show_end_credits() -> void:
	if end_credits_scene == null:
		push_error("No end_credits_scene assigned on bartender.gd.")
		_ending_in_progress = false
		return

	var err := get_tree().change_scene_to_packed(end_credits_scene)
	if err != OK:
		push_error("change_scene_to_packed failed with error code: %s" % err)
		_ending_in_progress = false
