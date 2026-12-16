extends Control
## Main menu: title, totals, Play / Settings / Quit. Must NOT hold progress rules.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.MENU_SEPARATION)
	center.add_child(column)
	column.add_child(UiFactory.label(Constants.GAME_NAME, Constants.FONT_SIZE_TITLE))
	var totals: String = "%d coins    %d stars" % [GameState.coins, GameState.total_stars]
	column.add_child(UiFactory.label(totals, Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD))
	column.add_child(UiFactory.scene_button("Play", Constants.SCENE_LEVEL_SELECT))
	column.add_child(UiFactory.scene_button("Settings", Constants.SCENE_SETTINGS))
	column.add_child(UiFactory.menu_button("Quit", func() -> void: get_tree().quit()))
