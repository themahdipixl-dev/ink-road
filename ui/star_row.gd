class_name StarRow
extends Control
## Draws the earned (gold) and missing (outline) stars. Must NOT compute stars.

var _stars: int = 0


func setup(stars: int) -> void:
	_stars = stars
	custom_minimum_size = Vector2(0.0, Constants.RESULT_STAR_RADIUS * 2.0)
	queue_redraw()


func _draw() -> void:
	for i in Constants.MAX_LEVEL_STARS:
		var offset: float = (i - (Constants.MAX_LEVEL_STARS - 1) * 0.5) * Constants.RESULT_STAR_SPACING
		var center := Vector2(size.x * 0.5 + offset, size.y * 0.5)
		var points := PackedVector2Array()
		for p in Constants.STAR_POINTS * 2:
			var radius: float = Constants.RESULT_STAR_RADIUS * (1.0 if p % 2 == 0 else Constants.STAR_INNER_RATIO)
			points.append(center + Vector2.from_angle(-PI / 2.0 + PI * p / Constants.STAR_POINTS) * radius)
		if i < _stars:
			draw_colored_polygon(points, Constants.COLOR_GOLD)
		else:
			points.append(points[0])
			draw_polyline(points, Constants.COLOR_INK, Constants.CITY_OUTLINE_WIDTH)
