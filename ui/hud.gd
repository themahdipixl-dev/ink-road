class_name Hud
extends CanvasLayer
## In-level HUD: budget, time, goals, pause and restart. Must NOT hold game rules.

var _budget: Label = UiFactory.label("", Constants.HUD_FONT_SIZE, Constants.COLOR_GOLD)
var _time: Label = UiFactory.label("", Constants.HUD_FONT_SIZE)
var _goal_row: HBoxContainer = HBoxContainer.new()
var _goals: Dictionary = {}  # good -> GoalItem
var _pause_button: Button
var _paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(
		Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE, Constants.HUD_MARGIN
	)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(top)
	for node: Label in [_budget, _time]:
		node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(node)
	_pause_button = UiFactory.button("II", _toggle_pause)
	top.add_child(_pause_button)
	top.add_child(UiFactory.button("↻", func() -> void: EventBus.restart_requested.emit()))
	_goal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_goal_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_goal_row)
	EventBus.budget_changed.connect(func(left: int) -> void: _budget.text = Loc.num(left))
	EventBus.level_time_changed.connect(_on_time_changed)
	EventBus.goal_progress.connect(_on_goal_progress)
	EventBus.level_completed.connect(func(_id: int, _stars: int, _stats: Dictionary) -> void: hide())
	EventBus.level_failed.connect(func(_id: int, _reason: String) -> void: hide())


func _toggle_pause() -> void:
	_paused = not _paused
	_pause_button.text = "▶" if _paused else "II"
	EventBus.pause_requested.emit(_paused)


func _on_time_changed(seconds_left: int) -> void:
	_time.text = Loc.digits("%d:%02d" % [floori(seconds_left / 60.0), seconds_left % 60])
	var is_low: bool = seconds_left <= Constants.HUD_LOW_TIME_SEC
	_time.add_theme_color_override("font_color", Constants.COLOR_ERROR if is_low else Constants.COLOR_INK)


func _on_goal_progress(good: String, current: int, target: int) -> void:
	if not _goals.has(good):
		var item := GoalItem.new()
		_goal_row.add_child(item)
		item.setup(good)
		_goals[good] = item
	(_goals[good] as GoalItem).set_progress(current, target)
