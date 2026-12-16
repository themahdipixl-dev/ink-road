class_name UiFactory
extends RefCounted
## Builds the plain black-on-white controls shared by HUD, popup and menus. Must NOT hold state.


static func label(text: String, size: int, color: Color = Constants.COLOR_INK) -> Label:
	var node := Label.new()
	node.text = text
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.add_theme_color_override("font_color", color)
	node.add_theme_font_size_override("font_size", size)
	return node


static func button(text: String, on_pressed: Callable) -> Button:
	var node := Button.new()
	node.text = text
	node.focus_mode = Control.FOCUS_NONE
	node.custom_minimum_size = Constants.BUTTON_MIN_SIZE
	node.add_theme_font_size_override("font_size", Constants.BUTTON_FONT_SIZE)
	for state: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		node.add_theme_color_override(state, Constants.COLOR_INK)
	node.add_theme_color_override("font_disabled_color", Color(Constants.COLOR_INK, Constants.DISABLED_ALPHA))
	for style_name: String in ["normal", "hover", "pressed", "disabled"]:
		node.add_theme_stylebox_override(style_name, box())
	if on_pressed.is_valid():
		node.pressed.connect(on_pressed)
	else:
		node.disabled = true
	return node


## Wide button for full-screen menus.
static func menu_button(text: String, on_pressed: Callable) -> Button:
	var node: Button = button(text, on_pressed)
	node.custom_minimum_size = Constants.MENU_BUTTON_SIZE
	node.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return node


## Menu button that asks for a scene change through EventBus.
static func scene_button(text: String, scene_path: String) -> Button:
	return menu_button(text, func() -> void: EventBus.scene_change_requested.emit(scene_path))


static func box() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Constants.COLOR_BG
	style.border_color = Constants.COLOR_INK
	style.set_border_width_all(Constants.UI_BORDER_WIDTH)
	style.set_corner_radius_all(Constants.UI_CORNER_RADIUS)
	style.set_content_margin_all(Constants.UI_PADDING)
	return style
