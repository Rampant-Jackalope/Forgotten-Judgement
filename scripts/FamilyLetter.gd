extends Item

# TODO: move this to the interaction with printer + computer, so it can be acquired the right way, instead of just for free on the table
# don't put it back on the table once Beatrice has it
func _can_spawn() -> bool:
	return super() && !Dialogic.VAR.COUPLE.GIRL.HANDED_END_UNLOCK_ITEM
