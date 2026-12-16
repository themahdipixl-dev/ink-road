extends Node2D
## Game scene root: builds a fixed test map and wires camera, roads, test caravan and budget label.
## Must NOT hold road rules, caravan movement or economy.

const TEST_MAP_PATH: String = "res://data/levels/test_map.json"

var _cities: Array[City] = []
var _camera: MapCamera


func _ready() -> void:
	_camera = MapCamera.new()
	add_child(_camera)
	_camera.position = Vector2(Constants.BASE_SIZE) * 0.5
	_camera.is_pan_blocked = _is_over_city
	add_child(BudgetLabel.new())
	var map: Dictionary = _load_map()
	var roads := RoadBuilder.new()
	add_child(roads)
	roads.setup(_camera, int(map.get("budget", 0)), float(map.get("road_cost_per_unit", 0.0)))
	for node_data in map.get("nodes", []):
		var city := City.new()
		add_child(city)
		city.setup(node_data)
		_cities.append(city)
		roads.register_city(city)
	_add_test_shuttle(map, roads.graph)


func _add_test_shuttle(map: Dictionary, graph: MapGraph) -> void:
	var route: Array = map.get("test_route", [])
	if route.size() != 2:
		return
	var shuttle := TestShuttle.new()
	add_child(shuttle)
	shuttle.setup(
		graph, route[0], route[1],
		int(map.get("caravan_capacity", 0)), float(map.get("caravan_speed", 0.0))
	)


func _is_over_city(world_pos: Vector2) -> bool:
	for city in _cities:
		if city.contains_point(world_pos):
			return true
	return false


func _load_map() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEST_MAP_PATH))
	if typeof(parsed) != TYPE_DICTIONARY or not (parsed as Dictionary).has("nodes"):
		push_error("Invalid map file: %s" % TEST_MAP_PATH)
		return {}
	return parsed
