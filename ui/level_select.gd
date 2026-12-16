extends Control
## Level select: grid of level circles with stars and locks. Must NOT decide unlock rules
## (asks GameState) and must NOT run levels.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, Constants.HUD_MARGIN)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.UI_PADDING)
	margin.add_child(column)
	column.add_child(UiFactory.label(Loc.t("LEVELS_TITLE"), Constants.MENU_TITLE_FONT_SIZE))
	column.add_child(
		UiFactory.label(Loc.fmt("STARS_COUNT", [GameState.total_stars]), Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD)
	)
	column.add_child(_build_grid())
	column.add_child(UiFactory.scene_button(Loc.t("BACK"), Constants.SCENE_MAIN_MENU))


func _build_grid() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var grid := GridContainer.new()
	grid.columns = Constants.LEVEL_GRID_COLUMNS
	grid.add_theme_constant_override("h_separation", Constants.LEVEL_GRID_GAP)
	grid.add_theme_constant_override("v_separation", Constants.LEVEL_GRID_GAP)
	center.add_child(grid)
	for level_id in range(1, Constants.LEVEL_COUNT + 1):
		var button := LevelButton.new()
		grid.add_child(button)
		button.setup(
			level_id, GameState.get_level_stars(level_id), GameState.is_level_unlocked(level_id),
			_start_level.bind(level_id)
		)
	return scroll


func _start_level(level_id: int) -> void:
	LevelLoader.requested_path = LevelLoader.level_path(level_id)
	EventBus.scene_change_requested.emit(Constants.SCENE_GAME)
