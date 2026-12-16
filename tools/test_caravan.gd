extends Node
## Headless test of pathfinding and caravan trips. Must NOT be used by the game.


func _ready() -> void:
	var graph := MapGraph.new()
	graph.add_node("a", Vector2(0, 0))
	graph.add_node("j", Vector2(300, 0))
	graph.add_node("b", Vector2(600, 0))
	graph.add_node("far", Vector2(300, 900))
	var shuttle := TestShuttle.new()
	add_child(shuttle)
	shuttle.setup(graph, "a", "b", 4, 300.0)
	var caravan: Caravan = shuttle.caravan
	_check(not caravan.is_moving() and caravan.load_amount == 0, "idle without path")

	graph.add_edge("a", "far", 0)
	graph.add_edge("far", "b", 0)
	var first: int = graph.add_edge("a", "j", 0)
	graph.add_edge("j", "b", 0)
	_check(PathFinder.find_path(graph, "a", "b") == ["a", "j", "b"], "shortest path")

	EventBus.road_built.emit(first, "a", "j", 0)
	_check(caravan.is_moving() and caravan.load_amount == 4, "departs loaded")
	caravan._process(2.0)
	_check(caravan.at_node == "b" and caravan.load_amount == 0, "arrives at b and unloads")
	caravan._process(2.0)
	_check(caravan.at_node == "a" and caravan.load_amount == 4, "returns to a and reloads")

	caravan._process(0.5)
	graph.remove_edge(first)
	EventBus.road_removed.emit(first)
	_check(caravan.position == Vector2.ZERO and caravan.is_moving(), "reroutes from last node")

	var a_far: int = graph.find_edge_near(Vector2(150, 450), 10.0)
	var far_b: int = graph.find_edge_near(Vector2(450, 450), 10.0)
	graph.remove_edge(far_b)
	EventBus.road_removed.emit(far_b)
	caravan._process(10.0)
	_check(caravan.at_node == "far" and not caravan.is_moving(), "stops when goal is cut off")
	_check(a_far > 0 and caravan.load_amount == 4, "keeps load while stranded")
	print("TEST PASS: caravan")
	get_tree().quit(0)


func _check(ok: bool, reason: String) -> void:
	if not ok:
		print("TEST FAIL: caravan - %s" % reason)
		get_tree().quit(1)
