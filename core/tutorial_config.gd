class_name TutorialConfig
extends RefCounted
## Loads data/tutorial.json once: tuning numbers and the guided steps of the first levels.
## Must NOT run steps, draw, or touch the scene.

const PATH: String = "res://data/tutorial.json"

## Set by the Settings replay button: show the tutorial even on levels already completed.
## Cleared when the tutorial is skipped or its last level is completed.
static var replay: bool = false

static var _cache: Dictionary = {}


## Steps of one level (each: text, optional hand, advance, optional seconds); empty if none.
static func steps_for(level_id: int) -> Array:
	var raw: Variant = _section("levels").get(str(level_id), [])
	return (raw as Array) if raw is Array else []


## The highest level id that has tutorial steps (0 if none).
static func last_level() -> int:
	var last: int = 0
	for key: Variant in _section("levels"):
		if str(key).is_valid_int():
			last = maxi(last, int(str(key)))
	return last


static func tuning(key: String) -> float:
	return float(_section("tuning").get(key, 0.0))


static func _section(key: String) -> Dictionary:
	if _cache.is_empty():
		_load()
	return _cache.get(key, {}) as Dictionary


static func _load() -> void:
	var file: FileAccess = FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		push_error("TutorialConfig: cannot open %s" % PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_cache = parsed
	else:
		push_error("TutorialConfig: %s is not a JSON object" % PATH)
