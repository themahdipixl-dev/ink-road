extends Node
## Permanent progress: coins, level stars and settings. Saves on every change.
## Must NOT draw UI or compute level rewards (see RewardCalc).

var coins: int = 0
var total_stars: int = 0

var _data: Dictionary = {}


func _ready() -> void:
	_data = SaveService.load_data()
	coins = maxi(_data["coins"] as int, 0)
	total_stars = _sum_stars()
	EventBus.level_completed.connect(_on_level_completed)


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


func get_setting(key: String) -> Variant:
	return (_data["settings"] as Dictionary).get(key)


func set_setting(key: String, value: Variant) -> void:
	(_data["settings"] as Dictionary)[key] = value
	_save()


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
	SaveService.save_data(_data)


func _sum_stars() -> int:
	var sum: int = 0
	for stars: Variant in (_data["level_stars"] as Dictionary).values():
		sum += int(stars)
	return sum


func _on_level_completed(level_id: int, stars: int, _stats: Dictionary) -> void:
	set_level_stars(level_id, stars)
