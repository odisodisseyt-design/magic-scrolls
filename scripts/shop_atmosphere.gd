class_name ShopAtmosphere
extends Control

# Renders dynamic window weather (clear dusk, twilight, rain, thunderstorm with lightning
# flashes & wind-swaying trees) strictly clipped to the exterior glass panes of
# shop_interior_bg.png, plus interior warm hearth/candle flickering light pools,
# floating candlelit dust motes, and rising steam from potion bottles.

signal weather_changed(weather_id: String)
signal time_of_day_changed(time_id: String)
signal lightning_flashed()

const WEATHER_CLEAR := "clear"
const WEATHER_OVERCAST := "overcast"
const WEATHER_TWILIGHT := "twilight"
const WEATHER_RAIN := "rain"
const WEATHER_THUNDERSTORM := "thunderstorm"

const TIME_DAY := "day"
const TIME_EVENING := "evening"
const TIME_NIGHT := "night"

# Exact native size of assets/backgrounds/shop_interior_bg.png (1376x768)
const BG_TEX_SIZE := Vector2(1376.0, 768.0)

# Exact normalized glass pane rects (u, v, uw, vh) inside shop_interior_bg.png
# so exterior scenery, rain, trees, tint, and window lightning are hardware-clipped strictly
# to the window/door glass openings and never leak inside the shop or onto wood frames.
const EXTERIOR_GLASS_PANES: Array[Rect2] = [
	# Bay window column 1 (leftmost narrow panes)
	Rect2(0.6920, 0.3490, 0.0155, 0.0820),
	Rect2(0.6930, 0.4490, 0.0145, 0.1100),
	Rect2(0.6940, 0.5755, 0.0135, 0.0840),
	# Bay window column 2
	Rect2(0.7166, 0.3359, 0.0196, 0.0911),
	Rect2(0.7166, 0.4401, 0.0189, 0.1224),
	Rect2(0.7166, 0.5781, 0.0189, 0.0951),
	# Bay window column 3
	Rect2(0.7456, 0.3242, 0.0116, 0.0951),
	Rect2(0.7456, 0.4336, 0.0116, 0.1289),
	Rect2(0.7456, 0.5820, 0.0116, 0.0990),
	# Bay window column 4
	Rect2(0.7667, 0.3138, 0.0116, 0.0990),
	Rect2(0.7667, 0.4297, 0.0116, 0.1367),
	Rect2(0.7667, 0.5859, 0.0116, 0.1068),
	# Bay window side return panes
	Rect2(0.8103, 0.2982, 0.0305, 0.1068),
	Rect2(0.8103, 0.4258, 0.0305, 0.1432),
	Rect2(0.8110, 0.5898, 0.0298, 0.1146),
	# Door top transom window (4 perspective-stepped strips matching the slanted wood frame)
	Rect2(0.8874, 0.1315, 0.0233, 0.1042),
	Rect2(0.9106, 0.1133, 0.0233, 0.1107),
	Rect2(0.9339, 0.0938, 0.0233, 0.1146),
	Rect2(0.9571, 0.0755, 0.0233, 0.1211),
	# Door glass column 1
	Rect2(0.8997, 0.3216, 0.0203, 0.1133),
	Rect2(0.8997, 0.4518, 0.0203, 0.1367),
	Rect2(0.8997, 0.6068, 0.0203, 0.1081),
	# Door glass column 2
	Rect2(0.9310, 0.3021, 0.0349, 0.1250),
	Rect2(0.9310, 0.4440, 0.0349, 0.1471),
	Rect2(0.9310, 0.6120, 0.0349, 0.1224),
]

const CUSTOM_WINDOW_EXTERIOR_RECT := Rect2(0.675, 0.050, 0.320, 0.700)

# Exact normalized glass-opening bounding rects per custom window style so exterior sky,
# scenery, falling rain, glass raindrops, and lightning stay strictly behind each frame's opaque
# alpha mask without leaking onto the ceiling or adjacent wall.
const CUSTOM_WINDOW_STYLE_RECTS := {
	"windows_pointed": [
		Rect2(0.704, 0.195, 0.141, 0.507), # Arched bay window + top trefoils
		Rect2(0.895, 0.178, 0.074, 0.443), # Arched door glass + top trefoil
	],
	"windows_stained": [
		Rect2(0.685, 0.296, 0.163, 0.410), # Bay stained glass
		Rect2(0.885, 0.115, 0.048, 0.138), # Door transom left
		Rect2(0.933, 0.085, 0.050, 0.168), # Door transom right
		Rect2(0.895, 0.298, 0.074, 0.440), # Door stained glass
	],
	"windows_porthole": [
		Rect2(0.706, 0.401, 0.042, 0.190), # Bay round porthole
		Rect2(0.911, 0.421, 0.037, 0.119), # Door round porthole
	],
}

var current_weather: String = WEATHER_CLEAR
var current_time_of_day: String = TIME_DAY
var current_window_style: String = "windows_standard"
var current_ceiling_style: String = "ceiling_rough_beams"
var current_walls_style: String = "walls_warm_wood"
var current_countertop_style: String = "countertop_worn_oak"
var current_theme_id: String = "default"
var current_lighting_tier: int = 1
var dust_motes: Array[Dictionary] = []
var rain_drops: Array[Dictionary] = []
var glass_droplets: Array[Dictionary] = []
var steam_puffs: Array[Dictionary] = []
var ceiling_stars: Array[Dictionary] = []
var window_tint: Color = Color(0.95, 0.65, 0.32, 0.06)
var show_window_tint: bool = true

