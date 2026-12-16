class_name ReachCheck
extends RefCounted
## Simple lose test: can the remaining budget (plus refunds) still connect every unmet goal?
## Uses a lower bound, so it never reports a false loss. Must NOT change the graph or budget.

var _graph: MapGraph
var _cities: Array[City]
var _dispatcher: Dispatcher
var _cost_per_unit: float


func _init(graph: MapGraph, cities: Array[City], dispatcher: Dispatcher, cost_per_unit: float) -> void:
	_graph = graph
	_cities = cities
	_dispatcher = dispatcher
	_cost_per_unit = cost_per_unit


func is_goal_unreachable(goals: Dictionary, delivered: Dictionary, budget: int) -> bool:
	for caravan in _dispatcher.caravans:
		if caravan.is_moving() or caravan.load_amount > 0:
			return false
	var money: int = budget + _refund_total()
	for good: String in goals:
		if delivered[good] < goals[good] and _cheapest_link(good) > money:
			return true
	return false


func _refund_total() -> int:
	var total: int = 0
	for i in _cities.size():
		for j in range(i + 1, _cities.size()):
			var a: String = _cities[i].city_id
			var b: String = _cities[j].city_id
			if _graph.has_edge(a, b):
				var cost: int = ceili(_graph.get_length(a, b) * _cost_per_unit)
				total += floori(cost * Constants.ROAD_REFUND_RATIO)
	return total


## Cheapest new roads for caravan -> producer -> consumer (the dearer leg is the lower bound).
func _cheapest_link(good: String) -> int:
	var best: int = Constants.UNREACHABLE_COST
	for producer in _cities:
		if producer.type != City.Type.PRODUCER or producer.good != good:
			continue
		var costs: Dictionary = _costs_from(producer.city_id)
		var approach: int = Constants.UNREACHABLE_COST
		for caravan in _dispatcher.caravans:
			approach = mini(approach, costs[caravan.at_node])
		for consumer in _cities:
			if consumer.type != City.Type.CONSUMER:
				continue
			if _dispatcher.orders.open_amount(consumer.city_id, good) <= 0:
				continue
			best = mini(best, maxi(approach, costs[consumer.city_id]))
	return best


## Dijkstra over all city pairs: existing roads are free, missing ones cost their price.
func _costs_from(start_id: String) -> Dictionary:
	var costs: Dictionary = {}
	var open: Array[String] = []
	for city in _cities:
		costs[city.city_id] = Constants.UNREACHABLE_COST
		open.append(city.city_id)
	costs[start_id] = 0
	while not open.is_empty():
		var current: String = open[0]
		for id in open:
			if costs[id] < costs[current]:
				current = id
		open.erase(current)
		for id in open:
			var step: int = 0
			if not _graph.has_edge(current, id):
				var length: float = _graph.get_length(current, id)
				if length < Constants.ROAD_MIN_LENGTH:
					continue
				step = ceili(length * _cost_per_unit)
			costs[id] = mini(costs[id], costs[current] + step)
	return costs
