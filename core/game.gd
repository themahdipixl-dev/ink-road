extends Node2D
## Game scene root: builds the test level, wires camera, roads, dispatcher, rules and UI,
## and applies pause/restart requests.
## Must NOT hold road rules, caravan movement, economy or level rules.

const TEST_MAP_PATH: String = "res://data/levels/test_map.json"

var _cities: Array[City] = []
var _camera: MapCamera


func _ready() -> void:
	_camera = MapCamera.new()
	add_child(_camera)
	_camera.position = Vector2(Constants.BASE_SIZE) * 0.5 - Vector2(0.0, Constants.HUD_HEIGHT * 0.5)
	_camera.is_pan_blocked = _is_over_city
	add_child(Hud.new())
	add_child(ResultPopup.new())
	EventBus.pause_requested.connect(_on_pause_requested)
	EventBus.restart_requested.connect(_on_restart_requested)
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
	var dispatcher := Dispatcher.new()
	add_child(dispatcher)
	dispatcher.setup(
		roads.graph, _cities, int(map.get("caravan_capacity", 0)), float(map.get("caravan_speed", 0.0)),
		int(map.get("caravan_count", Constants.CARAVAN_COUNT_DEFAULT))
	)
	var runner := LevelRunner.new()
	add_child(runner)
	runner.setup(map, ReachCheck.new(roads.graph, _cities, dispatcher, float(map.get("road_cost_per_unit", 0.0))))


func _on_pause_requested(paused: bool) -> void:
	get_tree().paused = paused


func _on_restart_requested() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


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
