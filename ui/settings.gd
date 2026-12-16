extends Control
## Basic settings: sound, music and vibration toggles saved through GameState, a tutorial
## replay button, plus a debug-only progress reset. Announces a change with `setting_changed`.
## Must NOT apply the settings itself (AudioService and Haptics read them).

const TOGGLES: Dictionary = {"sfx": "Sound", "music": "Music", "haptics": "Vibration"}

var _reset_armed: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.MENU_SEPARATION)
	center.add_child(column)
	column.add_child(UiFactory.label("Settings", Constants.MENU_TITLE_FONT_SIZE))
	for key: String in TOGGLES:
		_add_toggle(column, key, TOGGLES[key] as String)
	column.add_child(UiFactory.menu_button("Replay tutorial", _on_replay_tutorial_pressed))
	if OS.is_debug_build():
		_add_reset(column)
	column.add_child(UiFactory.scene_button("Back", Constants.SCENE_MAIN_MENU))


func _add_toggle(parent: Control, key: String, title: String) -> void:
	var button: Button = UiFactory.menu_button(_toggle_text(key, title), func() -> void: pass)
	button.pressed.connect(func() -> void:
		GameState.set_setting(key, not bool(GameState.get_setting(key)))
		button.text = _toggle_text(key, title)
		EventBus.setting_changed.emit(key, GameState.get_setting(key))
	)
	parent.add_child(button)


func _toggle_text(key: String, title: String) -> String:
	return "%s: %s" % [title, "On" if bool(GameState.get_setting(key)) else "Off"]


# Turns the tutorial back on and opens the first level, where it starts again.
func _on_replay_tutorial_pressed() -> void:
	GameState.set_setting(Tutorial.SETTING_KEY, true)
	TutorialConfig.replay = true
	LevelLoader.requested_path = LevelLoader.level_path(Constants.START_LEVEL)
	EventBus.scene_change_requested.emit(Constants.SCENE_GAME)


# Two taps: the first arms the button, the second erases coins and stars.
func _add_reset(parent: Control) -> void:
	var button: Button = UiFactory.menu_button("Reset progress (debug)", func() -> void: pass)
	button.pressed.connect(_on_reset_pressed.bind(button))
	parent.add_child(button)


func _on_reset_pressed(button: Button) -> void:
	if not _reset_armed:
		_reset_armed = true
		button.text = "Tap again to erase"
		return
	_reset_armed = false
	GameState.reset_progress()
	button.text = "Progress erased"
