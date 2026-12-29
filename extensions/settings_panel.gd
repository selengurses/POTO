extends CanvasLayer

const UI = preload("res://extensions/ui.gd")
const LABELS := ["Genel ses", "Müzik", "Ses efektleri", "Menü sesleri"]
var prefs
var card := Panel.new()
var sliders: Array[HSlider] = []
var values: Array[Label] = []
var mode: Button
var resolution: Button
var previous: Control
var opener: Button
var ready_for_sound := false
var closing := false
var size_step := 1

static func open(parent_page: Control, source: Button) -> void:
	var panel := new()
	panel.previous = parent_page
	panel.opener = source
	parent_page.hide()
	parent_page.get_parent().add_child(panel)

func _ready() -> void:
	name = "Settings"
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	prefs = AudioManager.get_node("Preferences")
	var shade := ColorRect.new()
	shade.color = Color("#28233e80")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(card)
	card.add_theme_stylebox_override("panel",UI.box(UI.PAPER,36))
	card.size = Vector2(704,602)
	var fit := func():
		card.scale = Vector2.ONE * minf(shade.size.x / 756,shade.size.y / 648)
		card.position = (shade.size - card.size * card.scale) * 0.5
	shade.resized.connect(fit)
	fit.call()
	UI.label(card,"Ayarlar",Rect2(0,17,704,52),36)
	_section("Ses",72)
	for i in LABELS.size():
		_slider(i)
	_section("Görüntü",315)
	UI.label(card,"Ekran modu",Rect2(42,360,238,50),22,UI.MEDIUM).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	UI.label(card,"Pencere çözünürlüğü",Rect2(42,427,280,50),22,UI.MEDIUM).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	mode = _button("",Rect2(332,360,330,50),_change_mode)
	resolution = _button("",Rect2(332,427,330,50),_pick_size)
	resolution.gui_input.connect(func(event: InputEvent):
		if event.is_pressed():
			size_step = -1 if event is InputEventMouseButton and event.position.x < 64 else 1)
	for selector: Button in [mode,resolution]:
		selector.draw.connect(_arrows.bind(selector))
	_button("Varsayılan Ayarlara Dön",Rect2(42,517,348,56),_reset)
	_button("Geri",Rect2(416,517,246,56),_back,true)
	_refresh()
	sliders[0].grab_focus()
	ready_for_sound = true

func _section(caption: String, y: int) -> void:
	var heading := UI.label(card,caption,Rect2(42,y,120,34),23)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	heading.add_theme_color_override("font_color",Color("#92415e"))
	var line := ColorRect.new()
	line.position = Vector2(167,y+17)
	line.size = Vector2(495,2)
	line.color = Color("#e7d7c8")
	card.add_child(line)

func _slider(i: int) -> void:
	var y := 111 + i*50
	var label := UI.label(card,LABELS[i],Rect2(42,y,198,42),21,UI.MEDIUM)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var slider := HSlider.new()
	slider.name = prefs.GROUPS[i]
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.position = Vector2(238,y)
	slider.size = Vector2(338,42)
	slider.accessibility_name = LABELS[i]
	var track := UI.box(Color("#e8dfd5"),7,0)
	track.set_border_width_all(0)
	track.shadow_size = 0
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	slider.add_theme_stylebox_override("slider",track)
	var fill := track.duplicate() as StyleBoxFlat
	fill.bg_color = Color("#ffbb47")
	slider.add_theme_stylebox_override("grabber_area",fill)
	slider.add_theme_stylebox_override("grabber_area_highlight",fill)
	var image := Image.create(24,24,false,Image.FORMAT_RGBA8)
	for x in 24:
		for row in 24:
			var d := Vector2(x,row).distance_to(Vector2(11.5,11.5))
			if d < 12:
				image.set_pixel(x,row,UI.INK if d > 9 else Color("#ff9abc"))
	var knob := ImageTexture.create_from_image(image)
	slider.add_theme_icon_override("grabber",knob)
	slider.add_theme_icon_override("grabber_highlight",knob)
	card.add_child(slider)
	sliders.append(slider)
	var percent := UI.label(card,"",Rect2(578,y,84,42),21,UI.MEDIUM)
	percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	values.append(percent)
	_watch(slider)
	slider.value_changed.connect(func(v: float):
		percent.text = "%%%d" % int(v)
		prefs.set_level(prefs.GROUPS[i],int(v)))
	slider.drag_ended.connect(func(_changed: bool): prefs.save())

