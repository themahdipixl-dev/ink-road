class_name FxCoinPop
extends Node2D
## A gold coin with "+N" that rises above a city and fades out. Frees itself.
## Must NOT hold game state.

var _text: String = ""
var _origin: Vector2 = Vector2.ZERO
var _age: float = 0.0
var _life: float = 1.0
var _rise: float = 0.0
var _radius: float = 0.0
var _outline: float = 0.0
var _font_size: int = 0
var _gap: float = 0.0


## `cfg`: the "fx" section of data/juice.json (pop_* keys).
func start(at: Vector2, text: String, cfg: Dictionary) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_text = Loc.digits(text)
	_origin = at + Vector2(0.0, float(cfg.get("pop_offset_y", 0.0)))
	position = _origin
	_life = maxf(float(cfg.get("pop_sec", 0.0)), 0.01)
	_rise = float(cfg.get("pop_rise", 0.0))
	_radius = float(cfg.get("pop_radius", 0.0))
	_outline = float(cfg.get("pop_outline", 0.0))
	_font_size = int(cfg.get("pop_font_size", 0))
	_gap = float(cfg.get("pop_text_gap", 0.0))
	queue_redraw()


func _process(delta: float) -> void:
	_age += delta
	var t: float = _age / _life
	if t >= 1.0:
		queue_free()
		return
	position = _origin + Vector2(0.0, -_rise * (1.0 - (1.0 - t) * (1.0 - t)))  # ease out
	modulate.a = 1.0 - t * t  # stays visible, then fades


func _draw() -> void:
	draw_circle(Vector2.ZERO, _radius, Constants.COLOR_GOLD)
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, Constants.ARC_POINTS, Constants.COLOR_INK, _outline, true)
	var font: Font = ThemeDB.fallback_font
	var baseline: float = font.get_ascent(_font_size) * 0.5
	draw_string(font, Vector2(_radius + _gap, baseline), _text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, _font_size, Constants.COLOR_GOLD)
