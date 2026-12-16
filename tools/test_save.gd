extends Node
## Headless test of save robustness (backup, corruption, migration, sanitizing) and coin
## rewards. Uses a temp file only: the real save is not touched. Must NOT be used by the game.

const TEST_PATH: String = "user://test_save_tmp.json"

var _failure: String = ""


func _ready() -> void:
	_test_roundtrip()
	_test_backup_recovery()
	_test_both_corrupt()
	_test_bad_shapes()
	_test_migration()
	_test_rewards()
	SaveService.delete_files(TEST_PATH)
	if _failure.is_empty():
		print("TEST PASS: save")
		get_tree().quit(0)
	else:
		print("TEST FAIL: save - %s" % _failure)
		get_tree().quit(1)


func _test_roundtrip() -> void:
	SaveService.delete_files(TEST_PATH)
	var data: Dictionary = SaveService.default_data()
	data["coins"] = 10
	(data["level_stars"] as Dictionary)["1"] = 3
	_check(SaveService.save_data(data, TEST_PATH), "save writes")
	var loaded: Dictionary = SaveService.load_data(TEST_PATH)
	_check(loaded["coins"] == 10, "coins roundtrip")
	_check((loaded["level_stars"] as Dictionary).get("1") == 3, "stars roundtrip")
	_check(loaded["total_stars"] == 3, "total stars recomputed")


func _test_backup_recovery() -> void:
	SaveService.delete_files(TEST_PATH)
	var data: Dictionary = SaveService.default_data()
	data["coins"] = 10
	SaveService.save_data(data, TEST_PATH)
	data["coins"] = 20
	SaveService.save_data(data, TEST_PATH)
	_write_raw(TEST_PATH, "{broken")
	var loaded: Dictionary = SaveService.load_data(TEST_PATH)
	_check(loaded["coins"] == 10, "backup restores the last good save")
	_check(FileAccess.file_exists(TEST_PATH + Constants.SAVE_CORRUPT_SUFFIX), "corrupt file kept aside")


func _test_both_corrupt() -> void:
	SaveService.delete_files(TEST_PATH)
	_write_raw(TEST_PATH, "{broken")
	_write_raw(TEST_PATH + Constants.SAVE_BACKUP_SUFFIX, "also broken")
	var loaded: Dictionary = SaveService.load_data(TEST_PATH)
	_check(loaded["coins"] == 0, "defaults when main and backup are corrupt")
	_check(loaded["version"] == Constants.SAVE_VERSION, "defaults carry the version")


func _test_bad_shapes() -> void:
	SaveService.delete_files(TEST_PATH)
	_write_raw(
		TEST_PATH,
		'{"version":1,"coins":"abc","level_stars":{"1":{},"2":9,"x":2,"3":2},"settings":5}'
	)
	var loaded: Dictionary = SaveService.load_data(TEST_PATH)
	var stars: Dictionary = loaded["level_stars"] as Dictionary
	_check(loaded["coins"] == 0, "text coins fall back to 0")
	_check(stars.size() == 2 and stars.get("2") == 3 and stars.get("3") == 2, "bad star entries cleaned")
	_check((loaded["settings"] as Dictionary).get("sfx") == true, "bad settings fall back")
	_write_raw(TEST_PATH, '{"coins":-50}')
	_check(SaveService.load_data(TEST_PATH)["coins"] == 0, "negative coins clamp to 0")


func _test_migration() -> void:
	SaveService.delete_files(TEST_PATH)
	_write_raw(TEST_PATH, '{"coins":42}')
	var loaded: Dictionary = SaveService.load_data(TEST_PATH)
	_check(loaded["coins"] == 42, "unversioned save keeps coins")
	_check(loaded["version"] == Constants.SAVE_VERSION, "unversioned save is upgraded")
	_write_raw(TEST_PATH, '{"version":99,"coins":5}')
	loaded = SaveService.load_data(TEST_PATH)
	_check(loaded["coins"] == 5 and loaded["version"] == 99, "newer save loads as is")


func _test_rewards() -> void:
	_check(RewardCalc.level_reward(0, 3) == 50, "first 3 star win pays 50")
	_check(RewardCalc.level_reward(0, 1) == 30, "first 1 star win pays 30")
	_check(RewardCalc.level_reward(1, 3) == 20, "two new stars pay 20")
	_check(RewardCalc.level_reward(3, 3) == Constants.COINS_REPLAY, "replay pays the flat reward")
	_check(RewardCalc.level_reward(2, 1) == Constants.COINS_REPLAY, "worse replay pays the flat reward")
	_check(RewardCalc.level_reward(0, 0) == 0, "no stars pay nothing")


func _write_raw(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _check(ok: bool, reason: String) -> void:
	if not ok and _failure.is_empty():
		_failure = reason
