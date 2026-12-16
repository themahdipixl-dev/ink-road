class_name TestShuttle
extends Node2D
## Temporary (until stage 5 dispatch): one caravan looping between two nodes.
## Must NOT produce or deliver goods.

var caravan: Caravan = Caravan.new()

var _from_id: String = ""
var _to_id: String = ""
var _is_returning: bool = false


func setup(graph: MapGraph, from_id: String, to_id: String, capacity: int, speed: float) -> void:
	_from_id = from_id
	_to_id = to_id
	add_child(caravan)
	caravan.setup(1, graph, from_id, capacity, speed)
	EventBus.road_built.connect(_on_road_built)
	EventBus.road_removed.connect(_on_road_removed)
	EventBus.caravan_arrived.connect(_on_caravan_arrived)
	_depart()


func _depart() -> void:
	if caravan.is_moving():
		return
	var has_left: bool = caravan.go_to(_target())
	if not _is_returning and caravan.at_node == _from_id:
		caravan.load_amount = caravan.capacity if has_left else 0


func _target() -> String:
	return _from_id if _is_returning else _to_id


func _on_road_built(_road_id: int, _a_id: String, _b_id: String, _cost: int) -> void:
	_depart()


func _on_road_removed(_road_id: int) -> void:
	caravan.on_roads_changed()
	_depart()


func _on_caravan_arrived(caravan_id: int) -> void:
	if caravan_id != caravan.caravan_id:
		return
	if caravan.at_node == _target():
		_is_returning = not _is_returning
		if _is_returning:
			caravan.load_amount = 0
	_depart()
