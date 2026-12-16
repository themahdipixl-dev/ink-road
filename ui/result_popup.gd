class_name ResultPopup
extends CanvasLayer
## Win/lose popup: stars, coins, next/retry/menu. Must NOT compute results.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 2
	hide()
	EventBus.level_completed.connect(_on_completed)
	EventBus.level_failed.connect(_on_failed)


func _on_completed(level_id: int, stars: int, stats: Dictionary) -> void:
	var star_row := StarRow.new()
	star_row.setup(stars)
	var coins: Label = UiFactory.label(
		"+%d coins" % int(stats.get("coins", 0)), Constants.HUD_FONT_SIZE, Constants.COLOR_GOLD
	)
	var extra: Array[Control] = [star_row, coins]
	if stats.has("streak"):
		extra.append(
			UiFactory.label(
				"Streak: %d days" % int(stats["streak"]), Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD
			)
		)
	_open("Level complete", Constants.COLOR_INK, extra, level_id + 1)


func _on_failed(_level_id: int, reason: String) -> void:
	var text: String = "Time is up" if reason == "time" else "Out of budget"
	_open(text, Constants.COLOR_ERROR, [], 0)


## `next_level` 0 or past the last level leaves Next disabled (so it does for generated levels).
func _open(title: String, color: Color, extra: Array[Control], next_level: int) -> void:
	var shade := ColorRect.new()
	shade.color = Color(Constants.COLOR_BG, Constants.RESULT_SHADE_ALPHA)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = Constants.RESULT_PANEL_WIDTH
	panel.add_theme_stylebox_override("panel", UiFactory.box())
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.UI_PADDING)
	panel.add_child(column)
	column.add_child(UiFactory.label(title, Constants.HUD_FONT_SIZE, color))
	for control in extra:
		column.add_child(control)
	var go_next := Callable()
	if next_level > 0 and next_level <= Constants.LEVEL_COUNT:
		go_next = _start_level.bind(next_level)
	column.add_child(UiFactory.button("Next", go_next))
	column.add_child(UiFactory.button("Retry", func() -> void: EventBus.restart_requested.emit()))
	var menu_scene: String = Constants.SCENE_DAILY if LevelLoader.is_generated() else Constants.SCENE_LEVEL_SELECT
	column.add_child(
		UiFactory.button("Menu", func() -> void: EventBus.scene_change_requested.emit(menu_scene))
	)
	show()


func _start_level(level_id: int) -> void:
	LevelLoader.requested_path = LevelLoader.level_path(level_id)
	EventBus.scene_change_requested.emit(Constants.SCENE_GAME)
