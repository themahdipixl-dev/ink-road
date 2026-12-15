class_name Constants
extends RefCounted
## Shared constants (colors, sizes, names). Must NOT hold state or logic.

const GAME_NAME: String = "Ink Road"

# Colors
const COLOR_BG: Color = Color("#FFFFFF")
const COLOR_INK: Color = Color("#000000")
const COLOR_GOLD: Color = Color("#C9A227")  # money and goals only
const COLOR_ERROR: Color = Color("#C0392B")  # errors only

# Sizes (in the 1080x1920 design space)
const BASE_SIZE: Vector2i = Vector2i(1080, 1920)
const MIN_TOUCH_SIZE: float = 96.0
const FONT_SIZE_TITLE: int = 120

# Save and progress
const SAVE_PATH: String = "user://save.json"
const SAVE_VERSION: int = 1
const MAX_LEVEL_STARS: int = 3
