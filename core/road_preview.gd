class_name RoadPreview
extends Node2D
## Draws the road being dragged and its cost (red if it cannot be built). Must NOT decide rules.

var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _cost: int = 0
var _is_valid: bool = false


func show_line(from: Vector2, to: Vector2, cost: int, is_valid: bool) -> void:
	_from = from
	_to = to
	_cost = cost
	_is_valid = is_valid
	visible = true
	queue_redraw()


func _draw() -> void:
	var line_color: Color = Constants.COLOR_INK if _is_valid else Constants.COLOR_ERROR
	var text_color: Color = Constants.COLOR_GOLD if _is_valid else Constants.COLOR_ERROR
	draw_dashed_line(_from, _to, line_color, Constants.ROAD_WIDTH, Constants.ROAD_DASH_LENGTH)
	var label_pos: Vector2 = _to + Constants.ROAD_COST_OFFSET
	draw_string(
		ThemeDB.fallback_font, label_pos, Loc.num(_cost), HORIZONTAL_ALIGNMENT_CENTER,
		Constants.ROAD_COST_WIDTH, Constants.ROAD_COST_FONT_SIZE, text_color
	)
