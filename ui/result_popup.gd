class_name ResultPopup
extends CanvasLayer
## Win/lose popup: stars, coins, next/retry/menu. Must NOT compute results.
## Next and menu stay disabled until the scene flow exists (stage 8).


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 2
	hide()
	EventBus.level_completed.connect(_on_completed)
	EventBus.level_failed.connect(_on_failed)


func _on_completed(_level_id: int, stars: int, stats: Dictionary) -> void:
	var star_row := StarRow.new()
	star_row.setup(stars)
	var coins: Label = UiFactory.label(
		"+%d coins" % int(stats.get("coins", 0)), Constants.HUD_FONT_SIZE, Constants.COLOR_GOLD
	)
	_open("Level complete", Constants.COLOR_INK, [star_row, coins])


func _on_failed(_level_id: int, reason: String) -> void:
	var text: String = "Time is up" if reason == "time" else "Out of budget"
	_open(text, Constants.COLOR_ERROR, [])


func _open(title: String, color: Color, extra: Array[Control]) -> void:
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
	column.add_child(UiFactory.button("Next", Callable()))
	column.add_child(UiFactory.button("Retry", func() -> void: EventBus.restart_requested.emit()))
	column.add_child(UiFactory.button("Menu", Callable()))
	show()
