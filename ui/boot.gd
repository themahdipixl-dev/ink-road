extends Control
## Boot screen: white background and the game title, then opens the main menu.
## Must NOT hold game logic.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_add_background()
	_add_title()
	get_tree().create_timer(Constants.BOOT_DELAY_SEC).timeout.connect(
		func() -> void: EventBus.scene_change_requested.emit(Constants.SCENE_MAIN_MENU)
	)


func _add_background() -> void:
	var background := ColorRect.new()
	background.color = Constants.COLOR_BG
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _add_title() -> void:
	var title := Label.new()
	title.text = Constants.GAME_NAME
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Constants.COLOR_INK)
	title.add_theme_font_size_override("font_size", Constants.FONT_SIZE_TITLE)
	add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
