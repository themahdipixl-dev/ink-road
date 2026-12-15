extends Node
## Reads and writes the versioned JSON save. Must NOT contain game rules.


## Defaults for every key, overridden by what is stored on disk.
func load_data(path: String = Constants.SAVE_PATH) -> Dictionary:
	var data: Dictionary = default_data()
	if not FileAccess.file_exists(path):
		return data
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		push_warning("Save file is unreadable, using defaults: %s" % path)
		return data
	_merge(data, json.data as Dictionary)
	data["version"] = Constants.SAVE_VERSION
	return data


## Writes to a temp file first so a killed app cannot leave a half-written save.
func save_data(data: Dictionary, path: String = Constants.SAVE_PATH) -> bool:
	var temp_path: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_warning("Cannot open save file: %s" % error_string(FileAccess.get_open_error()))
		return false
	var stored: bool = file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if not stored:
		return false
	return DirAccess.rename_absolute(temp_path, path) == OK


func default_data() -> Dictionary:
	return {
		"version": Constants.SAVE_VERSION,
		"coins": 0,
		"total_stars": 0,
		"level_stars": {},
		"owned_posts": [],
		"upgrades": {"speed": 0, "capacity": 0, "road_discount": 0},
		"last_seen_unix": 0,
		"settings": {"language": "fa", "sfx": true, "music": true, "haptics": true},
		"ads_removed": false,
		"daily": {"last_date": "", "streak": 0},
		"analytics_id": "",
	}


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
