extends Area2D

@export var next_scene: PackedScene
@export var ending_video: VideoStream
var leaving := false

func _ready() -> void:
	body_entered.connect(_enter)

func _enter(body: Node2D) -> void:
	if leaving or not body.is_in_group("Player"):
		return
	leaving = true
	add_to_group("poto_overlay")
	body.movement_enabled = false
	AudioManager.level_complete_sfx.play()
	if ending_video:
		var video_screen = preload("res://Scenes/Prefabs/level_end_video.tscn").instantiate()
		get_tree().root.add_child(video_screen)
		video_screen.play_video(ending_video, next_scene)
	else:
		SceneTransition.load_scene(next_scene)
