class_name Caravan
extends Node2D
## One caravan: follows the shortest road path, carries a load, draws itself.
## Must NOT choose destinations or goods.

var caravan_id: int = 0
var capacity: int = 0
var load_amount: int = 0:
	set(value):
		load_amount = clampi(value, 0, capacity)
		queue_redraw()
var at_node: String = ""  # last node reached

var _graph: MapGraph
var _speed: float = 0.0
var _path: Array[String] = []  # nodes still ahead


func setup(id: int, graph: MapGraph, start_node: String, cargo_capacity: int, speed: float) -> void:
	caravan_id = id
	_graph = graph
	at_node = start_node
	capacity = cargo_capacity
	_speed = speed
	position = graph.get_node_position(start_node)
	z_index = 1
	EventBus.caravan_spawned.emit(caravan_id)


func is_moving() -> bool:
	return not _path.is_empty()


## Starts the trip. False if already moving, already there or unreachable.
func go_to(node_id: String) -> bool:
	if is_moving():
		return false
	var path: Array[String] = PathFinder.find_path(_graph, at_node, node_id)
	if path.size() < 2:
		return false
	_path = path.slice(1)
	return true


## Call after roads change. On a removed road: back to the last node. Otherwise the rest
## of the trip is replanned; if the goal became unreachable it stops at the next node.
func on_roads_changed() -> void:
	if not is_moving():
		return
	if not _graph.has_edge(at_node, _path[0]):
		_path.clear()
		position = _graph.get_node_position(at_node)
		return
	var rest: Array[String] = PathFinder.find_path(_graph, _path[0], _path.back())
	_path = rest if not rest.is_empty() else _path.slice(0, 1)


func _process(delta: float) -> void:
	var step: float = _speed * delta
	while step > 0.0 and is_moving():
		var target: Vector2 = _graph.get_node_position(_path[0])
		var distance: float = position.distance_to(target)
		if step < distance:
			position = position.move_toward(target, step)
			return
		step -= distance
		position = target
		at_node = _path.pop_front()
		if _path.is_empty():
			EventBus.caravan_arrived.emit(caravan_id)
			return


func _draw() -> void:
	var half: float = Constants.CARAVAN_SIZE * 0.5
	draw_rect(Rect2(-half, -half, Constants.CARAVAN_SIZE, Constants.CARAVAN_SIZE), Constants.COLOR_INK)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-half, Constants.CARAVAN_FONT_SIZE * 0.35),
		Loc.num(load_amount),
		HORIZONTAL_ALIGNMENT_CENTER,
		Constants.CARAVAN_SIZE,
		Constants.CARAVAN_FONT_SIZE,
		Constants.COLOR_BG
	)
