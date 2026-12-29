extends StaticBody2D

signal opened
signal reset
@export_range(2,3) var required := 2
var sources := {}
var is_open := false
var slide: Tween
var awaiting_respawn := false

@onready var player := get_tree().get_first_node_in_group("Player") as CharacterBody2D

func _ready() -> void:
	set_physics_process(false)

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	# The existing death sequence restores movement after returning to spawn.
	if not player.movement_enabled:
		awaiting_respawn = true
	elif awaiting_respawn:
		_reset_puzzle()

func register_torch(torch: Area2D) -> void:
	if is_open or sources.has(torch):
		return
	sources[torch] = true
	set_physics_process(true)
	if sources.size() < required:
		return
	is_open = true
	$CollisionShape2D.set_deferred("disabled", true)
	slide = create_tween().set_parallel()
	slide.tween_property($Bars, "position:y", -96.0, 0.32).set_trans(Tween.TRANS_SINE)
	slide.tween_property($Bars, "modulate:a", 0.0, 0.32)
	slide.chain().tween_callback($Bars.hide)
	opened.emit()

func _reset_puzzle() -> void:
	for torch in sources:
		if is_instance_valid(torch):
			torch.extinguish()
	sources.clear()
	awaiting_respawn = false
	set_physics_process(false)
	if not is_open:
		return
	is_open = false
	slide.kill()
	$Bars.position.y = 0.0
	$Bars.modulate.a = 1.0
	$Bars.show()
	$CollisionShape2D.set_deferred("disabled", false)
	reset.emit()

