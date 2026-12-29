extends RefCounted

const REGULAR = preload("res://Assets/Fonts/DynaPuff/DynaPuff-Regular.ttf")
const MEDIUM = preload("res://Assets/Fonts/DynaPuff/DynaPuff-Medium.ttf")
const SEMIBOLD = preload("res://Assets/Fonts/DynaPuff/DynaPuff-SemiBold.ttf")
const BOLD = preload("res://Assets/Fonts/DynaPuff/DynaPuff-Bold.ttf")
const INK = Color("#393551")
const PAPER = Color("#fff9ed")
const GOLD = Color("#ffce59")

static func box(fill: Color, radius: int = 24, depth: int = 4) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = INK
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	style.shadow_color = INK
	style.shadow_offset = Vector2(0, depth)
	style.shadow_size = 1
	return style

static func label(parent: Control, caption: String, area: Rect2, pixels: int, face: Font = SEMIBOLD) -> Label:
	var item := Label.new()
	item.text = caption
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_override("font", face)
	item.add_theme_font_size_override("font_size", pixels)
	item.add_theme_color_override("font_color", INK)
	parent.add_child(item)
	item.position = area.position
	item.size = area.size
	return item

static func button(parent: Control, caption: String, pos: Vector2, action: Callable, main := false) -> Button:
	var item := Button.new()
	item.text = caption
	item.add_theme_font_override("font", MEDIUM)
	item.add_theme_font_size_override("font_size", 26)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		item.add_theme_color_override(state, INK)
	item.add_theme_stylebox_override("normal", box(GOLD if main else PAPER))
	item.add_theme_stylebox_override("hover", box(Color("#ffe596") if main else Color("#ffd6e5")))
	item.add_theme_stylebox_override("pressed", box(Color("#ffaac6"), 24, 1))
	if action.is_valid():
		item.pressed.connect(action)
	parent.add_child(item)
	item.position = pos
	item.size = Vector2(310, 56)
	return item

