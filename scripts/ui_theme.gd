class_name UITheme
extends RefCounted

# Unified warm 32-color cozy dark-fantasy palette
const COL_BG_DARK := Color("#1a110d")
const COL_WOOD_DARK := Color("#2b1b14")
const COL_WOOD_MID := Color("#3d261c")
const COL_WOOD_LIGHT := Color("#5c3a28")
const COL_BORDER_GOLD := Color("#c89848")
const COL_BORDER_DIM := Color("#7a5538")
const COL_PARCHMENT := Color("#ebd7b2")
const COL_PARCHMENT_DARK := Color("#cdb07e")
const COL_INK := Color("#2a1912")
const COL_TEXT_LIGHT := Color("#f6ebd4")
const COL_TEXT_MUTED := Color("#cbb593")
const COL_AMBER := Color("#f5a642")
const COL_GOLD := Color("#f7d060")
const COL_CYAN := Color("#4de8e8")
const COL_GOOD := Color("#6be89e")
const COL_BAD := Color("#ff6159")
const COL_VELVET := Color("#1b1318")
const COL_WAX_RED := Color("#8c1e20")

static var _font_bold: FontVariation
static var _font_regular: FontVariation
static var _font_pixel: FontVariation
static var _atlas_cache: Dictionary = {}

# Global UI font scale (0 = Мелкий, 1 = Обычный, 2 = Большой, 3 = Огромный)
const FONT_SCALES := [1.0, 1.15, 1.3, 1.5]
const FONT_SIZE_NAMES := ["Мелкий", "Обычный", "Большой", "Огромный"]
static var font_scale: float = 1.15

static func get_scale_for_index(idx: int) -> float:
	return float(FONT_SCALES[clampi(idx, 0, FONT_SCALES.size() - 1)])

static func get_scale_name(idx: int) -> String:
	return String(FONT_SIZE_NAMES[clampi(idx, 0, FONT_SIZE_NAMES.size() - 1)])

static func fs(base: int) -> int:
	return maxi(9, int(round(float(base) * font_scale)))

# Applies a scaled font size override and remembers the base size so the whole
# UI can be rescaled live without rebuilding.
static func set_font_size(ctrl: Control, base: int) -> void:
	ctrl.set_meta("ui_base_font_size", base)
	ctrl.add_theme_font_size_override("font_size", fs(base))

static func apply_font_scale(root: Node) -> void:
	ThemeDB.fallback_font_size = fs(16)
	_rescale_node(root)

static func _rescale_node(node: Node) -> void:
	if node is Control and node.has_meta("ui_base_font_size"):
		var base: int = int(node.get_meta("ui_base_font_size"))
		(node as Control).add_theme_font_size_override("font_size", fs(base))
	for child in node.get_children():
		_rescale_node(child)

static func get_font_bold() -> FontVariation:
	if _font_bold == null:
		_font_bold = _make_font("res://assets/fonts/Spectral-Bold.ttf")
	return _font_bold

static func get_font_regular() -> FontVariation:
	if _font_regular == null:
		_font_regular = _make_font("res://assets/fonts/Spectral-Regular.ttf")
	return _font_regular

static func get_font_pixel() -> FontVariation:
	if _font_pixel == null:
		_font_pixel = _make_font("res://assets/fonts/PressStart2P-Regular.ttf")
	return _font_pixel

static func _make_font(ttf_path: String) -> FontVariation:
	var fv := FontVariation.new()
	if ResourceLoader.exists(ttf_path):
		fv.base_font = load(ttf_path)
	else:
		fv.base_font = load("res://assets/fonts/NotoSans-Bold.ttf")
	var fallbacks: Array[Font] = []
	if ResourceLoader.exists("res://assets/fonts/NotoSans-Bold.ttf"):
		fallbacks.append(load("res://assets/fonts/NotoSans-Bold.ttf"))
	if ResourceLoader.exists("res://assets/fonts/NotoSansSymbols2-Regular.ttf"):
		fallbacks.append(load("res://assets/fonts/NotoSansSymbols2-Regular.ttf"))
	if ResourceLoader.exists("res://assets/fonts/NotoEmoji-Regular.ttf"):
		fallbacks.append(load("res://assets/fonts/NotoEmoji-Regular.ttf"))
	fv.fallbacks = fallbacks
	return fv

