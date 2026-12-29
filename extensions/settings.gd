extends Node

const FILE := "user://poto_settings.cfg"
const GROUPS := ["Master", "Music", "SFX", "UI"]
const SIZES := [Vector2i(1280,720), Vector2i(1600,900), Vector2i(1920,1080)]
var levels := {}
var ramps := {}
var fullscreen := false
var resolution := Vector2i.ZERO
var initial_size: Vector2i
var initial_mode: int
var decoration := Vector2i.ZERO
var save_timer := Timer.new()
var focus_sound := AudioStreamPlayer.new()
var click := AudioStreamPlayer.new()

static func install(host: Node) -> void:
	if host.has_node("Preferences"):
		return
	var prefs := new()
	prefs.name = "Preferences"
	host.add_child(prefs)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var window := get_window()
	initial_size = window.size
	initial_mode = window.mode
	decoration = window.get_size_with_decorations() - window.size
	for group in GROUPS:
		if AudioServer.get_bus_index(group) < 0:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx,group)
			AudioServer.set_bus_send(idx,"Master")
	for child in get_parent().get_children():
		if child is AudioStreamPlayer:
			child.bus = &"SFX"
	focus_sound.stream = AudioManager.jump_sfx.stream
	focus_sound.volume_db = -18
	focus_sound.pitch_scale = 1.35
	click.stream = preload("res://Assets/Sound/FX/DS_UI_Tiny_Click_01.wav")
	click.volume_db = -8
	for player in [focus_sound, click]:
		player.bus = &"UI"
		add_child(player)
	save_timer.one_shot = true
	save_timer.wait_time = 0.18
	add_child(save_timer)
	save_timer.timeout.connect(save)
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(FILE) and cfg.load(FILE) != OK:
		cfg.clear()
	for group in GROUPS:
		var v = cfg.get_value("audio",group,100)
		set_level(group, v if v is int and v >= 0 and v <= 100 else 100, true)
	var mode = cfg.get_value("display","fullscreen",false)
	var size_value = cfg.get_value("display","resolution",Vector2i.ZERO)
	fullscreen = mode is bool and mode
	if size_value is Vector2i and size_value in supported():
		resolution = size_value
	if fullscreen or resolution != Vector2i.ZERO:
		apply_display()

func set_level(group: String, percent: int, immediate := false) -> void:
	levels[group] = clampi(percent,0,100)
	var idx := AudioServer.get_bus_index(group)
	var target: float = levels[group] / 100.0
	if ramps.has(group):
		ramps[group].kill()
	var gain := func(value: float):
		AudioServer.set_bus_volume_db(idx,linear_to_db(maxf(value,0.00001)))
		AudioServer.set_bus_mute(idx,value <= 0)
	if immediate:
		gain.call(target)
		return
	var start := 0.0 if AudioServer.is_bus_mute(idx) else db_to_linear(AudioServer.get_bus_volume_db(idx))
	var ramp := create_tween()
	ramps[group] = ramp
	ramp.tween_method(gain,start,target,0.06)
	save_timer.start()

func supported() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if DisplayServer.get_name() == "headless":
		return result
	var space := DisplayServer.screen_get_usable_rect(get_window().current_screen).size - decoration
	for candidate: Vector2i in SIZES:
		if candidate.x <= space.x and candidate.y <= space.y:
			result.append(candidate)
	return result

func apply_display() -> void:
	var window := get_window()
	if DisplayServer.get_name() == "headless":
		return
	if fullscreen:
		window.mode = Window.MODE_FULLSCREEN
		return
	window.mode = Window.MODE_WINDOWED
	if resolution not in supported():
		resolution = Vector2i.ZERO
	var area := DisplayServer.screen_get_usable_rect(window.current_screen)
	var requested := initial_size if resolution == Vector2i.ZERO else resolution
	window.size = requested.min(area.size - decoration)
	window.move_to_center()

func reset() -> void:
	for group in GROUPS:
		set_level(group,100)
	fullscreen = false
	resolution = Vector2i.ZERO
	apply_display()
	if DisplayServer.get_name() != "headless":
		get_window().mode = initial_mode
	save()

func save() -> void:
	save_timer.stop()
	var cfg := ConfigFile.new()
	for group in GROUPS:
		cfg.set_value("audio",group,levels[group])
	cfg.set_value("display","fullscreen",fullscreen)
	cfg.set_value("display","resolution",resolution)
	if cfg.save(FILE) != OK:
		push_warning("POTO ayarları kaydedilemedi.")

func _exit_tree() -> void:
	if save_timer.time_left > 0:
		save()

