@tool
extends ScaffoldedNpc

func _ready() -> void:
	if WorldManager.instance:
		WorldManager.instance.world_changed.connect(_on_world_changed)

func _on_world_changed(in_2d: bool) -> void:
	if in_2d or WorldManager.previous_2d_world != "overworker_fight": return
	if in_2d and WorldManager.previous_2d_world == "overworker_fight":
		WorldManager.previous_2d_world = ""
		return

	if !DialogicFlags.has_fought(DialogicFlags.Npc.OVERWORKER): return

	Dialogic.VAR.OVERWORKER.POST_FIGHT_PENDING = true
	await get_tree().process_frame
	_play_post_fight()

func _play_post_fight() -> void:
	if DialogicFlags.has_reached_happy_ending(DialogicFlags.Npc.OVERWORKER):
		# already apologised, but quit before he gave the vinyl
		await Util.get_player().run_locked_dialogue("overworker/gaining_happy_ending")
	elif DialogicFlags.has_won_fight(DialogicFlags.Npc.OVERWORKER):
		await Util.get_player().run_locked_dialogue("overworker/post_fight_win")
	else:
		await Util.get_player().run_locked_dialogue("overworker/post_fight_loss")
	Dialogic.VAR.OVERWORKER.POST_FIGHT_PENDING = false

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	if Dialogic.VAR.OVERWORKER.POST_FIGHT_PENDING && DialogicFlags.has_fought(DialogicFlags.Npc.OVERWORKER):
		await _play_post_fight()
		return

	if !DialogicFlags.has_talked_to(DialogicFlags.Npc.OVERWORKER):
		interactor.player.run_locked_dialogue("overworker/intro")
		DialogicFlags.set_talked_to(DialogicFlags.Npc.OVERWORKER, true)

	var label = "neutral"
	if DialogicFlags.is_current_emotional_state(DialogicFlags.Npc.OVERWORKER, DialogicFlags.EmotionalState.ANNOYED):
		label = "annoyed"
	if DialogicFlags.has_reached_happy_ending(DialogicFlags.Npc.OVERWORKER):
		label = "downstairs"

	interactor.player.run_locked_dialogue("overworker/idle", label)
	
func is_downstairs() -> bool:
	return global_position == NpcPositionMarkers.get_marker("ow_happy_ending").global_position
