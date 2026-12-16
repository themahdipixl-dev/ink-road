class_name MetaCatalog
extends RefCounted
## Answers price, income and effect questions about trading posts and upgrades (data/economy.json).
## Must NOT hold player progress or spend coins.

const SECONDS_PER_HOUR: float = 3600.0


static func posts() -> Array:
	return Economy.data().get("posts", [])


static func upgrades() -> Array:
	return Economy.data().get("upgrades", [])


static func offline_cap_sec() -> int:
	return int(Economy.data().get("offline_cap_sec", 0))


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


## Coins per hour of all owned posts.
static func income_per_hour(owned: Array) -> int:
	var total: int = 0
	for post_id: Variant in owned:
		total += int(post(str(post_id)).get("income_per_hour", 0))
	return total


static func income_per_sec(owned: Array) -> float:
	return income_per_hour(owned) / SECONDS_PER_HOUR


## Price of the next level when `level` levels are already bought.
static func upgrade_price(key: String, level: int) -> int:
	var growth: float = float(Economy.data().get("price_growth", 1.0))
	return roundi(float(upgrade(key).get("base_price", 0)) * pow(growth, level))


static func upgrade_effect(key: String, level: int) -> float:
	return float(upgrade(key).get("step", 0.0)) * level
