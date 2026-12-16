class_name LevelLoader
extends RefCounted
## Reads level JSON and checks its format, reporting every problem by file and field.
## Must NOT build nodes or apply game rules.

const LEVEL_PATH: String = "res://data/levels/level_%03d.json"
const GENERATED_PATH: String = "generated://level"  # stands for `generated_level` in `requested_path`
const NODE_TYPES: Array[String] = ["producer", "consumer", "junction"]
const NUMBER_KEYS: Array[String] = [
	"id", "budget", "time_limit", "road_cost_per_unit", "caravan_capacity", "caravan_speed",
]

static var requested_path: String = ""  # set by tests or menus to override the start level
static var generated_level: Dictionary = {}  # the level behind GENERATED_PATH


static func level_path(level_id: int) -> String:
	return LEVEL_PATH % level_id


## Makes the next game scene play `level` (a daily mission or weekly map). Setting
## `requested_path` to a normal level path leaves this mode.
static func use_generated(level: Dictionary) -> void:
	generated_level = level.duplicate(true)
	requested_path = GENERATED_PATH


static func is_generated() -> bool:
	return requested_path == GENERATED_PATH


## `requested_path`, else `--level=N` from the user arguments, else the first level.
static func start_path() -> String:
	if not requested_path.is_empty():
		return requested_path
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--level="):
			return level_path(int(arg.trim_prefix("--level=")))
	return level_path(Constants.START_LEVEL)


## The level dictionary, or {} after pushing one error per problem.
static func load_level(path: String) -> Dictionary:
	if path == GENERATED_PATH:
		return _checked(path, generated_level.duplicate(true))
	if not FileAccess.file_exists(path):
		push_error("Level %s: file not found" % path)
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		push_error("Level %s: line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	if not json.data is Dictionary:
		push_error("Level %s: root must be an object" % path)
		return {}
	return _checked(path, json.data as Dictionary)


static func validate(level: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	for key in NUMBER_KEYS:
		if not _is_number(level.get(key)):
			errors.append("'%s' must be a number" % key)
		elif key != "id" and level[key] <= 0:
			errors.append("'%s' must be positive" % key)
	if level.has("caravan_count") and not (_is_number(level["caravan_count"]) and level["caravan_count"] >= 1):
		errors.append("'caravan_count' must be 1 or more")
	var stars: Variant = level.get("stars")
	if not (stars is Dictionary and _is_number(stars.get("two_budget_left"))
			and _is_number(stars.get("three_time_left"))):
		errors.append("'stars' needs numbers 'two_budget_left' and 'three_time_left'")
	var ids: Dictionary = {}
	var produced: Dictionary = {}  # good -> true
	var demanded: Dictionary = {}  # good -> total
	var nodes: Variant = level.get("nodes")
	if not nodes is Array or nodes.is_empty():
		errors.append("'nodes' must be a non-empty list")
		return errors
	for node: Variant in nodes:
		_check_node(node, ids, produced, demanded, errors)
	_check_roads(level.get("preset_roads", []), ids, errors)
	_check_goals(level.get("goals"), produced, demanded, errors)
	return errors


# Reports every problem of a parsed level; {} when there is any.
static func _checked(path: String, level: Dictionary) -> Dictionary:
	var errors: Array[String] = validate(level)
	for error in errors:
		push_error("Level %s: %s" % [path, error])
	return level if errors.is_empty() else {}


static func _check_node(
		node: Variant, ids: Dictionary, produced: Dictionary, demanded: Dictionary, errors: Array[String]
) -> void:
	if not node is Dictionary or not node.get("id") is String:
		errors.append("every node needs a text 'id'")
		return
	var where: String = "node '%s'" % node["id"]
	if ids.has(node["id"]):
		errors.append("%s: duplicate id" % where)
	ids[node["id"]] = true
	var pos: Variant = node.get("pos")
	if not (pos is Array and pos.size() == 2 and _is_number(pos[0]) and _is_number(pos[1])):
		errors.append("%s: 'pos' must be [x, y]" % where)
	var type: String = str(node.get("type"))
	if not NODE_TYPES.has(type):
		errors.append("%s: unknown type '%s'" % [where, type])
	elif type == "producer":
		var good: String = str(node.get("good"))
		if not Goods.exists(good):
			errors.append("%s: unknown good '%s'" % [where, good])
		if not (_is_number(node.get("rate")) and node["rate"] > 0):
			errors.append("%s: 'rate' must be positive" % where)
		produced[good] = true
	elif type == "consumer":
		var demand: Variant = node.get("demand")
		if not demand is Dictionary or demand.is_empty() or demand.size() > Constants.MAX_GOODS_PER_CONSUMER:
			errors.append("%s: 'demand' needs 1 to %d goods" % [where, Constants.MAX_GOODS_PER_CONSUMER])
			return
		for good: String in demand:
			if not (Goods.exists(good) and _is_number(demand[good]) and demand[good] > 0):
				errors.append("%s: bad demand '%s'" % [where, good])
				continue
			demanded[good] = demanded.get(good, 0) + int(demand[good])


static func _check_roads(roads: Variant, ids: Dictionary, errors: Array[String]) -> void:
	if not roads is Array:
		errors.append("'preset_roads' must be a list")
		return
	for road: Variant in roads:
		if not (road is Array and road.size() == 2 and ids.has(road[0]) and ids.has(road[1]) and road[0] != road[1]):
			errors.append("preset road %s must join two different nodes" % str(road))


static func _check_goals(goals: Variant, produced: Dictionary, demanded: Dictionary, errors: Array[String]) -> void:
	if not (goals is Dictionary and goals.get("deliver") is Dictionary and not goals["deliver"].is_empty()):
		errors.append("'goals.deliver' must list at least one good")
		return
	var deliver: Dictionary = goals["deliver"]
	for good: String in deliver:
		if not (_is_number(deliver[good]) and deliver[good] > 0):
			errors.append("goal '%s' must be positive" % good)
		elif not produced.has(good):
			errors.append("goal '%s' has no producer" % good)
		elif demanded.get(good, 0) < deliver[good]:
			errors.append("goal '%s' is larger than the total demand" % good)


static func _is_number(value: Variant) -> bool:
	return value is float or value is int
