extends Control

@export var container: VBoxContainer

class Hint extends Label:	
	func pop() -> void:
		self.queue_free()

func _ready() -> void:
	assert(container != null, "No container assigned for action hints")

func push_hint(action_name: String) -> Callable:
	var instance := Hint.new()
	instance.text = tr("action_hint").format({"key": Util.get_action_key_text(action_name), "action": tr("action." + action_name).to_lower()})
	container.add_child(instance)

	return instance.pop