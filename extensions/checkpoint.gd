extends Area2D

const Discovery = preload("res://extensions/discovery.gd")
const TUTORIAL_DISTANCE := 360.0

@export_range(1, 10) var level := 8
@export_range(1, 2) var order := 1
@export var broken_pairs: Dictionary[NodePath, NodePath]
@export var torch_gates: Array[NodePath]
@export var keyed_gates: Array[NodePath]
@export var show_tutorial := true

var snapshot := {}
var pickup_paths: Array[NodePath] = []
var star_ids: Array[int] = []
@onready var stage := get_parent().get_parent()
@onready var player := stage.get_node("Player") as CharacterBody2D

func _ready() -> void:
	for pickup in stage.get_node("Coins").get_children():
		pickup_paths.append(stage.get_path_to(pickup))
	for star in Discovery.stage_stars(stage):
		star_ids.append(star.star_id)
	body_entered.connect(_activate)
	$Notice.timeout.connect($Activated.hide)
	set_physics_process(show_tutorial)
	var pending: Dictionary = GameManager.get_meta(Discovery.CHECKPOINT_RELOAD, {})
	if pending.get("stage", "") != stage.scene_file_path:
		return
	if pending.get("order", 1) != order:
		if order < pending.get("order", 1):
			_show_active()
		return
	GameManager.remove_meta(Discovery.CHECKPOINT_RELOAD)
	snapshot = pending
	stage.set_meta(&"poto_stage_checkpoint", snapshot)
	for path in snapshot["removed"]:
		var node := stage.get_node_or_null(path)
		if node != null:
			node.queue_free()
	for path in snapshot.get("lit_torches", []):
		var torch := stage.get_node_or_null(path)
		if torch != null:
			torch.ignite.call_deferred()
	for path in snapshot.get("open_keyed_gates", []):
		stage.get_node(path).open_gate.call_deferred()
	for path in snapshot.get("defeated_enemies", []):
		var enemy := stage.get_node_or_null(path)
		if enemy != null:
			enemy.take_hit.call_deferred()
	player.has_key = snapshot["key"]
	player.global_position = $Arrival.global_position
	player.spawn_point.global_position = $Arrival.global_position
	_show_active()

func _physics_process(_delta: float) -> void:
	$Tutorial.visible = player.movement_enabled and global_position.distance_to(player.global_position) <= TUTORIAL_DISTANCE

func _activate(body: Node2D) -> void:
	var latest: Dictionary = stage.get_meta(&"poto_stage_checkpoint", {})
	if body != player or not player.movement_enabled or order <= latest.get("order", 0):
		return
	var removed: Array[NodePath] = []
	for path in pickup_paths:
		var pickup := stage.get_node_or_null(path) as Area2D
		if pickup == null or pickup.has_meta(&"poto_collected") or not pickup.monitoring or (pickup.is_key and player.has_key):
			removed.append(path)
	for wall_path in broken_pairs:
		var wall := stage.get_node_or_null(wall_path)
		# An active fuse isn't a solved puzzle, so only save broken walls.
		if wall == null or not wall.get_node("Barrier").visible:
			removed.append(wall_path)
			removed.append(broken_pairs[wall_path])
	var lit_torches: Array[NodePath] = []
	for path in torch_gates:
		var gate := stage.get_node_or_null(path)
		if gate != null:
			for torch in gate.sources:
				lit_torches.append(stage.get_path_to(torch))
	var saved_stars: Array[int] = []
	for star_id in star_ids:
		if Discovery.collected().has(star_id):
			saved_stars.append(star_id)
	var open_keyed_gates: Array[NodePath] = []
	for path in keyed_gates:
		if stage.get_node(path).is_open:
			open_keyed_gates.append(path)
	var defeated_enemies: Array[NodePath] = []
	for enemy in Discovery.stage_enemies(stage):
		if enemy.is_dead:
			defeated_enemies.append(stage.get_path_to(enemy))
	snapshot = {
		"stage": stage.scene_file_path,
		"order": order,
		"score": GameManager.score,
		"stars": saved_stars,
		"key": player.has_key,
		"removed": removed,
		"lit_torches": lit_torches,
		"open_keyed_gates": open_keyed_gates,
		"defeated_enemies": defeated_enemies,
	}
	stage.set_meta(&"poto_stage_checkpoint", snapshot)
	player.spawn_point.global_position = $Arrival.global_position
	Discovery.event("checkpoint")
	_show_active()
	$Activated.show()
	$Notice.start()
	$Chime.play()

func _show_active() -> void:
	$Flag.region_rect = Rect2(65, 195, 64, 64)
	$Tutorial.hide()
	set_physics_process(false)
	set_deferred("monitoring", false)
