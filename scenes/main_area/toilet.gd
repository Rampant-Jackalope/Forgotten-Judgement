
extends Node3D
@export var animation_player: AnimationPlayer
@export var audio_player: AudioStreamPlayer3D
@export var water_normal: MeshInstance3D
@export var water_flushing: MeshInstance3D

var _tween: Tween

func _ready() -> void:
	assert(animation_player)
	assert(audio_player)
	assert(water_normal)
	assert(water_flushing)

	water_flushing.hide()

func _on_interacted(_interactor: Interactor, _pop: Callable) -> void:
	if _tween and _tween.is_running(): _tween.kill()

	if animation_player.is_playing(): animation_player.stop()
	animation_player.play("toiletHandleAction")
	audio_player.play()

	_tween = get_tree().create_tween()
	_tween.tween_callback(water_flushing.show)
	_tween.tween_callback(water_normal.hide)

	_tween.tween_interval(2)

	_tween.tween_callback(water_flushing.hide)
	_tween.tween_callback(water_normal.show)

	_tween.play()