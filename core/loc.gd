class_name Loc
extends RefCounted
## Localization helper: loads translations/strings.csv into the TranslationServer, applies the
## language (the locale also sets the text and layout direction), formats digits and builds the
## UI font. Must NOT build UI or hold progress.

static var _loaded: bool = false
static var _font: Font


## Reads the CSV once (header: keys,<locale>,<locale>...) and registers one Translation per locale.
static func load_translations() -> void:
	if _loaded:
		return
	_loaded = true
	var file: FileAccess = FileAccess.open(Constants.LOC_CSV_PATH, FileAccess.READ)
	if file == null:
		push_error("Cannot open %s" % Constants.LOC_CSV_PATH)
		return
	var header: PackedStringArray = file.get_csv_line()
	var tables: Array[Translation] = []
	for column in range(1, header.size()):
		var table := Translation.new()
		table.locale = header[column]
		tables.append(table)
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() < 2 or row[0].is_empty():
			continue
		for column in range(1, mini(row.size(), header.size())):
			if not row[column].is_empty():
				tables[column - 1].add_message(row[0], row[column])
	for table in tables:
		TranslationServer.add_translation(table)


## Switches the language at once; unknown codes fall back to the default language.
static func apply_language(code: String) -> void:
	load_translations()
	var locale: String = code if Constants.LOC_LANGUAGES.has(code) else Constants.LOC_DEFAULT_LANGUAGE
	TranslationServer.set_locale(locale)


static func language() -> String:
	return TranslationServer.get_locale().substr(0, 2)


static func is_rtl() -> bool:
	return TextServerManager.get_primary_interface().is_locale_right_to_left(
		TranslationServer.get_locale()
	)


## Translated text for a key; the key itself when it is missing.
static func t(key: String) -> String:
	load_translations()
	return TranslationServer.translate(key)


## Like `t` but returns `fallback` when the key has no translation.
static func t_or(key: String, fallback: String) -> String:
	var text: String = t(key)
	return fallback if text == key else text


## Translated format string filled with `args`, digits in the chosen style.
static func fmt(key: String, args: Array) -> String:
	return digits(t(key) % args)


static func num(value: int) -> String:
	return digits(str(value))


## Persian digits when the `digits` setting says so; without the setting they follow the language.
static func uses_persian_digits() -> bool:
	var mode: Variant = GameState.get_setting(Constants.LOC_SETTING_DIGITS)
	if mode == Constants.LOC_DIGITS_FA:
		return true
	if mode == Constants.LOC_DIGITS_EN:
		return false
	return language() == Constants.LOC_DEFAULT_LANGUAGE


## Replaces 0-9 with Persian digits when they are selected; other characters stay.
static func digits(text: String) -> String:
	if not uses_persian_digits():
		return text
	var out: String = ""
	for ch in text:
		var digit: int = ch.unicode_at(0) - 48
		out += String.chr(Constants.LOC_PERSIAN_ZERO + digit) if digit >= 0 and digit <= 9 else ch
	return out


## Vazirmatn from res://fonts when present, else a system font list with Arabic-script support.
static func font() -> Font:
	if _font != null:
		return _font
	if ResourceLoader.exists(Constants.LOC_FONT_PATH):
		_font = load(Constants.LOC_FONT_PATH) as Font
	if _font == null:
		var system := SystemFont.new()
		system.font_names = PackedStringArray(Constants.LOC_FONT_FALLBACKS)
		_font = system
	return _font
