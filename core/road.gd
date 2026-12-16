class_name Road
extends Node2D
## Draws one road as a thick black line that grows out of its first node when it appears.
## Must NOT handle input, cost rules or the graph.

var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _progress: float = 1.0
var _grow_sec: float = 0.0
var _ease: float = 1.0


func setup(from: Vector2, to: Vector2) -> void:
	_from = from
	_to = to
	var fx: Dictionary = JuiceConfig.section("fx")
	_grow_sec = float(fx.get("road_draw_sec", 0.0))
	_ease = float(fx.get("road_draw_ease", 1.0))
	_progress = 0.0 if _grow_sec > 0.0 else 1.0
	set_process(_grow_sec > 0.0)
	queue_redraw()


func _process(delta: float) -> void:
	_progress = minf(_progress + delta / _grow_sec, 1.0)
	if _progress >= 1.0:
		set_process(false)
	queue_redraw()


func _draw() -> void:
	draw_line(_from, _from.lerp(_to, ease(_progress, _ease)), Constants.COLOR_INK, Constants.ROAD_WIDTH, true)
