extends Area2D

const Discovery = preload("res://extensions/discovery.gd")
@export_range(1,23) var star_id := 1
signal collected
var elapsed := 0.0

func _ready() -> void:
	if Discovery.collected().has(star_id):
		hide()
		queue_free()
		return
	$Star.texture = Discovery.icon()
	$Star/Glint.texture = preload("res://Assets/Textures/star_07.png")
	body_entered.connect(_collect)

func _process(delta: float) -> void:
	elapsed += delta
	$Star.position.y = sin(elapsed * 2.8) * 5
	var light := (1.0 + sin(elapsed * 4.5)) * 0.5
	$Star/Glint.modulate.a = light
	$Star/Glint.scale = Vector2.ONE * (6 + 11 * light) / $Star/Glint.texture.get_width()
	$Star/Glint.rotation = elapsed

func _collect(body: Node2D) -> void:
	if not body.is_in_group("Player") or Discovery.collected().has(star_id):
		return
	Discovery.collected()[star_id] = true
	Discovery.note_pickup()
	set_deferred("monitoring", false)
	collected.emit()
	AudioManager.coin_pickup_sfx.play()
	var pop := create_tween().set_parallel()
	pop.tween_property(self, "position:y", position.y - 34, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	pop.tween_property(self, "scale", Vector2.ONE * 1.48, 0.28)
	pop.tween_property(self, "modulate:a", 0.0, 0.23).set_delay(0.09)
	pop.chain().tween_callback(queue_free)

