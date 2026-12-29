extends Node

const SONG = preload("res://Assets/Sound/Carefree.mp3")
# 80 four-beat bars at 96 BPM. Overlap the outro with the next intro.
const REPEAT_AT := 200.0
const OVERLAP := 4.0
var current := AudioStreamPlayer.new()
var tail := AudioStreamPlayer.new()
var gain := -20.0
var video := false
var closing := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for player in [current, tail]:
		player.bus = &"Music"
		player.stream = SONG
		player.volume_db = gain
		add_child(player)
	current.play()
	get_tree().node_added.connect(_watch)
	get_tree().auto_accept_quit = false
	get_tree().root.close_requested.connect(shutdown)

func shutdown() -> void:
	if closing:
		return
	closing = true
	var tracker := AudioManager.get_node_or_null("JourneyRecords")
	if tracker != null:
		tracker.save_records()
	set_process(false)
	current.stop()
	tail.stop()
	await get_tree().create_timer(0.12, true, false, true).timeout
	get_tree().quit()

func _watch(node: Node) -> void:
	if node is VideoStreamPlayer:
		video = true
		node.finished.connect(_restore, CONNECT_ONE_SHOT)
		node.tree_exiting.connect(_restore, CONNECT_ONE_SHOT)

func _restore() -> void:
	video = false

func _process(delta: float) -> void:
	var target := -33.0 if video else -20.0
	if get_tree().paused and not get_tree().has_group("poto_overlay"):
		target = -25.0
	gain = move_toward(gain, target, delta * 19.0)
	var elapsed := current.get_playback_position()
	if elapsed >= REPEAT_AT or not current.playing:
		var next := tail
		tail = current
		current = next
		current.volume_db = -70
		current.play(maxf(0, elapsed - REPEAT_AT))
	if tail.playing:
		var blend := clampf((tail.get_playback_position() - REPEAT_AT) / OVERLAP, 0, 1)
		current.volume_db = gain + linear_to_db(maxf(0.001, sin(blend * PI / 2)))
		tail.volume_db = gain + linear_to_db(maxf(0.001, cos(blend * PI / 2)))
		if blend >= 1:
			tail.stop()
	else:
		current.volume_db = gain

