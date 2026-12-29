extends Control

signal closed

const UI = preload("res://extensions/ui.gd")
const WIDE := Vector2(968, 530)
const TALL := Vector2(502, 893)
const CARD_GAP := 466.0
const STACK_GAP := 363.0

var index := 0
var closing := false
var quiet_focus := true
var page_motion: Tween
var dots: Array[Panel] = []
var back: Button
var previous: Button
var next: Button
var page_number: Label

@onready var composition: Panel = $Composition
@onready var pages: Control = $Composition/Pages
@onready var header: Label = $Composition/Header
@onready var footer: Control = $Composition/Footer

func _ready() -> void:
	composition.add_theme_stylebox_override("panel", UI.box(UI.PAPER, 36))
	previous = _button("‹", Vector2(-155, 4), 54, _step.bind(-1))
	next = _button("›", Vector2(101, 4), 54, _step.bind(1))
	back = _button("Geri", Vector2(171, 4), 91, _close)
	page_number = UI.label(footer, "", Rect2(-62, 23, 124, 26), 17, UI.MEDIUM)
	for i in pages.get_child_count():
		var dot := Panel.new()
		dot.add_theme_stylebox_override("panel", UI.box(UI.GOLD, 12, 0))
		dot.mouse_filter = MOUSE_FILTER_IGNORE
		footer.add_child(dot)
		dot.position = Vector2((i - 2) * 20 - 6, 10)
		dot.size = Vector2(12, 12)
		dots.append(dot)
	_fit()
	resized.connect(_fit)
	_show_page()
	back.grab_focus()
	quiet_focus = false

func _button(caption: String, pos: Vector2, width: float, action: Callable) -> Button:
	var button := UI.button(footer, caption, pos, action)
	button.add_theme_font_size_override("font_size", 23 if caption == "Geri" else 34)
	button.size = Vector2(width, 46)
	button.pivot_offset = button.size * 0.5
	button.add_theme_stylebox_override("disabled", UI.box(Color("#e9e2db"), 24, 1))
	button.add_theme_color_override("font_disabled_color", Color("#766f85"))
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("#ae577f")
	focus.set_border_width_all(3)
	focus.set_corner_radius_all(24)
	button.add_theme_stylebox_override("focus", focus)
	button.mouse_entered.connect(func():
		if not button.disabled:
			button.grab_focus())
	button.focus_entered.connect(func():
		if not quiet_focus:
			AudioManager.get_node("Preferences").focus_sound.play()
		_scale_button(button, 1.06))
	button.focus_exited.connect(_scale_button.bind(button, 1.0))
	button.button_down.connect(func():
		AudioManager.get_node("Preferences").click.play()
		_scale_button(button, 0.93))
	button.button_up.connect(_scale_button.bind(button, 1.06))
	return button

func _scale_button(button: Button, amount: float) -> void:
	if button.has_meta("help_motion"):
		button.get_meta("help_motion").kill()
	var motion := button.create_tween()
	button.set_meta("help_motion", motion)
	motion.tween_property(button, "scale", Vector2.ONE * amount, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _fit() -> void:
	var available := (size - Vector2(24, 24)).max(Vector2.ONE)
	var wide_scale := minf(available.x / WIDE.x, available.y / WIDE.y)
	var tall_scale := minf(available.x / TALL.x, available.y / TALL.y)
	var stacked := tall_scale > wide_scale
	var bounds := TALL if stacked else WIDE
	composition.size = bounds
	composition.scale = Vector2.ONE * (tall_scale if stacked else minf(1.0, wide_scale))
	composition.position = (size - bounds * composition.scale) * 0.5
	header.size.x = bounds.x
	footer.position = Vector2(bounds.x * 0.5 - 50.0, bounds.y - 70.0)
	for page in pages.get_children():
		page.get_child(1).position = Vector2(0, STACK_GAP) if stacked else Vector2(CARD_GAP, 0)

func _step(direction: int) -> void:
	var target := index + direction
	if target < 0 or target >= pages.get_child_count() or closing:
		return
	index = target
	_show_page()

func _show_page() -> void:
	for i in pages.get_child_count():
		var page := pages.get_child(i) as Control
		var active := i == index
		page.visible = active
		page.process_mode = PROCESS_MODE_INHERIT if active else PROCESS_MODE_DISABLED
		for card in page.get_children():
			var timeline := card.get_node("Timeline") as AnimationPlayer
			timeline.stop()
			if active:
				timeline.play("demo")
				timeline.advance(0)
		dots[i].modulate = Color.WHITE if active else Color("#786e88a0")
	page_number.text = "%d / %d" % [index + 1, pages.get_child_count()]
	var focus := get_viewport().gui_get_focus_owner()
	previous.disabled = index == 0
	next.disabled = index == pages.get_child_count() - 1
	if focus == previous and previous.disabled:
		next.grab_focus()
	elif focus == next and next.disabled:
		previous.grab_focus()
	if page_motion != null:
		page_motion.kill()
	var shown := pages.get_child(index) as Control
	shown.modulate.a = 0.0
	shown.position.x = 9.0
	page_motion = shown.create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	page_motion.tween_property(shown, "modulate:a", 1.0, 0.20)
	page_motion.tween_property(shown, "position:x", 0.0, 0.20)

func _input(event: InputEvent) -> void:
	if event.is_echo() or closing:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.get_node("Preferences").click.play()
		_close()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		get_viewport().set_input_as_handled()
		var direction := -1 if event.is_action_pressed("ui_left") else 1
		if index + direction >= 0 and index + direction < pages.get_child_count():
			AudioManager.get_node("Preferences").click.play()
			_step(direction)

func _close() -> void:
	if closing:
		return
	closing = true
	for page in pages.get_children():
		page.process_mode = PROCESS_MODE_DISABLED
		for card in page.get_children():
			card.get_node("Timeline").stop()
	hide()
	closed.emit()
	queue_free()
