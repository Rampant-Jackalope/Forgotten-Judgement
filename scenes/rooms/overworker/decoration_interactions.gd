extends Node3D

@onready var interactables = Util.get_descendants_depthfirst(self, func(v): return v is Interactable) as Array[Interactable]

@onready var coffee_machine: MeshInstance3D = $Coffee_machine2/Coffee_machine
@onready var water_cooler: MeshInstance3D = $Water_cooler2/Water_cooler

# Desk items need to be highlighted at the same time
@onready var floppy: MeshInstance3D = $FloppyDisk2/FloppyDisk
@onready var puter: MeshInstance3D = $Macintosh2/Macintosh
@onready var mouse: MeshInstance3D = $Mouse2/Mouse
@onready var mouse_cable: MeshInstance3D = $MouseCable2/MouseCable
@onready var printer: MeshInstance3D = $Printer2/Printer
@onready var keyboard: MeshInstance3D = $ShittyKeyboard2/ShittyKeyboard

func _ready() -> void:
	Dialogic.timeline_ended.connect(update_enabled)
	update_enabled()

func update_enabled():
	if DialogicFlags.has_reached_happy_ending(DialogicFlags.Npc.OVERWORKER): for interactable in interactables:
		interactable.enabled = false

func _on_interactable_interacted(interactor: Interactor, _pop: Callable) -> void:
	Dialogic.VAR.OVERWORKER.TOUCH_COUNT += 1
	var warnings = Dialogic.VAR.OVERWORKER.TOUCH_COUNT
	if DialogicFlags.has_fought(DialogicFlags.Npc.OVERWORKER) || warnings >= 3:
		await interactor.player.run_locked_dialogue("overworker/warnings", "three")
		DialogicFlags.clear_fought(DialogicFlags.Npc.OVERWORKER)
		WorldManager.set_world_to_2d("overworker_fight")
	if warnings == 2:
		interactor.player.run_locked_dialogue("overworker/warnings", "two")
		DialogicFlags.set_emotional_state(DialogicFlags.Npc.OVERWORKER, DialogicFlags.EmotionalState.ANNOYED)
	if warnings <= 1:
		interactor.player.run_locked_dialogue("overworker/warnings", "one")

func water_cooler_highlight_on():
	water_cooler.set_instance_shader_parameter("enabled", true)

func water_cooler_highlight_off():
	water_cooler.set_instance_shader_parameter("enabled", false)

func coffee_machine_highlight_on():
	coffee_machine.set_instance_shader_parameter("enabled", true)

func coffee_machine_highlight_off():
	coffee_machine.set_instance_shader_parameter("enabled", false)

func desk_highlight_on():
	floppy.set_instance_shader_parameter("enabled", true)
	puter.set_instance_shader_parameter("enabled", true)
	mouse.set_instance_shader_parameter("enabled", true)
	mouse_cable.set_instance_shader_parameter("enabled", true)
	printer.set_instance_shader_parameter("enabled", true)
	keyboard.set_instance_shader_parameter("enabled", true)

func desk_highlight_off():
	floppy.set_instance_shader_parameter("enabled", false)
	puter.set_instance_shader_parameter("enabled", false)
	mouse.set_instance_shader_parameter("enabled", false)
	mouse_cable.set_instance_shader_parameter("enabled", false)
	printer.set_instance_shader_parameter("enabled", false)
	keyboard.set_instance_shader_parameter("enabled", false)