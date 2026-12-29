
extends Area2D

@export var next_scene: PackedScene
@export var ending_video: VideoStream

var level_end_video_scene = preload("res://Scenes/Prefabs/level_end_video.tscn")
var transitioning = false

func _on_body_entered(body):
	if body.is_in_group("Player") and body.has_key and not transitioning:
		transitioning = true

		get_tree().call_group("Player", "death_tween")
		AudioManager.level_complete_sfx.play()

		if ending_video:
			var video_screen = level_end_video_scene.instantiate()
			get_tree().root.add_child(video_screen)
			video_screen.play_video(ending_video, next_scene)
		else:
			SceneTransition.load_scene(next_scene)
