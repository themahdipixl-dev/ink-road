class_name ThemeBuilder
extends RefCounted
## Builds the shared UI theme in code (colors, rounded boxed buttons, font sizes).
## Must NOT hold state or create nodes. The font is added in stage 14.


static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = Constants.BUTTON_FONT_SIZE
	theme.set_color("font_color", "Label", Constants.COLOR_INK)
	theme.set_font_size("font_size", "Label", Constants.HUD_GOAL_FONT_SIZE)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		theme.set_stylebox(state, "Button", UiFactory.box())
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		theme.set_color(color_name, "Button", Constants.COLOR_INK)
	theme.set_color("font_disabled_color", "Button", Color(Constants.COLOR_INK, Constants.DISABLED_ALPHA))
	theme.set_font_size("font_size", "Button", Constants.BUTTON_FONT_SIZE)
	return theme
