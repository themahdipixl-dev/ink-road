class_name MapGraph
extends RefCounted
## Road network data: node positions and edges. Must NOT draw, handle input or hold budget.

var _positions: Dictionary = {}  # node id -> Vector2
var _edges: Dictionary = {}  # road id -> {"a": String, "b": String, "cost": int}
var _next_road_id: int = 1


func add_node(node_id: String, pos: Vector2) -> void:
	_positions[node_id] = pos


func get_node_position(node_id: String) -> Vector2:
	return _positions.get(node_id, Vector2.ZERO)


func get_length(a_id: String, b_id: String) -> float:
	return get_node_position(a_id).distance_to(get_node_position(b_id))


## True if the two nodes are already connected, in either direction.
func has_edge(a_id: String, b_id: String) -> bool:
	for edge: Dictionary in _edges.values():
		if (edge["a"] == a_id and edge["b"] == b_id) or (edge["a"] == b_id and edge["b"] == a_id):
			return true
	return false


func get_neighbors(node_id: String) -> Array[String]:
	var neighbors: Array[String] = []
	for edge: Dictionary in _edges.values():
		if edge["a"] == node_id:
			neighbors.append(edge["b"])
		elif edge["b"] == node_id:
			neighbors.append(edge["a"])
	return neighbors


func add_edge(a_id: String, b_id: String, cost: int) -> int:
	var road_id: int = _next_road_id
	_next_road_id += 1
	_edges[road_id] = {"a": a_id, "b": b_id, "cost": cost}
	return road_id


func get_edge(road_id: int) -> Dictionary:
	return _edges.get(road_id, {})


func remove_edge(road_id: int) -> void:
	_edges.erase(road_id)


## Id of the road closest to `point` within `max_distance`, or -1.
func find_edge_near(point: Vector2, max_distance: float) -> int:
	var best_id: int = -1
	var best_distance: float = max_distance
	for road_id: int in _edges:
		var a: Vector2 = get_node_position(_edges[road_id]["a"])
		var b: Vector2 = get_node_position(_edges[road_id]["b"])
		var distance: float = point.distance_to(Geometry2D.get_closest_point_to_segment(point, a, b))
		if distance <= best_distance:
			best_id = road_id
			best_distance = distance
	return best_id
