extends Parallax2D

func _ready() -> void:
	if name == "NearHills" and get_parent().name != "Level_01":
		var edge := ShaderMaterial.new()
		edge.shader = preload("res://extensions/edge.gdshader")
		$Sprite2D.material = edge
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var view := get_viewport_rect().size
	var source: Vector2 = $Sprite2D.texture.get_size()
	var factor := view.y / source.y
	$Sprite2D.scale = Vector2.ONE * factor
	repeat_size = Vector2(source.x * factor, 0)
	repeat_times = 2 + ceili(view.x / repeat_size.x)

