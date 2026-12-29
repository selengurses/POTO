extends Area2D

signal ignited(torch: Area2D)
var lit := false
var flicker: Tween

func _ready() -> void:
	add_to_group("poto_interactable")

func can_interact() -> bool:
	return not lit

func interaction_label() -> String:
	return "Yak"

func interact(body: CharacterBody2D) -> void:
	if lit or not body.is_in_group("Player"):
		return
	ignite()
	$Ignition.play()
	preload("res://extensions/discovery.gd").event("torch")

func ignite() -> void:
	if lit:
		return
	lit = true
	set_deferred("monitoring", false)
	$Sprite.region_rect = Rect2(65, 1105, 64, 64)
	flicker = create_tween().set_loops()
	flicker.tween_interval(0.18)
	flicker.tween_callback(func(): $Sprite.region_rect.position.x = 130)
	flicker.tween_interval(0.16)
	flicker.tween_callback(func(): $Sprite.region_rect.position.x = 65)
	ignited.emit(self)

func extinguish() -> void:
	if not lit:
		return
	lit = false
	flicker.kill()
	$Sprite.region_rect = Rect2(0, 1105, 64, 64)
	set_deferred("monitoring", true)

