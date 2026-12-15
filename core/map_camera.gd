class_name MapCamera
extends Camera2D
## Pan (one finger on empty space) and zoom (pinch or mouse wheel) for the map.
## Uses touch events only; the project emulates touch from the mouse for desktop tests.
## Must NOT know about cities or roads: the owner sets `is_pan_blocked` (world pos -> bool).

var is_pan_blocked: Callable = Callable()

var _touches: Dictionary = {}  # finger index -> screen position
var _pan_index: int = -1
var _pinch_distance: float = 0.0
var _pinch_center: Vector2 = Vector2.ZERO


func screen_to_world(screen_pos: Vector2) -> Vector2:
	return position + (screen_pos - get_viewport_rect().size * 0.5) / zoom.x


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_drag(event)
	elif event is InputEventMouseButton and event.pressed:
		_on_wheel(event)


func _on_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		_touches[event.index] = event.position
		if _touches.size() == 1:
			var blocked: bool = is_pan_blocked.is_valid() and is_pan_blocked.call(screen_to_world(event.position))
			_pan_index = -1 if blocked else event.index
		elif _touches.size() == 2:
			_pan_index = -1
			_start_pinch()
	else:
		_touches.erase(event.index)
		_pan_index = -1
		if _touches.size() == 1:
			_pan_index = _touches.keys()[0]


func _on_drag(event: InputEventScreenDrag) -> void:
	if not _touches.has(event.index):
		return
	_touches[event.index] = event.position
	if _touches.size() == 2:
		_update_pinch()
	elif event.index == _pan_index:
		position -= event.relative / zoom.x
		_clamp_position()


func _on_wheel(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_zoom_around(event.position, event.position, Constants.CAMERA_WHEEL_STEP)
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_zoom_around(event.position, event.position, 1.0 / Constants.CAMERA_WHEEL_STEP)


func _start_pinch() -> void:
	var points: Array = _touches.values()
	_pinch_distance = maxf((points[0] as Vector2).distance_to(points[1]), Constants.CAMERA_MIN_PINCH_DISTANCE)
	_pinch_center = ((points[0] as Vector2) + (points[1] as Vector2)) * 0.5


func _update_pinch() -> void:
	var points: Array = _touches.values()
	var distance: float = maxf((points[0] as Vector2).distance_to(points[1]), Constants.CAMERA_MIN_PINCH_DISTANCE)
	var center: Vector2 = ((points[0] as Vector2) + (points[1] as Vector2)) * 0.5
	_zoom_around(_pinch_center, center, distance / _pinch_distance)
	_pinch_distance = distance
	_pinch_center = center


## Zooms by `factor` keeping the world point under `from_screen` under `to_screen` afterwards.
func _zoom_around(from_screen: Vector2, to_screen: Vector2, factor: float) -> void:
	var anchor: Vector2 = screen_to_world(from_screen)
	var new_zoom: float = clampf(zoom.x * factor, Constants.CAMERA_ZOOM_MIN, Constants.CAMERA_ZOOM_MAX)
	zoom = Vector2(new_zoom, new_zoom)
	position = anchor - (to_screen - get_viewport_rect().size * 0.5) / new_zoom
	_clamp_position()


func _clamp_position() -> void:
	var margin: float = Constants.CAMERA_PAN_MARGIN
	position.x = clampf(position.x, -margin, float(Constants.BASE_SIZE.x) + margin)
	position.y = clampf(position.y, -margin, float(Constants.BASE_SIZE.y) + margin)
