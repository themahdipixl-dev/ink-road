class_name Road
extends Node2D
## Draws one road as a thick black line. Must NOT handle input, cost rules or the graph.

var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO


func setup(from: Vector2, to: Vector2) -> void:
	_from = from
	_to = to
	queue_redraw()


func _draw() -> void:
	draw_line(_from, _to, Constants.COLOR_INK, Constants.ROAD_WIDTH, true)
