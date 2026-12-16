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

# Map drawing (design space px)
const CITY_RADIUS: float = 64.0
const JUNCTION_RADIUS: float = 36.0
const CITY_OUTLINE_WIDTH: float = 8.0
const HEX_SIDES: int = 6
const ARC_POINTS: int = 48
const GOOD_ICON_RADIUS: float = 22.0
const GOOD_ICON_SPACING: float = 56.0
const STAR_POINTS: int = 5
const STAR_INNER_RATIO: float = 0.45
const CITY_COUNT_FONT_SIZE: int = 40
const CITY_COUNT_OFFSET: float = 56.0
const CITY_PROGRESS_ROW_HEIGHT: float = 52.0
const CITY_PROGRESS_ICON_X: float = -70.0
const CITY_PROGRESS_ICON_RADIUS: float = 16.0
const CITY_PROGRESS_ICON_RISE: float = 14.0
const CITY_PROGRESS_TEXT_X: float = -44.0
const CITY_PROGRESS_TEXT_WIDTH: float = 160.0
const JUNCTION_DOT_RADIUS: float = 12.0

# Camera
const CAMERA_ZOOM_MIN: float = 0.5
const CAMERA_ZOOM_MAX: float = 2.5
const CAMERA_WHEEL_STEP: float = 1.1
const CAMERA_PAN_MARGIN: float = 300.0
const CAMERA_MIN_PINCH_DISTANCE: float = 10.0

# Roads (design space px unless noted)
const ROAD_WIDTH: float = 14.0
const ROAD_DASH_LENGTH: float = 28.0
const ROAD_MIN_LENGTH: float = 120.0
const ROAD_REFUND_RATIO: float = 0.5
const ROAD_TOUCH_DISTANCE: float = 48.0
const ROAD_LONG_PRESS_SEC: float = 0.6
const ROAD_LONG_PRESS_SLOP: float = 24.0  # screen px
const ROAD_COST_FONT_SIZE: int = 48
const ROAD_COST_WIDTH: float = 200.0
const ROAD_COST_OFFSET: Vector2 = Vector2(-100.0, -90.0)

# Caravans
const CARAVAN_SIZE: float = 56.0
const CARAVAN_FONT_SIZE: int = 36

# Economy
const PRODUCER_QUEUE_CAPACITY: int = 12
const CARAVAN_COUNT_DEFAULT: int = 1
const DISPATCH_INTERVAL_SEC: float = 0.25

# Budget label (screen space)
const BUDGET_LABEL_POSITION: Vector2 = Vector2(48.0, 48.0)
const BUDGET_FONT_SIZE: int = 72
