extends RefCounted

const LEVELS := 10
const STARS := 23
const DIAMONDS := 51 # 6 + 3 + 4 + 4 + 3 + 5 + 5 + 6 + 7 + 8
const ENEMIES := 13 # 1 + 1 + 1 + 2 + 0 + 1 + 1 + 2 + 2 + 2
const IDS := &"poto_star_ids"
const DEATHS := &"poto_deaths"
const CHECKPOINT_RELOAD := &"poto_checkpoint_reload"
const SHEET = preload("res://Assets/Spritesheet/spritesheet-tiles-default.png")
const Records = preload("res://extensions/journey_records.gd")

static func collected() -> Dictionary:
	if not GameManager.has_meta(IDS):
		GameManager.set_meta(IDS, {})
	return GameManager.get_meta(IDS)

static func start() -> void:
	GameManager.score = 0
	collected().clear()
	GameManager.set_meta(DEATHS, 0)
	GameManager.remove_meta(CHECKPOINT_RELOAD)
	Records.install(AudioManager).begin()
	SceneTransition.load_scene(load("res://Scenes/Levels/Level_01.tscn"))

static func deaths() -> int:
	return GameManager.get_meta(DEATHS, 0)

static func record_death() -> void:
	GameManager.set_meta(DEATHS, deaths() + 1)
	var tracker := AudioManager.get_node_or_null("JourneyRecords")
	if tracker != null:
		tracker.record_death()

static func event(kind: String) -> void:
	var tracker := AudioManager.get_node_or_null("JourneyRecords")
	if tracker != null:
		tracker.metric(kind)

static func note_pickup() -> void:
	var tracker := AudioManager.get_node_or_null("JourneyRecords")
	if tracker != null:
		tracker.pickup(GameManager.score, collected().size())

static func icon() -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = SHEET
	atlas.region = Rect2(205,465,44,44)
	atlas.filter_clip = true
	return atlas


static func stage_stars(stage: Node) -> Array[Node]:
	var stars: Array[Node] = []
	for child in stage.get_children():
		if "star_id" in child:
			stars.append(child)
	return stars

static func stage_enemies(stage: Node) -> Array[Node]:
	var enemies: Array[Node] = []
	for node in stage.find_children("*", "CharacterBody2D", true, false):
		if node.scene_file_path == "res://Scenes/Prefabs/Enemy.tscn":
			enemies.append(node)
	return enemies
