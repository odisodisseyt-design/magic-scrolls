class_name ExteriorScenery
extends Node2D

# Renders a cozy 32-color pixel-art exterior world at native pixel resolution (148x180)
# inside a SubViewport, covering the shop's bay window, side return, door transom, and door glass.
# Smoothly adapts to Time of Day (day, evening, night) and Weather (clear, overcast/twilight,
# rain, thunderstorm) with drifting clouds, twinkling stars, crescent moon, rolling hills,
# frontier town rooftops with rising chimney smoke & glowing windows, swaying trees,
# glowing street lanterns, rain streaks, and lightning silhouette flashes.

const CANVAS_W := 148
const CANVAS_H := 180

# Exact UV region of shop_interior_bg.png mapped to this 148x180 pixel-art canvas.
# Aspect: (0.320 * 1376) / (0.700 * 768) = 440.32 / 537.6 = 0.819 ~= 148 / 180 (0.822).
const EXTERIOR_UV_RECT := Rect2(0.675, 0.050, 0.320, 0.700)

var _time: float = 0.0
var _breeze_boost: float = 0.0
var _lightning_alpha: float = 0.0
var _lightning_bolt_x: int = 64
var _lightning_seed: float = 0.0
var _is_rainy: bool = false
var _is_stormy: bool = false

# Smoothly interpolated atmosphere state
var _cur_state: Dictionary = {}
var _target_state: Dictionary = {}

# Precomputed pixel-art scenery data
var _stars: Array[Dictionary] = []
var _clouds_high: Array[Dictionary] = []
var _clouds_mid: Array[Dictionary] = []
var _smoke_puffs: Array[Dictionary] = []
var _ext_rain: Array[Dictionary] = []
var _far_hill_y: PackedInt32Array = PackedInt32Array()
var _near_hill_y: PackedInt32Array = PackedInt32Array()
var _town_buildings: Array[Dictionary] = []
var _town_windows: Array[Dictionary] = []
var _chimneys: Array[Vector2i] = []
var _trees: Array[Dictionary] = []
var _lanterns: Array[Vector2i] = []

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_init_stars()
	_init_clouds()
	_init_hills()
	_init_town()
	_init_trees()
	_init_lanterns()
	_init_smoke()
	_init_ext_rain()
	var init_pal: Dictionary = _build_palette("day", "clear")
	_cur_state = init_pal.duplicate(true)
	_target_state = init_pal.duplicate(true)

func set_atmosphere(time_of_day: String, weather_id: String, instant: bool = false) -> void:
	_is_rainy = (weather_id == "rain" or weather_id == "thunderstorm")
	_is_stormy = (weather_id == "thunderstorm")
	_target_state = _build_palette(time_of_day, weather_id)
	if instant or _cur_state.is_empty():
		_cur_state = _target_state.duplicate(true)
	queue_redraw()

func update_scene(
	delta: float,
	breeze_boost: float,
	lightning_alpha: float,
	lightning_bolt_u: float,
	lightning_seed: float
) -> void:
	_time += delta
	_breeze_boost = breeze_boost
	_lightning_alpha = lightning_alpha
	_lightning_seed = lightning_seed
	var bolt_nx: float = (lightning_bolt_u - EXTERIOR_UV_RECT.position.x) / EXTERIOR_UV_RECT.size.x
	_lightning_bolt_x = clampi(int(round(bolt_nx * float(CANVAS_W))), 12, CANVAS_W - 12)

	# Smoothly transition sky, hills, clouds, stars, and lantern brightness
	var lerp_t: float = minf(1.0, delta * 2.4)
	for k in _target_state.keys():
		var tv: Variant = _target_state[k]
		if not _cur_state.has(k):
			_cur_state[k] = tv
		elif tv is Color:
			var cv: Color = _cur_state[k]
			_cur_state[k] = cv.lerp(tv, lerp_t)
		elif tv is float:
			var fv: float = float(_cur_state[k])
			_cur_state[k] = lerpf(fv, float(tv), lerp_t)

	var wind: float = float(_cur_state.get("wind", 1.0)) + _breeze_boost * 2.2

	# Drift high clouds (visible in door transom & upper sky)
	for c in _clouds_high:
		var cx: float = float(c["x"]) + float(c["spd"]) * (0.65 + wind * 0.45) * delta
		if cx > float(CANVAS_W) + 28.0:
			cx = -float(c["w"]) - 12.0
		c["x"] = cx

	# Drift mid clouds (visible in bay window, arches, portholes, door)
	for c in _clouds_mid:
		var cx: float = float(c["x"]) + float(c["spd"]) * (0.75 + wind * 0.55) * delta
		if cx > float(CANVAS_W) + 34.0:
			cx = -float(c["w"]) - 14.0
		c["x"] = cx

	# Rising chimney smoke puffs
	for s in _smoke_puffs:
		var age: float = float(s["age"]) + float(s["spd"]) * delta
		if age >= 1.0:
			age -= 1.0
		s["age"] = age

	# Exterior pixel rain streaks
	if _is_rainy:
		var rain_spd_mult: float = (1.55 if _is_stormy else 1.0) + _breeze_boost * 0.5
		var wind_vx: float = (-42.0 if _is_stormy else -20.0) - _breeze_boost * 28.0
		for r in _ext_rain:
			var rx: float = float(r["x"]) + wind_vx * delta
			var ry: float = float(r["y"]) + float(r["spd"]) * rain_spd_mult * delta
			if ry > float(CANVAS_H) + 8.0 or rx < -10.0:
				ry = randf_range(-16.0, 42.0)
				rx = randf_range(0.0, float(CANVAS_W) + 28.0)
			r["x"] = rx
			r["y"] = ry

	queue_redraw()

# ==================== PALETTE DEFINITIONS (32-COLOR COZY FANTASY HARMONY) ====================

