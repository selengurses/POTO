extends Node2D

const UI = preload("res://extensions/ui.gd")
const GROUP := &"poto_interactable"
const RANGE := 80.0
const PROMPT_OFFSET := Vector2(0, -66)
const FADE_SECONDS := 0.16

var player: CharacterBody2D
var candidates: Array[Node] = []
var target: Area2D
var key_down := false
var prompt := Panel.new()
var action_label: Label
@onready var player_center := player.get_node("CollisionShape2D") as CollisionShape2D

static func install(level_player: CharacterBody2D) -> void:
	var stage := level_player.get_parent()
	var objects := level_player.get_tree().get_nodes_in_group(GROUP).filter(stage.is_ancestor_of)
	if objects.is_empty():
		return
	var interaction := new()
	interaction.name = "ObjectInteraction"
	interaction.player = level_player
	interaction.candidates.assign(objects)
	level_player.add_child(interaction)

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	top_level = true
	z_index = 3
	prompt.name = "Prompt"
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.add_theme_stylebox_override("panel", UI.box(UI.PAPER, 10, 2))
	prompt.modulate.a = 0.0
	prompt.hide()
	add_child(prompt)
	var key := Panel.new()
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key.add_theme_stylebox_override("panel", UI.box(UI.GOLD, 6, 0))
	prompt.add_child(key)
	key.position = Vector2(5, 5)
	key.size = Vector2(22, 22)
	UI.label(key, "E", Rect2(0, 0, 22, 22), 14, UI.MEDIUM).mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_label = UI.label(prompt, "", Rect2(32, 0, 0, 32), 16, UI.MEDIUM)
	action_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _can_control() -> bool:
	var tree := get_tree()
	return not tree.paused and player.movement_enabled and not tree.has_group("poto_overlay") and not tree.root.has_node("LevelEndVideo")

func _nearest() -> Area2D:
	var nearest: Area2D
	var distance_limit := RANGE * RANGE
	for object in candidates:
		if not is_instance_valid(object) or object.is_queued_for_deletion() or not object.can_interact():
			continue
		var distance: float = player_center.global_position.distance_squared_to(object.global_position)
		if distance <= distance_limit and (nearest == null or distance < distance_limit):
			nearest = object
			distance_limit = distance
	return nearest

func _process(delta: float) -> void:
	var can_control := _can_control()
	var nearest := _nearest() if can_control else null
	if nearest != target:
		target = nearest
		if target != null:
			action_label.text = target.interaction_label()
			action_label.size.x = action_label.get_minimum_size().x
			prompt.size = Vector2(action_label.size.x + 41, 32)
			prompt.position.x = -prompt.size.x * 0.5
			prompt.modulate.a = 0.0
	if target != null:
		global_position = target.global_position + PROMPT_OFFSET
	var goal := 1.0 if target != null else 0.0
	prompt.modulate.a = move_toward(prompt.modulate.a, goal, delta / FADE_SECONDS) if can_control else 0.0
	prompt.visible = prompt.modulate.a > 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("interact"):
		key_down = false
	elif event.is_action_pressed("interact") and not key_down:
		key_down = true
		if _can_control():
			var nearest := _nearest()
			if nearest != null:
				get_viewport().set_input_as_handled()
				nearest.interact(player)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		key_down = false
