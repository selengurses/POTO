extends "res://Scripts/LevelFinishDoor.gd"

# The key's pickup area can overlap the door's entrance.
func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		_on_body_entered(body)

func _on_body_entered(body):
	super._on_body_entered(body)
	if transitioning:
		set_physics_process(false)
