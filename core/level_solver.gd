class_name LevelSolver
extends RefCounted
## Reference solution of a generated level: the cheapest road network, its cost, a pessimistic
## play-time estimate and a full solvability check. Must NOT build nodes or read the save.


## Cheapest road network as [id, id] pairs: a minimum spanning tree over all nodes, with
## junctions that end a dead branch removed.
static func solve(level: Dictionary) -> Array:
	var nodes: Array = level["nodes"]
	var count: int = nodes.size()
	var in_tree: Array[bool] = []
	var best: Array[float] = []
	var parent: Array[int] = []
	for i in count:
		in_tree.append(false)
		best.append(INF)
		parent.append(-1)
	best[0] = 0.0
	var edges: Array = []  # [node index, node index]
	for _step in count:
		var pick: int = -1
		for i in count:
			if not in_tree[i] and (pick < 0 or best[i] < best[pick]):
				pick = i
		in_tree[pick] = true
		if parent[pick] >= 0:
			edges.append([parent[pick], pick])
		for i in count:
			if in_tree[i]:
				continue
			var distance: float = _pos(nodes[pick]).distance_to(_pos(nodes[i]))
			if distance < best[i]:
				best[i] = distance
				parent[i] = pick
	var roads: Array = []
	for edge: Array in _prune(nodes, edges):
		roads.append([nodes[edge[0]]["id"], nodes[edge[1]]["id"]])
	return roads


static func total_cost(level: Dictionary, roads: Array) -> int:
	var by_id: Dictionary = _positions(level)
	var total: int = 0
	for road: Array in roads:
		total += ceili((by_id[road[0]] as Vector2).distance_to(by_id[road[1]]) * float(level["road_cost_per_unit"]))
	return total


## Time a player needs to draw `road_count` roads.
static func draw_seconds(road_count: int, timing: Dictionary) -> float:
	return float(timing["draw_base_sec"]) + float(timing["draw_per_road_sec"]) * float(road_count)


## Pessimistic seconds from the moment all roads exist to the last delivery: the slowest good's
## production, plus every trip as a round trip across the whole network shared by the caravans,
## plus one more round trip. INF when something is not connected or has no producer.
static func estimate_seconds(level: Dictionary, roads: Array) -> float:
	var nodes: Array = level["nodes"]
	var dist: Array = _distances(level, roads)
	var terminals: Array[int] = []
	var rate_by_good: Dictionary = {}
	var trips: int = 0
	var capacity: int = int(level["caravan_capacity"])
	for i in nodes.size():
		var node: Dictionary = nodes[i]
		if node["type"] == "producer":
			terminals.append(i)
			rate_by_good[node["good"]] = float(rate_by_good.get(node["good"], 0.0)) + float(node["rate"])
		elif node["type"] == "consumer":
			terminals.append(i)
			for amount: Variant in (node["demand"] as Dictionary).values():
				trips += ceili(float(amount) / float(capacity))
	var diameter: float = 0.0
	for a in terminals:
		for b in terminals:
			diameter = maxf(diameter, dist[a][b])
	if is_inf(diameter):
		return INF
	var production: float = 0.0
	var deliver: Dictionary = (level["goals"] as Dictionary)["deliver"]
	for good: String in deliver:
		if not rate_by_good.has(good):
			return INF
		production = maxf(production, float(deliver[good]) / float(rate_by_good[good]))
	var leg: float = diameter / float(level["caravan_speed"])
	var caravans: int = maxi(int(level.get("caravan_count", Constants.CARAVAN_COUNT_DEFAULT)), 1)
	return production + float(trips) * 2.0 * leg / float(caravans) + 2.0 * leg


## "" when the level is solvable, else the first problem found: JSON rules, road length, cost
## within budget, everything connected, and 2 and 3 stars reachable with the reference roads.
static func verify(level: Dictionary, timing: Dictionary) -> String:
	var errors: Array[String] = LevelLoader.validate(level)
	if not errors.is_empty():
		return "invalid: %s" % errors[0]
	var roads: Array = solve(level)
	var by_id: Dictionary = _positions(level)
	for road: Array in roads:
		if (by_id[road[0]] as Vector2).distance_to(by_id[road[1]]) < Constants.ROAD_MIN_LENGTH:
			return "road %s is too short" % str(road)
	var cost: int = total_cost(level, roads)
	var budget: int = int(level["budget"])
	var stars: Dictionary = level["stars"]
	if cost > budget:
		return "roads cost %d but the budget is %d" % [cost, budget]
	if budget - cost < int(stars["two_budget_left"]):
		return "2 stars out of reach (budget)"
	var play: float = estimate_seconds(level, roads)
	if is_inf(play):
		return "producers and consumers are not connected"
	var spare: float = float(level["time_limit"]) - draw_seconds(roads.size(), timing) - play
	if spare < 0.0:
		return "time limit is shorter than the estimate"
	if spare < float(stars["three_time_left"]):
		return "3 stars out of reach (time)"
	return ""


static func _prune(nodes: Array, edges: Array) -> Array:
	var pruned: bool = true
	while pruned:
		pruned = false
		var degree: Array[int] = []
		for _i in nodes.size():
			degree.append(0)
		for edge: Array in edges:
			degree[edge[0]] += 1
			degree[edge[1]] += 1
		for i in nodes.size():
			if nodes[i]["type"] == "junction" and degree[i] == 1:
				edges = edges.filter(func(edge: Array) -> bool: return edge[0] != i and edge[1] != i)
				pruned = true
				break
	return edges


# All-pairs road distance between nodes (Floyd-Warshall), INF where no road path exists.
static func _distances(level: Dictionary, roads: Array) -> Array:
	var nodes: Array = level["nodes"]
	var index: Dictionary = {}  # node id -> position in nodes
	for i in nodes.size():
		index[nodes[i]["id"]] = i
	var by_id: Dictionary = _positions(level)
	var dist: Array = []
	for i in nodes.size():
		var row: Array[float] = []
		for j in nodes.size():
			row.append(0.0 if i == j else INF)
		dist.append(row)
	for road: Array in roads:
		var length: float = (by_id[road[0]] as Vector2).distance_to(by_id[road[1]])
		dist[index[road[0]]][index[road[1]]] = length
		dist[index[road[1]]][index[road[0]]] = length
	for k in nodes.size():
		for i in nodes.size():
			for j in nodes.size():
				dist[i][j] = minf(dist[i][j], dist[i][k] + dist[k][j])
	return dist


static func _positions(level: Dictionary) -> Dictionary:
	var by_id: Dictionary = {}
	for node: Dictionary in level["nodes"]:
		by_id[node["id"]] = _pos(node)
	return by_id


static func _pos(node: Dictionary) -> Vector2:
	return Vector2(float(node["pos"][0]), float(node["pos"][1]))
