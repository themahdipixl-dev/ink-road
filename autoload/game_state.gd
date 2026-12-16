extends Node
## Permanent progress: coins, level stars, trading posts, upgrades, offline income, daily
## mission records and settings. Saves on every change.
## Must NOT draw UI or compute level rewards (see RewardCalc and DailyMission).

var coins: int = 0
var total_stars: int = 0

var _data: Dictionary = {}
var _away: bool = false  # app in the background: last_seen must not move


func _ready() -> void:
	_data = SaveService.load_data()
	coins = maxi(_data["coins"] as int, 0)
	total_stars = _sum_stars()
	EventBus.level_completed.connect(_on_level_completed)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_accrue_offline_income()
	var heartbeat := Timer.new()
	heartbeat.wait_time = Constants.HEARTBEAT_SEC
	heartbeat.autostart = true
	heartbeat.timeout.connect(_save)
	add_child(heartbeat)


func _notification(what: int) -> void:
	if _data.is_empty():
		return
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_save()
		_away = true
	elif what == NOTIFICATION_APPLICATION_RESUMED and _away:
		_away = false
		_accrue_offline_income()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save()


func _exit_tree() -> void:
	_save()


func add_coins(amount: int) -> void:
	if amount <= 0:
		return
	_set_coins(mini(coins + amount, Constants.SAVE_MAX_COINS))


## Returns false (and changes nothing) when coins are not enough.
func spend_coins(amount: int) -> bool:
	if amount <= 0 or amount > coins:
		return false
	_set_coins(coins - amount)
	return true


func get_level_stars(level_id: int) -> int:
	return int((_data["level_stars"] as Dictionary).get(str(level_id), 0))


func is_level_completed(level_id: int) -> bool:
	return get_level_stars(level_id) > 0


## The first level is always open; every other level opens when the one before it is completed.
func is_level_unlocked(level_id: int) -> bool:
	return level_id <= Constants.START_LEVEL or is_level_completed(level_id - 1)


## Only an improvement is stored.
func set_level_stars(level_id: int, stars: int) -> void:
	var clamped: int = clampi(stars, 0, Constants.MAX_LEVEL_STARS)
	if clamped <= get_level_stars(level_id):
		return
	(_data["level_stars"] as Dictionary)[str(level_id)] = clamped
	total_stars = _sum_stars()
	_save()
	EventBus.stars_changed.emit(total_stars)


## A copy of the daily record: last_date, streak, weekly_week (see DailyMission).
func get_daily() -> Dictionary:
	return (_data["daily"] as Dictionary).duplicate()


## Records a finished daily mission or weekly map once per day or week and returns
## {"coins": reward, "streak": days}. The reward is 0 for a replay or a level without stars.
## The caller adds the coins.
func claim_special(special: Dictionary, stars: int) -> Dictionary:
	var daily: Dictionary = _data["daily"]
	var kind: String = str(special.get("kind", ""))
	var key: int = int(special.get("key", DailyMission.INVALID_INDEX))
	var result: Dictionary = {"coins": 0, "streak": int(daily["streak"])}
	if stars <= 0 or DailyMission.is_done(daily, kind, key):
		return result
	if kind == DailyMission.KIND_DAILY:
		daily["streak"] = DailyMission.next_streak(daily, key)
		daily["last_date"] = DailyMission.date_key(key)
	elif kind == DailyMission.KIND_WEEKLY:
		daily["weekly_week"] = DailyMission.date_key(key)
	else:
		return result
	_save()
	result["coins"] = DailyMission.reward(kind, int(daily["streak"]), stars)
	result["streak"] = int(daily["streak"])
	return result


func get_setting(key: String) -> Variant:
	return (_data["settings"] as Dictionary).get(key)


func set_setting(key: String, value: Variant) -> void:
	(_data["settings"] as Dictionary)[key] = value
	_save()


func get_pending_income() -> int:
	return int(_data["pending_income"])


## Moves the pending offline income into coins, multiplied (2 after a rewarded ad).
func claim_offline_income(multiplier: int = 1) -> void:
	var amount: int = get_pending_income() * maxi(multiplier, 1)
	_data["pending_income"] = 0
	add_coins(amount)


func get_owned_posts() -> Array:
	return _data["owned_posts"]


func owns_post(post_id: String) -> bool:
	return get_owned_posts().has(post_id)


## Posts open in order: each one needs the one before it.
func is_post_unlocked(post_id: String) -> bool:
	var previous: String = ""
	for entry: Dictionary in MetaCatalog.posts():
		if entry["id"] == post_id:
			return previous.is_empty() or owns_post(previous)
		previous = entry["id"]
	return false


func buy_post(post_id: String) -> bool:
	if owns_post(post_id) or not is_post_unlocked(post_id):
		return false
	if not spend_coins(int(MetaCatalog.post(post_id)["price"])):
		return false
	get_owned_posts().append(post_id)
	_save()
	EventBus.post_purchased.emit(post_id)
	return true


func get_upgrade_level(key: String) -> int:
	return int((_data["upgrades"] as Dictionary).get(key, 0))


func buy_upgrade(key: String) -> bool:
	var level: int = get_upgrade_level(key)
	if level >= int(MetaCatalog.upgrade(key).get("max_level", 0)):
		return false
	if not spend_coins(MetaCatalog.upgrade_price(key, level)):
		return false
	(_data["upgrades"] as Dictionary)[key] = level + 1
	_save()
	EventBus.upgrade_purchased.emit(key, level + 1)
	return true


## Debug tool: erases coins, stars and all save files, but keeps the settings.
func reset_progress() -> void:
	var settings: Dictionary = (_data["settings"] as Dictionary).duplicate()
	SaveService.delete_files()
	_data = SaveService.default_data()
	_data["settings"] = settings
	coins = 0
	total_stars = 0
	_save()
	EventBus.coins_changed.emit(coins)
	EventBus.stars_changed.emit(total_stars)


func _set_coins(value: int) -> void:
	coins = value
	_save()
	EventBus.coins_changed.emit(coins)


func _save() -> void:
	_data["coins"] = coins
	_data["total_stars"] = total_stars
	if not _away:
		_data["last_seen_unix"] = IdleIncome.next_last_seen(int(_data["last_seen_unix"]), _now())
	SaveService.save_data(_data)


# Income is kept as "pending" until claimed, so closing the app cannot lose it.
func _accrue_offline_income() -> void:
	var earned: int = IdleIncome.earned(
		int(_data["last_seen_unix"]), _now(),
		MetaCatalog.income_per_sec(get_owned_posts()), MetaCatalog.offline_cap_sec()
	)
	_data["pending_income"] = mini(get_pending_income() + earned, Constants.SAVE_MAX_COINS)
	_save()
	if get_pending_income() > 0:
		EventBus.offline_income_ready.emit(get_pending_income())


func _now() -> int:
	return int(Time.get_unix_time_from_system())


func _sum_stars() -> int:
	var sum: int = 0
	for stars: Variant in (_data["level_stars"] as Dictionary).values():
		sum += int(stars)
	return sum


# Generated levels (daily mission, weekly map) have negative ids and never store stars.
func _on_level_completed(level_id: int, stars: int, _stats: Dictionary) -> void:
	if level_id < 0:
		return
	set_level_stars(level_id, stars)
