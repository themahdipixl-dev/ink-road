class_name TutorialBanner
extends CanvasLayer
## Shows the current tutorial text under the HUD and a Skip button at the bottom.
## Texts arrive as translation keys through `EventBus.tutorial_text_changed` (empty hides it);
## Skip emits `EventBus.tutorial_skipped`. Must NOT decide steps and must NOT block map touches.

var _panel: PanelContainer
var _label: Label
var _skip: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = int(TutorialConfig.tuning("layer"))
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, Constants.HUD_MARGIN)
	margin.add_theme_constant_override("margin_top", int(Constants.HUD_HEIGHT))
	add_child(margin)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(column)
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override("panel", UiFactory.box())
	column.add_child(_panel)
	_label = UiFactory.label("", int(TutorialConfig.tuning("font_size")))
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel.add_child(_label)
	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(spacer)
	_skip = UiFactory.button(Loc.t("TUTORIAL_SKIP"), func() -> void: EventBus.tutorial_skipped.emit())
	_skip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(_skip)
	_set_shown(false)
	EventBus.tutorial_text_changed.connect(_on_text_changed)
	EventBus.level_completed.connect(func(_id: int, _stars: int, _stats: Dictionary) -> void: _set_shown(false))
	EventBus.level_failed.connect(func(_id: int, _reason: String) -> void: _set_shown(false))


func _on_text_changed(text_key: String) -> void:
	_label.text = "" if text_key.is_empty() else Loc.t(text_key)
	_set_shown(not text_key.is_empty())


func _set_shown(shown: bool) -> void:
	_panel.visible = shown
	_skip.visible = shown
