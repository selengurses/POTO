extends Control

const UI = preload("res://extensions/ui.gd")
const Discovery = preload("res://extensions/discovery.gd")
@export var level: int
@export var standalone := false
var shade := ColorRect.new()
var resume: Button
var entry_score: int
var stage_star_ids: Array[int] = []
var stage_enemies: Array[Node] = []
var awaiting_respawn := false
@onready var level_player := get_tree().get_first_node_in_group("Player") as CharacterBody2D

func _ready() -> void:
	preload("res://extensions/object_interaction.gd").install(level_player)
	entry_score = GameManager.score
	stage_enemies = Discovery.stage_enemies(get_parent().get_parent())
	for star in Discovery.stage_stars(get_parent().get_parent()):
		stage_star_ids.append(star.star_id)
	for coin in $"../../Coins".get_children():
		if coin is Area2D and not coin.is_key:
			coin.body_entered.connect(_lock_diamond.bind(coin))
	preload("res://extensions/settings.gd").install(AudioManager)
	var tracker := AudioManager.get_node_or_null("JourneyRecords")
	if tracker != null:
		tracker.enter_level(level)
	process_mode = Node.PROCESS_MODE_ALWAYS
	var hints := get_node_or_null("../../TutorialText")
	if hints:
		for hint in hints.get_children():
			if hint is Label:
				hint.add_theme_font_override("font", UI.REGULAR)
				hint.add_theme_font_size_override("font_size", 27)
				hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_counter($"../GameUI/Score", 16)
	var score: Label = $"../GameUI/Score/ScoreLabel"
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var total := score.duplicate() as Label
	total.name = "DiamondTotal"
	total.text = "/%d" % Discovery.DIAMONDS
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	score.add_sibling(total)
	total.position.x = score.position.x + score.size.x + 2
	_star_counter()
	if has_node("../GameUI/KeyCounter"):
		_counter($"../GameUI/KeyCounter", 174)
	var badge := Panel.new()
	badge.add_theme_stylebox_override("panel", UI.box(UI.PAPER, 22, 2))
	add_child(badge)
	badge.anchor_left = 0.5
	badge.anchor_right = 0.5
	badge.offset_left = -87
	badge.offset_right = 87
	badge.offset_top = 14
	badge.offset_bottom = 78
	UI.label(badge, "Bölüm %02d" % level, Rect2(0,3,174,32), 21, UI.MEDIUM)
	var dots := Discovery.LEVELS
	for i in dots:
		var dot := Panel.new()
		var style := UI.box(UI.GOLD if i + 1 == level else (Color("#67c7a1") if i < level else Color("#dfdce6")), 9, 0)
		style.set_border_width_all(1)
		style.shadow_size = 0
		dot.add_theme_stylebox_override("panel", style)
		badge.add_child(dot)
		dot.size = Vector2.ONE * (12 if i + 1 == level else 9)
		dot.position = Vector2(35 + i * 104.0 / (dots - 1),46) - dot.size / 2
	shade.color = Color("28233e99")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.hide()
	var card := Panel.new()
	card.add_theme_stylebox_override("panel", UI.box(UI.PAPER,32))
	shade.add_child(card)
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left = -190
	card.offset_top = -140
	card.offset_right = 190
	card.offset_bottom = 140
	UI.label(card, "Oyun Duraklatıldı", Rect2(0,26,380,52), 30)
	resume = UI.button(card, "Devam Et", Vector2(35,106), _toggle, true)
	var options := UI.button(card, "Ayarlar", Vector2(35,182), Callable())
	options.name = "SettingsButton"
	options.pressed.connect(preload("res://extensions/settings_panel.gd").open.bind(card,options))
	for b: Button in [resume,options]:
		b.pivot_offset = b.size / 2
		b.mouse_entered.connect(b.grab_focus)
		b.focus_entered.connect(_motion.bind(b,1.06))
		b.focus_exited.connect(_motion.bind(b,1.0))
		b.button_down.connect(_motion.bind(b,0.92))
		b.button_up.connect(_motion.bind(b,1.0))
		b.button_down.connect(AudioManager.get_node("Preferences").click.play)
		b.focus_entered.connect(AudioManager.get_node("Preferences").focus_sound.play)

func _lock_diamond(body: Node2D, coin: Area2D) -> void:
	if body == level_player:
		coin.set_meta(&"poto_collected", true)
		coin.set_deferred("monitoring", false)
		Discovery.note_pickup()

