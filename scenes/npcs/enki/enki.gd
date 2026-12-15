@tool
extends ScaffoldedNpc

func _ready() -> void:
	if WorldManager.instance:
		WorldManager.instance.world_changed.connect(_on_world_changed)

func _on_world_changed(in_2d: bool) -> void:
	# Replace "enki_fight" with the exact 2D world name used for Enki's fight if different
	if in_2d or WorldManager.previous_2d_world != "enki_fight":
		return
	if in_2d and WorldManager.previous_2d_world == "enki_fight":
		WorldManager.previous_2d_world = ""
		return

	if !DialogicFlags.has_fought(DialogicFlags.Npc.ENKI):
		return

	await get_tree().process_frame
	if DialogicFlags.has_won_fight(DialogicFlags.Npc.ENKI):
		# Runs enki/fight_win, which jumps to win_fight_mock or win_fight_lose (apologize) via ENKI.ENKI_CHOICE
		Util.get_player().run_locked_dialogue("enki/fight_win")
	else:
		# Runs enki/fight_lose, which jumps to lose_fight_mock or lose_fight_apologize via ENKI.ENKI_CHOICE
		Util.get_player().run_locked_dialogue("enki/fight_lose")

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	interactor.player.run_locked_dialogue("enki/main")
