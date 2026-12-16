class_name LevelButton
extends Button
## One level circle: number and stars when open, a lock when closed. Draws only.
## Must NOT decide whether it is unlocked (the caller passes that in).

var _level_id: int = 0
var _stars: int = 0
var _unlocked: bool = false


func setup(level_id: int, stars: int, unlocked: bool, on_press: Callable) -> void:
	_level_id = level_id
	_stars = stars
	_unlocked = unlocked
	custom_minimum_size = Constants.LEVEL_BUTTON_SIZE
	focus_mode = Control.FOCUS_NONE
	disabled = not unlocked
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	pressed.connect(on_press)
	queue_redraw()


func _draw() -> void:
	var ink := Color(Constants.COLOR_INK, 1.0 if _unlocked else Constants.DISABLED_ALPHA)
	var center := Vector2(size.x * 0.5, Constants.LEVEL_CIRCLE_RADIUS + Constants.CITY_OUTLINE_WIDTH)
	draw_arc(center, Constants.LEVEL_CIRCLE_RADIUS, 0.0, TAU, Constants.ARC_POINTS, ink, Constants.CITY_OUTLINE_WIDTH)
	if _unlocked:
		_draw_number(center, ink)
		_draw_stars(center)
	else:
		_draw_lock(center, ink)


func _draw_number(center: Vector2, color: Color) -> void:
	var font: Font = get_theme_default_font()
	var size_px: int = Constants.LEVEL_NUMBER_FONT_SIZE
	var baseline := Vector2(0.0, center.y + size_px * 0.35)
	draw_string(font, baseline, Loc.num(_level_id), HORIZONTAL_ALIGNMENT_CENTER, size.x, size_px, color)


func _draw_stars(center: Vector2) -> void:
	var y: float = center.y + Constants.LEVEL_CIRCLE_RADIUS + Constants.LEVEL_STAR_GAP
	for i in Constants.MAX_LEVEL_STARS:
		var offset: float = (i - (Constants.MAX_LEVEL_STARS - 1) * 0.5) * Constants.LEVEL_STAR_SPACING
		var points: PackedVector2Array = ShapeDraw.star(
			Vector2(center.x + offset, y), Constants.LEVEL_STAR_RADIUS, Constants.STAR_POINTS,
			Constants.STAR_INNER_RATIO
		)
		if i < _stars:
			draw_colored_polygon(points, Constants.COLOR_GOLD)
		else:
			points.append(points[0])
			draw_polyline(points, Constants.COLOR_INK, Constants.LEVEL_STAR_OUTLINE)


func _draw_lock(center: Vector2, color: Color) -> void:
	var body := Rect2(center + Vector2(-Constants.LEVEL_LOCK_BODY.x * 0.5, 0.0), Constants.LEVEL_LOCK_BODY)
	draw_rect(body, color)
	var shackle_center: Vector2 = center + Vector2(0.0, 0.0)
	draw_arc(
		shackle_center, Constants.LEVEL_LOCK_SHACKLE_RADIUS, PI, TAU, Constants.LEVEL_LOCK_ARC_POINTS, color,
		Constants.CITY_OUTLINE_WIDTH
	)
