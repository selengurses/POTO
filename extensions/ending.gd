extends Area2D

const UI = preload("res://extensions/ui.gd")
const Discovery = preload("res://extensions/discovery.gd")
const TOTAL = Discovery.DIAMONDS
const RANKS = ["Kasabanın Misafiri", "Meraklı Gezgin", "Sokak Kâşifi", "İz Peşinde", "Sırların İz Sürücüsü", "Kasabanın Usta Kâşifi"]
const Data = preload("res://extensions/journey_catalog.gd")
const Records = preload("res://extensions/journey_records.gd")
var result_data := {}
var final_score := 0
var final_stars := 0
var finished := false
var leaving := false

static func outcome(score: int, stars: int) -> Array:
	return Data.ending_for(score,stars)

static func rank_for_stars(stars: int) -> String:
	var rank := 0
	for minimum in [1, 6, 12, 18, Discovery.STARS]:
		if stars >= minimum:
			rank += 1
	return RANKS[rank]

func _ready() -> void:
	body_entered.connect(_finish)

func _finish(body: Node2D) -> void:
	if finished or not body.is_in_group("Player") or not body.movement_enabled:
		return
	finished = true
	final_score = GameManager.score
	final_stars = Discovery.collected().size()
	body.movement_enabled = false
	add_to_group("poto_overlay")
	var tracker := Records.install(AudioManager)
	var stage := get_parent()
	tracker.observe_enemies(stage,Discovery.stage_enemies(stage))
	result_data = tracker.finish(final_score,final_stars,Discovery.deaths(),Discovery.ENEMIES)
	get_tree().paused = true
	$"../UserInterface".hide()
	var backdrop := CanvasLayer.new()
	backdrop.name = "Return"
	backdrop.layer = 1
	backdrop.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(backdrop)
	var cutscene := preload("res://extensions/story_return.tscn").instantiate()
	backdrop.add_child(cutscene)
	await cutscene.completed
	_show_result()
	get_node("Result/Backdrop/Card/Replay").grab_focus()

