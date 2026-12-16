class_name Haptics
extends RefCounted
## Short phone vibrations for key events. Respects the `haptics` setting; does nothing on desktop.
## Must NOT decide when to vibrate (callers pass the event name); lengths live in data/juice.json.

static func pulse(event_name: String) -> void:
	if not bool(GameState.get_setting("haptics")):
		return
	var millis: int = int(JuiceConfig.section("haptics").get(event_name, 0))
	if millis > 0:
		Input.vibrate_handheld(millis)
