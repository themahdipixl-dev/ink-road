class_name RoadBuilder
extends Node2D
## Road input and rules: drag city to city to build, long press to remove, level budget.
## Must NOT move the camera or draw UI. Reports through EventBus only.

var budget: int = 0
var graph: MapGraph = MapGraph.new()

var _camera: MapCamera
var _cities: Array[City] = []
var _cost_per_unit: float = 0.0
var _roads: Dictionary = {}  # road id -> Road
var _road_layer: Node2D = Node2D.new()
var _preview: RoadPreview = RoadPreview.new()
var _touches: Dictionary = {}  # finger index -> true
var _drag_from: City = null
var _press_index: int = -1
var _press_screen: Vector2 = Vector2.ZERO
var _press_road_id: int = -1
var _press_time: float = 0.0


## Call once, after adding to the tree and before the cities are added above it.
func setup(camera: MapCamera, start_budget: int, cost_per_unit: float) -> void:
	_camera = camera
	budget = start_budget
	_cost_per_unit = cost_per_unit
	add_child(_road_layer)
	_preview.visible = false
	_preview.z_index = 1
	add_child(_preview)
	EventBus.budget_changed.emit(budget)


func register_city(city: City) -> void:
	_cities.append(city)
	graph.add_node(city.city_id, city.position)


func get_cost(a_id: String, b_id: String) -> int:
	return ceili(graph.get_length(a_id, b_id) * _cost_per_unit)


func can_build(a_id: String, b_id: String) -> bool:
	return (
		a_id != b_id
		and not graph.has_edge(a_id, b_id)
		and graph.get_length(a_id, b_id) >= Constants.ROAD_MIN_LENGTH
		and get_cost(a_id, b_id) <= budget
	)


func try_build(a_id: String, b_id: String) -> bool:
	if not can_build(a_id, b_id):
		return false
	var cost: int = get_cost(a_id, b_id)
	var road_id: int = _add_road(a_id, b_id, cost)
	budget -= cost
	EventBus.road_built.emit(road_id, a_id, b_id, cost)
	EventBus.budget_changed.emit(budget)
	return true


## A free road given by the level. It costs nothing and cannot be removed.
func add_preset(a_id: String, b_id: String) -> void:
	if not graph.has_edge(a_id, b_id):
		_add_road(a_id, b_id, 0)


func _add_road(a_id: String, b_id: String, cost: int) -> int:
	var road_id: int = graph.add_edge(a_id, b_id, cost)
	var road := Road.new()
	_road_layer.add_child(road)
	road.setup(graph.get_node_position(a_id), graph.get_node_position(b_id))
	_roads[road_id] = road
	return road_id


func remove_road(road_id: int) -> void:
	if not _roads.has(road_id) or int(graph.get_edge(road_id)["cost"]) == 0:
		return
	budget += floori(int(graph.get_edge(road_id)["cost"]) * Constants.ROAD_REFUND_RATIO)
	graph.remove_edge(road_id)
	(_roads[road_id] as Road).queue_free()
	_roads.erase(road_id)
	EventBus.road_removed.emit(road_id)
	EventBus.budget_changed.emit(budget)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag and event.index == _press_index:
		_on_drag(event)


func _process(delta: float) -> void:
	if _press_road_id < 0:
		return
	_press_time += delta
	if _press_time >= Constants.ROAD_LONG_PRESS_SEC:
		remove_road(_press_road_id)
		_cancel()


func _on_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		_touches[event.index] = true
		if _touches.size() == 1:
			_start_press(event.index, event.position)
		else:
			_cancel()  # a second finger means pinch zoom
		return
	_touches.erase(event.index)
	if event.index != _press_index:
		return
	if _drag_from != null and not event.canceled:
		var target: City = _city_at(_camera.screen_to_world(event.position))
		if target != null:
			try_build(_drag_from.city_id, target.city_id)
	_cancel()


func _start_press(index: int, screen_pos: Vector2) -> void:
	var world: Vector2 = _camera.screen_to_world(screen_pos)
	_press_index = index
	_press_screen = screen_pos
	_press_time = 0.0
	_drag_from = _city_at(world)
	if _drag_from == null:
		_press_road_id = graph.find_edge_near(world, Constants.ROAD_TOUCH_DISTANCE)


func _on_drag(event: InputEventScreenDrag) -> void:
	if event.position.distance_to(_press_screen) > Constants.ROAD_LONG_PRESS_SLOP:
		_press_road_id = -1  # the finger is panning, not holding
	if _drag_from == null:
		return
	var world: Vector2 = _camera.screen_to_world(event.position)
	var target: City = _city_at(world)
	if target == _drag_from:
		_preview.visible = false
		return
	var end: Vector2 = world if target == null else target.position
	var length: float = _drag_from.position.distance_to(end)
	var cost: int = ceili(length * _cost_per_unit)
	var is_valid: bool = (
		length >= Constants.ROAD_MIN_LENGTH and cost <= budget
		if target == null else can_build(_drag_from.city_id, target.city_id)
	)
	_preview.show_line(_drag_from.position, end, cost, is_valid)


func _cancel() -> void:
	_press_index = -1
	_press_road_id = -1
	_drag_from = null
	_preview.visible = false


func _city_at(world_pos: Vector2) -> City:
	for city in _cities:
		if city.contains_point(world_pos):
			return city
	return null
