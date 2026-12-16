extends Control
## Settings: sound, music and vibration toggles, language, digit style, tutorial replay, privacy,
## contact and a debug-only progress reset. Saves through GameState and announces a change with
## `setting_changed`. Must NOT apply the settings itself (AudioService, Haptics and Loc read them).

const TOGGLES: Dictionary = {"sfx": "SETTING_SFX", "music": "SETTING_MUSIC", "haptics": "SETTING_HAPTICS"}

var _reset_armed: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.SETTINGS_SEPARATION)
	center.add_child(column)
	column.add_child(UiFactory.label(Loc.t("SETTINGS_TITLE"), Constants.MENU_TITLE_FONT_SIZE))
	for key: String in TOGGLES:
		_add_toggle(column, key, TOGGLES[key] as String)
	_add_language(column)
	_add_digits(column)
	column.add_child(UiFactory.menu_button(Loc.t("SETTING_REPLAY_TUTORIAL"), _on_replay_tutorial_pressed))
	column.add_child(UiFactory.menu_button(Loc.t("SETTING_PRIVACY"), func() -> void: add_child(PrivacyPanel.new())))
	_add_contact(column)
	if OS.is_debug_build():
		_add_reset(column)
	column.add_child(UiFactory.scene_button(Loc.t("BACK"), Constants.SCENE_MAIN_MENU))
	for child in column.get_children():
		if child is Button:
			(child as Button).custom_minimum_size.y = Constants.SETTINGS_BUTTON_HEIGHT


func _add_toggle(parent: Control, key: String, title_key: String) -> void:
	var button: Button = UiFactory.menu_button(_toggle_text(key, title_key), func() -> void: pass)
	button.pressed.connect(func() -> void:
		GameState.set_setting(key, not bool(GameState.get_setting(key)))
		button.text = _toggle_text(key, title_key)
		EventBus.setting_changed.emit(key, GameState.get_setting(key))
	)
	parent.add_child(button)


func _toggle_text(key: String, title_key: String) -> String:
	return "%s: %s" % [Loc.t(title_key), Loc.t("SETTING_ON" if bool(GameState.get_setting(key)) else "SETTING_OFF")]


# Shows the current language in its own name; a press switches to the next one and rebuilds this screen.
func _add_language(parent: Control) -> void:
	var name: String = str(Constants.LOC_LANGUAGE_NAMES.get(Loc.language(), ""))
	parent.add_child(UiFactory.menu_button("%s: %s" % [Loc.t("SETTING_LANGUAGE"), name], _on_language_pressed))


func _on_language_pressed() -> void:
	var languages: Array[String] = Constants.LOC_LANGUAGES
	var next: String = languages[(languages.find(Loc.language()) + 1) % languages.size()]
	GameState.set_setting(Constants.LOC_SETTING_LANGUAGE, next)
	Loc.apply_language(next)
	EventBus.language_changed.emit(next)
	EventBus.setting_changed.emit(Constants.LOC_SETTING_LANGUAGE, next)
	get_tree().reload_current_scene()


# The button text is a sample number in the current digit style.
func _add_digits(parent: Control) -> void:
	var button: Button = UiFactory.menu_button(_digits_text(), func() -> void: pass)
	button.pressed.connect(func() -> void:
		var mode: String = Constants.LOC_DIGITS_EN if Loc.uses_persian_digits() else Constants.LOC_DIGITS_FA
		GameState.set_setting(Constants.LOC_SETTING_DIGITS, mode)
		button.text = _digits_text()
		EventBus.setting_changed.emit(Constants.LOC_SETTING_DIGITS, mode)
	)
	parent.add_child(button)


func _digits_text() -> String:
	return "%s: %s" % [Loc.t("SETTING_DIGITS"), Loc.digits("123")]


# Opens the mail app; says so on the button while no address is set.
func _add_contact(parent: Control) -> void:
	var button: Button = UiFactory.menu_button(Loc.t("SETTING_CONTACT"), func() -> void: pass)
	button.pressed.connect(func() -> void:
		if Constants.CONTACT_EMAIL.is_empty():
			button.text = Loc.t("SETTING_CONTACT_NONE")
		else:
			OS.shell_open("mailto:" + Constants.CONTACT_EMAIL)
	)
	parent.add_child(button)


# Turns the tutorial back on and opens the first level, where it starts again.
func _on_replay_tutorial_pressed() -> void:
	GameState.set_setting(Tutorial.SETTING_KEY, true)
	TutorialConfig.replay = true
	LevelLoader.requested_path = LevelLoader.level_path(Constants.START_LEVEL)
	EventBus.scene_change_requested.emit(Constants.SCENE_GAME)


# Two taps: the first arms the button, the second erases coins and stars.
func _add_reset(parent: Control) -> void:
	var button: Button = UiFactory.menu_button(Loc.t("SETTING_RESET"), func() -> void: pass)
	button.pressed.connect(_on_reset_pressed.bind(button))
	parent.add_child(button)


func _on_reset_pressed(button: Button) -> void:
	if not _reset_armed:
		_reset_armed = true
		button.text = Loc.t("SETTING_RESET_CONFIRM")
		return
	_reset_armed = false
	GameState.reset_progress()
	button.text = Loc.t("SETTING_RESET_DONE")
