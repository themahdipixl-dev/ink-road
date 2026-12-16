class_name OrderBook
extends RefCounted
## Orders of all consumers: demand, goods promised to caravans, goods delivered.
## Must NOT draw, move caravans or emit signals.

var _target: Dictionary = {}  # consumer id -> {good -> int}
var _delivered: Dictionary = {}
var _reserved: Dictionary = {}


func add_consumer(consumer_id: String, demand: Dictionary) -> void:
	var target: Dictionary = {}
	for good: String in demand:
		target[good] = int(demand[good])
	_target[consumer_id] = target
	_delivered[consumer_id] = {}
	_reserved[consumer_id] = {}


func get_consumer_ids() -> Array[String]:
	var ids: Array[String] = []
	for consumer_id: String in _target:
		ids.append(consumer_id)
	return ids


func get_target(consumer_id: String, good: String) -> int:
	return _read(_target, consumer_id, good)


func get_delivered(consumer_id: String, good: String) -> int:
	return _read(_delivered, consumer_id, good)


## Units still needed that no caravan is bringing yet.
func open_amount(consumer_id: String, good: String) -> int:
	return get_target(consumer_id, good) - get_delivered(consumer_id, good) - _read(_reserved, consumer_id, good)


func reserve(consumer_id: String, good: String, amount: int) -> void:
	_add(_reserved, consumer_id, good, amount)


func release(consumer_id: String, good: String, amount: int) -> void:
	_add(_reserved, consumer_id, good, -amount)


## Books a delivery and frees its reservation. Returns the amount accepted.
func deliver(consumer_id: String, good: String, amount: int) -> int:
	var accepted: int = clampi(amount, 0, get_target(consumer_id, good) - get_delivered(consumer_id, good))
	_add(_reserved, consumer_id, good, -amount)
	_add(_delivered, consumer_id, good, accepted)
	return accepted


func total_target(good: String) -> int:
	return _sum(_target, good)


func total_delivered(good: String) -> int:
	return _sum(_delivered, good)


func _read(book: Dictionary, consumer_id: String, good: String) -> int:
	var goods: Dictionary = book.get(consumer_id, {})
	return int(goods.get(good, 0))


func _add(book: Dictionary, consumer_id: String, good: String, amount: int) -> void:
	var goods: Dictionary = book.get(consumer_id, {})
	goods[good] = maxi(int(goods.get(good, 0)) + amount, 0)
	book[consumer_id] = goods


func _sum(book: Dictionary, good: String) -> int:
	var total: int = 0
	for consumer_id: String in book:
		total += _read(book, consumer_id, good)
	return total
