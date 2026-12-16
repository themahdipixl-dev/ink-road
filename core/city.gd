class_name City
extends Node2D
## Draws one map node (producer, consumer or junction) and answers hit tests. Must NOT handle input, roads or economy.

enum Type { PRODUCER, CONSUMER, JUNCTION }

var city_id: String = ""
var type: Type = Type.JUNCTION
var good: String = ""  # producer only
var rate: float = 0.0  # producer only: goods per second
var demand: Dictionary = {}  # consumer only: good -> amount
var delivered: Dictionary = {}  # consumer only: good -> amount received so far


## Fills the city from a level-JSON node dictionary (see docs/REGISTRY.md).
func setup(data: Dictionary) -> void:
	city_id = String(data.get("id", ""))
	type = _parse_type(String(data.get("type", "junction")))
	good = String(data.get("good", ""))
	rate = float(data.get("rate", 0.0))
	demand = data.get("demand", {})
	delivered.clear()
	if type == Type.CONSUMER and not EventBus.goods_delivered.is_connected(_on_goods_delivered):
		EventBus.goods_delivered.connect(_on_goods_delivered)
	var pos: Array = data.get("pos", [0, 0])
	position = Vector2(float(pos[0]), float(pos[1]))
	queue_redraw()


func get_touch_radius() -> float:
	return maxf(_body_radius(), Constants.MIN_TOUCH_SIZE * 0.5)


## True if a world-space point is inside this city's touch area.
func contains_point(world_pos: Vector2) -> bool:
	return world_pos.distance_to(global_position) <= get_touch_radius()


func _parse_type(type_name: String) -> Type:
	match type_name:
		"producer":
			return Type.PRODUCER
		"consumer":
			return Type.CONSUMER
	return Type.JUNCTION


func _body_radius() -> float:
	return Constants.JUNCTION_RADIUS if type == Type.JUNCTION else Constants.CITY_RADIUS


func _draw() -> void:
	match type:
		Type.PRODUCER:
			_draw_producer()
		Type.CONSUMER:
			_draw_consumer()
		Type.JUNCTION:
			_draw_junction()


func _draw_producer() -> void:
	var hexagon := ShapeDraw.regular_polygon(Vector2.ZERO, Constants.CITY_RADIUS, Constants.HEX_SIDES, -PI * 0.5)
	draw_colored_polygon(hexagon, Constants.COLOR_INK)
	Goods.draw_icon(self, good, Vector2.ZERO, Constants.GOOD_ICON_RADIUS, Constants.COLOR_BG)


func _draw_consumer() -> void:
	draw_circle(Vector2.ZERO, Constants.CITY_RADIUS, Constants.COLOR_BG)
	var half: float = Constants.CITY_RADIUS - Constants.CITY_OUTLINE_WIDTH * 0.5
	draw_arc(Vector2.ZERO, half, 0.0, TAU, Constants.ARC_POINTS, Constants.COLOR_INK, Constants.CITY_OUTLINE_WIDTH, true)
	var goods_list: Array = demand.keys()
	for i in goods_list.size():
		var x: float = (float(i) - float(goods_list.size() - 1) * 0.5) * Constants.GOOD_ICON_SPACING
		Goods.draw_icon(self, String(goods_list[i]), Vector2(x, 0.0), Constants.GOOD_ICON_RADIUS, Constants.COLOR_INK)
		_draw_progress_row(i, String(goods_list[i]))


## One line under the city: good icon and "delivered/needed".
func _draw_progress_row(row: int, good_name: String) -> void:
	var baseline: float = Constants.CITY_RADIUS + Constants.CITY_COUNT_OFFSET + float(row) * Constants.CITY_PROGRESS_ROW_HEIGHT
	var icon_pos := Vector2(Constants.CITY_PROGRESS_ICON_X, baseline - Constants.CITY_PROGRESS_ICON_RISE)
	Goods.draw_icon(self, good_name, icon_pos, Constants.CITY_PROGRESS_ICON_RADIUS, Constants.COLOR_INK)
	var text: String = Loc.digits("%d/%d" % [int(delivered.get(good_name, 0)), int(demand[good_name])])
	draw_string(
		ThemeDB.fallback_font, Vector2(Constants.CITY_PROGRESS_TEXT_X, baseline), text,
		HORIZONTAL_ALIGNMENT_LEFT, Constants.CITY_PROGRESS_TEXT_WIDTH,
		Constants.CITY_COUNT_FONT_SIZE, Constants.COLOR_GOLD
	)


func _on_goods_delivered(node_id: String, good_name: String, amount: int) -> void:
	if node_id != city_id:
		return
	delivered[good_name] = int(delivered.get(good_name, 0)) + amount
	queue_redraw()


func _draw_junction() -> void:
	var half: float = Constants.JUNCTION_RADIUS - Constants.CITY_OUTLINE_WIDTH * 0.5
	draw_arc(Vector2.ZERO, half, 0.0, TAU, Constants.ARC_POINTS, Constants.COLOR_INK, Constants.CITY_OUTLINE_WIDTH, true)
	draw_circle(Vector2.ZERO, Constants.JUNCTION_DOT_RADIUS, Constants.COLOR_INK)