var _time: float = 0.0
var _lightning_alpha: float = 0.0
var _lightning_timer: float = -1.0
var _lightning_duration: float = 0.58
var _lightning_double: bool = true
var _lightning_intensity: float = 1.0
var _lightning_bolt_u: float = 0.76
var _lightning_bolt_seed: float = 0.0
var _lightning_cooldown: float = 4.5
var _breeze_boost: float = 0.0
var _window_flash: float = 0.0
var _breeze_tween: Tween
var _weather_initialized: bool = false
var _tod_initialized: bool = false

var _ext_viewport: SubViewport
var _ext_scenery: ExteriorScenery
var _exterior_root: Control
var _pane_nodes: Array[_ExteriorGlassPane] = []
var _custom_panes: Array[_ExteriorGlassPane] = []
var _window_frame_overlay: TextureRect
var _interior_fx_layer: _InteriorFxLayer
var _bg_draw_offset: Vector2 = Vector2.ZERO
var _bg_draw_size: Vector2 = BG_TEX_SIZE

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_init_motes()
	_init_rain()
	_init_glass_droplets()
	_init_steam()
	_init_ceiling_stars()
	_build_exterior_panes()
	call_deferred("_layout_exterior_panes")

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout_exterior_panes()

func _build_exterior_panes() -> void:
	# Dedicated native-resolution pixel-art SubViewport for the exterior world
	_ext_viewport = SubViewport.new()
	_ext_viewport.name = "ExteriorSceneryViewport"
	_ext_viewport.size = Vector2i(ExteriorScenery.CANVAS_W, ExteriorScenery.CANVAS_H)
	_ext_viewport.transparent_bg = false
	_ext_viewport.disable_3d = true
	_ext_viewport.snap_2d_transforms_to_pixel = true
	_ext_viewport.snap_2d_vertices_to_pixel = true
	_ext_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_ext_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_ext_viewport)

	_ext_scenery = ExteriorScenery.new()
	_ext_scenery.name = "ExteriorScenery"
	_ext_viewport.add_child(_ext_scenery)
	_ext_scenery.set_atmosphere(current_time_of_day, current_weather, true)

	_exterior_root = Control.new()
	_exterior_root.name = "ExteriorWeatherClip"
	_exterior_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_exterior_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_exterior_root.clip_contents = true
	add_child(_exterior_root)

	_pane_nodes.clear()
	for i in range(EXTERIOR_GLASS_PANES.size()):
		var pane := _ExteriorGlassPane.new()
		pane.owner_atmo = self
		pane.uv_rect = EXTERIOR_GLASS_PANES[i]
		pane.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pane.clip_contents = true
		pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_exterior_root.add_child(pane)
		_pane_nodes.append(pane)

	# Pool of exterior panes used behind custom window frames (alpha cutouts mask scenery, rain & droplets pixel-accurately)
	_custom_panes.clear()
	for _ci in range(4):
		var cp := _ExteriorGlassPane.new()
		cp.owner_atmo = self
		cp.draw_opaque_sky = true
		cp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cp.clip_contents = true
		cp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cp.visible = false
		_exterior_root.add_child(cp)
		_custom_panes.append(cp)

	# Custom Window & Door frame layer sits ABOVE exterior scenery/rain/droplets and BELOW interior dust/hearth glow
	_window_frame_overlay = TextureRect.new()
	_window_frame_overlay.name = "WindowFrameOverlay"
	_window_frame_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_window_frame_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_window_frame_overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_window_frame_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_window_frame_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window_frame_overlay.visible = false
	add_child(_window_frame_overlay)

	# Interior dust motes, steam wisps, window light shafts, lightning spill, and warm hearth glow draw ABOVE the window frame
	_interior_fx_layer = _InteriorFxLayer.new()
	_interior_fx_layer.owner_atmo = self
	_interior_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_interior_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_interior_fx_layer)

func set_window_style(style_id: String) -> void:
	current_window_style = style_id
	if _window_frame_overlay == null:
		return
	var tex_path: String = InteriorLayers.get_texture_path(style_id)
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		_window_frame_overlay.texture = load(tex_path)
		_window_frame_overlay.visible = true
	else:
		_window_frame_overlay.texture = null
		_window_frame_overlay.visible = false
	_layout_exterior_panes()
	_redraw_all()

func set_interior_lighting_context(
	walls_id: String,
	ceiling_id: String,
	countertop_id: String,
	theme_id: String,
	lighting_tier: int
) -> void:
	current_walls_style = walls_id
	current_ceiling_style = ceiling_id
	current_countertop_style = countertop_id
	current_theme_id = theme_id
	current_lighting_tier = clampi(lighting_tier, 1, 4)
	_redraw_all()

