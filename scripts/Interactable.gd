class_name Interactable
extends Area3D

@export var enabled: bool = true
@export var look_target: Node3D ## Node3D that the player looks at when interacting
const INTERACTOR_LAYER := 1 << 2

# When a player actually interacts with an item it should grab the first item in the queue.
# Instead of running its own intended behavior, this is to avoid two items being active at the same time.
# NOTE: fucking doubt any items will be placed near each other to where this will be needed
# also even if that would happen, this could make it annoying if you want to pick up a specific item
static var interaction_queue: InteractQueue = InteractQueue.new()

static var _last_interact_frame: int = -1

var is_highlighted: bool = false
static var highlight_suppressed := false

var hint_pop_ref: Callable

signal interacted(interactor: Interactor, pop: Callable)

signal highlight_off()

signal highlight_on()

# shitty wrapper to enforce push for Queue-like behavior
class InteractQueue:
	var arr: Array[Interactable] = []

	func push(item: Interactable) -> void:
		arr.push_back(item)

	func pop() -> Interactable:
		return arr.pop_front()

	func peek() -> Interactable:
		if arr.size() > 0:
			return arr[0]
		else:
			return null

	func peek_back() -> Interactable:
		return arr[arr.size() - 1]

	func erase(item: Interactable) -> void:
		arr.erase(item)

	func is_priority(item: Interactable) -> bool:
		return arr.find(item) == 0

	func get_arr() -> Array:
		return arr

	func size() -> int:
		return arr.size()

func _enter_tree() -> void:
	self.area_entered.connect(
		func(_area: Area3D) -> void:
			if enabled: Interactable.interaction_queue.push(self),
	)
	self.area_exited.connect(
		func(_area: Area3D) -> void:
			Interactable.interaction_queue.erase(self),
	)
	self.collision_mask = INTERACTOR_LAYER

	if look_target != null:
		self.interacted.connect(
			func(interactor: Interactor, _pop):
				var controller: PlayerController3D = interactor.get_node("../PlayerController3D")
				if controller != null:
					controller.smooth_look_at(look_target.global_position),
		)

func _process(_delta: float) -> void:
	process_interaction()
	process_highlight()

func _exit_tree() -> void:
	Interactable.interaction_queue.erase(self)

# ------------------
# boilerplate functions to throw into _process() or wherever, when an item needs custom _process() behavior

func _should_be_highlighted() -> bool:
	return enabled and not Interactable.highlight_suppressed and Interactable.interaction_queue.is_priority(self)

func process_interaction() -> void:
	if not enabled: return
	if not Input.is_action_just_pressed("interact"): return
	if not Interactable.interaction_queue.is_priority(self): return
	if !_should_be_highlighted(): return

	var frame := Engine.get_process_frames()
	if frame == _last_interact_frame: return
	_last_interact_frame = frame
	interacted.emit(Util.get_player().interactor, Interactable.interaction_queue.pop)

func process_highlight() -> void:
	if _should_be_highlighted() != self.is_highlighted:
		self.is_highlighted = _should_be_highlighted()
		if _should_be_highlighted():
			self.is_highlighted = true
			if Settings.show_action_hints: self.hint_pop_ref = ActionHints.push_hint("interact")
			highlight_on.emit()
		else:
			self.is_highlighted = false
			if Settings.show_action_hints and self.hint_pop_ref.is_valid(): self.hint_pop_ref.call()
			highlight_off.emit()
