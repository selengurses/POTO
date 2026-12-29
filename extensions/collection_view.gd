extends Control

const UI = preload("res://extensions/ui.gd")
const Data = preload("res://extensions/journey_catalog.gd")
const Records = preload("res://extensions/journey_records.gd")
const Discovery = preload("res://extensions/discovery.gd")

var profile: Node
var on_close: Callable
var frame: Panel
var content: Control
var dialog: Panel
var tabs: Array[Button] = []
var selected := 0

static func open(parent: Control, back: Callable) -> Control:
	var view := new()
	view.on_close = back
	parent.add_child(view)
	return view

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	profile = Records.install(AudioManager)
	var shade := ColorRect.new()
	shade.color = Color("#28233ec5")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	frame = Panel.new()
	frame.add_theme_stylebox_override("panel", UI.box(UI.PAPER,32))
	add_child(frame)
	frame.size = Vector2(900,610)
	UI.label(frame,"Koleksiyon",Rect2(20,16,860,49),36,UI.BOLD)
	for i in 3:
		tabs.append(_button(frame, ["Sonlar","Başarımlar","İstatistikler"][i], Rect2(118 + i * 224,76,216,42), _tab.bind(i),20))
	_button(frame,"Geri",Rect2(28,550,150,39),_close)
	_button(frame,"Koleksiyon Verilerini Sıfırla",Rect2(571,550,300,39),_confirm,15)
	resized.connect(_fit)
	_fit()
	_tab(0)

func _fit() -> void:
	frame.scale = Vector2.ONE * minf(size.x / 940.0,size.y / 645.0)
	frame.position = (size - frame.size * frame.scale) * 0.5

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if is_instance_valid(dialog):
			_close_dialog()
		else:
			_close()

func _close() -> void:
	hide()
	queue_free()
	on_close.call()

func _button(parent: Control, text: String, rect: Rect2, action: Callable, font := 18) -> Button:
	var button := UI.button(parent,text,rect.position,Callable())
	button.add_theme_font_size_override("font_size",font)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = Color("#ae577f")
	focus.set_border_width_all(3)
	focus.set_corner_radius_all(15)
	button.add_theme_stylebox_override("focus", focus)
	button.custom_minimum_size = rect.size
	button.size = rect.size
	button.pivot_offset = rect.size * 0.5
	button.mouse_entered.connect(_motion.bind(button,1.025))
	button.mouse_exited.connect(_motion.bind(button,1.0))
	button.button_down.connect(_motion.bind(button,0.97))
	button.button_up.connect(_motion.bind(button,1.0))
	button.pressed.connect(func():
		AudioManager.get_node("Preferences").click.play()
		action.call())
	return button

