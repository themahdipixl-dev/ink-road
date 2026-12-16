extends SceneTree
## Renders the SVG icon to PNGs for stores and splash. Must NOT be used by the game.
## Run: godot --headless --path . -s tools/make_store_art.gd

const SOURCE := "res://assets/icon/icon.svg"
const SOURCE_SIZE := 512.0
const STORE_SIZE := 512
const SPLASH_SIZE := 512
const FEATURE_SIZE := Vector2i(1024, 500)
const FEATURE_ICON := 440


func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://build/store")
	_render(STORE_SIZE).save_png("res://build/store/icon_512.png")
	_render(SPLASH_SIZE).save_png("res://assets/icon/splash.png")
	var feature := Image.create_empty(FEATURE_SIZE.x, FEATURE_SIZE.y, false, Image.FORMAT_RGBA8)
	feature.fill(Color.WHITE)
	var icon := _render(FEATURE_ICON)
	icon.convert(Image.FORMAT_RGBA8)
	feature.blit_rect(icon, Rect2i(Vector2i.ZERO, icon.get_size()), (FEATURE_SIZE - icon.get_size()) / 2)
	feature.save_png("res://build/store/feature_1024x500.png")
	print("store art written")
	quit()


func _render(size: int) -> Image:
	var image := Image.new()
	image.load_svg_from_string(FileAccess.get_file_as_string(SOURCE), size / SOURCE_SIZE)
	return image
