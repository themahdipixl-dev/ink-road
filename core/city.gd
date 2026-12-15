class_name City
extends Node2D
## Draws one map node (producer, consumer or junction) and answers hit tests. Must NOT handle input, roads or economy.

enum Type { PRODUCER, CONSUMER, JUNCTION }

var city_id: String = ""
var type: Type = Type.JUNCTION
var good: String = ""  # producer only
var demand: Dictionary = {}  # consumer only: good -> amount


## Fills the city from a level-JSON node dictionary (see docs/REGISTRY.md).
func setup(data: Dictionary) -> void:
	city_id = String(data.get("id", ""))
	type = _parse_type(String(data.get("type", "junction")))
	good = String(data.get("good", ""))
	demand = data.get("demand", {})
	var pos: Array = data.get("pos", [0, 0])
	position = Vector2(float(pos[0]), float(pos[1]))
	queue_redraw()


func get_touch_radius() -> float:
	return maxf(_body_radius(), Constants.MIN_TOUCH_SIZE * 0.5)


## True if a world-space point is inside this city's touch area.
func contains_point(world_pos: Vector2) -> bool:
	return world_pos.distance_to(global_position) <= get_touch_radius()


func _parse_type(name: String) -> Type:
	match name:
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
	var font: Font = ThemeDB.fallback_font
	for i in goods_list.size():
		var x: float = (float(i) - float(goods_list.size() - 1) * 0.5) * Constants.GOOD_ICON_SPACING
		Goods.draw_icon(self, String(goods_list[i]), Vector2(x, 0.0), Constants.GOOD_ICON_RADIUS, Constants.COLOR_INK)
		var label_pos := Vector2(x - Constants.GOOD_ICON_SPACING * 0.5, Constants.CITY_RADIUS + Constants.CITY_COUNT_OFFSET)
		draw_string(
			font, label_pos, str(int(demand[goods_list[i]])), HORIZONTAL_ALIGNMENT_CENTER,
			Constants.GOOD_ICON_SPACING, Constants.CITY_COUNT_FONT_SIZE, Constants.COLOR_GOLD
		)


func _draw_junction() -> void:
	var half: float = Constants.JUNCTION_RADIUS - Constants.CITY_OUTLINE_WIDTH * 0.5
	draw_arc(Vector2.ZERO, half, 0.0, TAU, Constants.ARC_POINTS, Constants.COLOR_INK, Constants.CITY_OUTLINE_WIDTH, true)
	draw_circle(Vector2.ZERO, Constants.JUNCTION_DOT_RADIUS, Constants.COLOR_INK)