func _build_palette(tod: String, weather: String) -> Dictionary:
	var is_overcast: bool = (weather == "overcast" or weather == "twilight")
	var is_rain: bool = (weather == "rain")
	var is_storm: bool = (weather == "thunderstorm")

	var p: Dictionary = {}
	if tod == "night":
		if is_storm:
			p = {
				"sky0": Color("#090d1a"),
				"sky1": Color("#10172b"),
				"sky2": Color("#18223d"),
				"sky3": Color("#212f4f"),
				"sky4": Color("#2a3b5e"),
				"cloud_hi": Color("#384a6b"),
				"cloud_mid": Color("#222f47"),
				"cloud_lo": Color("#141c2e"),
				"hill_far": Color("#151f33"),
				"hill_mid": Color("#101829"),
				"town": Color("#0b101c"),
				"town_roof": Color("#131a2b"),
				"tree_hi": Color("#1b2b38"),
				"tree_mid": Color("#121e29"),
				"tree_lo": Color("#0a121a"),
				"ground": Color("#090e17"),
				"sun_alpha": 0.0,
				"star_alpha": 0.05,
				"moon_alpha": 0.14,
				"lantern_alpha": 1.0,
				"win_glow": 0.85,
				"cloud_alpha": 0.94,
				"wind": 3.2,
			}
		elif is_rain:
			p = {
				"sky0": Color("#0d1426"),
				"sky1": Color("#162138"),
				"sky2": Color("#20304d"),
				"sky3": Color("#2a3e5e"),
				"sky4": Color("#364d6e"),
				"cloud_hi": Color("#465d7d"),
				"cloud_mid": Color("#2d3f59"),
				"cloud_lo": Color("#1b283b"),
				"hill_far": Color("#19263b"),
				"hill_mid": Color("#131d2e"),
				"town": Color("#0e1524"),
				"town_roof": Color("#172133"),
				"tree_hi": Color("#20343f"),
				"tree_mid": Color("#15242e"),
				"tree_lo": Color("#0c161e"),
				"ground": Color("#0a101a"),
				"sun_alpha": 0.0,
				"star_alpha": 0.10,
				"moon_alpha": 0.22,
				"lantern_alpha": 1.0,
				"win_glow": 0.90,
				"cloud_alpha": 0.88,
				"wind": 2.0,
			}
		elif is_overcast:
			p = {
				"sky0": Color("#12182e"),
				"sky1": Color("#1d2645"),
				"sky2": Color("#283559"),
				"sky3": Color("#36456b"),
				"sky4": Color("#46557a"),
				"cloud_hi": Color("#5c6b8f"),
				"cloud_mid": Color("#3d4a6b"),
				"cloud_lo": Color("#26304a"),
				"hill_far": Color("#1e2842"),
				"hill_mid": Color("#161e33"),
				"town": Color("#101626"),
				"town_roof": Color("#1a2236"),
				"tree_hi": Color("#233642"),
				"tree_mid": Color("#172530"),
				"tree_lo": Color("#0e1821"),
				"ground": Color("#0b111c"),
				"sun_alpha": 0.0,
				"star_alpha": 0.42,
				"moon_alpha": 0.58,
				"lantern_alpha": 0.95,
				"win_glow": 0.92,
				"cloud_alpha": 0.80,
				"wind": 1.7,
			}
		else: # Clear starry night
			p = {
				"sky0": Color("#0e1329"),
				"sky1": Color("#172042"),
				"sky2": Color("#22305c"),
				"sky3": Color("#2f4273"),
				"sky4": Color("#3e5485"),
				"cloud_hi": Color("#546a99"),
				"cloud_mid": Color("#384a73"),
				"cloud_lo": Color("#233052"),
				"hill_far": Color("#1e2b4a"),
				"hill_mid": Color("#152038"),
				"town": Color("#101629"),
				"town_roof": Color("#1b233b"),
				"tree_hi": Color("#223b45"),
				"tree_mid": Color("#162933"),
				"tree_lo": Color("#0e1a24"),
				"ground": Color("#0b121f"),
				"sun_alpha": 0.0,
				"star_alpha": 1.0,
				"moon_alpha": 1.0,
				"lantern_alpha": 1.0,
				"win_glow": 1.0,
				"cloud_alpha": 0.42,
				"wind": 0.8,
			}
	elif tod == "evening":
		if is_storm:
			p = {
				"sky0": Color("#171b30"),
				"sky1": Color("#252a45"),
				"sky2": Color("#383d59"),
				"sky3": Color("#4d4f69"),
				"sky4": Color("#665f70"),
				"cloud_hi": Color("#5e637d"),
				"cloud_mid": Color("#3b4159"),
				"cloud_lo": Color("#23273b"),
				"hill_far": Color("#25283d"),
				"hill_mid": Color("#1b1d2e"),
				"town": Color("#141524"),
				"town_roof": Color("#211f30"),
				"tree_hi": Color("#26333d"),
				"tree_mid": Color("#1a242e"),
				"tree_lo": Color("#10171f"),
				"ground": Color("#0e121c"),
				"sun_alpha": 0.0,
				"star_alpha": 0.0,
				"moon_alpha": 0.08,
				"lantern_alpha": 0.95,
				"win_glow": 0.88,
				"cloud_alpha": 0.94,
				"wind": 3.1,
			}
		elif is_rain:
			p = {
				"sky0": Color("#222b45"),
				"sky1": Color("#35405c"),
				"sky2": Color("#4c5670"),
				"sky3": Color("#696c80"),
				"sky4": Color("#877d87"),
				"cloud_hi": Color("#757c91"),
				"cloud_mid": Color("#4f576e"),
				"cloud_lo": Color("#32394d"),
				"hill_far": Color("#2e364d"),
				"hill_mid": Color("#22293b"),
				"town": Color("#181e2e"),
				"town_roof": Color("#262b3d"),
				"tree_hi": Color("#2d4047"),
				"tree_mid": Color("#1f2e36"),
				"tree_lo": Color("#141f26"),
				"ground": Color("#111821"),
				"sun_alpha": 0.0,
				"star_alpha": 0.0,
				"moon_alpha": 0.12,
				"lantern_alpha": 0.90,
				"win_glow": 0.82,
				"cloud_alpha": 0.88,
				"wind": 2.0,
			}
		elif is_overcast:
			p = {
				"sky0": Color("#2f2e54"),
				"sky1": Color("#4c426b"),
				"sky2": Color("#735675"),
				"sky3": Color("#9c6d75"),
				"sky4": Color("#c48b74"),
				"cloud_hi": Color("#b88884"),
				"cloud_mid": Color("#7a5c73"),
				"cloud_lo": Color("#4a3b59"),
				"hill_far": Color("#3a324d"),
				"hill_mid": Color("#2b243b"),
				"town": Color("#201a2e"),
				"town_roof": Color("#30253b"),
				"tree_hi": Color("#364242"),
				"tree_mid": Color("#253033"),
				"tree_lo": Color("#182026"),
				"ground": Color("#161924"),
				"sun_alpha": 0.25,
				"star_alpha": 0.18,
				"moon_alpha": 0.30,
				"lantern_alpha": 0.82,
				"win_glow": 0.78,
				"cloud_alpha": 0.82,
				"wind": 1.65,
			}
		else: # Warm amber/rose sunset
			p = {
				"sky0": Color("#3b3563"),
				"sky1": Color("#6e436b"),
				"sky2": Color("#b05a5c"),
				"sky3": Color("#de8652"),
				"sky4": Color("#f5be6b"),
				"cloud_hi": Color("#fad48c"),
				"cloud_mid": Color("#d97e68"),
				"cloud_lo": Color("#85475c"),
				"hill_far": Color("#4d3854"),
				"hill_mid": Color("#382740"),
				"town": Color("#261b2e"),
				"town_roof": Color("#3b2638"),
				"tree_hi": Color("#474d42"),
				"tree_mid": Color("#303834"),
				"tree_lo": Color("#1f2426"),
				"ground": Color("#1c1721"),
				"sun_alpha": 0.85,
				"star_alpha": 0.28,
				"moon_alpha": 0.42,
				"lantern_alpha": 0.80,
				"win_glow": 0.76,
				"cloud_alpha": 0.72,
				"wind": 0.95,
			}
	else: # TIME_DAY
		if is_storm:
			p = {
				"sky0": Color("#253245"),
				"sky1": Color("#34455c"),
				"sky2": Color("#485b70"),
				"sky3": Color("#5d7082"),
				"sky4": Color("#758594"),
				"cloud_hi": Color("#6d7f91"),
				"cloud_mid": Color("#4a5b6e"),
				"cloud_lo": Color("#2e3c4d"),
				"hill_far": Color("#324252"),
				"hill_mid": Color("#263442"),
				"town": Color("#1e2633"),
				"town_roof": Color("#2d3442"),
				"tree_hi": Color("#2e4742"),
				"tree_mid": Color("#203634"),
				"tree_lo": Color("#152426"),
				"ground": Color("#162124"),
				"sun_alpha": 0.0,
				"star_alpha": 0.0,
				"moon_alpha": 0.0,
				"lantern_alpha": 0.72,
				"win_glow": 0.55,
				"cloud_alpha": 0.94,
				"wind": 3.0,
			}
		elif is_rain:
			p = {
				"sky0": Color("#40566b"),
				"sky1": Color("#546d82"),
				"sky2": Color("#6c8596"),
				"sky3": Color("#869ca8"),
				"sky4": Color("#a2b2b8"),
				"cloud_hi": Color("#99aab5"),
				"cloud_mid": Color("#6f8291"),
				"cloud_lo": Color("#4d6070"),
				"hill_far": Color("#465d6b"),
				"hill_mid": Color("#364a57"),
				"town": Color("#2a3542"),
				"town_roof": Color("#3b4452"),
				"tree_hi": Color("#3a594c"),
				"tree_mid": Color("#2a423a"),
				"tree_lo": Color("#1c2e2b"),
				"ground": Color("#1e2b29"),
				"sun_alpha": 0.0,
				"star_alpha": 0.0,
				"moon_alpha": 0.0,
				"lantern_alpha": 0.38,
				"win_glow": 0.32,
				"cloud_alpha": 0.88,
				"wind": 1.9,
			}
		elif is_overcast:
			p = {
				"sky0": Color("#5b6d82"),
				"sky1": Color("#748699"),
				"sky2": Color("#91a0ad"),
				"sky3": Color("#aeb8bf"),
				"sky4": Color("#cbd0cf"),
				"cloud_hi": Color("#d6d9d4"),
				"cloud_mid": Color("#9faab3"),
				"cloud_lo": Color("#72808f"),
				"hill_far": Color("#596e7a"),
				"hill_mid": Color("#445763"),
				"town": Color("#383945"),
				"town_roof": Color("#4d4652"),
				"tree_hi": Color("#4b6e52"),
				"tree_mid": Color("#35523e"),
				"tree_lo": Color("#243b2e"),
				"ground": Color("#27382b"),
				"sun_alpha": 0.15,
				"star_alpha": 0.0,
				"moon_alpha": 0.0,
				"lantern_alpha": 0.12,
				"win_glow": 0.10,
				"cloud_alpha": 0.82,
				"wind": 1.75,
			}
		else: # Clear cozy warm day
			p = {
				"sky0": Color("#4f87c4"),
				"sky1": Color("#6ca4d6"),
				"sky2": Color("#93c2e3"),
				"sky3": Color("#c5dde0"),
				"sky4": Color("#eddcb4"),
				"cloud_hi": Color("#fbf4e4"),
				"cloud_mid": Color("#e3d6c1"),
				"cloud_lo": Color("#b5b4bd"),
				"hill_far": Color("#618594"),
				"hill_mid": Color("#486b75"),
				"town": Color("#473b42"),
				"town_roof": Color("#6b4744"),
				"tree_hi": Color("#5a8754"),
				"tree_mid": Color("#3f6642"),
				"tree_lo": Color("#2a4733"),
				"ground": Color("#304731"),
				"sun_alpha": 0.65,
				"star_alpha": 0.0,
				"moon_alpha": 0.0,
				"lantern_alpha": 0.0,
				"win_glow": 0.0,
				"cloud_alpha": 0.78,
				"wind": 0.85,
			}
	return p

