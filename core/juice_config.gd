class_name JuiceConfig
extends RefCounted
## Loads data/juice.json once and hands out its sections (audio, fx, haptics).
## Must NOT play sounds, spawn effects or hold anything but the cache.

const PATH: String = "res://data/juice.json"

static var _cache: Dictionary = {}


static func section(key: String) -> Dictionary:
	if _cache.is_empty():
		_load()
	return _cache.get(key, {}) as Dictionary


static func _load() -> void:
	var file: FileAccess = FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		push_error("JuiceConfig: cannot open %s" % PATH)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_cache = parsed
	else:
		push_error("JuiceConfig: %s is not a JSON object" % PATH)
