class_name LevelRunner
extends Node
## Level rules: timer, goal tracking, stars, win and lose. Pauses the tree when the level ends.
## Must NOT draw or handle input. Talks to the UI only through EventBus.

var time_left: float = 0.0
var is_over: bool = false

var _level_id: int = 0
var _special: Dictionary = {}  # {kind, key} of a daily mission or weekly map, else {}
var _goals: Dictionary = {}  # good -> target
var _delivered: Dictionary = {}  # good -> int
var _two_budget_left: int = 0
var _three_time_left: float = 0.0
var _budget: int = 0
var _shown_seconds: int = -1
var _check_timer: float = 0.0
var _reach: ReachCheck


## Call after the HUD is in the tree: emits the initial goal, time and start signals.
func setup(level: Dictionary, reach: ReachCheck) -> void:
	_level_id = int(level.get("id", 0))
	_special = level.get("special", {})
	_reach = reach
	_budget = int(level.get("budget", 0))
	time_left = float(level.get("time_limit", 0.0))
	var stars: Dictionary = level.get("stars", {})
	_two_budget_left = int(stars.get("two_budget_left", 0))
	_three_time_left = float(stars.get("three_time_left", 0.0))
	var deliver: Dictionary = (level.get("goals", {}) as Dictionary).get("deliver", {})
	for good: String in deliver:
		_goals[good] = int(deliver[good])
		_delivered[good] = 0
	EventBus.goods_delivered.connect(_on_goods_delivered)
	EventBus.budget_changed.connect(_on_budget_changed)
	EventBus.level_started.emit(_level_id)
	for good: String in _goals:
		EventBus.goal_progress.emit(good, 0, _goals[good])
	_emit_time()


static func count_stars(budget_left: int, seconds_left: float, two_budget: int, three_time: float) -> int:
	if budget_left < two_budget:
		return 1
	return 3 if seconds_left >= three_time else 2


func _process(delta: float) -> void:
	if is_over:
		return
	time_left = maxf(time_left - delta, 0.0)
	_emit_time()
	if time_left <= 0.0:
		_fail("time")
		return
	_check_timer += delta
	if _check_timer >= Constants.LOSE_CHECK_INTERVAL_SEC:
		_check_timer = 0.0
		if _reach.is_goal_unreachable(_goals, _delivered, _budget):
			_fail("budget")


func _emit_time() -> void:
	var seconds: int = ceili(time_left)
	if seconds != _shown_seconds:
		_shown_seconds = seconds
		EventBus.level_time_changed.emit(seconds)


func _on_budget_changed(left: int) -> void:
	_budget = left


func _on_goods_delivered(_node_id: String, good: String, amount: int) -> void:
	if is_over or not _goals.has(good):
		return
	_delivered[good] = mini(_delivered[good] + amount, _goals[good])
	EventBus.goal_progress.emit(good, _delivered[good], _goals[good])
	for goal: String in _goals:
		if _delivered[goal] < _goals[goal]:
			return
	_win()


func _win() -> void:
	_end()
	var stars: int = count_stars(_budget, time_left, _two_budget_left, _three_time_left)
	var stats: Dictionary = {"budget_left": _budget, "time_left": time_left}
	var coins: int = _reward(stars, stats)
	GameState.add_coins(coins)
	stats["coins"] = coins
	Analytics.log_event("level_completed", {"level": _level_id, "stars": stars})
	EventBus.level_completed.emit(_level_id, stars, stats)


# Coins for this win. A daily mission also puts its streak in `stats`.
func _reward(stars: int, stats: Dictionary) -> int:
	if _special.is_empty():
		# Read the old stars before level_completed makes GameState store the new ones.
		return RewardCalc.level_reward(GameState.get_level_stars(_level_id), stars)
	var claim: Dictionary = GameState.claim_special(_special, stars)
	if str(_special.get("kind", "")) == DailyMission.KIND_DAILY:
		stats["streak"] = int(claim["streak"])
	return int(claim["coins"])


func _fail(reason: String) -> void:
	_end()
	Analytics.log_event("level_failed", {"level": _level_id, "reason": reason})
	EventBus.level_failed.emit(_level_id, reason)


func _end() -> void:
	is_over = true
	get_tree().paused = true