# ==================== INITIALIZATION OF DETERMINISTIC PIXEL SCENERY ====================

func _init_stars() -> void:
	_stars.clear()
	var coords: Array[Vector2i] = [
		# Door transom stars (y = 6..46)
		Vector2i(102, 12), Vector2i(118, 22), Vector2i(132, 14), Vector2i(140, 30),
		Vector2i(108, 34), Vector2i(124, 38), Vector2i(95, 20),
		# Upper & mid sky stars across bay window, arches, portholes, door
		Vector2i(10, 56), Vector2i(22, 68), Vector2i(36, 58), Vector2i(50, 72),
		Vector2i(62, 54), Vector2i(82, 62), Vector2i(94, 52), Vector2i(112, 64),
		Vector2i(128, 56), Vector2i(141, 66), Vector2i(15, 84), Vector2i(28, 92),
		Vector2i(44, 82), Vector2i(58, 90), Vector2i(84, 80), Vector2i(104, 86),
		Vector2i(118, 78), Vector2i(134, 88), Vector2i(74, 42), Vector2i(32, 36),
	]
	for i in range(coords.size()):
		var pt: Vector2i = coords[i]
		var col: Color = Color("#fff6d4")
		if i % 4 == 1:
			col = Color("#cde4ff")
		elif i % 5 == 2:
			col = Color("#ffd9a8")
		_stars.append({
			"x": pt.x,
			"y": pt.y,
			"phase": float(i) * 1.37,
			"spd": 1.6 + float(i % 5) * 0.55,
			"cross": (i == 1 or i == 8 or i == 14 or i == 23),
			"col": col,
		})

