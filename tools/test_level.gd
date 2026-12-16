extends Node
## Headless test of the real game scene: win with stars, time loss and budget loss.
## Must NOT be used by the game. Overwrites nothing: restores the save file afterwards.

var _result: String = ""
var _save_backup: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_save_backup = FileAccess.get_file_as_string(Constants.SAVE_PATH)
	EventBus.level_completed.connect(
		func(_id: int, stars: int, stats: Dictionary) -> void: _result = "win %d %d" % [stars, stats["coins"]]
	)
	EventBus.level_failed.connect(func(_id: int, reason: String) -> void: _result = reason)
	_check(LevelRunner.count_stars(79, 100.0, 80, 40.0) == 1, "one star")
	_check(LevelRunner.count_stars(80, 39.0, 80, 40.0) == 2, "two stars")
	_check(LevelRunner.count_stars(80, 40.0, 80, 40.0) == 3, "three stars")

	LevelLoader.requested_path = "res://data/levels/test_map.json"
	var game: Node = await _new_game()
	var roads: RoadBuilder = _find(game, "RoadBuilder")
	for pair in [["silk_src", "hub"], ["hub", "town_a"], ["carpet_src", "town_b"],
			["saffron_src", "town_b"], ["carpet_src", "hub"]]:
		_check(roads.try_build(pair[0], pair[1]), "build %s-%s" % pair)
	var started: int = Time.get_ticks_msec()
	while _result.is_empty() and Time.get_ticks_msec() - started < 60000:
		await get_tree().process_frame
	_check(_result == "win 3 50", "expected a 3 star win, got '%s'" % _result)
	_check(get_tree().paused, "game pauses at the end")

	game = await _new_game(game)
	(_find(game, "LevelRunner") as LevelRunner).time_left = 0.01
	await _wait_result()
	_check(_result == "time", "time loss")

	game = await _new_game(game)
	roads = _find(game, "RoadBuilder")
	roads.budget = 0
	EventBus.budget_changed.emit(0)
	await _wait_result()
	_check(_result == "budget", "budget loss")

	_restore_save()
	print("TEST PASS: level")
	get_tree().quit(0)


func _new_game(old: Node = null) -> Node:
	if old != null:
		old.free()
	get_tree().paused = false
	_result = ""
	var game: Node = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game)
	await get_tree().process_frame
	return game


func _wait_result() -> void:
	var started: int = Time.get_ticks_msec()
	while _result.is_empty() and Time.get_ticks_msec() - started < 5000:
		await get_tree().process_frame


func _find(game: Node, class_id: String) -> Node:
	for child in game.get_children():
		var script: Script = child.get_script()
		if script != null and script.get_global_name() == class_id:
			return child
	return null


func _restore_save() -> void:
	if _save_backup.is_empty():
		DirAccess.remove_absolute(Constants.SAVE_PATH)
	else:
		FileAccess.open(Constants.SAVE_PATH, FileAccess.WRITE).store_string(_save_backup)


func _check(ok: bool, reason: String) -> void:
	if not ok:
		_restore_save()
		print("TEST FAIL: level - %s" % reason)
		get_tree().quit(1)
