@tool
extends ScaffoldedNpc

func _ready() -> void:
	if Engine.is_editor_hint(): return
	if WorldManager.instance:
		WorldManager.instance.world_changed.connect(_on_world_change)

func _is_on_stage() -> bool:
	return global_position == NpcPositionMarkers.get_marker("singer_on_stage").global_position

func _set_fought_location() -> void:
	Dialogic.VAR.SINGER.HAS_FOUGHT_IN_ROOM = bool(Dialogic.VAR.SINGER.INTRO_DONE)

func _on_world_change(in_2d: bool) -> void:
	if in_2d: return

	await get_tree().process_frame
	if DialogicFlags.has_fought(DialogicFlags.Npc.SINGER):
		DialogicFlags.set_door_locked(DialogicFlags.Npc.SINGER, true)
	if WorldManager.previous_2d_world == "singer_fight" && _has_unfinished_post_fight():
		_play_post_fight()

func _has_unfinished_post_fight() -> bool:
	if !DialogicFlags.has_fought(DialogicFlags.Npc.SINGER): return false
	return !Dialogic.VAR.SINGER.INTRO_DONE || (!_is_on_stage() && Dialogic.VAR.SINGER.HAS_FOUGHT_IN_ROOM)

func _play_post_fight() -> void:
	if !Dialogic.VAR.SINGER.INTRO_DONE:
		await Util.get_player().run_locked_dialogue("singer/post_fight_stage")
		NpcPositionMarkers.transition("Singer_Room", DialogicFlags.Npc.SINGER)
		Dialogic.VAR.SINGER.INTRO_DONE = true
	else:
		await Util.get_player().run_locked_dialogue("singer/post_fight_room")
		PlayerPositionMarkers.transition("Singer_Outside")
		Dialogic.VAR.SINGER.HAS_FOUGHT_IN_ROOM = false
		#set to false so can't activate again.

func _is_angry() -> bool:
	return DialogicFlags.is_current_emotional_state(DialogicFlags.Npc.SINGER, DialogicFlags.EmotionalState.ANGRY)

func fight_if_angry() -> void:
	if _is_angry():
		WorldManager.set_world_to_2d("singer_fight")

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	# only reachable after quitting during the scene after her fight
	if _has_unfinished_post_fight():
		DialogicFlags.set_door_locked(DialogicFlags.Npc.SINGER, true)
		await _play_post_fight()
		return

	if _is_angry() && !DialogicFlags.has_fought(DialogicFlags.Npc.SINGER):
		DialogicFlags.set_talked_to(DialogicFlags.Npc.SINGER, true)
		fight_if_angry()
		return

	if !DialogicFlags.has_talked_to(DialogicFlags.Npc.SINGER):
		await interactor.player.run_locked_dialogue("singer/intro")
		fight_if_angry()
		DialogicFlags.set_talked_to(DialogicFlags.Npc.SINGER, true)
		# timeline sets `SINGER.INTRO_DONE` so that `_on_world_change()` gets toggled at the right time
		return

	if !DialogicFlags.has_fought(DialogicFlags.Npc.SINGER) and !Dialogic.VAR.SINGER.ROOM_INTRO_DONE:
		await interactor.player.run_locked_dialogue("singer/room_intro")
		fight_if_angry()
		Dialogic.VAR.SINGER.ROOM_INTRO_DONE = true
		return

	interactor.player.run_locked_dialogue("singer/idle")
