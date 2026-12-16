extends Node
## Changes scenes with a fade, applies the language and the shared theme, handles the back button
## (Android back, Escape) and saves battery in menus. Must NOT build screens or hold game rules.

var _fade: ColorRect = ColorRect.new()
var _busy: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	OS.low_processor_usage_mode = true  # redraw only on change until a level opens
	Loc.apply_language(str(GameState.get_setting(Constants.LOC_SETTING_LANGUAGE)))
	get_tree().root.theme = ThemeBuilder.build()
	var layer := CanvasLayer.new()
	layer.layer = Constants.FADE_LAYER
	add_child(layer)
	_fade.color = Color(Constants.COLOR_BG, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
	EventBus.scene_change_requested.connect(_on_scene_change_requested)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_back()


func _go_back() -> void:
	var current: Node = get_tree().current_scene
	if current == null or _busy:
		return
	var path: String = current.scene_file_path
	if path == Constants.SCENE_MAIN_MENU:
		get_tree().quit()
	elif Constants.BACK_TARGETS.has(path):
		var target: String = Constants.BACK_TARGETS[path]
		if path == Constants.SCENE_GAME and LevelLoader.is_generated():
			target = Constants.SCENE_DAILY
		EventBus.scene_change_requested.emit(target)


func _on_scene_change_requested(scene_path: String) -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var fade_out: Tween = create_tween()
	fade_out.tween_property(_fade, "color:a", 1.0, Constants.FADE_SEC)
	await fade_out.finished
	get_tree().paused = false
	OS.low_processor_usage_mode = scene_path != Constants.SCENE_GAME
	if get_tree().change_scene_to_file(scene_path) != OK:
		push_error("Cannot change scene to %s" % scene_path)
	await get_tree().process_frame
	await get_tree().process_frame
	var fade_in: Tween = create_tween()
	fade_in.tween_property(_fade, "color:a", 0.0, Constants.FADE_SEC)
	await fade_in.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
