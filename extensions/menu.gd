extends Control

const UI = preload("res://extensions/ui.gd")
const POTO = preload("res://new character/character_pink_idle.png")
const STORY = "Poto, yaşadığı küçük kasabanın her köşesini bildiğini sanıyordu. Bir gün daha önce hiç görmediği bir kapıyla karşılaştı. Kasabasının bilinmeyen bölgelerini keşfetmek için küçük bir maceraya çıktı."
var page := Control.new()
var select := AudioStreamPlayer.new()
var click := AudioStreamPlayer.new()
var busy := false
var silent := true
var automatic := false

func _ready() -> void:
	get_window().title = "POTO"
	preload("res://extensions/settings.gd").install(AudioManager)
	preload("res://extensions/journey_records.gd").install(AudioManager)
	select.bus = &"UI"
	click.bus = &"UI"
	if not AudioManager.has_node("MusicManager"):
		var music := preload("res://extensions/music.gd").new()
		music.name = "MusicManager"
		AudioManager.add_child(music)
	select.stream = AudioManager.jump_sfx.stream
	select.volume_db = -18
	select.pitch_scale = 1.35
	click.stream = preload("res://Assets/Sound/FX/DS_UI_Tiny_Click_01.wav")
	click.volume_db = -8
	add_child(select)
	add_child(click)
	for i in 3:
		var layer := TextureRect.new()
		layer.texture = load("res://extensions/scenery/town_%d.png" % i)
		layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		add_child(layer)
		layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		layer.modulate = Color.BLACK
		create_tween().tween_property(layer, "modulate", Color.WHITE, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	add_child(page)
	resized.connect(_fit)
	_fit()
	_home()

func _fit() -> void:
	page.scale = Vector2.ONE * minf(size.y / 648, size.x / 680)
	page.position = size * 0.5 - Vector2(320,324) * page.scale

func _clear() -> void:
	busy = false
	silent = true
	automatic = false
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()

func _hero(y: int) -> void:
	var hero := TextureRect.new()
	hero.texture = POTO
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.size = Vector2(188,188)
	hero.position = Vector2(220,y)
	page.add_child(hero)

func _home() -> void:
	_clear()
	_hero(-12)
	var title := UI.label(page, "POTO", Rect2(0,148,640,128), 103, UI.BOLD)
	title.add_theme_color_override("font_color", UI.PAPER)
	title.add_theme_color_override("font_outline_color", UI.INK)
	title.add_theme_constant_override("outline_size", 16)
	title.add_theme_color_override("font_shadow_color", UI.INK)
	title.add_theme_constant_override("shadow_offset_y", 9)
	title.position.y = -145
	title.create_tween().tween_property(title, "position:y", 148.0, 1.0).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	var first := _button("Oyuna Başla", 302, _open_story, true, 0.2)
	_button("Nasıl Oynanır?", 370, _open_help, false, 0.30).name = "HelpButton"
	_button("Koleksiyon", 438, _collection, false, 0.40).name = "CollectionButton"
	_button("Ayarlar", 506, _settings, false, 0.50).name = "SettingsButton"
	_button("Çıkış", 574, AudioManager.get_node("MusicManager").shutdown, false, 0.60)
	page.create_tween().tween_callback(_focus.bind(first)).set_delay(1.06)

func _settings() -> void:
	preload("res://extensions/settings_panel.gd").open(page,page.get_node("SettingsButton"))
	busy = false

func _open_story() -> void:
	SceneTransition.load_scene(preload("res://extensions/story_opening.tscn"))

func _collection() -> void:
	page.hide()
	preload("res://extensions/collection_view.gd").open(self,func():
		page.show()
		busy = false
		page.get_node("CollectionButton").grab_focus())

func _open_help() -> void:
	var help := preload("res://extensions/how_to_play.tscn").instantiate()
	help.closed.connect(func():
		page.show()
		busy = false
		_focus(page.get_node("HelpButton")))
	page.hide()
	add_child(help)

func _info(story: bool) -> void:
	if not story:
		_open_help()
		return
	_clear()
	var card := Panel.new()
	card.add_theme_stylebox_override("panel", UI.box(UI.PAPER, 36))
	card.position = Vector2(0,154)
	card.size = Vector2(640,407)
	page.add_child(card)
	_hero(-9)
	UI.label(page, "POTO", Rect2(0,190,640,50), 33)
	var body := UI.label(page, "", Rect2(35,245,570,195), 22, UI.REGULAR)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.text = STORY
	body.add_theme_constant_override("line_spacing", 5)
	_focus(_button("Devam Et", 466, _start, true))

func _focus(first: Button) -> void:
	if not is_instance_valid(first) or busy:
		return
	var target := first
	for child in page.get_children():
		if child is Button:
			child.disabled = false
			child.mouse_filter = Control.MOUSE_FILTER_STOP
			if child.get_global_rect().has_point(get_global_mouse_position()):
				target = child
	automatic = true
	target.grab_focus()
	if target.get_global_rect().has_point(get_global_mouse_position()):
		_scale(target, 1.1)
	silent = false

func _button(caption: String, y: int, action: Callable, main: bool, delay := 0.0) -> Button:
	var b := UI.button(page, caption, Vector2(165,y), Callable(), main)
	b.pressed.connect(_activate.bind(b, action, caption))
	b.pivot_offset = b.size / 2
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.mouse_entered.connect(_hover.bind(b))
	b.mouse_exited.connect(_exit_hover.bind(b))
	b.focus_entered.connect(_selected.bind(b))
	b.focus_exited.connect(_scale.bind(b,1.0))
	b.button_down.connect(_down.bind(b))
	b.button_up.connect(_up.bind(b))
	if delay > 0:
		b.disabled = true
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_theme_stylebox_override("disabled", b.get_theme_stylebox("normal"))
		b.add_theme_color_override("font_disabled_color", UI.INK)
		b.scale = Vector2.ZERO
		b.modulate.a = 0
		var intro := b.create_tween().set_parallel()
		b.set_meta("motion", intro)
		intro.tween_property(b, "modulate:a", 1.0, 0.3).set_delay(delay)
		intro.tween_property(b, "scale", Vector2.ONE, 0.48).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return b

func _scale(b: Button, amount: float, duration := 0.17) -> void:
	if b.has_meta("motion"):
		b.get_meta("motion").kill()
	var motion := b.create_tween()
	b.set_meta("motion", motion)
	motion.tween_property(b, "scale", Vector2.ONE * amount, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _selected(b: Button) -> void:
	if silent or busy:
		return
	automatic = false
	select.play()
	_scale(b, 1.1)

func _hover(b: Button) -> void:
	if busy or silent:
		return
	if b.has_focus():
		if automatic:
			_selected(b)
	else:
		b.grab_focus()

func _exit_hover(b: Button) -> void:
	if b.has_focus() and not busy:
		automatic = true
		_scale(b, 1.0)

func _down(b: Button) -> void:
	if not busy:
		click.play()
		_scale(b, 0.92, 0.08)

func _up(b: Button) -> void:
	if not busy:
		_scale(b, 1.1 if b.has_focus() else 1.0)

func _activate(b: Button, action: Callable, caption: String) -> void:
	if busy or silent:
		return
	busy = true
	if b:
		_scale(b, 0.92, 0.06)
		await get_tree().create_timer(0.06).timeout
		_scale(b, 1.0, 0.1)
	await get_tree().create_timer(0.24 if caption == "Çıkış" else 0.11).timeout
	action.call()

func _start() -> void:
	preload("res://extensions/discovery.gd").start()

