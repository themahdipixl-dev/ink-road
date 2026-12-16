extends Node
## Headless: every level loads, and building its reference roads (tools/level_solutions.json) wins
## with 3 stars and HUMAN_MARGIN_SEC to spare. Must NOT be used by the game. Restores the save.

const LEVEL_COUNT: int = 10
const SOLUTIONS_PATH: String = "res://tools/level_solutions.json"
const HUMAN_MARGIN_SEC: float = 20.0  # time a player needs to draw the roads

var _stars: int = 0
var _time_left: float = 0.0
var _ended: bool = false
var _save_backup: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_save_backup = FileAccess.get_file_as_string(Constants.SAVE_PATH)
	EventBus.level_completed.connect(_on_completed)
	EventBus.level_failed.connect(func(_id: int, _reason: String) -> void: _ended = true)
	_check(not LevelLoader.validate({}).is_empty(), "empty level must be rejected")
	var solutions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SOLUTIONS_PATH))
	for level_id in range(1, LEVEL_COUNT + 1):
		if not await _play(level_id, solutions[str(level_id)]):
			return
	_restore_save()
	print("TEST PASS: levels")
	get_tree().quit(0)


func _play(level_id: int, solution: Array) -> bool:
	LevelLoader.requested_path = LevelLoader.level_path(level_id)
	var level: Dictionary = LevelLoader.load_level(LevelLoader.requested_path)
	if not _check(not level.is_empty() and int(level["id"]) == level_id, "level %d does not load" % level_id):
		return false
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
	for pair: Array in solution:
		if not _check(roads.try_build(pair[0], pair[1]), "level %d: cannot build %s" % [level_id, pair]):
			return false
	var left: int = roads.budget
	while not _ended:
		await get_tree().process_frame
	game.free()
	var used: float = float(level["time_limit"]) - _time_left
	print("level %d: stars %d, budget left %d, solved in %.1fs" % [level_id, _stars, left, used])
	var spare: float = _time_left - float(level["stars"]["three_time_left"])
	return _check(_stars == 3 and spare >= HUMAN_MARGIN_SEC, "level %d: 3 stars too hard" % level_id)


func _on_completed(_level_id: int, stars: int, stats: Dictionary) -> void:
	_stars = stars
	_time_left = stats["time_left"]
	_ended = true


func _restore_save() -> void:
	if _save_backup.is_empty():
		DirAccess.remove_absolute(Constants.SAVE_PATH)
	else:
		FileAccess.open(Constants.SAVE_PATH, FileAccess.WRITE).store_string(_save_backup)


func _check(ok: bool, reason: String) -> bool:
	if not ok:
		_restore_save()
		print("TEST FAIL: levels - %s" % reason)
		get_tree().quit(1)
	return ok
