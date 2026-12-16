class_name DailyMission
extends RefCounted
## Date math, seeds, streak and reward rules of the daily mission and the weekly map, and the
## builders of their levels. Must NOT read or write the save (GameState does) or touch the tree.

const KIND_DAILY: String = "daily"
const KIND_WEEKLY: String = "weekly"
const INVALID_INDEX: int = -1
const SECONDS_PER_DAY: int = 86400
const DAYS_PER_WEEK: int = 7
const EPOCH_WEEKDAY_OFFSET: int = 3  # 1970-01-01 was a Thursday; weekday 0 is Monday
const KEY_PARTS: int = 3
const KEY_MIN_YEAR: int = 1970
const KEY_MAX_YEAR: int = 9999
const MONTHS_PER_YEAR: int = 12
const MAX_DAY_OF_MONTH: int = 31


## Days since 1970-01-01 of today's local date.
static func today_index() -> int:
	var now: Dictionary = Time.get_date_dict_from_system()
	return _index_of(int(now["year"]), int(now["month"]), int(now["day"]))


## 0 = Monday ... 6 = Sunday.
static func weekday_of(day: int) -> int:
	return posmod(day + EPOCH_WEEKDAY_OFFSET, DAYS_PER_WEEK)


## Day index of the Monday of that day's week.
static func week_start(day: int) -> int:
	return day - weekday_of(day)


## "YYYY-MM-DD" of a day index (the format stored in the save).
static func date_key(day: int) -> String:
	return Time.get_date_string_from_unix_time(day * SECONDS_PER_DAY)


## Day index of a "YYYY-MM-DD" text, or INVALID_INDEX.
static func index_of_key(key: String) -> int:
	var parts: PackedStringArray = key.split("-")
	if parts.size() != KEY_PARTS:
		return INVALID_INDEX
	for part in parts:
		if not part.is_valid_int():
			return INVALID_INDEX
	var year: int = int(parts[0])
	var month: int = int(parts[1])
	var day: int = int(parts[2])
	if year < KEY_MIN_YEAR or year > KEY_MAX_YEAR:
		return INVALID_INDEX
	if month < 1 or month > MONTHS_PER_YEAR or day < 1 or day > MAX_DAY_OF_MONTH:
		return INVALID_INDEX
	return _index_of(year, month, day)


## The streak the player has right now: it ends when a whole day is missed.
static func current_streak(daily: Dictionary, today: int) -> int:
	var last: int = index_of_key(str(daily.get("last_date", "")))
	if last == today or last == today - 1:
		return int(daily.get("streak", 0))
	return 0


## The streak after finishing the daily mission of day `key`.
static func next_streak(daily: Dictionary, key: int) -> int:
	var last: int = index_of_key(str(daily.get("last_date", "")))
	var streak: int = int(daily.get("streak", 0))
	if last == key:
		return streak
	if last == key - 1:
		return mini(streak + 1, Constants.DAILY_STREAK_MAX)
	return 1


## True when the daily mission of day `key` (or the weekly map of the week starting on `key`) is done.
static func is_done(daily: Dictionary, kind: String, key: int) -> bool:
	var field: String = "last_date" if kind == KIND_DAILY else "weekly_week"
	return index_of_key(str(daily.get(field, ""))) == key


static func reward(kind: String, streak: int, stars: int) -> int:
	if kind == KIND_WEEKLY:
		return Constants.WEEKLY_REWARD_BASE + stars * Constants.WEEKLY_REWARD_PER_STAR
	var bonus_days: int = clampi(streak, 1, Constants.DAILY_STREAK_CAP) - 1
	return Constants.DAILY_REWARD_BASE + bonus_days * Constants.DAILY_STREAK_STEP + stars * Constants.COINS_PER_STAR


## A complete, safe `daily` save entry from any loaded value.
static func sanitize(raw: Variant) -> Dictionary:
	var source: Dictionary = raw if raw is Dictionary else {}
	var streak: Variant = source.get("streak")
	return {
		"last_date": _clean_key(source.get("last_date")),
		"streak": clampi(int(streak) if streak is int or streak is float else 0, 0, Constants.DAILY_STREAK_MAX),
		"weekly_week": _clean_key(source.get("weekly_week")),
	}


## The level of day `day`: the same for everyone, harder later in the week.
static func daily_level(day: int) -> Dictionary:
	var difficulty: int = Constants.DAILY_DIFFICULTY[weekday_of(day)]
	var seed_value: int = day * Constants.DAILY_SEED_MULT + Constants.DAILY_SEED_SALT
	return _tag(LevelGenerator.generate(seed_value, difficulty), Constants.DAILY_LEVEL_ID, KIND_DAILY, day)


## The map of the week that contains `day`.
static func weekly_level(day: int) -> Dictionary:
	var start: int = week_start(day)
	var seed_value: int = start * Constants.WEEKLY_SEED_MULT + Constants.WEEKLY_SEED_SALT
	var level: Dictionary = LevelGenerator.generate(seed_value, Constants.WEEKLY_DIFFICULTY)
	return _tag(level, Constants.WEEKLY_LEVEL_ID, KIND_WEEKLY, start)


static func _tag(level: Dictionary, id: int, kind: String, key: int) -> Dictionary:
	if not level.is_empty():
		level["id"] = id
		level["name_key"] = kind.to_upper()
		level["special"] = {"kind": kind, "key": key}
	return level


static func _clean_key(raw: Variant) -> String:
	return raw if raw is String and index_of_key(raw) != INVALID_INDEX else ""


static func _index_of(year: int, month: int, day: int) -> int:
	var unix: int = Time.get_unix_time_from_datetime_dict(
		{"year": year, "month": month, "day": day, "hour": 0, "minute": 0, "second": 0}
	)
	return floori(float(unix) / float(SECONDS_PER_DAY))
