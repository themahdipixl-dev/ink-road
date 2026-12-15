class_name Goods
extends RefCounted
## Good keys and their icon shapes (shape, not color, tells goods apart). Must NOT hold state or economy logic.

enum Shape { CIRCLE, TRIANGLE, SQUARE, DIAMOND, STAR }

const SHAPES: Dictionary = {
	"silk": Shape.CIRCLE,
	"spice": Shape.TRIANGLE,
	"carpet": Shape.SQUARE,
	"saffron": Shape.DIAMOND,
	"tea": Shape.STAR,
}


## Draws the icon of `good` centered at `center` on `canvas` (call only from its _draw()).
static func draw_icon(canvas: CanvasItem, good: String, center: Vector2, radius: float, color: Color) -> void:
	var shape: int = SHAPES.get(good, Shape.CIRCLE)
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
