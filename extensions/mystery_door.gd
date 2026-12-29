@tool
extends Node2D

@export_range(0.0, 1.0) var openness := 0.0:
	set(value):
		openness = value
		if is_node_ready():
			_apply_opening()

func _ready() -> void:
	_apply_opening()

func _apply_opening() -> void:
	$Closed.modulate.a = 1.0 - openness
	$Opening.modulate.a = openness
	$Glow.modulate.a = openness * 0.43
