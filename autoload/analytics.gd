extends Node
## Event logging. Only prints for now. Must NOT send data anywhere or collect personal info.


func log_event(event_name: String, params: Dictionary = {}) -> void:
	print("[analytics] %s %s" % [event_name, JSON.stringify(params)])
