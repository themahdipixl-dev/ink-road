class_name MetaCatalog
extends RefCounted
## Reads trading posts and upgrades from JSON and answers price and effect questions.
## Must NOT hold player progress or spend coins.

const POSTS_PATH: String = "res://data/posts.json"
const UPGRADES_PATH: String = "res://data/upgrades.json"

static var _posts: Dictionary = {}
static var _upgrades: Dictionary = {}


static func posts() -> Array:
	return _posts_file().get("posts", [])


static func upgrades() -> Array:
	return _upgrades_file().get("upgrades", [])


static func offline_cap_sec() -> int:
	return int(_posts_file().get("offline_cap_sec", 0))


static func post(post_id: String) -> Dictionary:
	for entry: Dictionary in posts():
		if entry["id"] == post_id:
			return entry
	return {}


static func upgrade(key: String) -> Dictionary:
	for entry: Dictionary in upgrades():
		if entry["key"] == key:
			return entry
	return {}


## Coins per second of all owned posts.
static func income_per_sec(owned: Array) -> int:
	var total: int = 0
	for post_id: Variant in owned:
		total += int(post(str(post_id)).get("income_per_sec", 0))
	return total


## Price of the next level when `level` levels are already bought.
static func upgrade_price(key: String, level: int) -> int:
	var growth: float = float(_upgrades_file().get("price_growth", 1.0))
	return roundi(float(upgrade(key).get("base_price", 0)) * pow(growth, level))


static func upgrade_effect(key: String, level: int) -> float:
	return float(upgrade(key).get("step", 0.0)) * level


static func _posts_file() -> Dictionary:
	if _posts.is_empty():
		_posts = _read(POSTS_PATH)
	return _posts


static func _upgrades_file() -> Dictionary:
	if _upgrades.is_empty():
		_upgrades = _read(UPGRADES_PATH)
	return _upgrades


static func _read(path: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary:
		return data
	push_error("Bad data file: %s" % path)
	return {}
