
extends Control

@onready var video_player: VideoStreamPlayer = $VideoStreamPlayer

var next_scene: PackedScene

func _ready() -> void:
	video_player.finished.connect(_on_video_finished)

func play_video(video: VideoStream, scene: PackedScene) -> void:
	next_scene = scene
	video_player.stream = video
	video_player.modulate.a = 0.0
	video_player.play()

	var tween = create_tween()
	tween.tween_property(video_player, "modulate:a", 1.0, 0.8)

func _on_video_finished() -> void:
	video_player.stop()
	video_player.hide()

	if next_scene:
		SceneTransition.load_scene(next_scene)

	queue_free()
