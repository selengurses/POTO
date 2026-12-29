extends StaticBody2D

func shatter() -> void:
	if not $Barrier.visible:
		return
	$Barrier.hide()
	preload("res://extensions/discovery.gd").event("blast")
	$CollisionShape2D.set_deferred("disabled", true)
	var scatter := create_tween().set_parallel()
	for i in 9:
		var chip := Sprite2D.new()
		chip.texture = $Barrier/Middle.texture.atlas
		chip.region_enabled = true
		chip.region_rect = Rect2(325 + 65 * (i % 2), 65, 64, 64)
		chip.region_filter_clip_enabled = true
		chip.position.y = (i % 3 - 1) * 64
		chip.scale = Vector2.ONE * 0.65
		add_child(chip)
		var drift := Vector2((1 if i % 2 else -1) * (45 + 7*i), 20 - 13*(i % 4))
		scatter.tween_property(chip,"position",chip.position + drift,0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		scatter.tween_property(chip,"rotation",float(i-4),0.32)
		scatter.tween_property(chip,"modulate:a",0.0,0.2).set_delay(0.12)
	scatter.chain().tween_callback(queue_free)