func _init_clouds() -> void:
	_clouds_high = [
		{"x": 14.0, "y": 14, "w": 26, "h": 7, "spd": 2.4},
		{"x": 62.0, "y": 24, "w": 30, "h": 8, "spd": 1.9},
		{"x": 106.0, "y": 16, "w": 28, "h": 7, "spd": 2.6},
		{"x": 134.0, "y": 32, "w": 24, "h": 6, "spd": 2.1},
	]
	_clouds_mid = [
		{"x": 6.0, "y": 64, "w": 28, "h": 9, "spd": 3.4},
		{"x": 46.0, "y": 78, "w": 34, "h": 10, "spd": 2.8},
		{"x": 92.0, "y": 62, "w": 32, "h": 9, "spd": 3.6},
		{"x": 124.0, "y": 82, "w": 26, "h": 8, "spd": 3.1},
		{"x": 24.0, "y": 96, "w": 30, "h": 8, "spd": 2.5},
		{"x": 76.0, "y": 94, "w": 28, "h": 8, "spd": 2.9},
	]

func _init_hills() -> void:
	_far_hill_y.resize(CANVAS_W)
	_near_hill_y.resize(CANVAS_W)
	for x in range(CANVAS_W):
		var fx: float = float(x)
		# Gentle stepped rolling frontier ridge
		var far_h: float = 114.0 + sin(fx * 0.045) * 6.5 + cos(fx * 0.095 + 1.2) * 3.5
		_far_hill_y[x] = int(round(far_h))
		var near_h: float = 148.0 + sin(fx * 0.055 + 0.8) * 4.5 + cos(fx * 0.12) * 2.0
		_near_hill_y[x] = int(round(near_h))

func _init_town() -> void:
	# Cozy medieval pixel-art town skyline spanning all bay, porthole, and door panes
	_town_buildings = [
		# Left cottages (visible in bay columns 1-2 & bay porthole)
		{"x": 2, "w": 18, "top": 124, "roof_h": 9, "type": "gable"},
		{"x": 18, "w": 16, "top": 120, "roof_h": 10, "type": "gable"},
		# Mid-left timber house (bay columns 2-3)
		{"x": 32, "w": 20, "top": 126, "roof_h": 8, "type": "hip"},
		# Town belltower / guild spire (bay column 4 & side return)
		{"x": 54, "w": 12, "top": 112, "roof_h": 16, "type": "spire"},
		{"x": 64, "w": 18, "top": 122, "roof_h": 9, "type": "gable"},
		# Broad inn & bakery (bay side return -> door gap)
		{"x": 80, "w": 24, "top": 125, "roof_h": 8, "type": "hip"},
		# Right-side lane houses (door glass & door porthole)
		{"x": 104, "w": 18, "top": 121, "roof_h": 10, "type": "gable"},
		{"x": 120, "w": 16, "top": 126, "roof_h": 8, "type": "gable"},
		{"x": 134, "w": 16, "top": 122, "roof_h": 9, "type": "gable"},
	]

	_chimneys = [
		Vector2i(14, 118),
		Vector2i(42, 121),
		Vector2i(86, 120),
		Vector2i(118, 117),
	]

	# Cozy glowing cottage windows on the town silhouettes
	_town_windows = [
		{"x": 7, "y": 130, "w": 2, "h": 3, "ph": 0.4},
		{"x": 12, "y": 130, "w": 2, "h": 3, "ph": 1.8},
		{"x": 23, "y": 126, "w": 2, "h": 3, "ph": 2.6},
		{"x": 27, "y": 132, "w": 2, "h": 2, "ph": 0.9},
		{"x": 38, "y": 131, "w": 2, "h": 3, "ph": 3.5},
		{"x": 45, "y": 131, "w": 2, "h": 3, "ph": 4.2},
		{"x": 59, "y": 117, "w": 2, "h": 4, "ph": 1.1}, # Belfry lantern slit
		{"x": 69, "y": 128, "w": 2, "h": 3, "ph": 5.0},
		{"x": 74, "y": 133, "w": 2, "h": 2, "ph": 2.1},
		{"x": 86, "y": 131, "w": 2, "h": 3, "ph": 0.3},
		{"x": 94, "y": 131, "w": 2, "h": 3, "ph": 3.9},
		{"x": 110, "y": 127, "w": 2, "h": 3, "ph": 1.5},
		{"x": 114, "y": 133, "w": 2, "h": 2, "ph": 4.8},
		{"x": 125, "y": 132, "w": 2, "h": 3, "ph": 2.9},
		{"x": 139, "y": 128, "w": 2, "h": 3, "ph": 5.5},
	]

