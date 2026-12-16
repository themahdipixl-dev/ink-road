extends Control
## Main menu: title, totals, navigation and the offline income popup. Must NOT hold progress rules.

var _totals: Label
var _popup: OfflinePopup


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.MENU_SEPARATION)
	center.add_child(column)
	column.add_child(UiFactory.label(Constants.GAME_NAME, Constants.FONT_SIZE_TITLE))
	_totals = UiFactory.label("", Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD)
	column.add_child(_totals)
	column.add_child(UiFactory.scene_button(Loc.t("MENU_PLAY"), Constants.SCENE_LEVEL_SELECT))
	column.add_child(UiFactory.scene_button(Loc.t("MENU_DAILY"), Constants.SCENE_DAILY))
	column.add_child(UiFactory.scene_button(Loc.t("MENU_POSTS"), Constants.SCENE_META_MAP))
	column.add_child(UiFactory.scene_button(Loc.t("MENU_UPGRADES"), Constants.SCENE_UPGRADES))
	column.add_child(UiFactory.scene_button(Loc.t("MENU_SETTINGS"), Constants.SCENE_SETTINGS))
	column.add_child(UiFactory.menu_button(Loc.t("MENU_QUIT"), func() -> void: get_tree().quit()))
	EventBus.coins_changed.connect(_update_totals)
	EventBus.offline_income_ready.connect(_show_income)
	_update_totals(GameState.coins)
	_show_income(GameState.get_pending_income())


func _update_totals(coins: int) -> void:
	_totals.text = Loc.fmt("MENU_TOTALS", [coins, GameState.total_stars])


func _show_income(amount: int) -> void:
	if amount <= 0 or is_instance_valid(_popup):
		return
	_popup = OfflinePopup.new()
	add_child(_popup)
