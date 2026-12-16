extends Node2D
## Game scene root: builds the level, wires camera, roads, dispatcher, rules, feedback effects,
## tutorial and UI, and applies pause/restart requests.
## Must NOT hold road rules, caravan movement, economy or level rules.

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
	var map: Dictionary = LevelLoader.load_level(LevelLoader.start_path())
	if map.is_empty():
		return
	var roads := RoadBuilder.new()
	add_child(roads)
	var discount: float = MetaCatalog.upgrade_effect("road_discount", GameState.get_upgrade_level("road_discount"))
	var cost_per_unit: float = float(map.get("road_cost_per_unit", 0.0)) * (1.0 - discount)
	roads.setup(_camera, int(map.get("budget", 0)), cost_per_unit)
	for node_data in map["nodes"]:
		var city := City.new()
		add_child(city)
		city.setup(node_data)
		_cities.append(city)
		roads.register_city(city)
	for pair: Array in map.get("preset_roads", []):
		roads.add_preset(pair[0], pair[1])
	var dispatcher := Dispatcher.new()
	add_child(dispatcher)
	var capacity_bonus: int = int(MetaCatalog.upgrade_effect("capacity", GameState.get_upgrade_level("capacity")))
	var speed_bonus: float = MetaCatalog.upgrade_effect("speed", GameState.get_upgrade_level("speed"))
	dispatcher.setup(
		roads.graph, _cities, int(map.get("caravan_capacity", 0)) + capacity_bonus,
		float(map.get("caravan_speed", 0.0)) * (1.0 + speed_bonus),
		int(map.get("caravan_count", Constants.CARAVAN_COUNT_DEFAULT)), capacity_bonus
	)
	var juice := Juice.new()
	add_child(juice)
	juice.setup(_camera, _cities)
	var runner := LevelRunner.new()
	add_child(runner)
	runner.setup(map, ReachCheck.new(roads.graph, _cities, dispatcher, cost_per_unit))
	var tutorial := Tutorial.new()
	add_child(tutorial)
	tutorial.setup(int(map.get("id", 0)), _cities)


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
