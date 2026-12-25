@tool
@abstract
extends ScaffoldedNpc

var _self: DialogicFlags.Npc
static var _handling_post_fight: bool = false

func _ready() -> void:
	assert(_self != null, "child has not assigned `_self` value")
	if WorldManager.instance:
		WorldManager.instance.world_changed.connect(_on_world_changed)

func _on_world_changed(in_2d: bool) -> void:
	if in_2d: return
	if WorldManager.previous_2d_world != "couple_fight": return
	if _self != DialogicFlags.Npc.COUPLE_GIRL: return
	if _handling_post_fight: return
	if !DialogicFlags.has_fought(DialogicFlags.Npc.COUPLE_GIRL): return

	_handling_post_fight = true
	await get_tree().process_frame

	if DialogicFlags.has_won_fight(DialogicFlags.Npc.COUPLE_GIRL):
		await Util.get_player().run_locked_dialogue("couple/post_fight", "post_fight_win")
	else:
		await Util.get_player().run_locked_dialogue("couple/post_fight", "post_fight_loss")

	_handling_post_fight = false

# Runtime check to avoid timing issues
@abstract func _get_timeline_prefix() -> String
# Runtime check to avoid timing issues
@abstract func _partner() -> DialogicFlags.Npc

func _has_route_been_selected() -> bool:
	return Dialogic.VAR.COUPLE.INFER_ROUTE || Dialogic.VAR.COUPLE.DIRECT_ROUTE || Dialogic.VAR.COUPLE.LIE_ROUTE

# TODO: refactor this into DialogicFlags function instead
# GOOD_ENDING && BAD_ENDING && ENDING_TYPE_CHECKING
# I'm not inlining it because it will be a function later on anyway and the comment in the middle of the function would be annoying
func _has_an_ending_been_reached() -> bool:
	return Dialogic.VAR.COUPLE.ENDED || DialogicFlags.has_reached_happy_ending(_self)

func _on_interaction(interactor: Interactor) -> void:
	if !DialogicFlags.has_talked_to(_self):
		if DialogicFlags.has_talked_to(_partner()):
			await interactor.player.run_locked_dialogue(_get_timeline_prefix() + "intro_second")
		else:
			await interactor.player.run_locked_dialogue(_get_timeline_prefix() + "intro_first")
		return

	# only reachable after quitting mid fight, bc dying puts you outside of the room (see GuestDoor.gd)
	if Dialogic.VAR.COUPLE.FIGHT_IN_PROGRESS:
		await interactor.player.run_locked_dialogue("couple/direct-fight")
		return

	# only reachable after quitting during the talk after winning
	if DialogicFlags.has_won_fight(_self) && !_has_an_ending_been_reached():
		await interactor.player.run_locked_dialogue("couple/post_fight", "post_fight_win")
		return

	if Dialogic.VAR.COUPLE.INFER_ROUTE && !_has_an_ending_been_reached():
		await interactor.player.run_locked_dialogue(_get_timeline_prefix() + "idle", "infer")
	else:
		await interactor.player.run_locked_dialogue(_get_timeline_prefix() + "idle")
