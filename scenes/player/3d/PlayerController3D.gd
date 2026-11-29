class_name PlayerController3D
extends Node3D

@export_group("References")
@export var cam_pivot: Node3D
@export var camera: Camera3D
@export var collider: CollisionShape3D
@export var body: CharacterBody3D
@export var player_root: Player3D

@export_group("Movement")
@export_custom(PROPERTY_HINT_RANGE, "0,10,0.25,or_greater,suffix:m/s") var run_speed := 5.0
@export_custom(PROPERTY_HINT_RANGE, "0,100,1,or_less,or_greater,suffix:m/s^2") var gravity := 9.81
@export_custom(PROPERTY_HINT_RANGE, "0,10,0.1,or_greater,suffix:m") var step_height := 0.1

@export_group("Mouse")
@export_custom(PROPERTY_HINT_RANGE, "0.0,1.0,0.01,or_greater,radians_as_degrees,suffix:°/px") var mouse_sensitivity := 0.0025
@export_custom(PROPERTY_HINT_RANGE, "-90,0,1,degrees") var min_pitch_deg := -90.0 ## How far down you can look
@export_custom(PROPERTY_HINT_RANGE, "0,90,1,degrees") var max_pitch_deg := 90.0 ## How far up you can look

func _enter_tree() -> void:
	if Settings.sensitivity:
		mouse_sensitivity = deg_to_rad(Settings.sensitivity)
		Settings.sensitivity_changed.connect(func(): mouse_sensitivity = deg_to_rad(Settings.sensitivity))

func _ready() -> void:
	camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if player_root.dialogue_locked:
		return
	# Mouse look: yaw rotates the whole body, pitch only rotates the camera
	if event is InputEventMouseMotion:
		body.rotate_y(-event.relative.x * mouse_sensitivity)
		cam_pivot.rotate_x(wrapf(-event.relative.y * mouse_sensitivity, -PI, PI))
		cam_pivot.rotation.x = clamp(
			cam_pivot.rotation.x,
			deg_to_rad(min_pitch_deg),
			deg_to_rad(max_pitch_deg)
		)

	# Let Esc release the mouse (debugging/menu purposes)
	# if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
	# 	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return

func get_input() -> void:
	if player_root.dialogue_locked:
		body.velocity.x = 0.0
		body.velocity.z = 0.0
		return

	var input_dir := Vector3.ZERO
	if Input.is_action_pressed("move_forward"):
		input_dir.z -= 1.0
	if Input.is_action_pressed("move_backward"):
		input_dir.z += 1.0
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1.0
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1.0
	input_dir = input_dir.normalized()

	# Transform local input into world space using the body's yaw only
	var direction: Vector3 = (body.transform.basis * input_dir)
	body.velocity.x = direction.x * run_speed
	body.velocity.z = direction.z * run_speed

func _process(delta: float) -> void:
	if not body.is_on_floor():
		body.velocity.y -= gravity * delta
	get_input()

	_process_stepup(delta)

	body.move_and_slide()

func _process_stepup(delta: float) -> void:
	var target_movement = body.velocity * delta

	if not body.is_on_floor(): return
	var space_state = get_world_3d().direct_space_state

	var query = PhysicsShapeQueryParameters3D.new()
	query.shape_rid = collider.shape.get_rid()
	query.collision_mask = body.collision_mask
	query.exclude = [body.get_rid()]
	query.transform = collider.global_transform.translated(Vector3.UP * step_height)
	query.motion = target_movement.slide(Vector3.UP)

	var result = space_state.cast_motion(query)
	var safe_fraction = result[0]
	var _unsafe_fraction = result[1]

	query.transform = query.transform.translated(query.motion * safe_fraction)
	query.motion = Vector3.DOWN * step_height

	var result2 = space_state.cast_motion(query)
	var safe_fraction2 = result2[0]
	var unsafe_fraction2 = result2[1]

	if safe_fraction2 == 1.0 and unsafe_fraction2 == 1.0: return

	var collider_target_position = query.transform.origin + query.motion * unsafe_fraction2
	body.global_position = collider_target_position - (collider.global_position - body.global_position)

@export_group("Look At")
@export_range(0, 100) var minimum_pitch_distance = 0.2 ## The minimum distance to the target before pitch is also included

var is_looking_at: bool = false

func smooth_look_at(target_position: Vector3, duration: float = 0.35) -> void:
	var look_vector = target_position - camera.global_position
	var distance = look_vector.length()
	var horizontal_distance = Vector2(look_vector.x, look_vector.z).length()
	if distance < 0.05:
		return # target is basically on top of us; nothing to turn

	var goal_yaw = atan2(-look_vector.x, -look_vector.z)
	var yaw = body.rotation.y + wrapf(goal_yaw - body.rotation.y, -PI, PI)

	var goal_pitch = 0.0
	if distance > minimum_pitch_distance:
		goal_pitch = atan2(look_vector.y, horizontal_distance)
		goal_pitch = clampf(goal_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))

	is_looking_at = true
	var t = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(body, "rotation:y", yaw, duration)
	t.parallel().tween_property(cam_pivot, "rotation:x", goal_pitch, duration)
	await t.finished
	is_looking_at = false