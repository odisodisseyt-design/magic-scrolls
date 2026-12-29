class_name SaveManager
extends RefCounted

# Handles local game save (user://savegame.json) and user settings (user://settings.cfg),
# plus safe Android haptic feedback.

const SAVE_PATH := "user://savegame.json"
const SETTINGS_PATH := "user://settings.cfg"

static var music_volume: float = 0.75
static var sfx_volume: float = 0.85
static var haptics_enabled: bool = true
static var fast_text: bool = false
static var silent_updates: bool = true
static var update_channel: String = "release" # "release" | "debug"
static var font_size_index: int = 1 # 0 = Мелкий, 1 = Обычный, 2 = Большой, 3 = Огромный
static var _settings_loaded: bool = false

static func load_settings() -> void:
	if _settings_loaded:
		return
	_settings_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		music_volume = clampf(float(cfg.get_value("audio", "music_volume", 0.75)), 0.0, 1.0)
		sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 0.85)), 0.0, 1.0)
		haptics_enabled = bool(cfg.get_value("gameplay", "haptics_enabled", true))
		fast_text = bool(cfg.get_value("gameplay", "fast_text", false))
		silent_updates = bool(cfg.get_value("updates", "silent_updates", true))
		var ch := String(cfg.get_value("updates", "channel", "release"))
		update_channel = "debug" if ch == "debug" else "release"
		font_size_index = clampi(int(cfg.get_value("ui", "font_size_index", 1)), 0, 3)

static func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("gameplay", "haptics_enabled", haptics_enabled)
	cfg.set_value("gameplay", "fast_text", fast_text)
	cfg.set_value("updates", "silent_updates", silent_updates)
	cfg.set_value("updates", "channel", update_channel)
	cfg.set_value("ui", "font_size_index", font_size_index)
	cfg.save(SETTINGS_PATH)

static func trigger_haptic(duration_ms: int = 28) -> void:
	if not haptics_enabled:
		return
	if OS.has_feature("android") or OS.has_feature("ios") or DisplayServer.is_touchscreen_available():
		Input.vibrate_handheld(duration_ms)

static func has_save() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	return not load_game().is_empty()

static func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

static func save_game(data: Dictionary) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()

static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var raw: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		return parsed
	return {}
