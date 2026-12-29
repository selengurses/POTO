extends Node2D

const TUTORIAL_DISTANCE := 400.0
const TOP := -58.0
const HALF_WIDTH := 28.0

@export_range(700.0, 1500.0) var launch_speed := 1060.0
@export var tutorial_hint: Label

@onready var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
@onready var collider := player.get_node("CollisionShape2D") as CollisionShape2D
@onready var capsule := collider.shape as CapsuleShape2D
@onready var previous_foot := _foot_position()

func _physics_process(_delta: float) -> void:
	var foot := _foot_position()
	if tutorial_hint != null:
		tutorial_hint.visible = player.movement_enabled and foot.length() <= TUTORIAL_DISTANCE
	# Check the point where the feet cross the spring top, after player movement.
	if player.movement_enabled and player.velocity.y >= 0.0 and previous_foot.y < TOP and foot.y >= TOP:
		var crossing_x := lerpf(previous_foot.x, foot.x, inverse_lerp(previous_foot.y, foot.y, TOP))
		if absf(crossing_x) < HALF_WIDTH + capsule.radius:
			player.velocity.y = -launch_speed
			preload("res://extensions/discovery.gd").event("spring")
			$SpringSound.play()
			$Sprite.region_rect.position.x = 65
			$RestoreSprite.start()
	previous_foot = foot

func _foot_position() -> Vector2:
	return to_local(collider.to_global(Vector2(0.0, capsule.height * 0.5)))

func _on_restore_sprite_timeout() -> void:
	$Sprite.region_rect.position.x = 130
