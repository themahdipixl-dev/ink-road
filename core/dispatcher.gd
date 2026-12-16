class_name Dispatcher
extends Node
## In-level economy: fills producer queues and sends free caravans from the nearest stocked
## producer to the nearest consumer that still needs the good (only over existing roads).
## Must NOT draw, handle input or know levels, goals or budget.

class Job:
	var from_id: String = ""
	var to_id: String = ""
	var good: String = ""
	var amount: int = 0
	var is_loaded: bool = false

var orders: OrderBook = OrderBook.new()
var caravans: Array[Caravan] = []

var _graph: MapGraph
var _queues: Dictionary = {}  # producer id -> OutputQueue
var _jobs: Dictionary = {}  # caravan id -> Job
var _dispatch_timer: float = 0.0
var _capacity_bonus: int = 0


## Reads producers and consumers from `cities`; caravans start at the first producer.
func setup(graph: MapGraph, cities: Array[City], capacity: int, speed: float, count: int, capacity_bonus: int = 0) -> void:
	_graph = graph
	_capacity_bonus = capacity_bonus
	var start_id: String = ""
	for city in cities:
		if city.type == City.Type.PRODUCER:
			var queue := OutputQueue.new()
			queue.setup(city.good, city.rate, Constants.PRODUCER_QUEUE_CAPACITY)
			_queues[city.city_id] = queue
			if start_id.is_empty():
				start_id = city.city_id
		elif city.type == City.Type.CONSUMER:
			orders.add_consumer(city.city_id, city.demand)
	if not start_id.is_empty():
		for i in count:
			var caravan := Caravan.new()
			add_child(caravan)
			caravan.setup(i + 1, graph, start_id, capacity, speed)
			caravans.append(caravan)
	EventBus.road_built.connect(_on_road_built)
	EventBus.road_removed.connect(_on_road_removed)
	EventBus.caravan_arrived.connect(_on_caravan_arrived)


func get_stock(producer_id: String) -> int:
	var queue: OutputQueue = _queues.get(producer_id)
	return 0 if queue == null else queue.stock


func _process(delta: float) -> void:
	for queue: OutputQueue in _queues.values():
		queue.tick(delta)
	_dispatch_timer += delta
	if _dispatch_timer >= Constants.DISPATCH_INTERVAL_SEC:
		_dispatch_timer = 0.0
		_dispatch()


func _dispatch() -> void:
	for caravan in caravans:
		if caravan.is_moving():
			continue
		if _jobs.has(caravan.caravan_id):
			_advance(caravan)
		else:
			_assign(caravan)


func _on_road_built(_road_id: int, _a_id: String, _b_id: String, _cost: int) -> void:
	_dispatch()


func _on_road_removed(_road_id: int) -> void:
	for caravan in caravans:
		caravan.on_roads_changed()
	_dispatch()


func _on_caravan_arrived(caravan_id: int) -> void:
	for caravan in caravans:
		if caravan.caravan_id == caravan_id:
			_advance(caravan)
			return


## Gives an idle caravan the job from the nearest stocked producer, if any is possible.
func _assign(caravan: Caravan) -> void:
	var best: Job = null
	var best_distance: float = INF
	for producer_id: String in _queues:
		var queue: OutputQueue = _queues[producer_id]
		if queue.available() <= 0:
			continue
		var distance: float = _route_length(caravan.at_node, producer_id)
		if distance < 0.0 or distance >= best_distance:
			continue
		var job: Job = _plan_job(producer_id, queue, caravan.capacity)
		if job != null:
			best = job
			best_distance = distance
	if best == null:
		return
	var best_queue: OutputQueue = _queues[best.from_id]
	best_queue.reserve(best.amount)
	orders.reserve(best.to_id, best.good, best.amount)
	_jobs[caravan.caravan_id] = best
	_advance(caravan)


## Nearest reachable consumer that needs this producer's good, or null if a load is not ready.
func _plan_job(producer_id: String, queue: OutputQueue, capacity: int) -> Job:
	var consumer_id: String = ""
	var best_distance: float = INF
	for candidate in orders.get_consumer_ids():
		if orders.open_amount(candidate, queue.good) <= 0:
			continue
		var distance: float = _route_length(producer_id, candidate)
		if distance >= 0.0 and distance < best_distance:
			consumer_id = candidate
			best_distance = distance
	if consumer_id.is_empty():
		return null
	var open: int = orders.open_amount(consumer_id, queue.good)
	# An upgraded caravan leaves as soon as a base load is ready, so the upgrade never adds waiting.
	var full_load: int = mini(mini(capacity - _capacity_bonus, open), queue.capacity)
	if queue.available() < full_load:
		return null  # wait for a full load (or for exactly what the consumer still needs)
	var job := Job.new()
	job.from_id = producer_id
	job.to_id = consumer_id
	job.good = queue.good
	job.amount = mini(mini(capacity, open), queue.available())
	return job


## Moves a stopped caravan one step along its job: go to the producer, load, go to the consumer, unload.
func _advance(caravan: Caravan) -> void:
	var job: Job = _jobs.get(caravan.caravan_id)
	if job == null or caravan.is_moving():
		return
	if not job.is_loaded:
		if caravan.at_node != job.from_id:
			if not caravan.go_to(job.from_id):
				_cancel(caravan, job)
			return
		var queue: OutputQueue = _queues[job.from_id]
		job.amount = queue.take_reserved(job.amount)
		caravan.load_amount = job.amount
		job.is_loaded = true
	if caravan.at_node == job.to_id:
		_deliver(caravan, job)
	else:
		caravan.go_to(job.to_id)  # stays put (and retries later) if the road is gone


func _deliver(caravan: Caravan, job: Job) -> void:
	var accepted: int = orders.deliver(job.to_id, job.good, job.amount)
	caravan.load_amount = 0
	_jobs.erase(caravan.caravan_id)
	if accepted > 0:
		EventBus.goods_delivered.emit(job.to_id, job.good, accepted)
		EventBus.order_progress.emit(job.good, orders.total_delivered(job.good), orders.total_target(job.good))
	_assign(caravan)


## Drops a job that has not loaded yet and frees what it had reserved.
func _cancel(caravan: Caravan, job: Job) -> void:
	var queue: OutputQueue = _queues[job.from_id]
	queue.release(job.amount)
	orders.release(job.to_id, job.good, job.amount)
	_jobs.erase(caravan.caravan_id)


## Road length of the shortest path, or -1.0 if there is none.
func _route_length(from_id: String, to_id: String) -> float:
	var path: Array[String] = PathFinder.find_path(_graph, from_id, to_id)
	if path.is_empty():
		return -1.0
	var total: float = 0.0
	for i in range(1, path.size()):
		total += _graph.get_length(path[i - 1], path[i])
	return total
