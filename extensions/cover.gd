extends VideoStreamPlayer

func _ready() -> void:
	# Only redirect drawing. Removing a playing video from the tree stops it.
	var screen := get_parent() as Control
	var overlay := CanvasLayer.new()
	overlay.layer = 3
	add_child(overlay)
	RenderingServer.canvas_item_set_parent(screen.get_canvas_item(), overlay.get_canvas())
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	screen.resized.connect(_fit)
	_fit()

func _fit() -> void:
	var view: Vector2 = get_parent().size
	var native := Vector2(1920, 1080)
	size = native * maxf(view.x / native.x, view.y / native.y)
	position = (view - size) * 0.5