func _layout_exterior_panes() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	# Exact STRETCH_KEEP_ASPECT_COVERED transform of shop_interior_bg.png onto this Control
	var sx: float = size.x / BG_TEX_SIZE.x
	var sy: float = size.y / BG_TEX_SIZE.y
	var s: float = maxf(sx, sy)
	_bg_draw_size = BG_TEX_SIZE * s
	_bg_draw_offset = (size - _bg_draw_size) * 0.5
	var view_rect := Rect2(Vector2.ZERO, size)
	var exterior_active: bool = show_window_tint or current_weather == WEATHER_RAIN or current_weather == WEATHER_THUNDERSTORM
	var using_custom_window: bool = (_window_frame_overlay != null and _window_frame_overlay.visible)

	for i in range(_pane_nodes.size()):
		var uv: Rect2 = EXTERIOR_GLASS_PANES[i]
		var px: float = _bg_draw_offset.x + uv.position.x * _bg_draw_size.x
		var py: float = _bg_draw_offset.y + uv.position.y * _bg_draw_size.y
		var pw: float = maxf(1.0, uv.size.x * _bg_draw_size.x)
		var ph: float = maxf(1.0, uv.size.y * _bg_draw_size.y)
		var pane: _ExteriorGlassPane = _pane_nodes[i]
		pane.uv_rect = uv
		pane.position = Vector2(px, py)
		pane.size = Vector2(pw, ph)
		pane.visible = (not using_custom_window) and exterior_active and view_rect.intersects(Rect2(pane.position, pane.size))
		if pane.visible:
			pane.queue_redraw()

	var style_rects: Array = CUSTOM_WINDOW_STYLE_RECTS.get(current_window_style, [CUSTOM_WINDOW_EXTERIOR_RECT])
	for ci in range(_custom_panes.size()):
		var cp: _ExteriorGlassPane = _custom_panes[ci]
		if using_custom_window and ci < style_rects.size():
			var uv_c: Rect2 = style_rects[ci]
			cp.uv_rect = uv_c
			cp.position = Vector2(
				_bg_draw_offset.x + uv_c.position.x * _bg_draw_size.x,
				_bg_draw_offset.y + uv_c.position.y * _bg_draw_size.y
			)
			cp.size = Vector2(
				maxf(1.0, uv_c.size.x * _bg_draw_size.x),
				maxf(1.0, uv_c.size.y * _bg_draw_size.y)
			)
			cp.visible = view_rect.intersects(Rect2(cp.position, cp.size))
			if cp.visible:
				cp.queue_redraw()
		else:
			cp.visible = false

func _uv_to_local(uv: Vector2) -> Vector2:
	return _bg_draw_offset + Vector2(uv.x * _bg_draw_size.x, uv.y * _bg_draw_size.y)

func _init_motes() -> void:
	dust_motes.clear()
	for i in range(38):
		dust_motes.append({
			"nx": randf_range(0.03, 0.96),
			"ny": randf_range(0.06, 0.84),
			"vx": randf_range(-0.008, 0.012),
			"vy": randf_range(-0.015, -0.004),
			"phase": randf() * TAU,
			"speed": randf_range(1.2, 2.8),
			"sz": 2.0 if randf() < 0.65 else 3.0,
			"warm": randf() < 0.78,
		})

func _init_ceiling_stars() -> void:
	ceiling_stars.clear()
	for i in range(18):
		ceiling_stars.append({
			"nx": randf_range(0.06, 0.82),
			"ny": randf_range(0.02, 0.19),
			"phase": randf() * TAU,
			"speed": randf_range(1.5, 3.6),
			"sz": 2.0 if (i % 3 != 0) else 3.0,
		})

func _init_rain() -> void:
	rain_drops.clear()
	for i in range(56):
		rain_drops.append({
			"nx": randf_range(0.68, 1.02),
			"ny": randf_range(0.04, 0.76),
			"spd": randf_range(0.55, 0.98),
			"len": randf_range(10.0, 19.0),
			"alpha": randf_range(0.36, 0.74),
		})

func _init_glass_droplets() -> void:
	glass_droplets.clear()
	# Zone 0: Bay window panes (24 droplets)
	for _i in range(24):
		glass_droplets.append(_make_glass_droplet(0, true))
	# Zone 1: Bay circular porthole focal area (6 droplets)
	for _i in range(6):
		glass_droplets.append(_make_glass_droplet(1, true))
	# Zone 2: Door & transom panes (12 droplets)
	for _i in range(12):
		glass_droplets.append(_make_glass_droplet(2, true))
	# Zone 3: Door circular porthole focal area (4 droplets)
	for _i in range(4):
		glass_droplets.append(_make_glass_droplet(3, true))

func _make_glass_droplet(zone: int, random_y: bool) -> Dictionary:
	var nx: float = 0.75
	var ny: float = 0.35
	match zone:
		0:
			nx = randf_range(0.692, 0.842)
			ny = randf_range(0.24, 0.69) if random_y else randf_range(0.23, 0.38)
		1:
			nx = randf_range(0.710, 0.744)
			ny = randf_range(0.41, 0.58) if random_y else randf_range(0.405, 0.455)
		2:
			nx = randf_range(0.888, 0.974)
			ny = randf_range(0.08, 0.71) if random_y else randf_range(0.07, 0.34)
		3:
			nx = randf_range(0.915, 0.943)
			ny = randf_range(0.425, 0.530) if random_y else randf_range(0.422, 0.452)
	var is_sliding: bool = randf() < 0.45
	return {
		"zone": zone,
		"nx": nx,
		"ny": ny,
		"sz": 3.0 if randf() < 0.35 else 2.0,
		"sliding": is_sliding,
		"state_timer": randf_range(0.45, 2.2),
		"vy": randf_range(0.030, 0.074),
		"wobble": randf() * TAU,
		"trail": randf_range(4.0, 14.0) if is_sliding else randf_range(0.0, 4.0),
		"alpha": randf_range(0.62, 0.90),
	}

