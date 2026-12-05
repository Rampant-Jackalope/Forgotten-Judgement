extends AudioStreamPlayer

@export var area: Area3D
@export var is_initial: bool = true ## If this player is the first one that should be started

func _enter_tree() -> void:
	self.autoplay = false

func _ready() -> void:
	assert(area)

	area.body_entered.connect(func(_body):
		if is_initial: self.playing = true
	)
	area.body_exited.connect(func(_body):
		self.playing = false
	)

	if area.get_overlapping_bodies().size() > 0:
		self.playing = true
