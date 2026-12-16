class_name SaveMigration
extends RefCounted
## Brings a loaded save dictionary to the current version and makes it safe to use.
## Must NOT read or write files.


## Runs every upgrade step from the stored version to `Constants.SAVE_VERSION`.
## A missing version counts as 0. A newer version is kept as is (best effort).
static func migrate(data: Dictionary) -> Dictionary:
	var result: Dictionary = data.duplicate(true)
	var version: int = _to_int(result.get("version"), 0)
	if version > Constants.SAVE_VERSION:
		push_warning("Save version %d is newer than this game (%d)" % [version, Constants.SAVE_VERSION])
		return result
	while version < Constants.SAVE_VERSION:
		_upgrade_step(result, version)
		version += 1
		result["version"] = version
	return result


## Fixes values whose shape is valid JSON but wrong for the game. Call after merging defaults.
static func sanitize(data: Dictionary) -> Dictionary:
	data["coins"] = clampi(_to_int(data.get("coins"), 0), 0, Constants.SAVE_MAX_COINS)
	var level_stars: Dictionary = _clean_level_stars(data.get("level_stars"))
	data["level_stars"] = level_stars
	var total: int = 0
	for stars: Variant in level_stars.values():
		total += int(stars)
	data["total_stars"] = total
	data["pending_income"] = clampi(_to_int(data.get("pending_income"), 0), 0, Constants.SAVE_MAX_COINS)
	data["last_seen_unix"] = maxi(_to_int(data.get("last_seen_unix"), 0), 0)
	data["owned_posts"] = _clean_posts(data.get("owned_posts"))
	data["upgrades"] = _clean_upgrades(data.get("upgrades"))
	data["daily"] = DailyMission.sanitize(data.get("daily"))
	return data


# Add one case per version bump: `from_version` is the version `data` has now.
static func _upgrade_step(_data: Dictionary, from_version: int) -> void:
	match from_version:
		0:
			pass  # Version 0 had no version key; the defaults merge adds every new key.
		1:
			pass  # Version 2 added pending_income; the defaults merge covers it.
		2:
			pass  # Version 3 added daily.weekly_week; the defaults merge and sanitize cover it.
		_:
			push_error("No save migration from version %d" % from_version)


static func _clean_level_stars(raw: Variant) -> Dictionary:
	var clean: Dictionary = {}
	if not raw is Dictionary:
		return clean
	var source: Dictionary = raw as Dictionary
	for key: Variant in source:
		var stars: int = clampi(_to_int(source[key], 0), 0, Constants.MAX_LEVEL_STARS)
		if str(key).is_valid_int() and stars > 0:
			clean[str(key)] = stars
	return clean


static func _clean_posts(raw: Variant) -> Array:
	var clean: Array = []
	if raw is Array:
		for post_id: Variant in raw:
			if not MetaCatalog.post(str(post_id)).is_empty() and not clean.has(str(post_id)):
				clean.append(str(post_id))
	return clean


static func _clean_upgrades(raw: Variant) -> Dictionary:
	var source: Dictionary = raw if raw is Dictionary else {}
	var clean: Dictionary = {}
	for entry: Dictionary in MetaCatalog.upgrades():
		var key: String = entry["key"]
		clean[key] = clampi(_to_int(source.get(key), 0), 0, int(entry["max_level"]))
	return clean


static func _to_int(value: Variant, fallback: int) -> int:
	if value is int or value is float:
		return int(value)
	return fallback
