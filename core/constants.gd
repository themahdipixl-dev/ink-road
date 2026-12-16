class_name Constants
extends RefCounted
## Shared constants (colors, sizes, names). Must NOT hold state or logic.

const GAME_NAME: String = "Ink Road"
const CONTACT_EMAIL: String = ""  # set before release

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
const SAVE_VERSION: int = 3
const SAVE_TEMP_SUFFIX: String = ".tmp"
const SAVE_BACKUP_SUFFIX: String = ".bak"
const SAVE_CORRUPT_SUFFIX: String = ".corrupt"
const SAVE_MAX_COINS: int = 1000000000
const MAX_LEVEL_STARS: int = 3

# Localization
const LOC_CSV_PATH: String = "res://translations/strings.csv"
const LOC_LANGUAGES: Array[String] = ["fa", "en"]
const LOC_LANGUAGE_NAMES: Dictionary = {"fa": "فارسی", "en": "English"}
const LOC_DEFAULT_LANGUAGE: String = "fa"
const LOC_SETTING_LANGUAGE: String = "language"
const LOC_SETTING_DIGITS: String = "digits"  # "fa" | "en"; absent = follows the language
const LOC_DIGITS_FA: String = "fa"
const LOC_DIGITS_EN: String = "en"
const LOC_PERSIAN_ZERO: int = 0x06F0
const LOC_FONT_PATH: String = "res://fonts/Vazirmatn-Regular.ttf"
const LOC_FONT_FALLBACKS: Array[String] = ["Vazirmatn", "Noto Sans Arabic", "Noto Naskh Arabic", "Tahoma", "Arial", "sans-serif"]

# Meta layer
const HEARTBEAT_SEC: float = 30.0  # how often last_seen is stored while playing
const CLOCK_RESYNC_SEC: int = 86400
const PLACEMENT_IDLE_X2: String = "idle_collect_x2"
const META_MAP_SIZE: Vector2 = Vector2(900.0, 1180.0)
const META_POST_SIZE: Vector2 = Vector2(400.0, 190.0)
const META_LINE_WIDTH: float = 10.0
const META_FONT_SIZE: int = 40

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

# Economy (money numbers live in data/economy.json)
const PRODUCER_QUEUE_CAPACITY: int = 12
const CARAVAN_COUNT_DEFAULT: int = 1
const DISPATCH_INTERVAL_SEC: float = 0.25
static var AD_REWARD_MULTIPLIER: int = Economy.reward("ad_multiplier")

# Level rules
const START_LEVEL: int = 1
const LEVEL_COUNT: int = 10  # raise when levels are added
const MAX_GOODS_PER_CONSUMER: int = 2  # the city drawing fits two
const LOSE_CHECK_INTERVAL_SEC: float = 1.0
const UNREACHABLE_COST: int = 1000000000
static var COINS_PER_STAR: int = Economy.reward("coins_per_star")
static var COINS_LEVEL_BONUS: int = Economy.reward("level_bonus")
static var COINS_REPLAY: int = Economy.reward("replay")  # replay without more stars

# Daily mission and weekly map (generated levels use negative ids and never store stars)
const DAILY_LEVEL_ID: int = -1
const WEEKLY_LEVEL_ID: int = -2
const DAILY_SEED_MULT: int = 7919
const DAILY_SEED_SALT: int = 17
const WEEKLY_SEED_MULT: int = 104729
const WEEKLY_SEED_SALT: int = 31
const DAILY_DIFFICULTY: Array[int] = [1, 2, 2, 3, 3, 4, 4]  # generator tier per weekday, Monday first
const WEEKLY_DIFFICULTY: int = 5
const DAILY_STREAK_MAX: int = 100000
static var DAILY_REWARD_BASE: int = Economy.reward("daily_base")
static var DAILY_STREAK_STEP: int = Economy.reward("daily_streak_step")  # extra coins per streak day
static var DAILY_STREAK_CAP: int = Economy.reward("daily_streak_cap")  # streak days that still add coins
static var WEEKLY_REWARD_BASE: int = Economy.reward("weekly_base")
static var WEEKLY_REWARD_PER_STAR: int = Economy.reward("weekly_per_star")

# Scenes and flow
const SCENE_BOOT: String = "res://scenes/boot.tscn"
const SCENE_MAIN_MENU: String = "res://scenes/main_menu.tscn"
const SCENE_LEVEL_SELECT: String = "res://scenes/level_select.tscn"
const SCENE_SETTINGS: String = "res://scenes/settings.tscn"
const SCENE_GAME: String = "res://scenes/game.tscn"
const SCENE_META_MAP: String = "res://scenes/meta_map.tscn"
const SCENE_UPGRADES: String = "res://scenes/upgrades.tscn"
const SCENE_DAILY: String = "res://scenes/daily.tscn"
# Back button target per scene; the main menu quits, boot ignores back.
# From a generated level (daily/weekly) SceneManager goes to SCENE_DAILY instead.
const BACK_TARGETS: Dictionary = {
	SCENE_GAME: SCENE_LEVEL_SELECT,
	SCENE_LEVEL_SELECT: SCENE_MAIN_MENU,
	SCENE_SETTINGS: SCENE_MAIN_MENU,
	SCENE_META_MAP: SCENE_MAIN_MENU,
	SCENE_UPGRADES: SCENE_MAIN_MENU,
	SCENE_DAILY: SCENE_MAIN_MENU,
}
const FADE_SEC: float = 0.25
const FADE_LAYER: int = 100
const BOOT_DELAY_SEC: float = 0.8

# UI (screen space)
const UI_BORDER_WIDTH: int = 6
const UI_CORNER_RADIUS: int = 24
const UI_PADDING: int = 24
const DISABLED_ALPHA: float = 0.3
const BUTTON_MIN_SIZE: Vector2 = Vector2(120.0, 120.0)
const BUTTON_FONT_SIZE: int = 56
const HUD_MARGIN: int = 32
const HUD_HEIGHT: float = 240.0
const HUD_FONT_SIZE: int = 72
const HUD_LOW_TIME_SEC: int = 15
const HUD_GOAL_FONT_SIZE: int = 48
const HUD_GOAL_SIZE: Vector2 = Vector2(220.0, 72.0)
const HUD_GOAL_TEXT_X: float = 60.0
const RESULT_PANEL_WIDTH: float = 720.0
const RESULT_SHADE_ALPHA: float = 0.85
const RESULT_STAR_RADIUS: float = 80.0
const RESULT_STAR_SPACING: float = 190.0

# Menus (screen space)
const MENU_BUTTON_SIZE: Vector2 = Vector2(640.0, 140.0)
const SETTINGS_BUTTON_HEIGHT: float = 108.0
const SETTINGS_SEPARATION: int = 16
const MENU_SEPARATION: int = 48
const MENU_TITLE_FONT_SIZE: int = 96
const LEVEL_GRID_COLUMNS: int = 3
const LEVEL_GRID_GAP: int = 48
const LEVEL_BUTTON_SIZE: Vector2 = Vector2(260.0, 340.0)
const LEVEL_CIRCLE_RADIUS: float = 110.0
const LEVEL_NUMBER_FONT_SIZE: int = 88
const LEVEL_STAR_RADIUS: float = 30.0
const LEVEL_STAR_SPACING: float = 76.0
const LEVEL_STAR_GAP: float = 70.0
const LEVEL_STAR_OUTLINE: float = 4.0
const LEVEL_LOCK_BODY: Vector2 = Vector2(64.0, 48.0)
const LEVEL_LOCK_SHACKLE_RADIUS: float = 22.0
const LEVEL_LOCK_ARC_POINTS: int = 24