func _init_trees() -> void:
	# Foreground/midground swaying pixel trees positioned so every window style sees foliage
	_trees = [
		{"x": 11, "base_y": 160, "h": 28, "w": 16, "kind": "oak", "phase": 0.2},
		{"x": 47, "base_y": 158, "h": 32, "w": 14, "kind": "pine", "phase": 1.6},
		{"x": 74, "base_y": 162, "h": 30, "w": 18, "kind": "oak", "phase": 2.9},
		{"x": 102, "base_y": 160, "h": 26, "w": 12, "kind": "pine", "phase": 4.1},
		{"x": 136, "base_y": 162, "h": 30, "w": 16, "kind": "oak", "phase": 5.2},
	]

func _init_lanterns() -> void:
	# Street lanterns positioned in the lower bay window (visible below speech bubble!) & door glass
	_lanterns = [
		Vector2i(28, 146),
		Vector2i(118, 148),
	]

func _init_smoke() -> void:
	_smoke_puffs.clear()
	for ci in range(_chimneys.size()):
		for si in range(4):
			_smoke_puffs.append({
				"chimney_idx": ci,
				"age": float(si) * 0.25 + float(ci) * 0.11,
				"spd": 0.22 + float(si % 2) * 0.05,
				"phase": float(ci * 3 + si) * 1.4,
			})

func _init_ext_rain() -> void:
	_ext_rain.clear()
	for i in range(44):
		_ext_rain.append({
			"x": randf_range(0.0, float(CANVAS_W) + 20.0),
			"y": randf_range(0.0, float(CANVAS_H)),
			"spd": randf_range(95.0, 155.0),
			"len": randi_range(6, 11),
			"alpha": randf_range(0.32, 0.65),
		})

# ==================== PIXEL-ART DRAWING ====================

func _draw() -> void:
	if _cur_state.is_empty():
		return

	var sky0: Color = _cur_state["sky0"]
	var sky1: Color = _cur_state["sky1"]
	var sky2: Color = _cur_state["sky2"]
	var sky3: Color = _cur_state["sky3"]
	var sky4: Color = _cur_state["sky4"]
	var wind: float = float(_cur_state.get("wind", 1.0)) + _breeze_boost * 2.2

	# 1. Stepped 5-band pixel sky with crisp 2x2 Bayer dithering seams
	_draw_sky_bands(sky0, sky1, sky2, sky3, sky4)

	# 2. Warm solar horizon glow (Day / Evening clear)
	var sun_a: float = float(_cur_state.get("sun_alpha", 0.0))
	if sun_a > 0.02:
		_draw_pixel_sun_glow(sun_a)

	# 3. Twinkling pixel stars & crescent moon (Evening / Night)
	var star_a: float = float(_cur_state.get("star_alpha", 0.0))
	if star_a > 0.02:
		_draw_stars(star_a)

	var moon_a: float = float(_cur_state.get("moon_alpha", 0.0))
	if moon_a > 0.02:
		_draw_crescent_moon(moon_a, sky2)

	# 4. Drifting pixel-art clouds (high transom layer + mid sky layer)
	var cloud_a: float = float(_cur_state.get("cloud_alpha", 0.7))
	if cloud_a > 0.02:
		var c_hi: Color = _cur_state["cloud_hi"]
		var c_mid: Color = _cur_state["cloud_mid"]
		var c_lo: Color = _cur_state["cloud_lo"]
		if _lightning_alpha > 0.02:
			var lf: float = _lightning_alpha * 0.55
			c_hi = c_hi.lerp(Color("#d9ecff"), lf)
			c_mid = c_mid.lerp(Color("#7aa2cc"), lf * 0.7)
		for c in _clouds_high:
			_draw_pixel_cloud(int(round(float(c["x"]))), int(c["y"]), int(c["w"]), int(c["h"]), c_hi, c_mid, c_lo, cloud_a * 0.85)
		for c in _clouds_mid:
			_draw_pixel_cloud(int(round(float(c["x"]))), int(c["y"]), int(c["w"]), int(c["h"]), c_hi, c_mid, c_lo, cloud_a)

	# 5. Thunderstorm sky flash & jagged pixel lightning bolt behind the hills/town
	if _lightning_alpha > 0.01:
		draw_rect(Rect2(0, 0, CANVAS_W, 146), Color(0.76, 0.89, 1.0, _lightning_alpha * 0.52))
		if _lightning_alpha > 0.30:
			_draw_pixel_lightning()

	# 6. Far misty rolling hills + distant hilltop watchtower silhouette
	_draw_far_hills()

	# 7. Cozy frontier town rooftops, chimneys, rising pixel smoke, and glowing windows
	_draw_chimney_smoke(wind)
	_draw_town_skyline()

	# 8. Near rolling ground / lane silhouette
	_draw_near_ground()

	# 9. Swaying pixel-art trees & foliage
	_draw_swaying_trees(wind)

	# 10. Distant wrought-iron street lanterns with warm evening/night halo
	_draw_street_lanterns()

	# 11. Exterior falling pixel rain streaks
	if _is_rainy:
		_draw_ext_rain()

func _draw_sky_bands(c0: Color, c1: Color, c2: Color, c3: Color, c4: Color) -> void:
	# Band vertical boundaries matching transom (6..48) and main windows (64..148)
	var cuts: Array[int] = [0, 34, 66, 94, 118, CANVAS_H]
	var cols: Array[Color] = [c0, c1, c2, c3, c4]
	for bi in range(5):
		var y0: int = cuts[bi]
		var y1: int = cuts[bi + 1]
		draw_rect(Rect2(0, y0, CANVAS_W, y1 - y0), cols[bi])
		# Crisp 2px pixel-art dither transition along seam into next band
		if bi < 4:
			var next_col: Color = cols[bi + 1]
			var seam_y: int = y1 - 2
			for x in range(0, CANVAS_W, 2):
				draw_rect(Rect2(x, seam_y, 1, 1), next_col)
				draw_rect(Rect2(x + 1, seam_y + 1, 1, 1), next_col)

