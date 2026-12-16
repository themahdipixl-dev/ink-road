class_name PathFinder
extends RefCounted
## Dijkstra shortest path (by road length) over MapGraph. Must NOT draw or keep state.


## Node ids from `from_id` to `to_id`, both included. Empty if there is no path.
static func find_path(graph: MapGraph, from_id: String, to_id: String) -> Array[String]:
	var distances: Dictionary = {from_id: 0.0}
	var previous: Dictionary = {}
	var open: Array[String] = [from_id]
	var path: Array[String] = []
	while not open.is_empty():
		var current: String = open[0]
		for node_id: String in open:
			if distances[node_id] < distances[current]:
				current = node_id
		if current == to_id:
			path.append(current)
			while previous.has(current):
				current = previous[current]
				path.push_front(current)
			return path
		open.erase(current)
		for next_id: String in graph.get_neighbors(current):
			var distance: float = distances[current] + graph.get_length(current, next_id)
			if not distances.has(next_id) or distance < distances[next_id]:
				distances[next_id] = distance
				previous[next_id] = current
				open.append(next_id)
	return path
