extends Control
## Map of permanent trading posts: price, income and buying. Must NOT hold purchase rules.

var _canvas: Control = Control.new()
var _summary: Label
var _buttons: Dictionary = {}  # post id -> Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", Constants.UI_PADDING)
	center.add_child(column)
	column.add_child(UiFactory.label(Loc.t("POSTS_TITLE"), Constants.MENU_TITLE_FONT_SIZE))
	_summary = UiFactory.label("", Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD)
	column.add_child(_summary)
	_canvas.custom_minimum_size = Constants.META_MAP_SIZE
	_canvas.draw.connect(_draw_links)
	column.add_child(_canvas)
	for entry: Dictionary in MetaCatalog.posts():
		_add_post(entry)
	column.add_child(UiFactory.scene_button(Loc.t("BACK"), Constants.SCENE_MAIN_MENU))
	EventBus.coins_changed.connect(func(_total: int) -> void: _refresh())
	EventBus.post_purchased.connect(func(_id: String) -> void: _refresh())
	_refresh()


func _add_post(entry: Dictionary) -> void:
	var post_id: String = entry["id"]
	var button: Button = UiFactory.button("", func() -> void: GameState.buy_post(post_id))
	button.add_theme_font_size_override("font_size", Constants.META_FONT_SIZE)
	button.position = Vector2(entry["pos"][0], entry["pos"][1]) - Vector2(Constants.META_POST_SIZE.x * 0.5, 0.0)
	button.position.x = clampf(button.position.x, 0.0, Constants.META_MAP_SIZE.x - Constants.META_POST_SIZE.x)
	button.size = Constants.META_POST_SIZE
	_canvas.add_child(button)
	_buttons[post_id] = button


func _refresh() -> void:
	_summary.text = Loc.fmt(
		"POSTS_SUMMARY", [GameState.coins, MetaCatalog.income_per_hour(GameState.get_owned_posts())]
	)
	for entry: Dictionary in MetaCatalog.posts():
		var post_id: String = entry["id"]
		var post_name: String = Loc.t_or(post_id.to_upper(), str(entry["name"]))
		var button: Button = _buttons[post_id]
		var owned: bool = GameState.owns_post(post_id)
		var state: String = Loc.t("POST_OWNED") if owned else Loc.fmt("COINS_AMOUNT", [int(entry["price"])])
		button.text = "%s\n%s\n%s" % [post_name, state, Loc.fmt("POST_INCOME", [int(entry["income_per_hour"])])]
		button.disabled = (
			owned or not GameState.is_post_unlocked(post_id) or GameState.coins < int(entry["price"])
		)
		if owned:
			button.add_theme_color_override("font_disabled_color", Constants.COLOR_GOLD)
	_canvas.queue_redraw()


func _draw_links() -> void:
	var previous: Button = null
	for entry: Dictionary in MetaCatalog.posts():
		var button: Button = _buttons[entry["id"]]
		if previous != null:
			_canvas.draw_line(
				previous.position + previous.size * 0.5, button.position + button.size * 0.5,
				Constants.COLOR_INK, Constants.META_LINE_WIDTH
			)
		previous = button