func _watch(control: Control) -> void:
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = Color("#b64670")
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(14 if control is HSlider else 26)
	ring.set_expand_margin_all(3)
	control.add_theme_stylebox_override("focus",ring)
	control.focus_entered.connect(func():
		if ready_for_sound:
			prefs.focus_sound.play())
	control.mouse_entered.connect(func():
		if not (control is Button and control.disabled):
			control.grab_focus())

func _button(caption: String, bounds: Rect2, action: Callable, primary := false) -> Button:
	var b := UI.button(card,caption,bounds.position,action,primary)
	b.add_theme_font_size_override("font_size",21)
	b.size = bounds.size
	b.pivot_offset = b.size/2
	var disabled := UI.box(Color("#e8dfd5"),24,1)
	disabled.border_color = Color("#baaeb1")
	b.add_theme_stylebox_override("disabled",disabled)
	b.add_theme_color_override("font_disabled_color",Color("#716673"))
	_watch(b)
	b.focus_entered.connect(_scale.bind(b,1.035))
	b.focus_exited.connect(_scale.bind(b,1.0))
	b.button_down.connect(func():
		prefs.click.play()
		_scale(b,0.94))
	b.button_up.connect(_scale.bind(b,1.0))
	return b

func _scale(b: Button, factor: float) -> void:
	if b.has_meta("motion"):
		b.get_meta("motion").kill()
	var tween := b.create_tween()
	b.set_meta("motion",tween)
	tween.tween_property(b,"scale",Vector2.ONE*factor,0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _refresh() -> void:
	for i in sliders.size():
		var v: int = prefs.levels[prefs.GROUPS[i]]
		sliders[i].set_value_no_signal(v)
		values[i].text = "%%%d" % v
	mode.text = "Tam ekran" if prefs.fullscreen else "Pencere"
	resolution.disabled = prefs.fullscreen or prefs.supported().is_empty()
	var dims: Vector2i = prefs.resolution if prefs.resolution != Vector2i.ZERO else prefs.initial_size
	resolution.text = "Otomatik" if prefs.fullscreen else "%d × %d" % [dims.x,dims.y]

func _change_mode() -> void:
	prefs.fullscreen = not prefs.fullscreen
	prefs.apply_display()
	prefs.save()
	_refresh()

func _arrows(selector: Button) -> void:
	if selector.disabled:
		return
	for side in [-1,1]:
		var center := selector.size / 2 + Vector2(side * 137,0)
		var points := PackedVector2Array([center + Vector2(-side*4,-6),center + Vector2(side*3,0),center + Vector2(-side*4,6)])
		selector.draw_polyline(points,UI.INK,3,true)

func _pick_size() -> void:
	_next_size(size_step)
	size_step = 1

func _next_size(direction := 1) -> void:
	var options: Array[Vector2i] = prefs.supported()
	options.push_front(Vector2i.ZERO)
	var index := options.find(prefs.resolution)
	prefs.resolution = options[posmod(index+direction,options.size())]
	prefs.apply_display()
	prefs.save()
	_refresh()

func _reset() -> void:
	prefs.reset()
	_refresh()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		prefs.click.play()
		_back()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		if mode.has_focus() or (resolution.has_focus() and not resolution.disabled):
			get_viewport().set_input_as_handled()
			prefs.click.play()
			if mode.has_focus():
				_change_mode()
			else:
				_next_size(-1 if event.is_action_pressed("ui_left") else 1)

func _back() -> void:
	if closing:
		return
	closing = true
	prefs.save()
	hide()
	previous.show()
	opener.grab_focus()
	queue_free()

