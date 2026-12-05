@tool
class_name BurstHomingProjectile
extends HomingProjectile

## Three-phase homing projectile:
##   LAUNCH -> flies from where it spawned to a waypoint (eases out, so it "stops" there)
##   HOLD   -> sits at the waypoint (and swings round to aim at the player)
##   HOMING -> normal HomingProjectile behaviour, the hitbox only turns on here
##
## Rotation: the sprite is rotated to face its travel direction.
## Don't add a SpinModifier to this, it will fuck with the aiming.

enum State { LAUNCH, HOLD, HOMING }
enum ArtFacing { RIGHT, DOWN, LEFT, UP }

@export_group("Launch")
## Used only if nobody calls set_waypoint(). Offset from the spawn point.
@export var waypoint_offset: Vector2 = Vector2(0, -150)
@export var launch_time: float = 0.35
@export var hold_time: float = 0.5

@export_group("Rotation")
## Which way the projectiles TIP points in sprite frames. RIGHT = Godot's default (rotation 0).
@export var art_facing: ArtFacing = ArtFacing.RIGHT
## While holding, how fast the arrow swings round to aim at the player. 0 = stays as launched.
@export var hold_aim_speed: float = 8.0

@export_group("Telegraph")
## Sprite alpha while the hitbox is off. Uses self_modulate so FlashModifier doesn't fight it.
@export_range(0.0, 1.0) var unarmed_alpha: float = 0.5

@export_group("On Hit")
@export var free_on_hit: bool = true

var state: State = State.LAUNCH

var _start: Vector2
var _waypoint: Vector2
var _has_waypoint: bool = false
var _initialised: bool = false
var _elapsed: float = 0.0

func set_waypoint(global_point: Vector2) -> void:
	_waypoint = global_point
	_has_waypoint = true

func prepare() -> void:
	if _initialised:
		return
	_initialised = true
	_start = global_position
	if not _has_waypoint:
		_waypoint = _start + waypoint_offset
	_face(_waypoint - _start)

func _enter_tree() -> void:
	super._enter_tree()
	if Engine.is_editor_hint():
		return
	# ProjectileBase turns the hitbox on in its _enter_tree, so prevent that ig as to not fuck with it too much
	hitbox.monitoring = false
	hitbox.monitorable = false
	self_modulate.a = unarmed_alpha

func apply_motion(delta: float) -> void:
	prepare()

	match state:
		State.LAUNCH:
			_elapsed += delta
			var t := clampf(_elapsed / maxf(launch_time, 0.001), 0.0, 1.0)
			var eased := 1.0 - pow(1.0 - t, 3.0)
			global_position = _start.lerp(_waypoint, eased)
			if t >= 1.0:
				_enter_state(State.HOLD)
		State.HOLD:
			_elapsed += delta
			_aim_at_target(delta)
			if _elapsed >= hold_time:
				_enter_state(State.HOMING)
		State.HOMING:
			super.apply_motion(delta)
			_face(velocity)

func _aim_at_target(delta: float) -> void:
	if hold_aim_speed <= 0.0 or not is_instance_valid(body) or body == self:
		return
	var want := (body.global_position - global_position).angle() - _art_angle()
	global_rotation = lerp_angle(global_rotation, want, minf(hold_aim_speed * delta, 1.0))

## Angle of the arrow tip as drawn in the sprite, in radians (Godot: +angle = clockwise).
func _art_angle() -> float:
	match art_facing:
		ArtFacing.DOWN: return PI / 2.0
		ArtFacing.LEFT: return PI
		ArtFacing.UP: return -PI / 2.0
	return 0.0

func _face(direction: Vector2) -> void:
	if direction.length_squared() < 0.0001:
		return
	global_rotation = direction.angle() - _art_angle()

func _enter_state(next: State) -> void:
	state = next
	_elapsed = 0.0
	if next == State.HOMING:
		_arm()

func _arm() -> void:
	hitbox.set_deferred("monitoring", true)
	hitbox.set_deferred("monitorable", true)
	self_modulate.a = 1.0
	if not hitbox.body_entered.is_connected(_on_projectile_hit):
		hitbox.body_entered.connect(_on_projectile_hit)

func _on_projectile_hit(hit_body: Node2D) -> void:
	super._on_projectile_hit(hit_body)
	if free_on_hit:
		queue_free()
