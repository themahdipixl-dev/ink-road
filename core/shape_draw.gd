class_name ShapeDraw
extends RefCounted
## Point-list helpers for polygon shapes. Must NOT draw anything or hold state.


## Regular polygon with `sides` corners; rotation in radians (0 = first corner on +x).
static func regular_polygon(center: Vector2, radius: float, sides: int, rotation: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in sides:
		var angle: float = rotation + TAU * float(i) / float(sides)
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points


## Star with `tips` points, alternating outer and inner radius, one tip pointing up.
static func star(center: Vector2, outer_radius: float, tips: int, inner_ratio: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var corners: int = tips * 2
	for i in corners:
		var angle: float = -PI * 0.5 + TAU * float(i) / float(corners)
		var radius: float = outer_radius if i % 2 == 0 else outer_radius * inner_ratio
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
