extends Node

const Data = preload("res://extensions/journey_catalog.gd")
const UI = preload("res://extensions/ui.gd")
const SAVE_VERSION := 2
const DEFAULT_PATH := "user://poto_collection.cfg"

var save_path := DEFAULT_PATH
var stats: Dictionary
var endings := {}
var achievements := {}
var new_badges: Array[String] = []
var active := false
var elapsed := 0.0
var unsaved_time := 0.0
var level := 0
var result := {}
var peak_gems := 0
var peak_stars := 0
var defeated_this_run := {}
var career_seen_this_run := {}
var pending: Array[Array] = []
var toast: Panel
var toast_motion: Tween
var sound: AudioStreamPlayer
var layer: CanvasLayer

static func install(audio: Node) -> Node:
	var tracker := audio.get_node_or_null("JourneyRecords")
	if tracker == null:
		tracker = new()
		tracker.name = "JourneyRecords"
		audio.add_child(tracker)
	return tracker

static func defaults() -> Dictionary:
	return {"started":0,"finished":0,"deaths":0,"active_time":0.0,"best_gems":0,"best_stars":0,
		"min_deaths":-1,"max_deaths":-1,"fastest":-1.0,"latest":"","peak_gems":0,"peak_stars":0,"level":0,
		"defeated":0,"best_defeated":-1,"all_enemy_finishes":0}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_records()
	_evaluate({"lifetime_deaths":stats.deaths}, false)
	new_badges.clear()
	get_tree().node_added.connect(_observe)
	get_window().close_requested.connect(save_records)
	layer = CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	sound = AudioStreamPlayer.new()
	sound.bus = &"UI"
	sound.stream = AudioManager.level_complete_sfx.stream
	sound.volume_db = -16.0
	add_child(sound)

func load_records() -> void:
	stats = defaults()
	endings.clear()
	achievements.clear()
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK and cfg.load(save_path + ".bak") != OK:
		return
	var saved: Variant = cfg.get_value("collection", "stats", {})
	if saved is Dictionary:
		for key in stats:
			var value: Variant = saved.get(key)
			if typeof(value) == typeof(stats[key]) or (stats[key] is float and value is int):
				stats[key] = value
	saved = cfg.get_value("collection", "endings", {})
	if saved is Dictionary:
		for row in Data.ENDINGS:
			var entry: Variant = saved.get(row[0])
			if entry is Dictionary and entry.get("count") is int and entry.get("date") is String and entry["count"] > 0:
				endings[row[0]] = entry
	saved = cfg.get_value("collection", "achievements", {})
	if saved is Dictionary:
		for row in Data.ACHIEVEMENTS:
			if saved.get(row[0]) is String:
				achievements[row[0]] = saved[row[0]]

func save_records() -> bool:
	var cfg := ConfigFile.new()
	cfg.set_value("collection", "version", SAVE_VERSION)
	cfg.set_value("collection", "stats", stats)
	cfg.set_value("collection", "endings", endings)
	cfg.set_value("collection", "achievements", achievements)
	if cfg.save(save_path + ".tmp") != OK:
		return false
	if FileAccess.file_exists(save_path):
		if DirAccess.rename_absolute(save_path, save_path + ".bak") != OK:
			push_warning("POTO koleksiyon yedeği güncellenemedi.")
			return false
	if DirAccess.rename_absolute(save_path + ".tmp", save_path) == OK:
		unsaved_time = 0.0
		return true
	else:
		push_warning("POTO koleksiyon dosyası güncellenemedi.")
		return false

func reset_records() -> void:
	stats = defaults()
	endings.clear()
	achievements.clear()
	new_badges.clear()
	pending.clear()
	result.clear()
	defeated_this_run.clear()
	career_seen_this_run.clear()
	_dismiss_toast()
	# Replace the recovery copy too so a reset cannot resurrect old records.
	if save_records():
		DirAccess.copy_absolute(save_path, save_path + ".bak")

func begin() -> void:
	active = true
	elapsed = 0.0
	level = 0
	peak_gems = 0
	peak_stars = 0
	defeated_this_run.clear()
	career_seen_this_run.clear()
	result = {}
	new_badges.clear()
	pending.clear()
	_dismiss_toast()
	stats.started += 1
	save_records()

func _observe(node: Node) -> void:
	if active and node.name == &"LevelEndVideo":
		reach_level(level)

func enter_level(number: int) -> void:
	if active and number > level:
		reach_level(number - 1)
		level = number

func reach_level(number: int) -> void:
	if number > stats.level:
		stats.level = number
		_evaluate({"level": number})
		save_records()

func _process(delta: float) -> void:
	var tree := get_tree()
	var stage := tree.current_scene
	var play := active and stage != null and stage.scene_file_path.begins_with("res://Scenes/Levels/Level_") and not tree.paused and not tree.root.has_node("LevelEndVideo") and not tree.has_group("poto_overlay")
	if not play:
		if toast != null:
			toast.hide()
		if toast_motion != null and toast_motion.is_valid():
			toast_motion.pause()
		return
	elapsed += delta
	stats.active_time += delta
	unsaved_time += delta
	if unsaved_time >= 15.0:
		save_records()
	var player := tree.get_first_node_in_group("Player")
	if player == null or not player.movement_enabled:
		if toast != null:
			toast.hide()
		if toast_motion != null and toast_motion.is_valid():
			toast_motion.pause()
		return
	if toast != null:
		toast.show()
		if toast_motion != null and toast_motion.is_valid():
			toast_motion.play()
	elif not pending.is_empty():
		_show_toast(pending.pop_front())

func metric(kind: String) -> void:
	if active:
		_evaluate({kind: 1})

func record_death() -> void:
	if active:
		stats.deaths += 1
		_evaluate({"death":1,"lifetime_deaths":stats.deaths})
		save_records()

