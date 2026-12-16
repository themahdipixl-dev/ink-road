class_name LevelGenerator
extends RefCounted
## Builds a level from a seed and a difficulty tier (data/generator.json). The same seed and tier
## always give the same level, and every level is verified by LevelSolver before it is returned.
## Must NOT touch saves, scenes or the date (DailyMission picks the seeds).

const DATA_PATH: String = "res://data/generator.json"
const MAX_ATTEMPTS: int = 20

static var _config: Dictionary = {}


static func config() -> Dictionary:
	if _config.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary:
			_config = parsed
		else:
			push_error("Invalid generator file: %s" % DATA_PATH)
	return _config


static func tier_count() -> int:
	return (config().get("tiers", []) as Array).size()


## "" when the level is solvable (see LevelSolver.verify).
static func check(level: Dictionary) -> String:
	return LevelSolver.verify(level, config()["timing"])


## The level for `seed_value` at `difficulty` (1 = easiest), or {} after push_error when no valid
## level was found. Id 0 and no `special` key: DailyMission tags its levels.
static func generate(seed_value: int, difficulty: int) -> Dictionary:
	var tiers: Array = config().get("tiers", [])
	if tiers.is_empty():
		return {}
	var tier: Dictionary = tiers[clampi(difficulty, 1, tiers.size()) - 1]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for _attempt in MAX_ATTEMPTS:
		var level: Dictionary = _build(rng, tier)
		if check(level).is_empty():
			return level
	push_error("No valid level for seed %d, tier %d" % [seed_value, difficulty])
	return {}


static func _build(rng: RandomNumberGenerator, tier: Dictionary) -> Dictionary:
	var layout: Dictionary = config()["layout"]
	var goods: Array[String] = Goods.keys()
	_shuffle(rng, goods)
	goods.resize(int(tier["producers"]))
	var producer_cells: Array[Vector2i] = _pick_cells(rng, layout, "producer", goods.size())
	var consumer_cells: Array[Vector2i] = _pick_cells(rng, layout, "consumer", int(tier["consumers"]))
	var junction_cells: Array[Vector2i] = _pick_cells(rng, layout, "junction", int(tier["junctions"]))
	var demands: Array[Dictionary] = _make_demands(rng, tier, goods, consumer_cells.size())
	var nodes: Array = []
	for i in producer_cells.size():
		var rate: float = rng.randf_range(float(tier["rate_min"]), float(tier["rate_max"]))
		nodes.append({
			"id": "p%d" % (i + 1), "type": "producer", "pos": _position(rng, layout, producer_cells[i]),
			"good": goods[i], "rate": snappedf(rate, float(config()["rate_step"])),
		})
	var deliver: Dictionary = {}
	for i in consumer_cells.size():
		nodes.append({
			"id": "c%d" % (i + 1), "type": "consumer", "pos": _position(rng, layout, consumer_cells[i]),
			"demand": demands[i],
		})
		for good: String in demands[i]:
			deliver[good] = int(deliver.get(good, 0)) + int(demands[i][good])
	for i in junction_cells.size():
		nodes.append({"id": "j%d" % (i + 1), "type": "junction", "pos": _position(rng, layout, junction_cells[i])})
	var level: Dictionary = {
		"id": 0, "name_key": "GENERATED", "budget": 1, "time_limit": 1,
		"road_cost_per_unit": config()["road_cost_per_unit"],
		"caravan_capacity": int(tier["capacity"]), "caravan_speed": int(tier["speed"]),
		"caravan_count": int(tier["caravans"]), "goals": {"deliver": deliver},
		"stars": {"two_budget_left": 0, "three_time_left": 0}, "nodes": nodes, "preset_roads": [],
	}
	_fit(level, tier)
	return level


# Sets budget, time limit and star thresholds from the reference solution.
static func _fit(level: Dictionary, tier: Dictionary) -> void:
	var timing: Dictionary = config()["timing"]
	var share: float = float(timing["star_share"])
	var roads: Array = LevelSolver.solve(level)
	var cost: int = LevelSolver.total_cost(level, roads)
	var budget: int = maxi(ceili(float(cost) * float(tier["budget_slack"])), cost + int(timing["min_budget_gap"]))
	budget = _round_up(budget, int(timing["budget_round"]))
	var stars: Dictionary = level["stars"]
	level["budget"] = budget
	stars["two_budget_left"] = maxi(floori(float(budget - cost) * share), 1)
	var play: float = LevelSolver.estimate_seconds(level, roads)
	if is_inf(play):
		return  # verify() rejects the level
	var draw: float = LevelSolver.draw_seconds(roads.size(), timing)
	var limit: int = _round_up(ceili(play * float(tier["time_slack"]) + draw), int(timing["time_round_sec"]))
	level["time_limit"] = limit
	stars["three_time_left"] = maxi(floori((float(limit) - draw - play) * share), 1)


# Every produced good is demanded by someone; a consumer gets at most MAX_GOODS_PER_CONSUMER goods.
static func _make_demands(
		rng: RandomNumberGenerator, tier: Dictionary, goods: Array[String], consumer_count: int
) -> Array[Dictionary]:
	var demands: Array[Dictionary] = []
	for _i in consumer_count:
		demands.append({})
	if consumer_count == 0:
		return demands
	for i in goods.size():
		demands[i % consumer_count][goods[i]] = _amount(rng, tier)
	var per_consumer: int = clampi(int(tier["goods_per_consumer"]), 1, Constants.MAX_GOODS_PER_CONSUMER)
	for demand in demands:
		var order: Array[String] = goods.duplicate()
		_shuffle(rng, order)
		for good in order:
			if demand.size() >= per_consumer:
				break
			if not demand.has(good):
				demand[good] = _amount(rng, tier)
	return demands


static func _amount(rng: RandomNumberGenerator, tier: Dictionary) -> int:
	return rng.randi_range(int(tier["demand_min"]), int(tier["demand_max"]))


# Free grid cells of a role in random order, at most `count` of them.
static func _pick_cells(rng: RandomNumberGenerator, layout: Dictionary, role: String, count: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for row: Variant in layout["roles"][role]:
		for col in int(layout["cols"]):
			cells.append(Vector2i(col, int(row)))
	_shuffle(rng, cells)
	cells.resize(mini(count, cells.size()))
	return cells


# Cell center plus a random jitter, so neighbours stay far enough apart to draw and build roads.
static func _position(rng: RandomNumberGenerator, layout: Dictionary, cell: Vector2i) -> Array:
	var jitter: float = float(layout["jitter"])
	var x: float = lerpf(float(layout["x_min"]), float(layout["x_max"]), float(cell.x) / float(int(layout["cols"]) - 1))
	var y: float = lerpf(float(layout["y_min"]), float(layout["y_max"]), float(cell.y) / float(int(layout["rows"]) - 1))
	return [roundi(x + rng.randf_range(-jitter, jitter)), roundi(y + rng.randf_range(-jitter, jitter))]


# Fisher-Yates with the seeded generator (Array.shuffle would use the global one).
static func _shuffle(rng: RandomNumberGenerator, items: Array) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var swap: Variant = items[i]
		items[i] = items[j]
		items[j] = swap


static func _round_up(value: int, step: int) -> int:
	return ceili(float(value) / float(step)) * step
