extends Control
## Basic settings: sound, music and vibration toggles saved through GameState.
## Must NOT apply the settings itself (audio and haptics read them later).

const TOGGLES: Dictionary = {"sfx": "Sound", "music": "Music", "haptics": "Vibration"}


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
	column.add_child(UiFactory.scene_button("Back", Constants.SCENE_MAIN_MENU))


func _add_toggle(parent: Control, key: String, title: String) -> void:
	var button: Button = UiFactory.menu_button(_toggle_text(key, title), func() -> void: pass)
	button.pressed.connect(func() -> void:
		GameState.set_setting(key, not bool(GameState.get_setting(key)))
		button.text = _toggle_text(key, title)
	)
	parent.add_child(button)


func _toggle_text(key: String, title: String) -> String:
	return "%s: %s" % [title, "On" if bool(GameState.get_setting(key)) else "Off"]