func observe_enemies(stage: Node, enemies: Array[Node]) -> void:
	if not active:
		return
	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy.is_dead:
			continue
		var id := stage.scene_file_path + "::" + str(stage.get_path_to(enemy))
		if defeated_this_run.has(id):
			continue
		defeated_this_run[id] = true
		if not career_seen_this_run.has(id):
			career_seen_this_run[id] = true
			stats.defeated += 1
			_evaluate({"defeated":stats.defeated})
			save_records()

func restore_stage_defeats(stage_path: String, kept_paths: Array) -> void:
	var prefix := stage_path + "::"
	for id in defeated_this_run.keys():
		if id.begins_with(prefix):
			defeated_this_run.erase(id)
	for path in kept_paths:
		defeated_this_run[prefix + str(path)] = true

func pickup(gems: int, stars: int) -> void:
	if not active:
		return
	peak_gems = maxi(peak_gems, gems)
	peak_stars = maxi(peak_stars, stars)
	stats.peak_gems = maxi(stats.peak_gems, peak_gems)
	stats.peak_stars = maxi(stats.peak_stars, peak_stars)
	_evaluate({"gems":gems,"stars":stars,"perfect":int(gems == 51 and stars == 23)})

func finish(gems: int, stars: int, deaths: int, enemy_total: int) -> Dictionary:
	var row := Data.ending_for(gems, stars)
	var defeated := defeated_this_run.size()
	if not active or row.is_empty():
		return result if not result.is_empty() else {"row":row,"seconds":elapsed,"death":deaths,"defeated":defeated,"new_ending":false,"badges":[]}
	active = false
	_dismiss_toast()
	pending.clear()
	var id: String = row[0]
	var fresh := not endings.has(id)
	var entry: Dictionary = endings.get(id, {"date":Time.get_date_string_from_system(),"count":0})
	entry.count += 1
	endings[id] = entry
	stats.finished += 1
	stats.best_gems = maxi(stats.best_gems, gems)
	stats.best_stars = maxi(stats.best_stars, stars)
	stats.best_defeated = maxi(stats.best_defeated, defeated)
	var all_enemies := defeated == enemy_total
	stats.all_enemy_finishes += int(all_enemies)
	stats.min_deaths = deaths if stats.min_deaths < 0 else mini(stats.min_deaths, deaths)
	stats.max_deaths = maxi(stats.max_deaths, deaths)
	stats.fastest = elapsed if stats.fastest < 0.0 else minf(stats.fastest, elapsed)
	stats.latest = id
	stats.level = 10
	var perfect := gems == 51 and stars == 23
	_evaluate({"level":10,"finished":stats.finished,"endings":endings.size(),
		"all_enemies":int(all_enemies),
		"finish_deaths":deaths,"zero_death":int(deaths == 0),"immortal":int(deaths == 0 and perfect),
		"speed":int(elapsed < Data.SPEED_LIMIT_SECONDS),"empty":int(gems == 0 and stars == 0)}, false)
	result = {"row":row,"seconds":elapsed,"death":deaths,"defeated":defeated,"new_ending":fresh,"badges":new_badges.duplicate()}
	save_records()
	if fresh:
		sound.play()
	return result

func _evaluate(values: Dictionary, notify := true) -> void:
	var changed := false
	for row in Data.ACHIEVEMENTS:
		if Data.enabled(row) and not achievements.has(row[0]) and values.get(row[4], 0) >= row[5]:
			achievements[row[0]] = Time.get_date_string_from_system()
			new_badges.append(row[1])
			if notify:
				pending.append(row)
			changed = true
	if changed:
		save_records()

func unlocked_count() -> int:
	var count := 0
	for row in Data.ACHIEVEMENTS:
		if Data.enabled(row) and achievements.has(row[0]):
			count += 1
	return count

func best_ending() -> String:
	var best := 0
	var title := "—"
	for row in Data.ENDINGS:
		var entry: Dictionary = endings.get(row[0], {})
		if entry.get("count", 0) > best:
			best = entry.count
			title = row[1]
	return title

static func clock(seconds: float) -> String:
	var total := maxi(0, int(seconds))
	return "%02d:%02d:%02d" % [int(total / 3600.0), int(total / 60.0) % 60, total % 60]

func _show_toast(row: Array) -> void:
	toast = Panel.new()
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(toast)
	toast.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	toast.offset_left = -325.0
	toast.offset_right = -18.0
	toast.offset_top = 82.0
	toast.offset_bottom = 180.0
	toast.add_theme_stylebox_override("panel", UI.box(UI.PAPER, 18, 3))
	var badge := TextureRect.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge.texture = Data.badge(row[7])
	toast.add_child(badge)
	badge.position = Vector2(12,26)
	badge.size = Vector2(38,38)
	for label in [
		UI.label(toast,"Başarım Açıldı!",Rect2(58,7,237,19),13),
		UI.label(toast,row[1],Rect2(58,26,237,23),17),
		UI.label(toast,row[2],Rect2(58,52,237,38),13,UI.REGULAR)
	]:
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size.x = 237
	toast.modulate.a = 0.0
	toast.scale = Vector2.ONE * 0.95
	sound.play()
	toast_motion = create_tween()
	toast_motion.tween_property(toast,"modulate:a",1.0,0.22)
	toast_motion.parallel().tween_property(toast,"scale",Vector2.ONE,0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	toast_motion.tween_interval(3.2)
	toast_motion.tween_property(toast,"modulate:a",0.0,0.22)
	toast_motion.tween_callback(_dismiss_toast)

func _dismiss_toast() -> void:
	if toast_motion != null and toast_motion.is_running():
		toast_motion.kill()
	if is_instance_valid(toast):
		toast.queue_free()
	toast = null
