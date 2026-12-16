class_name OutputQueue
extends RefCounted
## Output queue of one producer: fills at a rate up to a cap and hands out reserved goods.
## Must NOT draw, move caravans or know consumers.

var good: String = ""
var capacity: int = 0
var stock: int = 0  # whole units waiting, reserved ones included

var _rate: float = 0.0
var _progress: float = 0.0
var _reserved: int = 0


func setup(produced_good: String, rate_per_sec: float, max_stock: int) -> void:
	good = produced_good
	_rate = rate_per_sec
	capacity = max_stock


func tick(delta: float) -> void:
	if stock >= capacity:
		_progress = 0.0
		return
	_progress += _rate * delta
	var whole: int = floori(_progress)
	_progress -= float(whole)
	stock = mini(stock + whole, capacity)


## Units not yet promised to a caravan.
func available() -> int:
	return stock - _reserved


func reserve(amount: int) -> void:
	_reserved = mini(_reserved + amount, stock)


func release(amount: int) -> void:
	_reserved = maxi(_reserved - amount, 0)


## Hands reserved goods over to a caravan; returns how many it got.
func take_reserved(amount: int) -> int:
	var taken: int = mini(amount, stock)
	stock -= taken
	_reserved = maxi(_reserved - amount, 0)
	return taken