func _show_result() -> void:
	var score := final_score
	var stars := final_stars
	var ending: Array = result_data["row"]
	var overlay := CanvasLayer.new()
	overlay.name = "Result"
	overlay.layer = 2
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(overlay)
	var shade := ColorRect.new()
	shade.name = "Backdrop"
	shade.color = Color("#201c40ba")
	overlay.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := Panel.new()
	card.name = "Card"
	shade.add_child(card)
	card.add_theme_stylebox_override("panel", UI.box(UI.PAPER, 38))
	card.size = Vector2(760,620)
	var fit := func():
		card.scale = Vector2.ONE * minf(shade.size.x / 810, shade.size.y / 785)
		card.position = shade.size / 2 - Vector2(380,270) * card.scale
	shade.resized.connect(fit)
	fit.call()
	var hero := TextureRect.new()
	hero.texture = preload("res://new character/character_pink_idle.png")
	hero.position = Vector2(316,-106)
	card.add_child(hero)
	UI.label(card, "Tebrikler!  Oyunu bitirdin!", Rect2(0,27,760,30), 22)
	UI.label(card, ending[1], Rect2(0,71,760,51), 39, UI.BOLD).name = "Title"
	var badge := TextureRect.new()
	badge.texture = Data.badge(ending[7])
	badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.add_child(badge)
	badge.size = Vector2(55,55)
	badge.position = Vector2(643,53)
	badge.pivot_offset = badge.size * 0.5
	var body_text := UI.label(card, "", Rect2(48,131,664,103), 21, UI.REGULAR)
	body_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_text.text = ending[2]
	UI.label(card,"Elmas  %d/%d       Yıldız  %d/%d       Bölüm  %d/%d" % [score,TOTAL,stars,Discovery.STARS,Discovery.LEVELS,Discovery.LEVELS],Rect2(10,239,740,33),21,UI.MEDIUM)
	UI.label(card,"Ölüm  %d       Süre  %s" % [result_data.death,Records.clock(result_data.seconds)],Rect2(10,276,740,32),19,UI.MEDIUM)
	UI.label(card,"Etkisiz Hâle Getirilen Düşmanlar  %d/%d" % [result_data.defeated,Discovery.ENEMIES],Rect2(10,307,740,27),17).name = "Enemies"
	UI.label(card,rank_for_stars(stars),Rect2(0,334,760,32),24).name = "Rank"
	var records := Records.install(AudioManager)
	var notice := "Yeni Son Keşfedildi!" if result_data.new_ending else "Sonlar Koleksiyonu"
	UI.label(card,"%s   %d/%d" % [notice,records.endings.size(),Data.ENDINGS.size()],Rect2(0,368,760,32),19)
	UI.label(card,"Bu Yolculuğun Başarımları",Rect2(0,406,760,25),17)
	var scroll := ScrollContainer.new()
	card.add_child(scroll)
	scroll.position = Vector2(68,437)
	scroll.size = Vector2(624,99)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.focus_mode = Control.FOCUS_ALL
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var unlocked: Array = result_data.badges
	if unlocked.is_empty():
		unlocked = ["Bu yolculukta yeni başarım açılmadı."]
	for achievement in unlocked:
		var line := Label.new()
		line.text = achievement
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.add_theme_font_override("font",UI.MEDIUM)
		line.add_theme_font_size_override("font_size",17)
		line.add_theme_color_override("font_color",UI.INK)
		list.add_child(line)
	var replay := UI.button(card,"Tekrar Oyna",Vector2(26,550),_leave.bind(true),true)
	replay.name = "Replay"
	var collection := UI.button(card,"Koleksiyon",Vector2(275,550),_collection.bind(shade,card))
	var home := UI.button(card,"Ana Menü",Vector2(524,550),_leave.bind(false))
	home.name = "Home"
	for button: Button in [replay,collection,home]:
		button.size = Vector2(210,53)
		button.add_theme_font_size_override("font_size",22)
		button.pivot_offset = button.size / 2
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_scale.bind(button,1.08))
		button.focus_exited.connect(_scale.bind(button,1.0))
		button.button_down.connect(_scale.bind(button,0.92))
		button.button_up.connect(_scale.bind(button,1.0))
	if result_data.new_ending:
		badge.scale = Vector2.ZERO
		badge.create_tween().tween_property(badge,"scale",Vector2.ONE,0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_celebrate(card)

func _collection(shade: Control, card: Panel) -> void:
	AudioManager.get_node("Preferences").click.play()
	card.hide()
	preload("res://extensions/collection_view.gd").open(shade,func():
		card.show()
		card.get_node("Replay").grab_focus())

func _scale(button: Button, amount: float) -> void:
	if button.has_meta("motion"):
		button.get_meta("motion").kill()
	var motion := button.create_tween()
	button.set_meta("motion", motion)
	motion.tween_property(button, "scale", Vector2.ONE * amount, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _celebrate(card: Panel) -> void:
	for i in 12:
		var gem := TextureRect.new()
		gem.texture = Discovery.icon() if i % 2 else preload("res://Assets/platformPack_item008.png")
		gem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gem.size = Vector2(40,40)
		gem.pivot_offset = gem.size / 2
		gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gem.position = Vector2(340,-22)
		gem.modulate.a = 0.0
		card.add_child(gem)
		var destination := Vector2(340,-22) + Vector2.from_angle(PI + (i + 0.5) * PI / 12) * Vector2(330,64)
		var burst := gem.create_tween().set_parallel()
		burst.tween_property(gem, "modulate:a", 1.0, 0.12).set_delay(0.28)
		burst.tween_property(gem, "position", destination, 0.6).set_delay(0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		burst.tween_property(gem, "rotation", 1.5, 1.0)
		burst.tween_property(gem, "modulate:a", 0.0, 0.42).set_delay(0.86)
		burst.chain().tween_callback(gem.queue_free)

func _leave(replay: bool) -> void:
	if leaving or not get_tree().paused:
		return
	leaving = true
	var click := AudioStreamPlayer.new()
	click.bus = &"UI"
	click.stream = preload("res://Assets/Sound/FX/DS_UI_Tiny_Click_01.wav")
	click.volume_db = -8
	$Result.add_child(click)
	click.play()
	await get_tree().create_timer(0.17).timeout
	get_tree().paused = false
	if replay:
		Discovery.start()
	else:
		SceneTransition.load_scene(load("res://extensions/menu.tscn"))

