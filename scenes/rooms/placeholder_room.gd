@tool
extends Node3D

@export var room_color: Color = Color.WHITE:
	set(value):
		room_color = value
		_update_room()
@export var exit_teleport_target: StringName
@export var entrance_teleport_target_id: StringName

@export_group("Room Dimensions")
## Y value
@export var height: float = 3.6:
	set(value):
		height = value
		_update_room()
## X value
@export var width: float = 7.5:
	set(value):
		width = value
		_update_room()
## Z value
@export var length: float = 5:
	set(value):
		length = value
		_update_room()

signal before_teleport(door: Node3D, interactor: Interactor, pop: Callable)
signal after_teleport(door: Node3D, interactor: Interactor, pop: Callable)

@onready var _collision_shape := $'StaticBody3D/CollisionShape3D' as CollisionShape3D
@onready var _mesh := $'MeshInstance3D' as MeshInstance3D
@onready var _door := $'callback_door' as Node3D

var _shape: ConcavePolygonShape3D
var _box: BoxMesh
var _mat: StandardMaterial3D

func _ready() -> void:
	_make_resources_unique()
	_update_room()

	if not Engine.is_editor_hint():
		assert(!exit_teleport_target.is_empty(), "No exit teleport target assigned")
		assert(!entrance_teleport_target_id.is_empty(), "No entrance teleport target assigned")
		var player_marker = PlayerMarker.new(entrance_teleport_target_id)
		add_child(player_marker)
		var l_position := _door.position
		player_marker.position = Vector3(l_position.x - 3, l_position.y, l_position.z)

func _make_resources_unique() -> void:
	_shape = ConcavePolygonShape3D.new()
	_shape.backface_collision = true # collide from inside AND outside so the player cannot fall into the fucking void
	_collision_shape.shape = _shape

	_box = _mesh.mesh.duplicate() as BoxMesh
	_mesh.mesh = _box

	_mat = _mesh.get_active_material(0).duplicate() as StandardMaterial3D
	_mesh.material_override = _mat

func _update_room() -> void:
	if not is_node_ready():
		return

	var size := Vector3(width, height, length)
	_box.size = size
	_shape.set_faces(_box.get_faces())

	_mesh.position.y = height / 2
	_collision_shape.position.y = height / 2

	_door.position.x = width / 2

	_mat.albedo_color = room_color

func _on_callback_door_interacted(door: Node3D, interactor: Interactor, pop: Callable) -> void:
	before_teleport.emit(door, interactor, pop)
	PlayerPositionMarkers.transition(exit_teleport_target)
	after_teleport.emit(door, interactor, pop)
