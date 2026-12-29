extends Control

signal completed

const UI = preload("res://extensions/ui.gd")
const Discovery = preload("res://extensions/discovery.gd")

@export var opening := true
var completed_once := false
var button_tween: Tween

func _ready() -> void:
	preload("res://extensions/settings.gd").install(AudioManager)
	_fit()
	resized.connect(_fit)
	$Timeline.animation_finished.connect(_animation_ended)
	var button: Button = $Composition/Skip
	button.add_theme_stylebox_override("normal", UI.box(UI.PAPER, 18, 2))
	button.add_theme_stylebox_override("hover", UI.box(UI.GOLD, 18, 2))
	button.add_theme_stylebox_override("pressed", UI.box(Color("#ffd6e5"), 18, 1))
	button.add_theme_color_override("font_color", UI.INK)
	button.add_theme_color_override("font_hover_color", UI.INK)
	button.add_theme_color_override("font_pressed_color", UI.INK)
	button.add_theme_color_override("font_focus_color", UI.INK)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("#ae577f")
	focus.set_border_width_all(3)
	focus.set_corner_radius_all(18)
	button.add_theme_stylebox_override("focus", focus)
	button.pivot_offset = button.size * 0.5
	button.mouse_entered.connect(_scale_button.bind(1.06))
	button.mouse_exited.connect(_scale_button.bind(1.0))
	button.button_down.connect(_scale_button.bind(0.94))
	button.button_up.connect(_scale_button.bind(1.0))
	button.pressed.connect(skip)
	button.grab_focus()
	var preferences := AudioManager.get_node_or_null("Preferences")
	if preferences != null:
		button.focus_entered.connect(preferences.focus_sound.play)
	button.mouse_entered.connect(button.grab_focus)
	$Timeline.play("sequence")

func _fit() -> void:
	$Composition.scale = Vector2.ONE * minf(size.x / 1152.0, size.y / 648.0)
	$Composition.position = (size - Vector2(1152,648) * $Composition.scale) * 0.5

func _scale_button(amount: float) -> void:
	if button_tween != null:
		button_tween.kill()
	button_tween = create_tween()
	button_tween.tween_property($Composition/Skip, "scale", Vector2.ONE * amount, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not completed_once:
		get_viewport().set_input_as_handled()
		skip()

func _animation_ended(animation: StringName) -> void:
	if animation == &"sequence":
		_finish()

func skip() -> void:
	if completed_once:
		return
	$Click.play()
	$Timeline.seek($Timeline.get_animation("sequence").length, true, true)
	_finish()

func _finish() -> void:
	if completed_once:
		return
	completed_once = true
	$Timeline.pause()
	$Composition/Skip.hide()
	if opening:
		Discovery.start()
	else:
		completed.emit()

func chime() -> void:
	$Chime.play()
