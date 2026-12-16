extends Control
## Daily mission and weekly map screen: streak, reward text and the two play buttons.
## Must NOT build levels, hold reward rules (DailyMission does) or touch the save.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.MENU_SEPARATION)
	center.add_child(column)
	var daily: Dictionary = GameState.get_daily()
	var today: int = DailyMission.today_index()
	var week: int = DailyMission.week_start(today)
	column.add_child(UiFactory.label(Loc.t("DAILY_TITLE"), Constants.HUD_FONT_SIZE))
	column.add_child(UiFactory.label(Loc.digits(DailyMission.date_key(today)), Constants.HUD_GOAL_FONT_SIZE))
	var streak: int = DailyMission.current_streak(daily, today)
	column.add_child(
		UiFactory.label(Loc.fmt("DAILY_STREAK", [streak]), Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD)
	)
	column.add_child(UiFactory.label(_status(daily, DailyMission.KIND_DAILY, today), Constants.HUD_GOAL_FONT_SIZE))
	column.add_child(
		UiFactory.menu_button(Loc.t("DAILY_PLAY"), func() -> void: _play(DailyMission.daily_level(today)))
	)
	column.add_child(UiFactory.label(Loc.t("WEEKLY_TITLE"), Constants.HUD_FONT_SIZE))
	column.add_child(UiFactory.label(_status(daily, DailyMission.KIND_WEEKLY, week), Constants.HUD_GOAL_FONT_SIZE))
	column.add_child(
		UiFactory.menu_button(Loc.t("WEEKLY_PLAY"), func() -> void: _play(DailyMission.weekly_level(week)))
	)
	column.add_child(UiFactory.scene_button(Loc.t("BACK"), Constants.SCENE_MAIN_MENU))


func _status(daily: Dictionary, kind: String, key: int) -> String:
	if DailyMission.is_done(daily, kind, key):
		return Loc.t("DAILY_DONE_TODAY" if kind == DailyMission.KIND_DAILY else "DAILY_DONE_WEEK")
	var base: int = 0
	var per_star: int = Constants.WEEKLY_REWARD_PER_STAR
	if kind == DailyMission.KIND_DAILY:
		base = DailyMission.reward(kind, DailyMission.next_streak(daily, key), 0)
		per_star = Constants.COINS_PER_STAR
	else:
		base = DailyMission.reward(kind, 0, 0)
	return Loc.fmt("DAILY_REWARD", [base, per_star])


func _play(level: Dictionary) -> void:
	if level.is_empty():
		return
	LevelLoader.use_generated(level)
	EventBus.scene_change_requested.emit(Constants.SCENE_GAME)
