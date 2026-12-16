extends Control
## Upgrade shop: one button per upgrade with level, effect and price. Must NOT hold purchase rules.

var _coins: Label
var _buttons: Dictionary = {}  # upgrade key -> Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.MENU_SEPARATION)
	center.add_child(column)
	column.add_child(UiFactory.label(Loc.t("UPGRADES_TITLE"), Constants.MENU_TITLE_FONT_SIZE))
	_coins = UiFactory.label("", Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD)
	column.add_child(_coins)
	for entry: Dictionary in MetaCatalog.upgrades():
		var key: String = entry["key"]
		var button: Button = UiFactory.menu_button("", func() -> void: GameState.buy_upgrade(key))
		button.add_theme_font_size_override("font_size", Constants.META_FONT_SIZE)
		column.add_child(button)
		_buttons[key] = button
	column.add_child(UiFactory.scene_button(Loc.t("BACK"), Constants.SCENE_MAIN_MENU))
	EventBus.coins_changed.connect(func(_total: int) -> void: _refresh())
	EventBus.upgrade_purchased.connect(func(_key: String, _level: int) -> void: _refresh())
	_refresh()


func _refresh() -> void:
	_coins.text = Loc.fmt("COINS_AMOUNT", [GameState.coins])
	for entry: Dictionary in MetaCatalog.upgrades():
		var key: String = entry["key"]
		var level: int = GameState.get_upgrade_level(key)
		var max_level: int = int(entry["max_level"])
		var maxed: bool = level >= max_level
		var price: int = MetaCatalog.upgrade_price(key, level)
		var upgrade_name: String = Loc.t_or("UPGRADE_" + key.to_upper(), str(entry["name"]))
		var effect: String = Loc.digits(Loc.t_or("UPGRADE_%s_EFFECT" % key.to_upper(), str(entry["effect"])))
		var cost: String = Loc.t("UPGRADE_MAX") if maxed else Loc.fmt("COINS_AMOUNT", [price])
		var button: Button = _buttons[key]
		button.text = "%s  %s\n%s  -  %s" % [upgrade_name, Loc.digits("%d/%d" % [level, max_level]), effect, cost]
		button.disabled = maxed or GameState.coins < price
