extends Node
## Headless test of pathfinding and caravan trips. Must NOT be used by the game.


func _ready() -> void:
	var graph := MapGraph.new()
	graph.add_node("a", Vector2(0, 0))
	graph.add_node("j", Vector2(300, 0))
	graph.add_node("b", Vector2(600, 0))
	graph.add_node("far", Vector2(300, 900))
	var caravan := Caravan.new()
	add_child(caravan)
	caravan.setup(1, graph, "a", 4, 300.0)
	caravan.load_amount = 4
	_check(not caravan.go_to("b") and not caravan.is_moving(), "idle without path")

	graph.add_edge("a", "far", 0)
	var far_b: int = graph.add_edge("far", "b", 0)
	graph.add_edge("a", "j", 0)
	var j_b: int = graph.add_edge("j", "b", 0)
	_check(PathFinder.find_path(graph, "a", "b") == ["a", "j", "b"], "shortest path")

	_check(caravan.go_to("b") and caravan.is_moving(), "departs")
	caravan._process(2.0)
	_check(caravan.at_node == "b" and not caravan.is_moving(), "arrives at b")

	_check(caravan.go_to("a"), "returns")
	caravan._process(0.5)
	graph.remove_edge(j_b)
	caravan.on_roads_changed()
	_check(caravan.position == Vector2(600, 0) and not caravan.is_moving(), "back to last node")

	_check(caravan.go_to("a"), "reroutes over the other road")
	caravan._process(10.0)
	_check(caravan.at_node == "a" and not caravan.is_moving(), "arrives at a")

	_check(caravan.go_to("b"), "departs again")
	caravan._process(1.0)
	graph.remove_edge(far_b)
	caravan.on_roads_changed()
	caravan._process(10.0)
	_check(caravan.at_node == "far" and not caravan.is_moving(), "stops when goal is cut off")
	_check(caravan.load_amount == 4, "keeps load while stranded")
	print("TEST PASS: caravan")
	get_tree().quit(0)


func _check(ok: bool, reason: String) -> void:
	if not ok:
		print("TEST FAIL: caravan - %s" % reason)
		get_tree().quit(1)