func _init_steam() -> void:
	steam_puffs.clear()
	# Origin normalized positions matching the counter potion vials & shelf bottles
	var origins: Array[Vector2] = [
		Vector2(0.67, 0.74),
		Vector2(0.71, 0.76),
		Vector2(0.28, 0.45),
		Vector2(0.53, 0.42),
	]
	for i in range(16):
		var o: Vector2 = origins[i % origins.size()]
		steam_puffs.append({
			"ox": o.x + randf_range(-0.018, 0.018),
			"oy": o.y,
			"age": randf(),
			"spd": randf_range(0.26, 0.42),
			"phase": randf() * TAU,
			"cyan": (i % 2 == 0),
		})

func set_day_phase(day_num: int) -> void:
	var cycle: int = (day_num - 1) % 4
	if cycle == 0:
		set_weather(WEATHER_CLEAR)
	elif cycle == 1:
		set_weather(WEATHER_TWILIGHT)
	elif cycle == 2:
		set_weather(WEATHER_RAIN)
	else:
		set_weather(WEATHER_THUNDERSTORM)

func set_time_of_day(time_id: String, instant: bool = false) -> void:
	var clean_id: String = time_id
	if clean_id != TIME_DAY and clean_id != TIME_EVENING and clean_id != TIME_NIGHT:
		clean_id = TIME_DAY
	if _tod_initialized and current_time_of_day == clean_id and not instant:
		return
	_tod_initialized = true
	current_time_of_day = clean_id
	_update_window_tint()
	if _ext_scenery != null:
		_ext_scenery.set_atmosphere(current_time_of_day, current_weather, instant)
	time_of_day_changed.emit(current_time_of_day)
	_redraw_all()

func set_weather(weather_id: String, instant: bool = false) -> void:
	if _weather_initialized and current_weather == weather_id and not instant:
		return
	_weather_initialized = true
	current_weather = weather_id
	if current_weather == WEATHER_THUNDERSTORM:
		_lightning_cooldown = randf_range(2.0, 4.2)
	_update_window_tint()
	if _ext_scenery != null:
		_ext_scenery.set_atmosphere(current_time_of_day, current_weather, instant)
	_layout_exterior_panes()
	weather_changed.emit(current_weather)
	_redraw_all()

func _update_window_tint() -> void:
	# Subtle glass sheen over the pixel-art exterior scenery so the glass feels tangible without muddying art
	match current_weather:
		WEATHER_CLEAR:
			if current_time_of_day == TIME_NIGHT:
				window_tint = Color(0.28, 0.38, 0.72, 0.08)
			elif current_time_of_day == TIME_EVENING:
				window_tint = Color(0.98, 0.64, 0.34, 0.07)
			else:
				window_tint = Color(0.96, 0.92, 0.78, 0.05)
		WEATHER_OVERCAST, WEATHER_TWILIGHT:
			window_tint = Color(0.42, 0.48, 0.66, 0.08)
		WEATHER_RAIN:
			window_tint = Color(0.24, 0.46, 0.64, 0.12)
		WEATHER_THUNDERSTORM:
			window_tint = Color(0.14, 0.24, 0.40, 0.16)

func is_stormy() -> bool:
	return current_weather == WEATHER_THUNDERSTORM

func get_time_of_day_label_ru() -> String:
	match current_time_of_day:
		TIME_DAY:
			return "День"
		TIME_EVENING:
			return "Вечер"
		TIME_NIGHT:
			return "Ночь"
	return "День"

func get_weather_label_ru() -> String:
	match current_weather:
		WEATHER_CLEAR:
			if current_time_of_day == TIME_NIGHT:
				return "Ясная ночь"
			elif current_time_of_day == TIME_EVENING:
				return "Ясный вечер"
			return "Ясный день"
		WEATHER_OVERCAST, WEATHER_TWILIGHT:
			if current_time_of_day == TIME_NIGHT:
				return "Облачная ночь"
			elif current_time_of_day == TIME_EVENING:
				return "Ветреный вечер"
			return "Пасмурно"
		WEATHER_RAIN:
			return "Дождь"
		WEATHER_THUNDERSTORM:
			return "Гроза"
	return "Ясно"

func trigger_lightning_flash() -> void:
	_lightning_timer = 0.0
	_lightning_double = randf() < 0.72
	_lightning_duration = 0.62 if _lightning_double else 0.42
	_lightning_intensity = randf_range(0.72, 1.0)
	_lightning_bolt_u = randf_range(0.718, 0.832) if randf() < 0.75 else randf_range(0.905, 0.958)
	_lightning_bolt_seed = randf() * 100.0
	_lightning_alpha = 0.78 * _lightning_intensity
	lightning_flashed.emit()

