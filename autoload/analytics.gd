extends Node
## Event logging to a local JSON-lines file, plus day 1 and day 7 return detection.
## Must NOT send data anywhere or collect personal info.

const SETTING_KEY: String = "analytics"  # absent = on
const LOG_PATH: String = "user://analytics.jsonl"
const STATE_PATH: String = "user://analytics_state.json"
const MAX_LOG_BYTES: int = 262144  # the log starts over above this size
const RETURN_DAYS: Array[int] = [1, 7]


func _ready() -> void:
	# Level end and tutorial skip are logged by LevelRunner and Tutorial.
	EventBus.level_started.connect(func(id: int) -> void: log_event("level_started", {"level": id}))
	EventBus.ad_shown.connect(func(p: String) -> void: log_event("ad_shown", {"placement": p}))
	EventBus.ad_reward_granted.connect(func(p: String) -> void: log_event("ad_completed", {"placement": p}))
	EventBus.purchase_completed.connect(func(id: String) -> void: log_event("purchase", {"product": id}))
	_check_return.call_deferred()  # GameState loads after this autoload


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		_check_return()


func log_event(event_name: String, params: Dictionary = {}) -> void:
	if not _enabled():
		return
	var line: String = JSON.stringify({"t": int(Time.get_unix_time_from_system()), "event": event_name, "params": params})
	if OS.is_debug_build():
		print("[analytics] " + line)
	var file: FileAccess = FileAccess.open(LOG_PATH, FileAccess.READ_WRITE)
	if file == null or file.get_length() > MAX_LOG_BYTES:
		file = FileAccess.open(LOG_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.seek_end()
	file.store_line(line)


func _enabled() -> bool:
	return GameState.get_setting(SETTING_KEY) != false


# Logs return_d1 / return_d7 once, on the matching day after the first launch.
func _check_return() -> void:
	if not _enabled():
		return
	var today: int = DailyMission.today_index()
	var state: Dictionary = {"first_day": today, "sent": []}
	if FileAccess.file_exists(STATE_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(STATE_PATH))
		if parsed is Dictionary and parsed.get("sent") is Array and parsed.has("first_day"):
			state = parsed
	var days: int = today - int(state["first_day"])
	var sent: Array = state["sent"]
	if RETURN_DAYS.has(days) and not sent.has("d%d" % days):
		sent.append("d%d" % days)
		log_event("return_d%d" % days)
	var file: FileAccess = FileAccess.open(STATE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(state))
