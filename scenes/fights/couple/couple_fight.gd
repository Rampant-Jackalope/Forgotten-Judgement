extends Node2D

@export var initial_attack_delay: float = 0.5
@export var survival_time_seconds: float = 30
@export var couple_health: Health

@export var min_attack_interval: float = 0:
	set(value):
		min_attack_interval = value
		if max_attack_interval < value: max_attack_interval = value
@export var max_attack_interval: float = 1:
	set(value):
		max_attack_interval = value
		if min_attack_interval > value: min_attack_interval = value

var attack_cooldown_timer: Timer
var couple_damage_timer: Timer
var rng = RandomNumberGenerator.new()

var player: Node2D
var player_controller: PlayerController2D
var player_health: Health

var _attacks: Array[AttackBase] = []
var _finished := false
var _attack_running := false

func _ready() -> void:
	attack_cooldown_timer = Timer.new()

	attack_cooldown_timer.timeout.connect(_spawn_projectile)
	attack_cooldown_timer.one_shot = true
	add_child(attack_cooldown_timer)

	assert(couple_health != null, "Couple health node is not assigned")

	player = get_node("Player2D")
	assert(player != null, "Could not find player node")

	var player_body = player.get_node("Body")
	assert(player_body != null, "Could not find player body component, cannot connect to death signal")
	player_body.died.connect(_on_player_death)

	player_controller = player_body.get_node("PlayerController2D")
	assert(player_controller != null)

	player_health = player.get_node("Health")
	assert(player_health != null, "Could not find player health component")

	for child in get_children():
		if child is AttackBase:
			_attacks.push_back(child)

	attack_cooldown_timer.start(initial_attack_delay)

	# The couple's health running out == the survival time running out
	couple_health.became_empty.connect(_on_couple_timeout)

	# Take 1 damage per tick, spaced so health reaches 0 exactly at survival_time_seconds.
	# couple_health._health is set in its own _ready, but max_health is an export so it's safe to read here.
	couple_damage_timer = Timer.new()
	couple_damage_timer.wait_time = survival_time_seconds / float(couple_health.max_health)
	couple_damage_timer.one_shot = false
	couple_damage_timer.timeout.connect(_on_couple_damage_tick)
	add_child(couple_damage_timer)
	couple_damage_timer.start()

func _spawn_projectile() -> void:
	# TODO: actually get some animation in there and create unique attacks
	if _finished or _attack_running:
		return
	_attack_running = true
	await _attacks.pick_random().trigger(rng)
	_attack_running = false
	if _finished:
		return
	attack_cooldown_timer.start(rng.randf_range(min_attack_interval, max_attack_interval))

func _on_couple_damage_tick() -> void:
	couple_health.damage(1)

func _on_player_death() -> void:
	if _finished:
		return
	_finish()
	DialogicFlags.set_fought(DialogicFlags.Npc.COUPLE_GUY, false)
	DialogicFlags.set_fought(DialogicFlags.Npc.COUPLE_GIRL, false)
	Dialogic.VAR.COUPLE.FIGHT_IN_PROGRESS = true
	PlayerPositionMarkers.transition("Generic_Player_Death") # TODO: change
	WorldManager.set_world_to_3d()
	Util.get_player().run_locked_dialogue("misc-popups", "couple_fight_death")

func _on_couple_timeout() -> void:
	if _finished:
		return
	_finish()
	DialogicFlags.set_fought(DialogicFlags.Npc.COUPLE_GUY, true)
	DialogicFlags.set_fought(DialogicFlags.Npc.COUPLE_GIRL, true)
	Dialogic.VAR.COUPLE.FIGHT_IN_PROGRESS = false
	WorldManager.set_world_to_3d()

func _finish() -> void:
	_finished = true
	couple_damage_timer.stop()
	attack_cooldown_timer.stop()