func trigger_window_breeze() -> void:
	if _breeze_tween != null and _breeze_tween.is_valid():
		_breeze_tween.kill()
	_breeze_boost = 1.0
	_window_flash = 0.42
	_breeze_tween = create_tween()
	_breeze_tween.parallel().tween_property(self, "_breeze_boost", 0.0, 1.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_breeze_tween.parallel().tween_property(self, "_window_flash", 0.0, 0.65).set_ease(Tween.EASE_OUT)
	# Gust of wind shakes loose clinging raindrops on the glass
	if current_weather == WEATHER_RAIN or current_weather == WEATHER_THUNDERSTORM:
		for gd in glass_droplets:
			if randf() < 0.55:
				gd["sliding"] = true
				gd["state_timer"] = randf_range(0.7, 1.6)
	if current_weather == WEATHER_THUNDERSTORM and _lightning_alpha <= 0.05:
		trigger_lightning_flash()

func _process(delta: float) -> void:
	_time += delta

	# Dust motes (stirred gently when window breeze is triggered)
	var breeze_push: float = -0.055 * _breeze_boost
	for m in dust_motes:
		var nx: float = float(m["nx"]) + (float(m["vx"]) + breeze_push + sin(_time * 0.7 + float(m["phase"])) * 0.004) * delta
		var ny: float = float(m["ny"]) + (float(m["vy"]) - 0.014 * _breeze_boost) * delta
		if ny < 0.05:
			ny = 0.85
			nx = randf_range(0.05, 0.95)
		if nx < 0.02:
			nx = 0.96
		elif nx > 0.98:
			nx = 0.04
		m["nx"] = nx
		m["ny"] = ny

	# Rain drops & glass droplets during rain or thunderstorm (in shop_interior_bg texture UV space)
	if current_weather == WEATHER_RAIN or current_weather == WEATHER_THUNDERSTORM:
		var is_storm: bool = (current_weather == WEATHER_THUNDERSTORM)
		var wind_dx: float = (-0.22 if is_storm else -0.11) - 0.18 * _breeze_boost
		var spd_mult: float = (1.45 if is_storm else 1.0) + 0.55 * _breeze_boost
		for d in rain_drops:
			var ny: float = float(d["ny"]) + float(d["spd"]) * spd_mult * delta
			var nx: float = float(d["nx"]) + wind_dx * delta
			if ny > 0.76 or nx < 0.67:
				ny = randf_range(0.02, 0.28)
				nx = randf_range(0.69, 1.04)
			d["nx"] = nx
			d["ny"] = ny

		# Stick-slip glass raindrops sliding down the window panes
		var drop_spd_mult: float = (1.50 if is_storm else 1.0) + 0.75 * _breeze_boost
		for gd in glass_droplets:
			var st: float = float(gd["state_timer"]) - delta
			var sliding: bool = bool(gd["sliding"])
			if st <= 0.0:
				sliding = not sliding
				if sliding:
					st = randf_range(0.65, 2.0)
				else:
					st = randf_range(0.45, 1.8 if not is_storm else 1.1)
				gd["sliding"] = sliding
			gd["state_timer"] = st

			var ny_g: float = float(gd["ny"])
			var nx_g: float = float(gd["nx"])
			var trail: float = float(gd["trail"])
			if sliding:
				var vy: float = float(gd["vy"]) * drop_spd_mult
				ny_g += vy * delta
				# Subtle wind/surface-tension horizontal drift while sliding
				nx_g += sin(_time * 4.5 + float(gd["wobble"]) + ny_g * 28.0) * 0.0022 * delta
				trail = minf(20.0 if is_storm else 15.0, trail + delta * 18.0)
			else:
				# Wet streak slowly evaporates while bead pauses
				trail = maxf(0.0, trail - delta * 6.5)

			var zone: int = int(gd["zone"])
			var max_y: float = 0.72
			if zone == 1:
				max_y = 0.592
			elif zone == 3:
				max_y = 0.542
			if ny_g > max_y:
				var fresh: Dictionary = _make_glass_droplet(zone, false)
				gd["nx"] = fresh["nx"]
				gd["ny"] = fresh["ny"]
				gd["sz"] = fresh["sz"]
				gd["sliding"] = fresh["sliding"]
				gd["state_timer"] = fresh["state_timer"]
				gd["vy"] = fresh["vy"]
				gd["wobble"] = fresh["wobble"]
				gd["trail"] = 0.0
				gd["alpha"] = fresh["alpha"]
			else:
				gd["nx"] = nx_g
				gd["ny"] = ny_g
				gd["trail"] = trail

	# Periodic subtle lightning in thunderstorm
	if current_weather == WEATHER_THUNDERSTORM:
		_lightning_cooldown -= delta
		if _lightning_cooldown <= 0.0:
			trigger_lightning_flash()
			_lightning_cooldown = randf_range(5.5, 11.5)

	# Multi-pulse lightning envelope (quick strike + optional dimmer after-flash + smooth decay)
	if _lightning_timer >= 0.0:
		_lightning_timer += delta
		var t: float = _lightning_timer
		var env: float = 0.0
		if t < 0.035:
			env = lerpf(0.35, 1.0, t / 0.035)
		elif t < 0.14:
			env = lerpf(1.0, 0.22, (t - 0.035) / 0.105)
		elif _lightning_double and t < 0.20:
			env = lerpf(0.22, 0.72, (t - 0.14) / 0.06)
		elif _lightning_double and t < _lightning_duration:
			var frac: float = (t - 0.20) / maxf(0.01, _lightning_duration - 0.20)
			env = 0.72 * pow(1.0 - frac, 1.9)
		elif not _lightning_double and t < _lightning_duration:
			var frac2: float = (t - 0.14) / maxf(0.01, _lightning_duration - 0.14)
			env = 0.22 * pow(1.0 - frac2, 1.6)
		else:
			_lightning_timer = -1.0
			env = 0.0
		_lightning_alpha = clampf(env * _lightning_intensity, 0.0, 1.0)
	elif _lightning_alpha > 0.0:
		_lightning_alpha = maxf(0.0, _lightning_alpha - delta * 4.0)

	# Rising steam from potion bottles
	for s in steam_puffs:
		var age: float = float(s["age"]) + float(s["spd"]) * delta
		if age >= 1.0:
			age = 0.0
		s["age"] = age

	# Step pixel-art exterior scenery & disable SubViewport GPU work when hidden
	if _ext_viewport != null:
		var vis_now: bool = is_visible_in_tree() and (show_window_tint or current_weather == WEATHER_RAIN or current_weather == WEATHER_THUNDERSTORM)
		_ext_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if vis_now else SubViewport.UPDATE_DISABLED
		if vis_now and _ext_scenery != null:
			_ext_scenery.update_scene(delta, _breeze_boost, _lightning_alpha, _lightning_bolt_u, _lightning_bolt_seed)

	_redraw_all()

func _redraw_all() -> void:
	for pane in _pane_nodes:
		if pane.visible:
			pane.queue_redraw()
	for cp in _custom_panes:
		if cp.visible:
			cp.queue_redraw()
	if _interior_fx_layer != null:
		_interior_fx_layer.queue_redraw()

func _draw_exterior_pane(pane: _ExteriorGlassPane) -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var origin: Vector2 = pane.position
	var is_stained: bool = (current_window_style == "windows_stained")

	# 1. Crisp nearest-neighbor slice of the native pixel-art ExteriorScenery SubViewport
	var ext_tex: Texture2D = _ext_viewport.get_texture() if _ext_viewport != null else null
	if ext_tex != null and pane.uv_rect.size.x > 0.0 and pane.uv_rect.size.y > 0.0:
		var ext_uv: Rect2 = ExteriorScenery.EXTERIOR_UV_RECT
		var u0: float = (pane.uv_rect.position.x - ext_uv.position.x) / ext_uv.size.x
		var v0: float = (pane.uv_rect.position.y - ext_uv.position.y) / ext_uv.size.y
		var uw: float = pane.uv_rect.size.x / ext_uv.size.x
		var vh: float = pane.uv_rect.size.y / ext_uv.size.y
		var src := Rect2(
			u0 * float(ExteriorScenery.CANVAS_W),
			v0 * float(ExteriorScenery.CANVAS_H),
			uw * float(ExteriorScenery.CANVAS_W),
			vh * float(ExteriorScenery.CANVAS_H)
		)
		pane.draw_texture_rect_region(ext_tex, Rect2(Vector2.ZERO, pane.size), src)

	# 2. Subtle glass sheen, mood tint, lightning glass flash, and breeze reaction
	if show_window_tint:
		pane.draw_rect(Rect2(Vector2.ZERO, pane.size), window_tint)
		# Crisp subtle glass corner reflection highlight on non-stained panes
		if not is_stained and pane.size.x >= 6.0 and pane.size.y >= 10.0:
			pane.draw_rect(Rect2(1.0, 1.0, minf(2.0, pane.size.x * 0.25), minf(6.0, pane.size.y * 0.25)), Color(1.0, 0.98, 0.92, 0.09))

		if _lightning_alpha > 0.01:
			var sky_flash_a: float = _lightning_alpha * (0.48 if is_stained else 0.24)
			pane.draw_rect(Rect2(Vector2.ZERO, pane.size), Color(0.84, 0.93, 1.0, sky_flash_a))

		if _window_flash > 0.01:
			var shift_col := Color(0.74, 0.90, 1.0, _window_flash * 0.36) if (current_weather == WEATHER_RAIN or current_weather == WEATHER_THUNDERSTORM) else Color(1.0, 0.86, 0.56, _window_flash * 0.32)
			pane.draw_rect(Rect2(Vector2.ZERO, pane.size), shift_col)

	# 3. Pixel-art raindrops & sliding wet streaks directly on the window glass (kept crisp over exterior view)
	if current_weather == WEATHER_RAIN or current_weather == WEATHER_THUNDERSTORM:
		var alpha_boost: float = 1.25 if is_stained else 1.0
		var flash_glint: float = _lightning_alpha * 0.35
		for gd in glass_droplets:
			var wp: Vector2 = _uv_to_local(Vector2(float(gd["nx"]), float(gd["ny"])))
			var gx: float = floor(wp.x - origin.x)
			var gy: float = floor(wp.y - origin.y)
			var trail_len: float = floor(float(gd["trail"]))
			var sz: float = float(gd["sz"])
			# Quick reject if droplet + trail is completely outside this glass pane
			if gy + sz + 2.0 < 0.0 or gy - trail_len - 2.0 > pane.size.y or gx + sz + 2.0 < 0.0 or gx - 2.0 > pane.size.x:
				continue

			var base_a: float = clampf(float(gd["alpha"]) * alpha_boost + flash_glint, 0.0, 0.98)

			# Wet sliding streak above the droplet (stepped pixel segments fading upward)
			if trail_len >= 2.0:
				var seg_count: int = mini(6, int(ceil(trail_len / 3.0)))
				var seg_h: float = maxf(2.0, floor(trail_len / float(seg_count)))
				var wob: float = float(gd["wobble"])
				for si in range(seg_count):
					var fade: float = 1.0 - (float(si) / float(seg_count))
					var sx_off: float = floor(sin(wob + float(si) * 1.3) * 0.9)
					var sy_pos: float = gy - float(si + 1) * seg_h
					var streak_col := Color(0.80, 0.92, 1.0, base_a * 0.44 * fade)
					pane.draw_rect(Rect2(Vector2(gx + sx_off, sy_pos), Vector2(1.0 if sz <= 2.0 else 2.0, seg_h)), streak_col)

			# Subtle dark-blue bottom rim for glass depth
			pane.draw_rect(Rect2(Vector2(gx, gy + sz), Vector2(sz, 1.0)), Color(0.14, 0.25, 0.42, base_a * 0.65))
			# Main pixel-art water bead body
			pane.draw_rect(Rect2(Vector2(gx, gy), Vector2(sz, sz)), Color(0.68, 0.86, 1.0, base_a * 0.82))
			# Crisp 1x1 specular pixel highlight on top-left (catches candlelight & lightning)
			var glint_col := Color(0.96, 0.99, 1.0, minf(1.0, base_a + 0.15))
			pane.draw_rect(Rect2(Vector2(gx, gy), Vector2(1.0, 1.0)), glint_col)

func _draw_interior_fx(canvas: Control) -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return

	# 0. Subtle atmospheric mood grading & cozy dark-fantasy corner vignette
	# (keeps center bright and crisp while framing the shop edges in warm shadow)
	var mood_col := Color(0.05, 0.03, 0.015, 0.05)
	if current_time_of_day == TIME_EVENING:
		mood_col = Color(0.08, 0.04, 0.03, 0.09)
	elif current_time_of_day == TIME_NIGHT:
		mood_col = Color(0.03, 0.04, 0.14, 0.16)
	if current_weather == WEATHER_TWILIGHT or current_weather == WEATHER_OVERCAST:
		mood_col = mood_col.lerp(Color(0.05, 0.07, 0.16, maxf(mood_col.a, 0.12)), 0.5)
	elif current_weather == WEATHER_RAIN:
		mood_col = mood_col.lerp(Color(0.04, 0.09, 0.15, maxf(mood_col.a, 0.15)), 0.6)
	elif current_weather == WEATHER_THUNDERSTORM:
		mood_col = mood_col.lerp(Color(0.03, 0.06, 0.14, maxf(mood_col.a, 0.21)), 0.7)
	if current_walls_style == "walls_night_silk" or current_theme_id == "theme_observatory":
		mood_col = mood_col.lerp(Color(0.04, 0.05, 0.18, mood_col.a + 0.04), 0.45)
	elif current_theme_id == "theme_herbalist":
		mood_col = mood_col.lerp(Color(0.05, 0.10, 0.04, mood_col.a), 0.35)
	elif current_theme_id == "theme_capital_study":
		mood_col = mood_col.lerp(Color(0.12, 0.04, 0.04, mood_col.a + 0.02), 0.35)
	canvas.draw_rect(Rect2(Vector2.ZERO, size), mood_col)

	# Soft top & side shadow vignette bands for cozy candlelit depth
	var vig_h: float = size.y * 0.18
	for v in range(4):
		var va: float = 0.09 * (1.0 - float(v) / 4.0)
		canvas.draw_rect(Rect2(0.0, float(v) * (vig_h * 0.25), size.x, vig_h * 0.25), Color(0.03, 0.015, 0.01, va))

	# 1. Soft feathered diagonal window light shafts entering from the bay window
	var shaft_col := Color(1.0, 0.90, 0.62, 0.026)
	if current_time_of_day == TIME_EVENING:
		shaft_col = Color(1.0, 0.68, 0.36, 0.026)
	elif current_time_of_day == TIME_NIGHT:
		shaft_col = Color(0.56, 0.72, 1.0, 0.020)
	if current_weather == WEATHER_TWILIGHT or current_weather == WEATHER_OVERCAST:
		shaft_col = shaft_col.lerp(Color(0.62, 0.76, 1.0, 0.018), 0.55)
	elif current_weather == WEATHER_RAIN:
		shaft_col = Color(0.50, 0.72, 0.88, 0.016)
	elif current_weather == WEATHER_THUNDERSTORM:
		shaft_col = Color(0.70, 0.86, 1.0, 0.014 + _lightning_alpha * 0.075)
	var shaft_sway: float = sin(_time * 0.6) * 5.0 + _breeze_boost * 10.0
	for si in range(3):
		var spread: float = float(si) * 0.032
		var sc: Color = shaft_col
		sc.a = shaft_col.a * (1.0 - float(si) * 0.25)
		var shaft_poly := PackedVector2Array([
			Vector2(size.x * (0.69 - spread), size.y * 0.26),
			Vector2(size.x * (0.87 + spread), size.y * 0.22),
			Vector2(size.x * (0.64 + spread * 1.4) + shaft_sway, size.y * 0.94),
			Vector2(size.x * (0.38 - spread * 1.4) + shaft_sway, size.y * 0.94),
		])
		canvas.draw_colored_polygon(shaft_poly, sc)

	# Stained-glass jewel prism highlights when "Витраж" window layer is equipped
	if current_window_style == "windows_stained":
		var prism_pulse: float = 0.75 + 0.25 * sin(_time * 1.4) + _lightning_alpha * 0.85
		var prism_cols := [
			Color(1.0, 0.42, 0.36, 0.06 * prism_pulse),
			Color(0.36, 0.78, 1.0, 0.06 * prism_pulse),
			Color(1.0, 0.84, 0.32, 0.06 * prism_pulse),
		]
		for pi in range(prism_cols.size()):
			var pc := Vector2(size.x * (0.50 + float(pi) * 0.075) + shaft_sway * 0.5, size.y * (0.74 + float(pi) * 0.035))
			canvas.draw_circle(pc, 28.0, prism_cols[pi])

	# 2. Silky warm hearth / fireplace flickering bounce light on left wooden floor & wall
	var hearth_flicker: float = 0.84 + 0.12 * sin(_time * 7.8) + 0.06 * sin(_time * 17.3) + 0.03 * sin(_time * 26.5)
	var hearth_boost: float = 1.24 if (current_weather == WEATHER_THUNDERSTORM or current_weather == WEATHER_RAIN or current_time_of_day == TIME_NIGHT) else 1.05
	var hearth_center := Vector2(size.x * 0.06, size.y * 0.80)
	var h_rings := 16
	for i in range(h_rings, 0, -1):
		var frac: float = float(i) / float(h_rings)
		var hc := Color(1.0, 0.54, 0.18, 0.055 * pow(1.0 - frac, 1.7) * hearth_flicker * hearth_boost)
		canvas.draw_circle(hearth_center, 175.0 * frac * hearth_flicker, hc)

	# 3. Soft warm ambient pool over the wooden counter & potion shelf accents
	var counter_flicker: float = 0.90 + 0.10 * sin(_time * 5.6 + 1.2)
	var counter_glow_r: float = 150.0 + float(current_lighting_tier - 1) * 18.0
	var counter_pool_center := Vector2(size.x * 0.46, size.y * 0.90)
	var c_rings := 14
	for ci in range(c_rings, 0, -1):
		var cfrac: float = float(ci) / float(c_rings)
		var ccol := Color(1.0, 0.72, 0.30, 0.032 * pow(1.0 - cfrac, 1.8) * counter_flicker)
		canvas.draw_circle(counter_pool_center, counter_glow_r * cfrac, ccol)

	# Subtle brass specular glint along counter edge when brass inlay countertop is equipped
	if current_countertop_style == "countertop_brass_inlay":
		var glint_x: float = size.x * (0.28 + 0.44 * (0.5 + 0.5 * sin(_time * 1.1)))
		canvas.draw_circle(Vector2(glint_x, size.y * 0.92), 16.0, Color(1.0, 0.88, 0.48, 0.14 * counter_flicker))

	# Twinkling starlight sparkles under the ceiling when "Звёздный купол" or Observatory theme is active
	if current_ceiling_style == "ceiling_star_dome" or current_theme_id == "theme_observatory":
		for st in ceiling_stars:
			var twk: float = 0.25 + 0.75 * (0.5 + 0.5 * sin(_time * float(st["speed"]) + float(st["phase"])))
			var spx: float = floor(float(st["nx"]) * size.x)
			var spy: float = floor(float(st["ny"]) * size.y)
			var ssz: float = float(st["sz"])
			canvas.draw_rect(Rect2(Vector2(spx, spy), Vector2(ssz, ssz)), Color(1.0, 0.93, 0.64, 0.62 * twk))

	# 4. Rising pixel-art steam wisps from glowing potion vials
	for s in steam_puffs:
		var age: float = float(s["age"])
		var px: float = floor((float(s["ox"]) + sin(_time * 2.2 + float(s["phase"]) + age * 4.0) * 0.012) * size.x)
		var py: float = floor((float(s["oy"]) - age * 0.13) * size.y)
		var alpha: float = sin(age * PI) * 0.46
		var col: Color = Color(0.65, 0.96, 1.0, alpha) if bool(s["cyan"]) else Color(1.0, 0.90, 0.68, alpha)
		var sz: float = 3.0 if age < 0.5 else 4.0
		canvas.draw_rect(Rect2(Vector2(px, py), Vector2(sz, sz)), col)

	# 5. Floating candlelit dust motes
	for m in dust_motes:
		var pulse: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * float(m["speed"]) + float(m["phase"])))
		var base_col: Color = Color(1.0, 0.88, 0.56, 0.62 * pulse) if bool(m["warm"]) else Color(0.62, 0.94, 0.98, 0.48 * pulse)
		var px: float = floor(float(m["nx"]) * size.x)
		var py: float = floor(float(m["ny"]) * size.y)
		var sz: float = float(m["sz"])
		canvas.draw_rect(Rect2(Vector2(px, py), Vector2(sz, sz)), base_col)

	# 6. Soft directional cool-blue/white lightning spill onto nearby right interior wall & floor
	if _lightning_alpha > 0.01:
		# Radial cool glow radiating inward from the bay window onto right wall & sill
		var win_spill_center := Vector2(size.x * 0.80, size.y * 0.50)
		var l_rings := 10
		for li in range(l_rings, 0, -1):
			var lfrac: float = float(li) / float(l_rings)
			var la: float = _lightning_alpha * 0.036 * pow(1.0 - lfrac, 1.45)
			canvas.draw_circle(win_spill_center, size.x * 0.34 * lfrac, Color(0.76, 0.89, 1.0, la))

		# Cool bounce pool onto the wooden floor in front of the bay window & door
		var floor_spill_center := Vector2(size.x * 0.68, size.y * 0.86)
		for fi in range(8, 0, -1):
			var ffrac: float = float(fi) / 8.0
			var fa: float = _lightning_alpha * 0.032 * pow(1.0 - ffrac, 1.5)
			canvas.draw_circle(floor_spill_center, size.x * 0.28 * ffrac, Color(0.72, 0.86, 1.0, fa))

		# Very gentle whole-shop ambient cool flash lift (never harsh or blinding)
		canvas.draw_rect(Rect2(Vector2.ZERO, size), Color(0.76, 0.88, 1.0, _lightning_alpha * 0.085))


class _ExteriorGlassPane extends Control:
	var owner_atmo: ShopAtmosphere
	var draw_opaque_sky: bool = false
	var uv_rect: Rect2 = Rect2()

	func _draw() -> void:
		if owner_atmo != null:
			owner_atmo._draw_exterior_pane(self)


class _InteriorFxLayer extends Control:
	var owner_atmo: ShopAtmosphere

	func _draw() -> void:
		if owner_atmo != null:
			owner_atmo._draw_interior_fx(self)
