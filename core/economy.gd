class_name Economy
extends RefCounted
## Reads data/economy.json, the one place for economy numbers. Must NOT hold player progress.

const PATH: String = "res://data/economy.json"

static var _data: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary:
			_data = parsed
		else:
			push_error("Bad data file: %s" % PATH)
	return _data


## One number from the "rewards" section.
static func reward(key: String) -> int:
	return int((data().get("rewards", {}) as Dictionary).get(key, 0))
