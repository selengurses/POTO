extends Area2D

signal exploded
@export var ground_path: NodePath = ^"../Ground"
@export var tutorial_hint: Label
@export var warning_text := "Geri çekil!"

const TUTORIAL_DISTANCE := 400.0

var armed := false
var blink: Tween
var player: CharacterBody2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player") as CharacterBody2D
	add_to_group("poto_interactable")
	$Fuse.timeout.connect(_explode)
	$Warning.text = warning_text
	set_process(tutorial_hint != null)

func _process(_delta: float) -> void:
	var player_active: bool = is_instance_valid(player) and player.movement_enabled
	if armed:
		if not player_active:
			$Warning.hide()
			set_process(false)
	elif tutorial_hint != null:
		tutorial_hint.visible = player_active and global_position.distance_to(player.global_position) <= TUTORIAL_DISTANCE

func can_interact() -> bool:
	return not armed

func interaction_label() -> String:
	return "Etkinleştir"

func interact(body: CharacterBody2D) -> void:
	if armed or not body.is_in_group("Player"):
		return
	armed = true
	player = body
	if tutorial_hint != null:
		tutorial_hint.hide()
	if player.movement_enabled:
		$Warning.show()
		set_process(true)
	set_deferred("monitoring", false)
	$Fuse.start()
	blink = create_tween().set_loops()
	blink.tween_property($Sprite, "modulate", Color(1.6, 1.3, 1.1), 0.125)
	blink.tween_property($Sprite, "modulate", Color.WHITE, 0.125)

func _explode() -> void:
	$Warning.hide()
	set_process(false)
	blink.kill()
	$Sprite.modulate = Color.WHITE
	exploded.emit()
	_hit_nearby_player()
	$Burst.play()
	$Sprite.region_rect = Rect2(260, 65, 64, 64)
	var flash := create_tween().set_parallel()
	flash.tween_property($Sprite, "scale", Vector2.ONE * 1.6, 0.22)
	flash.tween_property($Sprite, "modulate:a", 0.0, 0.22)
	flash.chain().tween_interval(0.55)
	flash.chain().tween_callback(queue_free)

func _hit_nearby_player() -> void:
	var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D
	var ground := get_node_or_null(ground_path) as TileMapLayer
	if player == null or not player.movement_enabled or ground == null or ground.tile_set == null:
		return

	var player_collision := player.get_node("CollisionShape2D") as CollisionShape2D
	var bomb_cell := ground.local_to_map(ground.to_local(global_position))
	var cell_size := Vector2(ground.tile_set.tile_size)
	# The bomb's cell and its immediate neighbors are lethal. Edge contact
	# alone leaves one full tile between the bomb cell and the player's body.
	var blast := RectangleShape2D.new()
	blast.size = cell_size * 3.0 - Vector2(0.02, 0.02)
	var center := ground.to_global(ground.map_to_local(bomb_cell))
	var blast_transform := Transform2D(ground.global_transform.x, ground.global_transform.y, center)
	if not blast.collide(blast_transform, player_collision.shape, player_collision.global_transform):
		return
	AudioManager.death_sfx.play()
	preload("res://extensions/discovery.gd").event("bomb_death")
	player.death_particles.emitting = true
	player.death_tween()

