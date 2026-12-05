extends AudioStreamPlayer

@export var start_next: AudioStreamPlayer

func _ready() -> void:
	self.finished.connect(func():
		if start_next != null: start_next.playing = true
	)
