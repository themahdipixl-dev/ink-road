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
	column.add_child(UiFactory.label("Upgrades", Constants.MENU_TITLE_FONT_SIZE))
	_coins = UiFactory.label("", Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD)
	column.add_child(_coins)
	for entry: Dictionary in MetaCatalog.upgrades():
		var key: String = entry["key"]
		var button: Button = UiFactory.menu_button("", func() -> void: GameState.buy_upgrade(key))
		button.add_theme_font_size_override("font_size", Constants.META_FONT_SIZE)
		column.add_child(button)
		_buttons[key] = button
	column.add_child(UiFactory.scene_button("Back", Constants.SCENE_MAIN_MENU))
	EventBus.coins_changed.connect(func(_total: int) -> void: _refresh())
	EventBus.upgrade_purchased.connect(func(_key: String, _level: int) -> void: _refresh())
	_refresh()


func _refresh() -> void:
	_coins.text = "%d coins" % GameState.coins
	for entry: Dictionary in MetaCatalog.upgrades():
		var key: String = entry["key"]
		var level: int = GameState.get_upgrade_level(key)
		var maxed: bool = level >= int(entry["max_level"])
		var price: int = MetaCatalog.upgrade_price(key, level)
		var button: Button = _buttons[key]
		button.text = "%s  %d/%d\n%s  -  %s" % [
			entry["name"], level, int(entry["max_level"]), entry["effect"],
			"Max" if maxed else "%d coins" % price
		]
		button.disabled = maxed or GameState.coins < price
