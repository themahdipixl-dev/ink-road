extends Node
## Headless economy simulator: a player who plays, does the daily mission and weekly map, collects
## offline income and buys the cheapest open item. Prints the day of every purchase.
## Assumptions: "sim" in data/economy.json. Must NOT touch the save.


func _ready() -> void:
	var sim: Dictionary = Economy.data()["sim"]
	var stars: int = int(sim["level_stars"])
	var coins: int = 0
	var owned: Array = []
	var levels: Dictionary = {}  # upgrade key -> level
	var played: int = 0
	for day in range(1, int(sim["days"]) + 1):
		for _i in int(sim["levels_per_day"]):
			var old_stars: int = 0 if played < Constants.LEVEL_COUNT else stars
			coins += RewardCalc.level_reward(old_stars, stars)
			played += 1
		coins += DailyMission.reward(DailyMission.KIND_DAILY, day, stars)
		if day % DailyMission.DAYS_PER_WEEK == 1:
			coins += DailyMission.reward(DailyMission.KIND_WEEKLY, 0, stars)
		var away: int = int(sim["collects_per_day"]) * MetaCatalog.offline_cap_sec()
		coins += floori(mini(away, DailyMission.SECONDS_PER_DAY) * MetaCatalog.income_per_sec(owned))
		coins = _shop(day, coins, owned, levels)
	print("after %d days: %d coins, %d coins/hour" % [int(sim["days"]), coins, MetaCatalog.income_per_hour(owned)])
	get_tree().quit(0)


# Buys the cheapest open post or upgrade while the coins last; returns the coins left.
func _shop(day: int, coins: int, owned: Array, levels: Dictionary) -> int:
	while true:
		var best: String = ""
		var best_price: int = Constants.SAVE_MAX_COINS
		var is_post: bool = false
		if owned.size() < MetaCatalog.posts().size():
			var next_post: Dictionary = MetaCatalog.posts()[owned.size()]
			best = next_post["id"]
			best_price = int(next_post["price"])
			is_post = true
		for entry: Dictionary in MetaCatalog.upgrades():
			var key: String = entry["key"]
			var level: int = int(levels.get(key, 0))
			if level < int(entry["max_level"]) and MetaCatalog.upgrade_price(key, level) < best_price:
				best = key
				best_price = MetaCatalog.upgrade_price(key, level)
				is_post = false
		if best.is_empty() or coins < best_price:
			break
		coins -= best_price
		if is_post:
			owned.append(best)
		else:
			levels[best] = int(levels.get(best, 0)) + 1
		print("day %d: %s for %d" % [day, best, best_price])
	return coins
