extends Area2D

@export var rotation_speed: float = 180.0

func _process(delta):
	$Sprite2D.rotation_degrees += rotation_speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		AudioManager.death_sfx.play()
		body.death_particles.emitting = true
		body.death_tween()
