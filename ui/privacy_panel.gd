class_name PrivacyPanel
extends CanvasLayer
## Full-screen privacy text with the analytics on/off button. Must NOT log or send data.


func _ready() -> void:
	layer = 2
	var shade := ColorRect.new()
	shade.color = Constants.COLOR_BG
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.MENU_SEPARATION)
	center.add_child(column)
	column.add_child(UiFactory.label(Loc.t("SETTING_PRIVACY"), Constants.MENU_TITLE_FONT_SIZE))
	var body: Label = UiFactory.label(Loc.t("PRIVACY_TEXT"), Constants.HUD_GOAL_FONT_SIZE)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = Constants.META_MAP_SIZE.x
	column.add_child(body)
	var toggle: Button = UiFactory.menu_button(_toggle_text(), func() -> void: pass)
	toggle.pressed.connect(func() -> void:
		var on: bool = GameState.get_setting(Analytics.SETTING_KEY) != false
		GameState.set_setting(Analytics.SETTING_KEY, not on)
		toggle.text = _toggle_text()
		EventBus.setting_changed.emit(Analytics.SETTING_KEY, not on)
	)
	column.add_child(toggle)
	column.add_child(UiFactory.menu_button(Loc.t("BACK"), queue_free))


func _toggle_text() -> String:
	var on: bool = GameState.get_setting(Analytics.SETTING_KEY) != false
	return "%s: %s" % [Loc.t("SETTING_ANALYTICS"), Loc.t("SETTING_ON" if on else "SETTING_OFF")]