func _draw_pixel_sun_glow(alpha: float) -> void:
	var cx: int = 62
	var cy: int = 112
	var outer := Color(1.0, 0.78, 0.42, 0.22 * alpha)
	var mid := Color(1.0, 0.88, 0.58, 0.34 * alpha)
	var core := Color(1.0, 0.96, 0.78, 0.48 * alpha)
	_draw_pixel_disc(cx, cy, 24, outer)
	_draw_pixel_disc(cx, cy, 14, mid)
	_draw_pixel_disc(cx, cy, 6, core)

func _draw_stars(alpha: float) -> void:
	for s in _stars:
		var twk: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * float(s["spd"]) + float(s["phase"])))
		var sa: float = clampf(alpha * twk, 0.0, 1.0)
		if sa < 0.05:
			continue
		var col: Color = s["col"]
		col.a = sa
		var sx: int = int(s["x"])
		var sy: int = int(s["y"])
		draw_rect(Rect2(sx, sy, 1, 1), col)
		if bool(s["cross"]) and twk > 0.62:
			var arm := col
			arm.a = sa * 0.55
			draw_rect(Rect2(sx - 1, sy, 1, 1), arm)
			draw_rect(Rect2(sx + 1, sy, 1, 1), arm)
			draw_rect(Rect2(sx, sy - 1, 1, 1), arm)
			draw_rect(Rect2(sx, sy + 1, 1, 1), arm)

func _draw_crescent_moon(alpha: float, sky_cut_col: Color) -> void:
	# Positioned at (70, 74) — clearly framed in the wide bay side-return, pointed arch & stained glass
	var mx: int = 70
	var my: int = 74
	# Subtle pixel-stepped moonlight halo
	var halo_col := Color(0.84, 0.90, 1.0, 0.14 * alpha)
	_draw_pixel_disc(mx, my, 9, halo_col)
	var halo_in := Color(0.96, 0.95, 0.84, 0.22 * alpha)
	_draw_pixel_disc(mx, my, 6, halo_in)
	# Crisp pixel crescent (radius 4 disc minus offset shadow disc)
	var moon_hi := Color(1.0, 0.97, 0.84, alpha)
	var moon_mid := Color(0.88, 0.84, 0.68, alpha)
	var cut_col := sky_cut_col
	cut_col.a = alpha
	for dy in range(-4, 5):
		for dx in range(-4, 5):
			if dx * dx + dy * dy <= 16:
				# Carve crescent shadow on upper-right
				var sx: int = dx - 2
				var sy: int = dy + 1
				if sx * sx + sy * sy <= 11:
					continue
				var c: Color = moon_hi if (dx < 0 or dy > 0) else moon_mid
				draw_rect(Rect2(mx + dx, my + dy, 1, 1), c)

func _draw_pixel_cloud(x: int, y: int, w: int, h: int, c_hi: Color, c_mid: Color, c_lo: Color, alpha: float) -> void:
	if x + w < -4 or x > CANVAS_W + 4:
		return
	var hi := c_hi
	var mid := c_mid
	var lo := c_lo
	hi.a = alpha
	mid.a = alpha
	lo.a = alpha
	# Stepped 3-puff pixel-art cloud silhouette
	var p1_w: int = maxi(6, int(w * 0.42))
	var p2_w: int = maxi(8, int(w * 0.52))
	var p3_w: int = maxi(5, int(w * 0.34))
	# Bottom shadow base
	draw_rect(Rect2(x + 1, y + h - 2, w - 2, 2), lo)
	# Main cloud puffs
	draw_rect(Rect2(x + 2, y + 2, p1_w, h - 3), mid)
	draw_rect(Rect2(x + int(w * 0.24), y, p2_w, h - 1), mid)
	draw_rect(Rect2(x + w - p3_w - 2, y + 2, p3_w, h - 3), mid)
	# Top highlight rim
	draw_rect(Rect2(x + 3, y + 2, p1_w - 2, 2), hi)
	draw_rect(Rect2(x + int(w * 0.24) + 2, y, p2_w - 4, 2), hi)
	draw_rect(Rect2(x + w - p3_w - 1, y + 2, p3_w - 2, 1), hi)

func _draw_pixel_lightning() -> void:
	var bolt_a: float = clampf((_lightning_alpha - 0.26) * 1.4, 0.0, 1.0)
	var glow_col := Color(0.58, 0.84, 1.0, bolt_a * 0.45)
	var core_col := Color(0.96, 0.99, 1.0, bolt_a)
	var cx: int = _lightning_bolt_x
	var cy: int = 8
	var seg_h: int = 16
	for si in range(7):
		var jag: int = int(round(sin(_lightning_seed + float(si) * 2.7) * 5.0))
		var nx: int = clampi(cx + jag, 4, CANVAS_W - 4)
		var ny: int = cy + seg_h
		_draw_pixel_line(cx, cy, nx, ny, glow_col, 3)
		_draw_pixel_line(cx, cy, nx, ny, core_col, 1)
		if si == 2 or si == 4:
			var fdir: int = 1 if si == 2 else -1
			_draw_pixel_line(nx, ny, clampi(nx + fdir * 9, 2, CANVAS_W - 2), ny + 10, glow_col, 1)
		cx = nx
		cy = ny

func _draw_far_hills() -> void:
	var hill_col: Color = _cur_state["hill_far"]
	var rim_a: float = _lightning_alpha * 0.65
	var rim_col := Color(0.74, 0.89, 1.0, rim_a)
	for x in range(CANVAS_W):
		var hy: int = _far_hill_y[x]
		draw_rect(Rect2(x, hy, 1, CANVAS_H - hy), hill_col)
		if rim_a > 0.04:
			draw_rect(Rect2(x, hy, 1, 1), rim_col)

	# Distant hilltop watchtower silhouette at x=21 (visible in bay window & bay porthole!)
	var tx: int = 21
	var ty: int = _far_hill_y[tx] - 9
	draw_rect(Rect2(tx, ty, 5, 10), hill_col.darkened(0.14))
	draw_rect(Rect2(tx - 1, ty, 7, 2), hill_col.darkened(0.18))
	if float(_cur_state.get("win_glow", 0.0)) > 0.25:
		var wg: float = float(_cur_state["win_glow"])
		draw_rect(Rect2(tx + 2, ty + 3, 1, 2), Color(1.0, 0.78, 0.36, wg * 0.85))

