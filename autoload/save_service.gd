extends Node
## Reads and writes the versioned JSON save with a backup copy. Must NOT contain game rules.


## Always returns a complete, migrated and sanitized save. A corrupt main file falls back to
## the backup, then to defaults; it never crashes.
func load_data(path: String = Constants.SAVE_PATH) -> Dictionary:
	var stored: Dictionary = _read_valid(path)
	if stored.is_empty() and FileAccess.file_exists(path):
		push_warning("Save file is corrupt, trying the backup: %s" % path)
		DirAccess.copy_absolute(path, path + Constants.SAVE_CORRUPT_SUFFIX)
		stored = _read_valid(path + Constants.SAVE_BACKUP_SUFFIX)
	var data: Dictionary = default_data()
	if stored.is_empty():
		return data
	_merge(data, SaveMigration.migrate(stored))
	return SaveMigration.sanitize(data)


## Writes to a temp file first so a killed app cannot leave a half-written save. The previous
## valid save is copied to the backup before it is replaced.
func save_data(data: Dictionary, path: String = Constants.SAVE_PATH) -> bool:
	var temp_path: String = path + Constants.SAVE_TEMP_SUFFIX
	var file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_warning("Cannot open save file: %s" % error_string(FileAccess.get_open_error()))
		return false
	var stored: bool = file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if not stored:
		return false
	if not _read_valid(path).is_empty():
		DirAccess.copy_absolute(path, path + Constants.SAVE_BACKUP_SUFFIX)
	return DirAccess.rename_absolute(temp_path, path) == OK


## Removes the save and every side file (backup, temp, corrupt copy).
func delete_files(path: String = Constants.SAVE_PATH) -> void:
	for suffix: String in ["", Constants.SAVE_BACKUP_SUFFIX, Constants.SAVE_TEMP_SUFFIX, Constants.SAVE_CORRUPT_SUFFIX]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)


func default_data() -> Dictionary:
	return {
		"version": Constants.SAVE_VERSION,
		"coins": 0,
		"total_stars": 0,
		"level_stars": {},
		"owned_posts": [],
		"upgrades": {"speed": 0, "capacity": 0, "road_discount": 0},
		"last_seen_unix": 0,
		"pending_income": 0,
		"settings": {"language": "fa", "sfx": true, "music": true, "haptics": true, "tutorial": true},
		"ads_removed": false,
		"daily": {"last_date": "", "streak": 0, "weekly_week": ""},
		"analytics_id": "",
	}


# Empty when the file is missing, unparsable or not a JSON object.
func _read_valid(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {}
	return json.data as Dictionary


# Keeps the default when the stored type is wrong. JSON numbers arrive as float.
func _merge(target: Dictionary, source: Dictionary) -> void:
	for key: String in source:
		var value: Variant = source[key]
		if not target.has(key):
			target[key] = value
			continue
		var current: Variant = target[key]
		if current is Dictionary and value is Dictionary:
			_merge(current as Dictionary, value as Dictionary)
		elif current is int and value is float:
			target[key] = int(value)
		elif typeof(current) == typeof(value):
			target[key] = value
