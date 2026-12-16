extends Node
## Headless test of production, dispatch and delivery. Must NOT be used by the game.


func _ready() -> void:
	var graph := MapGraph.new()
	var cities: Array[City] = []
	var nodes: Array[Dictionary] = [
		{"id": "p", "type": "producer", "pos": [0, 0], "good": "silk", "rate": 1.0},
		{"id": "c", "type": "consumer", "pos": [600, 0], "demand": {"silk": 6}},
		{"id": "far", "type": "consumer", "pos": [0, 900], "demand": {"silk": 2}},
	]
	for node_data in nodes:
		var city := City.new()
		add_child(city)
		city.setup(node_data)
		cities.append(city)
		graph.add_node(city.city_id, city.position)
	var seen: Dictionary = {"delivered": 0, "progress": ""}
	EventBus.goods_delivered.connect(
		func(_node_id: String, _good: String, amount: int) -> void: seen["delivered"] += amount
	)
	EventBus.order_progress.connect(
		func(good: String, current: int, target: int) -> void: seen["progress"] = "%s %d/%d" % [good, current, target]
	)
	var dispatcher := Dispatcher.new()
	add_child(dispatcher)
	dispatcher.setup(graph, cities, 4, 300.0, 1)
	var caravan: Caravan = dispatcher.caravans[0]

	for i in 20:
		dispatcher._process(1.0)
	_check(dispatcher.get_stock("p") == Constants.PRODUCER_QUEUE_CAPACITY, "queue fills up to its cap")
	_check(not caravan.is_moving() and seen["delivered"] == 0, "no road, no trip")

	var road_pc: int = graph.add_edge("p", "c", 0)
	EventBus.road_built.emit(road_pc, "p", "c", 0)
	_check(caravan.is_moving() and caravan.load_amount == 4, "departs with a full load")
	caravan._process(2.0)
	_check(seen["delivered"] == 4 and seen["progress"] == "silk 4/8", "first delivery")
	_check(cities[1].delivered.get("silk", 0) == 4, "city shows its progress")
	caravan._process(2.0)
	_check(caravan.at_node == "p" and caravan.load_amount == 2, "loads only what is still needed")
	caravan._process(2.0)
	_check(seen["delivered"] == 6 and seen["progress"] == "silk 6/8", "order completed")
	_check(not caravan.is_moving() and dispatcher.get_stock("p") == 6, "idle, unreachable town ignored")

	var road_cf: int = graph.add_edge("c", "far", 0)
	EventBus.road_built.emit(road_cf, "c", "far", 0)
	_check(caravan.is_moving(), "new road opens a new order")
	caravan._process(1.0)
	graph.remove_edge(road_pc)
	EventBus.road_removed.emit(road_pc)
	_check(not caravan.is_moving() and caravan.position == Vector2(600, 0), "cut off before pickup")
	_check(dispatcher.orders.open_amount("far", "silk") == 2, "cancelled job frees its order")

	var road_back: int = graph.add_edge("p", "c", 0)
	EventBus.road_built.emit(road_back, "p", "c", 0)
	_check(caravan.is_moving(), "road rebuilt, job planned again")
	print("TEST PASS: economy")
	get_tree().quit(0)


func _check(ok: bool, reason: String) -> void:
	if not ok:
		print("TEST FAIL: economy - %s" % reason)
		get_tree().quit(1)
