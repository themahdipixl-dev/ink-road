class_name Tutorial
extends Node
## Guides a first-time player through the first levels: shows one step at a time (text and a
## finger animation) and moves on when the player acts. Skippable; replayable from Settings.
## Must NOT build roads, change goals or touch level rules.

const ADVANCE_ROAD: String = "road_built"
const ADVANCE_DELIVERY: String = "goods_delivered"
const ADVANCE_TIMER: String = "timer"
const HAND_DRAG: String = "drag"
const HAND_TAP: String = "tap"
const SETTING_KEY: String = "tutorial"

var _level_id: int = 0
var _steps: Array = []
var _index: int = -1
var _elapsed: float = 0.0
var _cities: Dictionary = {}  # city id -> City
var _hand: TutorialHand


func _ready() -> void:
	set_process(false)


## Starts only for a level with steps, while the `tutorial` setting is on and the level is not
## completed yet (or the player asked for a replay). Call after the cities and roads exist.
func setup(level_id: int, cities: Array[City]) -> void:
	_level_id = level_id
	_steps = TutorialConfig.steps_for(level_id)
	if _steps.is_empty() or not bool(GameState.get_setting(SETTING_KEY)):
		return
	if GameState.is_level_completed(level_id) and not TutorialConfig.replay:
		return
	for city in cities:
		_cities[city.city_id] = city
	add_child(TutorialBanner.new())
	_hand = TutorialHand.new()
	add_child(_hand)
	EventBus.road_built.connect(_on_road_built)
	EventBus.goods_delivered.connect(_on_goods_delivered)
	EventBus.level_completed.connect(_on_level_completed)
	EventBus.level_failed.connect(_on_level_failed)
	EventBus.tutorial_skipped.connect(_on_skipped)
	Analytics.log_event("tutorial_started", {"level": level_id})
	_show_step(0)


func _process(delta: float) -> void:
	var step: Dictionary = _steps[_index]
	if str(step.get("advance", "")) != ADVANCE_TIMER:
		return
	_elapsed += delta
	if _elapsed >= float(step.get("seconds", TutorialConfig.tuning("step_default_sec"))):
		_show_step(_index + 1)


func _show_step(index: int) -> void:
	if index >= _steps.size():
		_stop()
		return
	_index = index
	_elapsed = 0.0
	var step: Dictionary = _steps[index]
	EventBus.tutorial_text_changed.emit(str(step.get("text", "")))
	_point_hand(step.get("hand", {}) as Dictionary)
	set_process(true)


func _point_hand(hand: Dictionary) -> void:
	var kind: String = str(hand.get("kind", ""))
	if kind == HAND_DRAG and _cities.has(str(hand.get("from", ""))) and _cities.has(str(hand.get("to", ""))):
		_hand.show_drag(_city_position(str(hand["from"])), _city_position(str(hand["to"])))
	elif kind == HAND_TAP and _cities.has(str(hand.get("at", ""))):
		_hand.show_tap(_city_position(str(hand["at"])))
	else:
		_hand.hide_hand()


func _city_position(city_id: String) -> Vector2:
	return (_cities[city_id] as City).position


func _advance_on(kind: String) -> void:
	if _index >= 0 and str(_steps[_index].get("advance", "")) == kind:
		_show_step(_index + 1)


func _stop() -> void:
	set_process(false)
	_index = -1
	_hand.hide_hand()
	EventBus.tutorial_text_changed.emit("")


# Ends the tutorial for good: the setting goes off and a replay request is cleared.
func _finish_for_good() -> void:
	GameState.set_setting(SETTING_KEY, false)
	TutorialConfig.replay = false


func _on_road_built(_road_id: int, _a_id: String, _b_id: String, _cost: int) -> void:
	_advance_on(ADVANCE_ROAD)


func _on_goods_delivered(_node_id: String, _good: String, _amount: int) -> void:
	_advance_on(ADVANCE_DELIVERY)


func _on_level_completed(level_id: int, _stars: int, _stats: Dictionary) -> void:
	_stop()
	if level_id == TutorialConfig.last_level():
		_finish_for_good()
		Analytics.log_event("tutorial_completed", {})


func _on_level_failed(_failed_level_id: int, _reason: String) -> void:
	_stop()


func _on_skipped() -> void:
	Analytics.log_event("tutorial_skipped", {"level": _level_id, "step": _index})
	_stop()
	_finish_for_good()
