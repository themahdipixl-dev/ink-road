extends Node
## Headless test of road rules and input. Must NOT be used by the game.

var _built: int = 0
var _removed: int = 0


func _ready() -> void:
	EventBus.road_built.connect(func(_id: int, _a: String, _b: String, _c: int) -> void: _built += 1)
	EventBus.road_removed.connect(func(_id: int) -> void: _removed += 1)
	var camera := MapCamera.new()
	add_child(camera)
	camera.position = Vector2(Constants.BASE_SIZE) * 0.5
	var roads := RoadBuilder.new()
	add_child(roads)
	roads.setup(camera, 150, 0.2)
	var positions: Dictionary = {"a": [200, 500], "b": [700, 500], "c": [260, 500], "d": [200, 1500]}
	for id: String in positions:
		var city := City.new()
		add_child(city)
		city.setup({"id": id, "pos": positions[id]})
		roads.register_city(city)

	var to_screen := func(world: Vector2) -> Vector2:
		return world - camera.position + get_viewport().get_visible_rect().size * 0.5

	_touch(roads, to_screen.call(Vector2(200, 500)), true)
	var drag := InputEventScreenDrag.new()
	drag.position = to_screen.call(Vector2(700, 500))
	roads._unhandled_input(drag)
	_touch(roads, drag.position, false)
	_check(_built == 1 and roads.budget == 50, "drag builds and costs 100")
	_check(not roads.try_build("b", "a"), "duplicate rejected")
	_check(not roads.try_build("a", "c"), "short road rejected")
	_check(not roads.try_build("a", "d") and roads.budget == 50, "over budget rejected")

	_touch(roads, to_screen.call(Vector2(450, 500)), true)
	roads._process(Constants.ROAD_LONG_PRESS_SEC)
	_touch(roads, to_screen.call(Vector2(450, 500)), false)
	_check(_removed == 1 and roads.budget == 100, "long press refunds 50")
	print("TEST PASS: roads")
	get_tree().quit(0)


func _touch(roads: RoadBuilder, pos: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pos
	event.pressed = pressed
	roads._unhandled_input(event)


func _check(ok: bool, reason: String) -> void:
	if not ok:
		print("TEST FAIL: roads - %s" % reason)
		get_tree().quit(1)