func _physics_process(_delta: float) -> void:
	var tree := get_tree()
	if tree.paused or not is_instance_valid(level_player):
		return
	var tracker := AudioManager.get_node_or_null("JourneyRecords")
	if tracker != null:
		tracker.observe_enemies(get_parent().get_parent(),stage_enemies)
	var exit := get_node_or_null("../../LevelFinishDoor")
	# The original keyed exits use the same animation before playing a video.
	if tree.has_group("poto_overlay") or tree.root.has_node("LevelEndVideo") or (exit != null and exit.transitioning):
		awaiting_respawn = false
		return
	if not level_player.movement_enabled:
		awaiting_respawn = true
	elif awaiting_respawn:
		awaiting_respawn = false
		_reload_attempt.call_deferred()

func _reload_attempt() -> void:
	var tree := get_tree()
	if tree.current_scene != get_parent().get_parent():
		return
	var saved_score := entry_score
	var star_ids := stage_star_ids.duplicate()
	var snapshot: Dictionary = tree.current_scene.get_meta(&"poto_stage_checkpoint", {})
	var stage_path := tree.current_scene.scene_file_path
	if tree.reload_current_scene() == OK:
		GameManager.score = snapshot.get("score", saved_score)
		for star_id in star_ids:
			Discovery.collected().erase(star_id)
		for star_id in snapshot.get("stars", []):
			Discovery.collected()[star_id] = true
		if not snapshot.is_empty():
			GameManager.set_meta(Discovery.CHECKPOINT_RELOAD, snapshot)
		var tracker := AudioManager.get_node_or_null("JourneyRecords")
		if tracker != null:
			tracker.restore_stage_defeats(stage_path,snapshot.get("defeated_enemies",[]))
		Discovery.record_death()
		if not snapshot.is_empty():
			Discovery.event("checkpoint_respawn")

func _motion(b: Button, amount: float) -> void:
	if b.has_meta("motion"):
		b.get_meta("motion").kill()
	var tween := b.create_tween()
	b.set_meta("motion",tween)
	tween.tween_property(b,"scale",Vector2.ONE*amount,0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _star_counter() -> void:
	var counter := Control.new()
	counter.name = "StarCounter"
	add_child(counter)
	counter.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	counter.offset_left = -134
	counter.offset_right = -16
	counter.offset_top = 16
	counter.offset_bottom = 68
	counter.pivot_offset = Vector2(54,26)
	var icon := TextureRect.new()
	icon.name = "ScoreTexture"
	icon.texture = Discovery.icon()
	counter.add_child(icon)
	var value := Label.new()
	value.name = "ScoreLabel"
	counter.add_child(value)
	_style(counter)
	value.size.x = 68
	var update := func():
		if standalone:
			var local_stars := 0
			for star_id in stage_star_ids:
				if Discovery.collected().has(star_id):
					local_stars += 1
			value.text = "%d/%d" % [local_stars, stage_star_ids.size()]
		else:
			value.text = "%d/%d" % [Discovery.collected().size(), Discovery.STARS]
	update.call()
	for star in Discovery.stage_stars(get_parent().get_parent()):
		star.collected.connect(func():
			update.call()
			var pulse := counter.create_tween()
			pulse.tween_property(counter, "scale", Vector2.ONE * 1.13, 0.11)
			pulse.tween_property(counter, "scale", Vector2.ONE, 0.17))

func _counter(counter: Control, left: int) -> void:
	counter.position = Vector2(left,16)
	counter.size = Vector2(108,52)
	_style(counter)

func _style(counter: Control) -> void:
	var icon: TextureRect = counter.get_node("ScoreTexture")
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(4,3)
	icon.size = Vector2(46,46)
	var value: Label = counter.get_node("ScoreLabel")
	value.add_theme_font_override("font", UI.MEDIUM)
	value.add_theme_constant_override("outline_size",3)
	value.add_theme_color_override("font_outline_color",Color("#393551bc"))
	value.add_theme_color_override("font_color",UI.PAPER)
	value.add_theme_font_size_override("font_size",22)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	value.position = Vector2(46,0)
	value.size = Vector2(55,52)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not get_tree().has_group("poto_overlay") and not get_tree().root.has_node("LevelEndVideo"):
		get_viewport().set_input_as_handled()
		_toggle()

func _toggle() -> void:
	shade.visible = not shade.visible
	get_tree().paused = shade.visible
	if shade.visible:
		resume.grab_focus()

