class_name TutorialHand
extends Node2D
## Animated finger drawn in world space: a tap pulse or a drag from one point to another.
## Must NOT read input or decide tutorial steps.

enum Kind { NONE, TAP, DRAG }

var _kind: Kind = Kind.NONE
var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _phase: float = 0.0


func _ready() -> void:
	z_index = int(TutorialConfig.tuning("z_index"))
	set_process(false)


func show_tap(at: Vector2) -> void:
	_start(Kind.TAP, at, at)


func show_drag(from: Vector2, to: Vector2) -> void:
	_start(Kind.DRAG, from, to)


func hide_hand() -> void:
	_kind = Kind.NONE
	set_process(false)
	queue_redraw()


func _start(kind: Kind, from: Vector2, to: Vector2) -> void:
	_kind = kind
	_from = from
	_to = to
	_phase = 0.0
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta / TutorialConfig.tuning("hand_cycle_sec"), 1.0)
	queue_redraw()


func _draw() -> void:
	match _kind:
		Kind.DRAG:
			_draw_drag()
		Kind.TAP:
			_draw_tap()


# Cycle: appear and press at the start, slide to the end, hold, release and fade.
func _draw_drag() -> void:
	var appear_end: float = TutorialConfig.tuning("appear_end")
	var move_end: float = TutorialConfig.tuning("move_end")
	var hold_end: float = TutorialConfig.tuning("hold_end")
	var pos: Vector2 = _to
	var pressed: float = 1.0
	var alpha: float = 1.0
	if _phase < appear_end:
		pos = _from
		alpha = _phase / appear_end
		pressed = alpha
	elif _phase < move_end:
		pos = _from.lerp(_to, smoothstep(0.0, 1.0, (_phase - appear_end) / (move_end - appear_end)))
	elif _phase >= hold_end:
		alpha = 1.0 - (_phase - hold_end) / (1.0 - hold_end)
		pressed = alpha
	if pos != _from:
		var trail := Color(Constants.COLOR_INK, TutorialConfig.tuning("trail_alpha") * alpha)
		draw_dashed_line(_from, pos, trail, Constants.ROAD_WIDTH, Constants.ROAD_DASH_LENGTH)
	_draw_finger(pos, pressed, alpha)


# Cycle: come in, press with a growing ring, release and fade.
func _draw_tap() -> void:
	var press_end: float = TutorialConfig.tuning("tap_press_end")
	var hold_end: float = TutorialConfig.tuning("tap_hold_end")
	var pressed: float = 1.0
	var alpha: float = 1.0
	var ripple: float = 0.0
	if _phase < press_end:
		alpha = _phase / press_end
		pressed = alpha
	elif _phase < hold_end:
		ripple = (_phase - press_end) / (hold_end - press_end)
	else:
		alpha = 1.0 - (_phase - hold_end) / (1.0 - hold_end)
		pressed = alpha
		ripple = 1.0
	if ripple > 0.0:
		var ring_radius: float = TutorialConfig.tuning("hand_radius") * (1.0 + TutorialConfig.tuning("ripple_grow") * ripple)
		var ring := Color(Constants.COLOR_INK, alpha * (1.0 - ripple))
		draw_arc(_from, ring_radius, 0.0, TAU, Constants.ARC_POINTS, ring, TutorialConfig.tuning("ripple_width"))
	_draw_finger(_from, pressed, alpha)


# A fingertip circle with a stem toward the bottom right: black outline, white fill.
func _draw_finger(at: Vector2, pressed: float, alpha: float) -> void:
	var radius: float = TutorialConfig.tuning("hand_radius") * (1.0 - TutorialConfig.tuning("press_shrink") * pressed)
	var border: float = TutorialConfig.tuning("hand_border")
	var stem_end: Vector2 = at + Vector2(TutorialConfig.tuning("hand_stem_x"), TutorialConfig.tuning("hand_stem_y"))
	var ink := Color(Constants.COLOR_INK, alpha)
	var fill := Color(Constants.COLOR_BG, alpha)
	draw_line(at, stem_end, ink, 2.0 * (radius + border))
	draw_circle(stem_end, radius + border, ink)
	draw_circle(at, radius + border, ink)
	draw_line(at, stem_end, fill, 2.0 * radius)
	draw_circle(stem_end, radius, fill)
	draw_circle(at, radius, fill)
