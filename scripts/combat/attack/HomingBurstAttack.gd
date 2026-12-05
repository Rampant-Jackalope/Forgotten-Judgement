class_name HomingBurstAttack
extends AttackBase

## Fires one BurstHomingProjectile per waypoint (depending on mode), all from `origin`.
## Same animation/trigger-frame pattern as DropItemAttack.

@export var scene: PackedScene
@export var animator: AnimatedSprite2D
@export var animation_name: StringName
@export var trigger_frame: int

enum WaypointMode { ALL, RANDOM_ONE }

@export_group("Volley")
## ALL = one projectile per waypoint. RANDOM_ONE = a single projectile to one randomly picked waypoint.
@export var waypoint_mode: WaypointMode = WaypointMode.ALL
## Where projectiles spawn
@export var origin: Marker2D
## One projectile per marker. Each flies origin -> its waypoint, holds, then homes.
@export var waypoints: Array[Marker2D] = []
## What the projectiles home onto. Falls back to the first node in group "player".
@export var target: Node2D
## Delay between each projectile in the volley. 0 = all at once.
@export var stagger: float = 0.12

func _ready() -> void:
	assert(scene)
	assert(origin)
	assert(not waypoints.is_empty())
	assert(animator)
	assert(animator.sprite_frames.has_animation(animation_name))
	assert(animator.sprite_frames.get_frame_count(animation_name) > trigger_frame)
	animator.frame_changed.connect(_animation_frame_changed)

func _animation_frame_changed() -> void:
	if animator.animation == animation_name and animator.frame == trigger_frame:
		_fire_volley()

func _fire_volley() -> void:
	var homing_target := target
	if homing_target == null:
		homing_target = get_tree().get_first_node_in_group("player") as Node2D

	for wp in _pick_waypoints():
		if not is_inside_tree():
			return
		var p := scene.instantiate() as BurstHomingProjectile
		p.body = homing_target # HomingProjectile's target is `body`
		p.set_waypoint(wp.global_position)
		add_child(p)
		p.global_position = origin.global_position
		p.prepare() # locks in spawn point + points the arrow at its waypoint before the first frame draws
		if stagger > 0.0:
			await get_tree().create_timer(stagger).timeout

func _pick_waypoints() -> Array:
	if waypoint_mode == WaypointMode.RANDOM_ONE:
		var i := random.randi_range(0, waypoints.size() - 1) if random else randi_range(0, waypoints.size() - 1)
		return [waypoints[i]]
	return waypoints

func do() -> void:
	var prev_animation = animator.animation
	animator.play(animation_name)
	await animator.animation_finished
	animator.play(prev_animation)