func _draw_chimney_smoke(wind: float) -> void:
	var smoke_base: Color = _cur_state["cloud_mid"]
	for s in _smoke_puffs:
		var ci: int = int(s["chimney_idx"])
		if ci < 0 or ci >= _chimneys.size():
			continue
		var ch: Vector2i = _chimneys[ci]
		var age: float = float(s["age"])
		var drift_x: float = age * (6.0 + wind * 5.5) + sin(_time * 2.0 + float(s["phase"]) + age * 4.0) * 1.4
		var rise_y: float = age * 22.0
		var px: int = int(round(float(ch.x) + drift_x))
		var py: int = int(round(float(ch.y) - 2.0 - rise_y))
		var sz: int = 2 if age < 0.45 else 3
		var a: float = sin(age * PI) * 0.46
		var col := smoke_base.lightened(0.18)
		col.a = a
		draw_rect(Rect2(px, py, sz, 2), col)

func _draw_town_skyline() -> void:
	var body_col: Color = _cur_state["town"]
	var roof_col: Color = _cur_state["town_roof"]
	var rim_a: float = _lightning_alpha * 0.80
	var rim_col := Color(0.80, 0.92, 1.0, rim_a)

	for b in _town_buildings:
		var bx: int = int(b["x"])
		var bw: int = int(b["w"])
		var top: int = int(b["top"])
		var rh: int = int(b["roof_h"])
		var btype: String = String(b["type"])

		# Main building wall down to ground
		draw_rect(Rect2(bx, top, bw, CANVAS_H - top), body_col)

		# Pixel-stepped pitched roof / gable / spire
		if btype == "spire":
			for ry in range(rh):
				var frac: float = float(ry) / float(maxi(1, rh - 1))
				var rw: int = maxi(1, int(round(lerpf(1.0, float(bw + 2), frac))))
				var rx: int = bx + (bw - rw) / 2
				draw_rect(Rect2(rx, top - rh + ry, rw, 1), roof_col)
			# Spire weathervane finial
			draw_rect(Rect2(bx + bw / 2, top - rh - 3, 1, 3), roof_col)
		elif btype == "hip":
			for ry in range(rh):
				var inset: int = (rh - 1 - ry) / 2
				var rx: int = bx - 1 + inset
				var rw: int = maxi(2, bw + 2 - inset * 2)
				draw_rect(Rect2(rx, top - rh + ry, rw, 1), roof_col)
		else: # Gable
			for ry in range(rh):
				var frac: float = float(ry) / float(maxi(1, rh - 1))
				var rw: int = maxi(2, int(round(lerpf(2.0, float(bw + 2), frac))))
				var rx: int = bx + (bw - rw) / 2
				draw_rect(Rect2(rx, top - rh + ry, rw, 1), roof_col)

		if rim_a > 0.04:
			draw_rect(Rect2(bx + bw / 2 - 1, top - rh, 3, 1), rim_col)

	# Brick chimneys
	for ch in _chimneys:
		draw_rect(Rect2(ch.x, ch.y, 3, 8), body_col.darkened(0.08))
		draw_rect(Rect2(ch.x - 1, ch.y, 5, 1), roof_col)

	# Cozy lit cottage windows (fade on at Evening/Night & dark storms)
	var win_glow: float = float(_cur_state.get("win_glow", 0.0))
	if win_glow > 0.04:
		for w in _town_windows:
			var flk: float = 0.86 + 0.14 * sin(_time * 4.2 + float(w["ph"]))
			var wa: float = clampf(win_glow * flk, 0.0, 1.0)
			var wx: int = int(w["x"])
			var wy: int = int(w["y"])
			var ww: int = int(w["w"])
			var wh: int = int(w["h"])
			# Warm amber window glow
			draw_rect(Rect2(wx - 1, wy - 1, ww + 2, wh + 2), Color(1.0, 0.68, 0.24, wa * 0.26))
			draw_rect(Rect2(wx, wy, ww, wh), Color(1.0, 0.84, 0.44, wa))

func _draw_near_ground() -> void:
	var g_col: Color = _cur_state["ground"]
	var mid_col: Color = _cur_state["hill_mid"]
	for x in range(CANVAS_W):
		var ny: int = _near_hill_y[x]
		draw_rect(Rect2(x, ny, 1, 5), mid_col)
		draw_rect(Rect2(x, ny + 5, 1, CANVAS_H - (ny + 5)), g_col)