static func make_panel_style(
	bg: Color,
	border: Color,
	border_w: int = 2,
	radius: int = 8,
	pad_h: int = 12,
	pad_v: int = 8
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	return sb

static func make_parchment_slip_style(pad_h: int = 12, pad_v: int = 5) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#ecd9b5")
	sb.border_color = Color("#7d5836")
	sb.set_border_width_all(2)
	sb.border_width_bottom = 3
	sb.set_corner_radius_all(4)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0.08, 0.04, 0.02, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	return sb

static func make_brass_plaque_style(pad_h: int = 10, pad_v: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#3a2614")
	sb.border_color = Color("#d4a24c")
	sb.set_border_width_all(2)
	sb.border_width_top = 2
	sb.border_width_bottom = 3
	sb.set_corner_radius_all(6)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	return sb

static func make_stone_tile_style(bg: Color, border: Color, border_w: int = 2, pad_h: int = 5, pad_v: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = border_w
	sb.border_width_right = border_w
	sb.border_width_top = border_w
	sb.border_width_bottom = border_w + 2
	sb.set_corner_radius_all(7)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	return sb

static func style_button(btn: Button, bg: Color, border: Color, font_size: int = 20, text_col: Color = COL_TEXT_LIGHT) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", get_font_bold())
	set_font_size(btn, font_size)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", COL_GOLD)
	btn.add_theme_color_override("font_disabled_color", Color(0.6, 0.55, 0.5, 0.7))
	btn.add_theme_stylebox_override("normal", make_panel_style(bg, border, 2, 8, 14, 10))
	btn.add_theme_stylebox_override("hover", make_panel_style(bg.lightened(0.14), border.lightened(0.18), 2, 8, 14, 10))
	btn.add_theme_stylebox_override("pressed", make_panel_style(bg.darkened(0.15), COL_GOLD, 3, 8, 14, 10))
	btn.add_theme_stylebox_override("disabled", make_panel_style(bg.darkened(0.35), border.darkened(0.35), 2, 8, 14, 10))

static func style_parchment_button(btn: Button, font_size: int = 16) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", get_font_bold())
	set_font_size(btn, font_size)
	btn.add_theme_color_override("font_color", Color("#3b2112"))
	btn.add_theme_color_override("font_hover_color", Color("#1e0e06"))
	btn.add_theme_color_override("font_pressed_color", Color("#6e2219"))
	var n := make_parchment_slip_style(12, 6)
	var h := make_parchment_slip_style(12, 6)
	h.bg_color = Color("#f6e6c6")
	h.border_color = Color("#a87b48")
	var p := make_parchment_slip_style(12, 6)
	p.bg_color = Color("#d9be90")
	p.border_color = Color("#8c3a2b")
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", p)

static func get_sheet_cell(sheet_path: String, cols: int, index: int) -> Texture2D:
	var key := "%s:%d:%d" % [sheet_path, cols, index]
	if _atlas_cache.has(key):
		return _atlas_cache[key]
	if not ResourceLoader.exists(sheet_path):
		return null
	var base_tex: Texture2D = load(sheet_path)
	if base_tex == null:
		return null
	var fw: float = float(base_tex.get_width()) / float(maxi(cols, 1))
	var fh: float = float(base_tex.get_height())
	var atlas := AtlasTexture.new()
	atlas.atlas = base_tex
	atlas.region = Rect2(fw * float(index), 0.0, fw, fh)
	_atlas_cache[key] = atlas
	return atlas

static func get_sheet_region(sheet_path: String, region: Rect2) -> Texture2D:
	var key := "%s:r:%d:%d:%d:%d" % [sheet_path, int(region.position.x), int(region.position.y), int(region.size.x), int(region.size.y)]
	if _atlas_cache.has(key):
		return _atlas_cache[key]
	if not ResourceLoader.exists(sheet_path):
		return null
	var base_tex: Texture2D = load(sheet_path)
	if base_tex == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = base_tex
	atlas.region = region
	_atlas_cache[key] = atlas
	return atlas

