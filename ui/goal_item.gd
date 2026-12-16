class_name GoalItem
extends Control
## One goal in the HUD: good icon and delivered/target. Must NOT track deliveries itself.

var _good: String = ""
var _label: Label = UiFactory.label("", Constants.HUD_GOAL_FONT_SIZE, Constants.COLOR_GOLD)


func setup(good: String) -> void:
	_good = good
	custom_minimum_size = Constants.HUD_GOAL_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.position.x = Constants.HUD_GOAL_TEXT_X
	add_child(_label)


func set_progress(current: int, target: int) -> void:
	_label.text = Loc.digits("%d/%d" % [current, target])


func _draw() -> void:
	var center := Vector2(Constants.GOOD_ICON_RADIUS, Constants.HUD_GOAL_SIZE.y * 0.5)
	Goods.draw_icon(self, _good, center, Constants.GOOD_ICON_RADIUS, Constants.COLOR_INK)