func _draw_swaying_trees(wind: float) -> void:
	var t_hi: Color = _cur_state["tree_hi"]
	var t_mid: Color = _cur_state["tree_mid"]
	var t_lo: Color = _cur_state["tree_lo"]
	var trunk_col: Color = _cur_state["ground"].lightened(0.08)
	var rim_a: float = _lightning_alpha * 0.72
	var rim_col := Color(0.76, 0.90, 1.0, rim_a)

	for tr in _trees:
		var tx: int = int(tr["x"])
		var by: int = int(tr["base_y"])
		var th: int = int(tr["h"])
		var tw: int = int(tr["w"])
		var ph: float = float(tr["phase"])
		var kind: String = String(tr["kind"])

		# Wind-driven sway (gentle in clear, strong gusty lean in storm/breeze)
		var gust: float = sin(_time * (1.7 + wind * 0.95) + ph) * (0.7 + wind * 1.15)
		var lean: float = -wind * 0.65 if wind > 1.8 else 0.0
		var sway_top: int = int(round(gust + lean))
		var sway_mid: int = int(round((gust + lean) * 0.55))

		# Trunk
		draw_rect(Rect2(tx - 1, by - int(th * 0.48), 3, int(th * 0.52)), trunk_col)

		if kind == "pine":
			# 3 stacked pixel pine tiers swaying progressively more near the top
			var tiers: Array[Dictionary] = [
				{"dy": int(th * 0.36), "w": tw, "h": 9, "sw": int(round(float(sway_mid) * 0.5))},
				{"dy": int(th * 0.64), "w": tw - 3, "h": 9, "sw": sway_mid},
				{"dy": int(th * 0.90), "w": maxi(5, tw - 7), "h": 8, "sw": sway_top},
			]
			for ti in tiers:
				var cy: int = by - int(ti["dy"])
				var cw: int = int(ti["w"])
				var ch: int = int(ti["h"])
				var sw: int = int(ti["sw"])
				for ry in range(ch):
					var row_w: int = maxi(2, int(round(lerpf(2.0, float(cw), float(ry) / float(maxi(1, ch - 1))))))
					var rx: int = tx + sw - row_w / 2
					var col: Color = t_lo if ry >= ch - 2 else (t_hi if ry <= 2 else t_mid)
					draw_rect(Rect2(rx, cy - ch + ry, row_w, 1), col)
				if rim_a > 0.04:
					draw_rect(Rect2(tx + sw - 1, cy - ch, 3, 1), rim_col)
		else:
			# Layered cozy oak/deciduous canopy clusters
			var c1_x: int = tx + sway_mid
			var c1_y: int = by - int(th * 0.62)
			var c2_x: int = tx + sway_top
			var c2_y: int = by - int(th * 0.84)
			var r1: int = maxi(5, tw / 2)
			var r2: int = maxi(4, int(tw * 0.40))
			_draw_pixel_disc(c1_x, c1_y + 2, r1, t_lo)
			_draw_pixel_disc(c1_x - 2, c1_y, r1 - 1, t_mid)
			_draw_pixel_disc(c1_x + 2, c1_y, r1 - 1, t_mid)
			_draw_pixel_disc(c2_x, c2_y, r2, t_mid)
			_draw_pixel_disc(c2_x - 1, c2_y - 1, maxi(2, r2 - 2), t_hi)
			if rim_a > 0.04:
				draw_rect(Rect2(c2_x - r2 + 1, c2_y - r2, r2 * 2 - 2, 1), rim_col)

func _draw_street_lanterns() -> void:
	var lantern_a: float = float(_cur_state.get("lantern_alpha", 0.0))
	var iron_col := Color("#16141c")
	var iron_hi := Color("#332f40")

	for i in range(_lanterns.size()):
		var lp: Vector2i = _lanterns[i]
		var lx: int = lp.x
		var ly: int = lp.y
		# Wrought-iron post, base, bracket & lantern cap
		draw_rect(Rect2(lx - 1, ly + 12, 3, 8), iron_col)
		draw_rect(Rect2(lx, ly - 2, 1, 16), iron_col)
		draw_rect(Rect2(lx, ly - 2, 1, 2), iron_hi)
		draw_rect(Rect2(lx, ly - 3, 4, 1), iron_col) # Bracket arm
		draw_rect(Rect2(lx + 2, ly - 2, 3, 1), iron_col) # Lantern cap
		draw_rect(Rect2(lx + 2, ly + 2, 3, 1), iron_col) # Lantern bottom

		var gx: int = lx + 3
		var gy: int = ly
		if lantern_a > 0.03:
			var flk: float = 0.88 + 0.12 * sin(_time * 6.4 + float(i) * 2.3)
			var la: float = clampf(lantern_a * flk, 0.0, 1.0)
			# Crisp stepped warm pixel halo
			_draw_pixel_disc(gx, gy, 11, Color(1.0, 0.56, 0.16, 0.14 * la))
			_draw_pixel_disc(gx, gy, 7, Color(1.0, 0.72, 0.26, 0.26 * la))
			_draw_pixel_disc(gx, gy, 4, Color(1.0, 0.86, 0.44, 0.42 * la))
			# Bright lantern glass core
			draw_rect(Rect2(lx + 2, ly - 1, 3, 3), Color(1.0, 0.78, 0.30, la))
			draw_rect(Rect2(lx + 3, ly, 1, 1), Color(1.0, 0.97, 0.78, la))
		else:
			# Unlit daytime glass lantern pane
			draw_rect(Rect2(lx + 2, ly - 1, 3, 3), Color(0.70, 0.78, 0.84, 0.65))

func _draw_ext_rain() -> void:
	var slant: int = (-4 if _is_stormy else -2) - int(round(_breeze_boost * 2.0))
	for r in _ext_rain:
		var x0: int = int(round(float(r["x"])))
		var y0: int = int(round(float(r["y"])))
		var rlen: int = int(r["len"])
		var ra: float = minf(0.95, float(r["alpha"]) + _lightning_alpha * 0.30)
		var rcol := Color(0.76, 0.90, 1.0, ra)
		_draw_pixel_line(x0, y0, x0 + slant, y0 + rlen, rcol, 1)

# ==================== INTEGER PIXEL PRIMITIVES ====================

func _draw_pixel_disc(cx: int, cy: int, radius: int, col: Color) -> void:
	if radius <= 0 or col.a <= 0.005:
		return
	var r2: int = radius * radius
	for dy in range(-radius, radius + 1):
		var rem: int = r2 - dy * dy
		if rem < 0:
			continue
		var dx: int = int(sqrt(float(rem)))
		draw_rect(Rect2(cx - dx, cy + dy, dx * 2 + 1, 1), col)

func _draw_pixel_line(x0: int, y0: int, x1: int, y1: int, col: Color, thickness: int = 1) -> void:
	var dx: int = absi(x1 - x0)
	var dy: int = absi(y1 - y0)
	var steps: int = maxi(dx, dy)
	if steps == 0:
		draw_rect(Rect2(x0, y0, thickness, thickness), col)
		return
	var off: int = thickness / 2
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var px: int = int(round(lerpf(float(x0), float(x1), t)))
		var py: int = int(round(lerpf(float(y0), float(y1), t)))
		draw_rect(Rect2(px - off, py - off, thickness, thickness), col)