func _motion(button: Button, amount: float) -> void:
	if button.has_meta("pulse"):
		button.get_meta("pulse").kill()
	var motion := button.create_tween()
	button.set_meta("pulse",motion)
	motion.tween_property(button,"scale",Vector2.ONE * amount,0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _tab(index: int) -> void:
	selected = index
	if is_instance_valid(content):
		frame.remove_child(content)
		content.queue_free()
	content = Control.new()
	frame.add_child(content)
	content.position = Vector2(28,130)
	content.size = Vector2(844,410)
	for i in tabs.size():
		tabs[i].add_theme_stylebox_override("normal", UI.box(UI.GOLD if i == index else UI.PAPER,18,2))
	tabs[index].grab_focus()
	match index:
		0: _endings()
		1: _achievements()
		2: _stats()
	content.modulate.a = 0.0
	content.create_tween().tween_property(content,"modulate:a",1.0,0.2).set_trans(Tween.TRANS_SINE)

func _progress(title: String, amount: int, total: int) -> void:
	UI.label(content,"%s   %d/%d" % [title, amount,total],Rect2(0,0,844,27),20,UI.SEMIBOLD)
	var bar := ProgressBar.new()
	content.add_child(bar)
	bar.position = Vector2(192,34)
	bar.custom_minimum_size = Vector2(0,8)
	bar.show_percentage = false
	bar.max_value = total
	bar.value = amount
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for part in ["background","fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = UI.GOLD if part == "fill" else Color("#e4dce9")
		style.border_color = UI.INK
		style.set_border_width_all(1)
		style.set_corner_radius_all(5)
		bar.add_theme_stylebox_override(part, style)
	bar.size = Vector2(460,10)

func _icon(parent: Control, index: int, rect: Rect2) -> void:
	var icon := TextureRect.new()
	icon.texture = Data.badge(index)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(icon)
	icon.position = rect.position
	icon.size = rect.size

func _endings() -> void:
	_progress("Keşfedilen Sonlar",profile.endings.size(),Data.ENDINGS.size())
	for i in Data.ENDINGS.size():
		var row: Array = Data.ENDINGS[i]
		var visible_ending: bool = profile.endings.has(row[0])
		var card := _button(content,"",Rect2(5 + (i % 4) * 211,56 + floori(i / 4.0) * 113,200,102),_ending_detail.bind(row))
		card.add_theme_stylebox_override("normal",UI.box(Color("#fff2ce") if visible_ending else Color("#e9e2ed"),18,2))
		_icon(card,row[7] if visible_ending else 12,Rect2(76,5,48,48))
		var label := UI.label(card,row[1] if visible_ending else "???",Rect2(9,54,182,42),16,UI.MEDIUM)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ending_detail(row: Array) -> void:
	var entry: Dictionary = profile.endings.get(row[0],{})
	_open_dialog()
	if entry.is_empty():
		_icon(dialog,12,Rect2(218,20,64,64))
		UI.label(dialog,"???",Rect2(0,84,500,38),28)
		UI.label(dialog,"Bu son henüz keşfedilmedi.",Rect2(15,130,470,64),21,UI.REGULAR)
	else:
		_icon(dialog,row[7],Rect2(218,14,64,64))
		UI.label(dialog,row[1],Rect2(0,76,500,39),27)
		var text := UI.label(dialog,"",Rect2(30,116,440,99),19,UI.REGULAR)
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.text = row[2]
		UI.label(dialog,"%d–%d elmas  /  %d–%d yıldız" % [row[3],row[4],row[5],row[6]],Rect2(12,217,476,35),18)
		UI.label(dialog,"İlk keşif %s   ·   %d ulaşma" % [entry.date,entry.count],Rect2(12,252,476,33),17,UI.REGULAR)
	_button(dialog,"Geri",Rect2(175,299,150,42),_close_dialog).grab_focus()

func _scroll() -> VBoxContainer:
	var scroll := ScrollContainer.new()
	content.add_child(scroll)
	scroll.position = Vector2(6,55)
	scroll.size = Vector2(832,350)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",8)
	scroll.add_child(list)
	return list

func _achievements() -> void:
	var enabled_count := 0
	for row in Data.ACHIEVEMENTS:
		enabled_count += int(Data.enabled(row))
	_progress("Kazanılan Başarımlar",profile.unlocked_count(),enabled_count)
	var list := _scroll()
	for category in Data.CATEGORIES.size():
		var heading := Label.new()
		heading.text = Data.CATEGORIES[category]
		heading.add_theme_font_override("font",UI.BOLD)
		heading.add_theme_font_size_override("font_size",20)
		heading.add_theme_color_override("font_color",UI.INK)
		list.add_child(heading)
		for row in Data.ACHIEVEMENTS:
			if row[3] != category or not Data.enabled(row):
				continue
			var earned: bool = profile.achievements.has(row[0])
			var hidden: bool = row[6] and not earned
			var item := _row(list, earned)
			_icon(item,row[7] if not hidden else 12,Rect2(8,8,52,52))
			var suffix := "Kazanıldı" if earned else "Kilitli"
			if not hidden and not earned and row[5] > 1:
				var values := {"finished":profile.stats.finished,"endings":profile.endings.size(),
					"gems":profile.stats.peak_gems,"stars":profile.stats.peak_stars,"level":profile.stats.level,
					"defeated":profile.stats.defeated,"lifetime_deaths":profile.stats.deaths}
				if values.has(row[4]):
					suffix = "%d/%d" % [mini(values[row[4]],row[5]),row[5]]
			if row[0] == "town_guardian" and not earned:
				suffix = "%d/%d" % [profile.defeated_this_run.size(),Discovery.ENEMIES]
			_left(item,"Gizli Başarım" if hidden else row[1],Rect2(68,5,510,27),20)
			_left(item,"Koşul keşfedilene kadar gizli." if hidden else row[2],Rect2(68,33,640,29),15)
			UI.label(item,suffix,Rect2(704,9,94,47),16,UI.MEDIUM)

func _row(list: VBoxContainer, earned := false) -> Panel:
	var item := Panel.new()
	item.focus_mode = Control.FOCUS_ALL
	item.custom_minimum_size.y = 68
	item.add_theme_stylebox_override("panel", UI.box(Color("#fff2ce") if earned else Color("#ede6ef"),14,1))
	list.add_child(item)
	item.focus_entered.connect(func(): item.modulate = Color("#efd0ef"))
	item.focus_exited.connect(func(): item.modulate = Color.WHITE)
	return item

func _left(parent: Control, text: String, rect: Rect2, font: int) -> void:
	var label := UI.label(parent,text,rect,font,UI.MEDIUM)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

func _stats() -> void:
	UI.label(content,"Yolculuk İstatistikleri",Rect2(0,0,844,40),22)
	var list := _scroll()
	var stats: Dictionary = profile.stats
	var done: bool = stats.finished > 0
	var empty := "Henüz tamamlanan oyun yok"
	var latest := Data.ending_named(stats.latest)
	var rows := [
		["Başlatılan oyunlar",str(stats.started)],["Tamamlanan oyunlar",str(stats.finished)],
		["Keşfedilen farklı sonlar",str(profile.endings.size())],["Kazanılan başarımlar",str(profile.unlocked_count())],
		["En yüksek elmas",str(stats.best_gems) if done else empty],["En yüksek yıldız",str(stats.best_stars) if done else empty],
		["Toplam ölüm",str(stats.deaths)],["Bir bitirişte en az ölüm",str(stats.min_deaths) if done else empty],
		["Bir bitirişte en fazla ölüm",str(stats.max_deaths) if done else empty],
		["Toplam etkisiz hâle getirilen düşman",str(stats.defeated)],
		["Bir bitirişte en çok düşman",str(stats.best_defeated) if stats.best_defeated >= 0 else empty],
		["Tüm düşmanlarla bitirilen oyunlar",str(stats.all_enemy_finishes)],
		["En hızlı bitiriş",Records.clock(stats.fastest) if done else empty],
		["Aktif oyun süresi",Records.clock(stats.active_time)],["Son ulaşılan hikâye sonu",latest[1] if not latest.is_empty() else empty],
		["En sık ulaşılan hikâye sonu",profile.best_ending() if done else empty]
	]
	for row in rows:
		var item := _row(list)
		_left(item,row[0],Rect2(20,4,370,59),20)
		var value := UI.label(item,row[1],Rect2(380,4,405,59),19,UI.MEDIUM)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func _open_dialog() -> void:
	_close_dialog()
	for child in frame.get_children():
		child.hide()
	dialog = Panel.new()
	frame.add_child(dialog)
	dialog.position = Vector2(200,125)
	dialog.size = Vector2(500,360)
	dialog.add_theme_stylebox_override("panel",UI.box(UI.PAPER,27,4))

func _close_dialog() -> void:
	if not is_instance_valid(dialog):
		return
	frame.remove_child(dialog)
	dialog.queue_free()
	dialog = null
	for child in frame.get_children():
		child.show()
	tabs[selected].grab_focus()

func _confirm() -> void:
	_open_dialog()
	UI.label(dialog,"Koleksiyonu Sıfırla",Rect2(10,30,480,52),27)
	var text := UI.label(dialog,"",Rect2(34,96,432,156),21,UI.REGULAR)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.text = "Tüm keşfedilen sonlar, kazanılan başarımlar ve oyun istatistikleri silinecek. Bu işlem geri alınamaz. Devam etmek istiyor musun?"
	_button(dialog,"İptal",Rect2(65,280,170,45),_close_dialog).grab_focus()
	_button(dialog,"Sıfırla",Rect2(265,280,170,45),func():
		profile.reset_records()
		_close_dialog()
		_tab(selected))
