extends Node
## Headless: generated levels are deterministic and solvable (100 seeds on every tier), the daily
## and weekly rules hold, and a few levels are played end to end with the reference roads.
## Run with --fixed-fps 30. Must NOT be used by the game. Restores the save.

const SEED_COUNT: int = 100
const SEED_START: int = 20261216
const PLAY_TIERS: Array[int] = [1, 3, 5]
const PLAY_SEED: int = 7
const SAMPLE_DAY: int = 20800
const STREAK_SAMPLE_DAY: int = 100

var _stars: int = 0
var _ended: bool = false
var _save_backup: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_save_backup = FileAccess.get_file_as_string(Constants.SAVE_PATH)
	EventBus.level_completed.connect(_on_completed)
	EventBus.level_failed.connect(func(_id: int, _reason: String) -> void: _ended = true)
	if not (_test_seeds() and _test_daily_rules() and _test_daily_levels()):
		return
	for tier in PLAY_TIERS:
		var level: Dictionary = LevelGenerator.generate(PLAY_SEED, tier)
		if not await _play(level, "tier %d" % tier):
			return
	LevelLoader.requested_path = ""
	_restore_save()
	print("TEST PASS: generator")
	get_tree().quit(0)


func _test_seeds() -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED_START
	for tier in range(1, LevelGenerator.tier_count() + 1):
		for _i in SEED_COUNT:
			var seed_value: int = rng.randi()
			var where: String = "tier %d seed %d" % [tier, seed_value]
			var level: Dictionary = LevelGenerator.generate(seed_value, tier)
			if not _check(not level.is_empty(), "%s: no level" % where):
				return false
			var problem: String = LevelGenerator.check(level)
			if not _check(problem.is_empty(), "%s: %s" % [where, problem]):
				return false
			var again: Dictionary = LevelGenerator.generate(seed_value, tier)
			if not _check(JSON.stringify(again) == JSON.stringify(level), "%s: not deterministic" % where):
				return false
	return true


func _test_daily_rules() -> bool:
	var monday: int = DailyMission.week_start(SAMPLE_DAY)
	var daily: Dictionary = {"last_date": DailyMission.date_key(STREAK_SAMPLE_DAY), "streak": 3}
	var checks: Array[Array] = [
		[DailyMission.weekday_of(monday) == 0, "week starts on Monday"],
		[DailyMission.week_start(0) == -DailyMission.EPOCH_WEEKDAY_OFFSET, "epoch was a Thursday"],
		[DailyMission.index_of_key(DailyMission.date_key(SAMPLE_DAY)) == SAMPLE_DAY, "date key roundtrip"],
		[DailyMission.index_of_key("nope") == DailyMission.INVALID_INDEX, "bad date key rejected"],
		[DailyMission.next_streak(daily, STREAK_SAMPLE_DAY + 1) == 4, "next day continues the streak"],
		[DailyMission.next_streak(daily, STREAK_SAMPLE_DAY) == 3, "same day keeps the streak"],
		[DailyMission.next_streak(daily, STREAK_SAMPLE_DAY + 3) == 1, "missed days reset the streak"],
		[DailyMission.current_streak(daily, STREAK_SAMPLE_DAY + 1) == 3, "streak alive the day after"],
		[DailyMission.current_streak(daily, STREAK_SAMPLE_DAY + 2) == 0, "streak over after a missed day"],
		[DailyMission.is_done(daily, DailyMission.KIND_DAILY, STREAK_SAMPLE_DAY), "daily marked done"],
		[not DailyMission.is_done(daily, DailyMission.KIND_WEEKLY, monday), "weekly not done"],
		[DailyMission.reward(DailyMission.KIND_DAILY, 1, 3) == Constants.DAILY_REWARD_BASE + 3 * Constants.COINS_PER_STAR, "first day reward"],
		[DailyMission.reward(DailyMission.KIND_DAILY, 999, 0) == Constants.DAILY_REWARD_BASE + (Constants.DAILY_STREAK_CAP - 1) * Constants.DAILY_STREAK_STEP, "streak bonus is capped"],
		[DailyMission.sanitize({"last_date": "nope", "streak": -5})["streak"] == 0, "bad streak clamps"],
		[DailyMission.sanitize("x")["last_date"] == "", "bad daily entry gets defaults"],
	]
	for entry in checks:
		if not _check(entry[0], entry[1]):
			return false
	return true


func _test_daily_levels() -> bool:
	var monday: int = DailyMission.week_start(SAMPLE_DAY)
	var today: String = JSON.stringify(DailyMission.daily_level(SAMPLE_DAY))
	var week: String = JSON.stringify(DailyMission.weekly_level(monday))
	var checks: Array[Array] = [
		[today == JSON.stringify(DailyMission.daily_level(SAMPLE_DAY)), "same day, same level"],
		[today != JSON.stringify(DailyMission.daily_level(SAMPLE_DAY + 1)), "next day, new level"],
		[week == JSON.stringify(DailyMission.weekly_level(monday + DailyMission.DAYS_PER_WEEK - 1)), "whole week, same map"],
		[week != JSON.stringify(DailyMission.weekly_level(monday + DailyMission.DAYS_PER_WEEK)), "next week, new map"],
		[DailyMission.daily_level(SAMPLE_DAY)["special"]["key"] == SAMPLE_DAY, "daily level is tagged"],
	]
	for entry in checks:
		if not _check(entry[0], entry[1]):
			return false
	return true


func _play(level: Dictionary, label: String) -> bool:
	LevelLoader.use_generated(level)
	get_tree().paused = false
	_ended = false
	_stars = 0
	var game: Node = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game)
	await get_tree().process_frame
	var roads: RoadBuilder = null
	for child in game.get_children():
		if child is RoadBuilder:
			roads = child
	for pair: Array in LevelSolver.solve(level):
		if not _check(roads.try_build(pair[0], pair[1]), "%s: cannot build %s" % [label, str(pair)]):
			return false
	while not _ended:
		await get_tree().process_frame
	game.free()
	return _check(_stars == 3, "%s: reference roads gave %d stars" % [label, _stars])


func _on_completed(_level_id: int, stars: int, _stats: Dictionary) -> void:
	_stars = stars
	_ended = true


func _restore_save() -> void:
	if _save_backup.is_empty():
		DirAccess.remove_absolute(Constants.SAVE_PATH)
	else:
		FileAccess.open(Constants.SAVE_PATH, FileAccess.WRITE).store_string(_save_backup)


func _check(ok: bool, reason: String) -> bool:
	if not ok:
		_restore_save()
		print("TEST FAIL: generator - %s" % reason)
		get_tree().quit(1)
	return ok
