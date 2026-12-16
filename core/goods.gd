class_name Goods
extends RefCounted
## Good keys and their icon shapes (shape, not color, tells goods apart). Must NOT hold state or economy logic.

enum Shape { CIRCLE, TRIANGLE, SQUARE, DIAMOND, STAR }

const DATA_PATH: String = "res://data/goods.json"
const SHAPE_NAMES: Dictionary = {
	"circle": Shape.CIRCLE,
	"triangle": Shape.TRIANGLE,
	"square": Shape.SQUARE,
	"diamond": Shape.DIAMOND,
	"star": Shape.STAR,
}

static var _shapes: Dictionary = {}  # good key -> Shape, filled from DATA_PATH


static func exists(good: String) -> bool:
	return _get_shapes().has(good)


## All good keys in file order (stable, so seeded generators stay deterministic).
static func keys() -> Array[String]:
	var result: Array[String] = []
	for key: String in _get_shapes():
		result.append(key)
	return result


static func _get_shapes() -> Dictionary:
	if _shapes.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if not parsed is Dictionary:
			push_error("Invalid goods file: %s" % DATA_PATH)
			return _shapes
		for entry: Dictionary in parsed.get("goods", []):
			_shapes[entry["key"]] = SHAPE_NAMES.get(entry["shape"], Shape.CIRCLE)
	return _shapes


## Draws the icon of `good` centered at `center` on `canvas` (call only from its _draw()).
static func draw_icon(canvas: CanvasItem, good: String, center: Vector2, radius: float, color: Color) -> void:
	var shape: int = _get_shapes().get(good, Shape.CIRCLE)
	match shape:
		Shape.CIRCLE:
			canvas.draw_circle(center, radius, color)
		Shape.TRIANGLE:
			canvas.draw_colored_polygon(ShapeDraw.regular_polygon(center, radius, 3, -PI * 0.5), color)
		Shape.SQUARE:
			canvas.draw_colored_polygon(ShapeDraw.regular_polygon(center, radius, 4, -PI * 0.25), color)
		Shape.DIAMOND:
			canvas.draw_colored_polygon(ShapeDraw.regular_polygon(center, radius, 4, -PI * 0.5), color)
		Shape.STAR:
			canvas.draw_colored_polygon(
				ShapeDraw.star(center, radius, Constants.STAR_POINTS, Constants.STAR_INNER_RATIO), color
			)
