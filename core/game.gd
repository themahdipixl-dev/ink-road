extends Node2D
## Game scene root: builds the cities of a fixed test map and wires the camera.
## Must NOT hold roads, caravans or economy (later stages).

const TEST_MAP_PATH: String = "res://data/levels/test_map.json"

var _cities: Array[City] = []
var _camera: MapCamera


func _ready() -> void:
	_camera = MapCamera.new()
	add_child(_camera)
	_camera.position = Vector2(Constants.BASE_SIZE) * 0.5
	_camera.is_pan_blocked = _is_over_city
	for node_data in _load_nodes():
		var city := City.new()
		add_child(city)
		city.setup(node_data)
		_cities.append(city)


func _is_over_city(world_pos: Vector2) -> bool:
	for city in _cities:
		if city.contains_point(world_pos):
			return true
	return false


func _load_nodes() -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TEST_MAP_PATH))
	if typeof(parsed) != TYPE_DICTIONARY or not (parsed as Dictionary).has("nodes"):
		push_error("Invalid map file: %s" % TEST_MAP_PATH)
		return []
	return (parsed as Dictionary)["nodes"]
