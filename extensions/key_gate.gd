extends StaticBody2D

@export var finish: Area2D
var is_open := false

func _ready() -> void:
	$Sensor.body_entered.connect(_try_key)

func _physics_process(_delta: float) -> void:
	for body in $Sensor.get_overlapping_bodies():
		_try_key(body)

func _try_key(body: Node2D) -> void:
	if body.is_in_group("Player") and body.has_key:
		open_gate()

func open_gate() -> void:
	if is_open:
		return
	is_open = true
	$Door.modulate.a = 0.35
	$CollisionShape2D.set_deferred("disabled", true)
	finish.set_deferred("monitoring", true)
	set_physics_process(false)
