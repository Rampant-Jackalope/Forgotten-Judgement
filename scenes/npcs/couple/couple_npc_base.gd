@tool
@abstract
extends ScaffoldedNpc

var _self: DialogicFlags.Npc

func _ready() -> void:
	assert(_self != null, "child has not assigned `_self` value")

# runtime check to avoid timing issues
func _get_timeline_prefix() -> String:
	match _self:
		DialogicFlags.Npc.COUPLE_GIRL:
			return "couple/girl/"
		DialogicFlags.Npc.COUPLE_GUY:
			return "couple/guy/"
		_:
			assert(false, "Invalid _self value assigned")

	# not reachable purely to shut the LSP up
	return ""

# runtime check to avoid timing issues
func _partner() -> DialogicFlags.Npc:
	match _self:
		DialogicFlags.Npc.COUPLE_GIRL:
			return DialogicFlags.Npc.COUPLE_GUY 
		DialogicFlags.Npc.COUPLE_GUY:
			return DialogicFlags.Npc.COUPLE_GIRL 
		_:
			assert(false, "Invalid _self value assigned")

	# not reachable purely to shut the LSP up, and no I don't want to add a `sentinel` value
	return DialogicFlags.Npc.BARTENDER

func _has_route_been_selected() -> bool:
	return Dialogic.VAR.COUPLE.INFER_ROUTE || Dialogic.VAR.COUPLE.DIRECT_ROUTE || Dialogic.VAR.COUPLE.LIE_ROUTE

# TODO: refactor this into DialogicFlags function instead
# GOOD_ENDING && BAD_ENDING && ENDING_TYPE_CHECKING
# I'm not inlining it because it will be a function later on anyway and the comment in the middle of the function would be annoying
func _has_an_ending_been_reached() -> bool:
	return Dialogic.VAR.COUPLE.ENDED

func _on_interaction(interactor: Interactor) -> void:
	if !DialogicFlags.has_talked_to(_self):
		if DialogicFlags.has_talked_to(_partner()):
			interactor.player.run_locked_dialogue(_get_timeline_prefix() + "intro_second")
		else:
			interactor.player.run_locked_dialogue(_get_timeline_prefix() + "intro_first")

	if !_has_route_been_selected() || _has_an_ending_been_reached():
		interactor.player.run_locked_dialogue(_get_timeline_prefix() + "idle")
	
	match true:
		Dialogic.VAR.COUPLE.INFER_ROUTE:
			_run_infer_route(interactor.player)
		Dialogic.VAR.COUPLE.DIRECT_ROUTE:
			_run_direct_route(interactor.player)
		Dialogic.VAR.COUPLE.LIE_ROUTE:
			_run_lie_route(interactor.player)

@abstract func _run_infer_route(player: Player3D) -> void
@abstract func _run_direct_route(player: Player3D) -> void
@abstract func _run_lie_route(player: Player3D) -> void
