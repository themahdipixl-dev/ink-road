class_name FxBurst
extends Node2D
## One short particle burst drawn in code: small squares fly out, slow down, shrink and fade.
## Frees itself when done. Must NOT hold game state.

var _points: Array[Vector2] = []
var _velocities: Array[Vector2] = []
var _color: Color = Color.BLACK
var _size: float = 0.0
var _life: float = 1.0
var _drag: float = 0.0
var _age: float = 0.0


## `preset`: {count, speed, speed_min, life, size, drag} from data/juice.json.
func start(at: Vector2, preset: Dictionary, color: Color) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	position = at
	_color = color
	_size = float(preset.get("size", 0.0))
	_life = maxf(float(preset.get("life", 0.0)), 0.01)
	_drag = float(preset.get("drag", 0.0))
	var speed: float = float(preset.get("speed", 0.0))
	var speed_min: float = float(preset.get("speed_min", 1.0))
	for i in int(preset.get("count", 0)):
		_points.append(Vector2.ZERO)
		_velocities.append(Vector2.from_angle(randf() * TAU) * speed * randf_range(speed_min, 1.0))
	queue_redraw()


func _process(delta: float) -> void:
	_age += delta
	if _age >= _life:
		queue_free()
		return
	var damp: float = maxf(1.0 - _drag * delta, 0.0)
	for i in _points.size():
		_velocities[i] *= damp
		_points[i] += _velocities[i] * delta
	queue_redraw()


func _draw() -> void:
	var fade: float = 1.0 - _age / _life
	var half: Vector2 = Vector2.ONE * _size * fade * 0.5
	var color: Color = Color(_color, fade)
	for point in _points:
		draw_rect(Rect2(point - half, half * 2.0), color)
