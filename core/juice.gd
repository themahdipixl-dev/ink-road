class_name Juice
extends Node2D
## Game-scene feedback: particle bursts, coin pops, very light screen shake and haptics.
## Reacts to EventBus only (sounds are AudioService's job). Numbers come from data/juice.json.
## Must NOT change game rules or state.

var _camera: MapCamera
var _cities: Dictionary = {}  # city id -> City
var _fx: Dictionary = {}
var _shake_strength: float = 0.0
var _shake_total: float = 1.0
var _shake_left: float = 0.0


## Add to the game scene after the cities exist. Effects live in world space.
func setup(camera: MapCamera, cities: Array[City]) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 10
	_camera = camera
	_fx = JuiceConfig.section("fx")
	for city: City in cities:
		_cities[city.city_id] = city
	EventBus.road_built.connect(_on_road_built)
	EventBus.road_removed.connect(_on_road_removed)
	EventBus.goods_delivered.connect(_on_goods_delivered)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.level_failed.connect(_on_level_failed)


func _process(delta: float) -> void:
	if _shake_left <= 0.0 or not is_instance_valid(_camera):
		return
	_shake_left = maxf(_shake_left - delta, 0.0)
	var fall: float = _shake_left / _shake_total
	_camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength * fall


func _on_road_built(_id: int, a_id: String, b_id: String, _cost: int) -> void:
	for city_id: String in [a_id, b_id]:
		var city: City = _cities.get(city_id) as City
		if city != null:
			_burst(city.position, "road", Constants.COLOR_INK)
	_shake("road_built")
	Haptics.pulse("road_built")


func _on_road_removed(_id: int) -> void:
	Haptics.pulse("road_removed")


func _on_goods_delivered(node_id: String, _good: String, amount: int) -> void:
	Haptics.pulse("goods_delivered")
	var city: City = _cities.get(node_id) as City
	if city == null:
		return
	_burst(city.position, "delivery", Constants.COLOR_GOLD)
	if _has_room():
		var pop: FxCoinPop = FxCoinPop.new()
		add_child(pop)
		pop.start(city.position, "+%d" % amount, _fx)


func _on_level_completed(_id: int, _stars: int, _stats: Dictionary) -> void:
	_burst(_camera.get_screen_center_position(), "win", Constants.COLOR_GOLD)
	_shake("level_completed")
	Haptics.pulse("level_completed")


func _on_level_failed(_id: int, _reason: String) -> void:
	_shake("level_failed")
	Haptics.pulse("level_failed")


func _shake(key: String) -> void:
	var spec: Array = (_fx.get("shake", {}) as Dictionary).get(key, [])
	if spec.size() < 2:
		return
	_shake_strength = float(spec[0])
	_shake_total = maxf(float(spec[1]), 0.01)
	_shake_left = _shake_total


func _burst(at: Vector2, preset_key: String, color: Color) -> void:
	if not _has_room():
		return
	var preset: Dictionary = (_fx.get("bursts", {}) as Dictionary).get(preset_key, {}) as Dictionary
	var burst: FxBurst = FxBurst.new()
	add_child(burst)
	burst.start(at, preset, color)


# Caps the live effect nodes so a delivery storm cannot hurt the frame rate.
func _has_room() -> bool:
	return get_child_count() < int(_fx.get("max_nodes", 0))
