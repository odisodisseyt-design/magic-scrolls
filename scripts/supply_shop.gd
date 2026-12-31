class_name SupplyShop
extends RefCounted

# "Лавка поставок" — Supply & Customization Shop catalog:
# - Tab 1 ("Мастерская"): 5x5 / 6x6 workbenches, extra presets, embossed parchment
# - Tab 2 ("Уют лавки"):
#     1) Progressive 4-tier interior upgrades ("Грейды"): cat_bed, lighting, shelves, counter
#     2) Swaying & interactive decor items: herbs, curtains, silk banners, hearth rug, frontier map
#     3) 4 switchable interior themes: Тихий приют (default), Звёздная обсерватория,
#        Лесная травница, Столичный кабинет
# All UI text is in Russian.

const DEFAULT_TIERS := {
	"cat_bed": 1,
	"lighting": 1,
	"shelves": 1,
	"counter": 1,
}

const MAP_ARCHMAGE_NOTES := [
	"Шпиль (400 лиг к востоку): «Надеюсь, Совет до сих пор ищет мой парадный колпак на вешалке.»",
	"Тиховодье (вы здесь): «Лучшие плюшки на окраине, тёплая печка и ровно ноль военных советов.»",
	"Перевал Ветров: «Слишком узкая дорога для столичных карет. Идеальный фильтр от незваных гостей.»",
	"Болото Споров: «Два графа воевали за него тридцать лет, пока не утопили саму карту границ.»",
	"Тихая Бухта: «Старый маячник Прохор варит отличный сбитень. Надо бы заглянуть с котом.»",
	"Старая переправа Савелия: «Туман гуще киселя, зато рыбаки не задают лишних вопросов о прошлом.»",
	"Липовая пасека Пахома: «Пчёлы знают все городские сплетни на день раньше почтальона Гриши.»",
	"Ратушная башня Герасима: «Часы идут на две секунды быстрее столичных — и, пожалуй, так даже лучше.»",
]

static func make_default_tiers() -> Dictionary:
	return DEFAULT_TIERS.duplicate(true)

static func get_tier(tiers: Dictionary, track_id: String) -> int:
	return clampi(int(tiers.get(track_id, 1)), 1, 4)

static func get_workshop_items() -> Array[Dictionary]:
	return [
		{
			"id": "workbench_5x5",
			"name": "Большой верстак 5×5",
			"price": 250,
			"desc": "Расширяет сетку свитка до 5×5 для более сложных рунных цепей.",
			"sheet": "res://assets/sprites/icons_hud_4x1.png",
			"cols": 4,
			"index": 3,
			"prereq": "",
		},
		{
			"id": "workbench_6x6",
			"name": "Мастерский верстак 6×6",
			"price": 450,
			"desc": "Вершина ремесла: огромная сетка 6×6 для грандиозных свитков.",
			"sheet": "res://assets/sprites/icons_hud_4x1.png",
			"cols": 4,
			"index": 3,
			"prereq": "workbench_5x5",
		},
		{
			"id": "extra_presets",
			"name": "Дополнительные закладки заготовок",
			"price": 120,
			"desc": "Расширяет Книгу знаний до 10 закладок для сохранения и быстрой выкладки своих схем.",
			"sheet": "res://assets/sprites/scroll_vfx_props_4x1.png",
			"cols": 4,
			"index": 0,
			"prereq": "",
		},
		{
			"id": "embossed_parchment",
			"name": "Тиснёный пергамент",
			"price": 160,
			"desc": "Повышает цену продажи свитков на +20% и смягчает штрафы за побочные эффекты и осечки.",
			"sheet": "res://assets/sprites/scroll_vfx_props_4x1.png",
			"cols": 4,
			"index": 1,
			"prereq": "",
		},
		{
			"id": "rune_compass",
			"name": "Латунный рунный циркуль",
			"price": 190,
			"desc": "Увеличивает награду за творческие многорунные связки (+8 зол. за каждую синергию стихий).",
			"sheet": "res://assets/sprites/supply_extras_4x1.png",
			"cols": 4,
			"index": 0,
			"prereq": "",
		},
		{
			"id": "silver_ink",
			"name": "Серебряные чернила",
			"price": 240,
			"desc": "Делает линии рун безупречно чистыми: +12% к репутации и +6 зол. за каждый удачный свиток.",
			"sheet": "res://assets/sprites/supply_extras_4x1.png",
			"cols": 4,
			"index": 1,
			"prereq": "",
		},
	]

static func get_tier_tracks() -> Array[Dictionary]:
	return [
		{
			"id": "cat_bed",
			"track_name": "Лежанка кота",
			"sheet": "res://assets/sprites/shop_decor_cat_3x1.png",
			"cols": 3,
			"index": 0,
			"tiers": [
				{"tier": 1, "name": "Потёртый плед", "price": 0, "desc": "Скромный шерстяной плед у печки — базовый уют."},
				{"tier": 2, "name": "Бархатная лежанка", "price": 95, "desc": "+15% к чаевым от довольных посетителей."},
				{"tier": 3, "name": "Лежанка с балдахином", "price": 220, "desc": "Мягко покачивающийся балдахин; +25% к чаевым и спокойные клиенты."},
				{"tier": 4, "name": "Шёлковый лежак архимага", "price": 420, "desc": "Королевский шёлк с рунным сиянием; +35% к чаевым и ежедневный подарок от кота (нажмите на лежак!)."},
			],
		},
		{
			"id": "lighting",
			"track_name": "Освещение лавки",
			"sheet": "res://assets/sprites/shop_decor_interior_4x1.png",
			"cols": 4,
			"index": 0,
			"tiers": [
				{"tier": 1, "name": "Восковые свечи", "price": 0, "desc": "Простые огарки на стенах — тёплый, но скромный свет."},
				{"tier": 2, "name": "Фонарь у входа и кованые свечи", "price": 140, "desc": "+1 дополнительный посетитель каждый день."},
				{"tier": 3, "name": "Хрустальная люстра", "price": 290, "desc": "Переливается в такт погоде; +10% к репутации за чистые свитки."},
				{"tier": 4, "name": "Парящие светильники", "price": 480, "desc": "Парящие сферы под потолком (нажмите для вспышки!); снижают штраф за нестабильность."},
			],
		},
		{
			"id": "shelves",
			"track_name": "Полки и алхимия",
			"sheet": "res://assets/sprites/shop_decor_interior_4x1.png",
			"cols": 4,
			"index": 1,
			"tiers": [
				{"tier": 1, "name": "Простые полки", "price": 0, "desc": "Редкие склянки и связки старых заметок."},
				{"tier": 2, "name": "Алхимические склянки", "price": 160, "desc": "Звенят и пузырятся при нажатии; +8% к цене всех свитков."},
				{"tier": 3, "name": "Витрина редких зелий", "price": 310, "desc": "Светящиеся флаконы; +12% к оплате за сложные и богатые заказы."},
				{"tier": 4, "name": "Реликвии старой школы", "price": 520, "desc": "Дымящиеся сосуды и редкости; +18% к доходу в Акте III и Вольной жизни."},
			],
		},
		{
			"id": "counter",
			"track_name": "Прилавок мастера",
			"sheet": "res://assets/sprites/shop_decor_counter_3x1.png",
			"cols": 3,
			"index": 0,
			"tiers": [
				{"tier": 1, "name": "Дубовый прилавок", "price": 0, "desc": "Крепкая столешница с царапинами от старых свитков."},
				{"tier": 2, "name": "Песочные часы и колокольчик", "price": 150, "desc": "Нажмите на часы ради подсказки о желании клиента, а на колокольчик — ради звона."},
				{"tier": 3, "name": "Самовар и перо феникса", "price": 270, "desc": "Нажмите на самовар, чтобы пустить уютный пар; перо феникса даёт +15% к цене свитков."},
				{"tier": 4, "name": "Настольная астролябия", "price": 460, "desc": "Вращающиеся кольца и мягкое сияние; снижает штраф на сложных схемах."},
			],
		},
	]

static func get_decor_items() -> Array[Dictionary]:
	return [
		{
			"id": "decor_herbs",
			"name": "Связки трав под балками",
			"price": 95,
			"desc": "Плавно покачивающиеся травы; смягчают потерю репутации при неудачных заказах.",
			"sheet": "res://assets/sprites/shop_decor_interior_4x1.png",
			"cols": 4,
			"index": 2,
			"region": Rect2(648, 30, 155, 285),
		},
		{
			"id": "decor_curtains",
			"name": "Льняные занавески",
			"price": 110,
			"desc": "Лёгкие шторы у окна и двери — колышутся от сквозняка и прихода гостей.",
			"sheet": "res://assets/sprites/shop_themes_props_2x1.png",
			"cols": 2,
			"index": 1,
			"region": Rect2(259, 0, 250, 128),
		},
		{
			"id": "decor_banners",
			"name": "Шёлковые вымпелы",
			"price": 130,
			"desc": "Настенные вымпелы с мягкой волной ткани; добавляют лавке благородный уют (+3 зол. к заказу).",
			"sheet": "res://assets/sprites/shop_themes_props_2x1.png",
			"cols": 2,
			"index": 0,
			"region": Rect2(58, 0, 182, 128),
		},
		{
			"id": "decor_rug",
			"name": "Узорчатый ковёр",
			"price": 180,
			"desc": "Уютный ковёр у печки: посетители приходят терпеливее и оставляют +5 зол. благодарности.",
			"sheet": "res://assets/sprites/shop_decor_interior_4x1.png",
			"cols": 4,
			"index": 3,
		},
		{
			"id": "decor_map",
			"name": "Карта окраин",
			"price": 145,
			"desc": "Настенная карта с булавками — нажимайте на неё, чтобы читать ироничные заметки архимага.",
			"sheet": "res://assets/sprites/scroll_vfx_props_4x1.png",
			"cols": 4,
			"index": 0,
		},
		{
			"id": "decor_windchime",
			"name": "Хрустальная музыка ветра",
			"price": 125,
			"desc": "Подвеска у окна — мелодично звенит на сквозняке и приносит +4 зол. в дождливые и грозовые дни.",
			"sheet": "res://assets/sprites/supply_extras_4x1.png",
			"cols": 4,
			"index": 2,
		},
		{
			"id": "decor_terrarium",
			"name": "Светящийся флорариум",
			"price": 165,
			"desc": "Стеклянный купол с лунным мхом на прилавке — мягко светится и приносит +4 зол. за удачный свиток.",
			"sheet": "res://assets/sprites/supply_extras_4x1.png",
			"cols": 4,
			"index": 3,
		},
		{
			"id": "decor_cat_toy",
			"name": "Клубок с колокольчиком",
			"price": 135,
			"desc": "Любимая игрушка рыжего соседа: +10% к чаевым за отличные свитки и больше мурлыканья!",
			"sheet": "res://assets/sprites/shop_decor_cat_3x1.png",
			"cols": 3,
			"index": 1,
		},
	]

static func get_theme_items() -> Array[Dictionary]:
	return [
		{
			"id": "default",
			"name": "Тихий приют",
			"price": 0,
			"desc": "Базовый тёплый уют деревянной лавки со свечами и запахом старого пергамента.",
			"sheet": "res://assets/sprites/shop_decor_interior_4x1.png",
			"cols": 4,
			"index": 3,
			"is_default": true,
		},
		{
			"id": "theme_observatory",
			"name": "Звёздная обсерватория",
			"price": 260,
			"desc": "Глубокое индиго и золото, звёздные карты и латунная астролябия.",
			"sheet": "res://assets/sprites/shop_themes_props_2x1.png",
			"cols": 2,
			"index": 0,
			"region": Rect2(58, 0, 182, 128),
			"is_default": false,
		},
		{
			"id": "theme_herbalist",
			"name": "Лесная травница",
			"price": 260,
			"desc": "Плющ на балках, тёплые солнечные лучи и горшки с волшебными травами.",
			"sheet": "res://assets/sprites/shop_themes_props_2x1.png",
			"cols": 2,
			"index": 1,
			"region": Rect2(259, 0, 250, 128),
			"is_default": false,
		},
		{
			"id": "theme_capital_study",
			"name": "Столичный кабинет",
			"price": 340,
			"desc": "Бордовый бархат, позолоченные рамы и аристократический лоск — без единого советника!",
			"sheet": "res://assets/sprites/shop_decor_counter_3x1.png",
			"cols": 3,
			"index": 1,
			"is_default": false,
		},
	]


class ShopDecorLayer extends Control:
	# Renders all progressive interior tiers, swaying/interactive decor, and switchable
	# interior themes inside the shop viewport across three depth-ordered layer hosts:
	# - _back_host: walls, ceiling beams, window curtains, back shelves, floor rug (behind customer & speech bubble)
	# - _counter_host: cat bed (under cat) and upgraded counter props (non-overlapping with base counter props)
	# - _over_cat_host: cat bed canopy draped above the cat
	signal hourglass_clicked()
	signal samovar_clicked()
	signal floating_orbs_clicked()
	signal map_pin_clicked(note_ru: String)
	signal cat_daily_bonus_clicked()
	signal prop_interacted(sfx_kind: String)

	var _time: float = 0.0
	var _gust_strength: float = 0.0
	var _is_stormy: bool = false
	var _map_note_idx: int = 0
	var _tiers: Dictionary = SupplyShop.make_default_tiers()
	var _purchased: Dictionary = {}

	var _back_host: Control
	var _counter_host: Control
	var _over_cat_host: Control

	# Theme visuals
	var _theme_tint: ColorRect
	var _theme_prop_l: TextureRect
	var _theme_prop_r: TextureRect

	# Swaying & interactive standalone decor
	var _herbs_btn: TextureButton
	var _curtain_l: PanelContainer
	var _curtain_r: PanelContainer
	var _banner_l: PanelContainer
	var _banner_r: PanelContainer
	var _rug_rect: TextureRect
	var _map_btn: Button
	var _windchime_btn: TextureButton
	var _terrarium_btn: TextureButton
	var _terrarium_glow: CandleLight
	var _cat_toy_btn: TextureButton

	# Tiered tracks visuals
	var _cat_bed_rect: TextureRect
	var _cat_canopy: PanelContainer
	var _cat_archmage_btn: Button
	var _cat_archmage_glow: CandleLight

	var _lantern_glow: CandleLight
	var _lantern_btn: TextureButton
	var _chandelier_panel: PanelContainer
	var _chandelier_glow: CandleLight
	var _orbs_btn: Button
	var _orb_nodes: Array[Control] = []

	var _shelves_btn: TextureButton
	var _shelves_glow: CandleLight
	var _shelves_steam: CPUParticles2D

	var _hourglass_btn: TextureButton
	var _hourglass_sand: CPUParticles2D
	var _hourglass_tween: Tween
	var _quill_btn: TextureButton
	var _samovar_btn: Button
	var _samovar_steam: CPUParticles2D
	var _astrolabe_btn: Button
	var _astrolabe_ring: PanelContainer
	var _astrolabe_glow: CandleLight

	func setup_layers(back_host: Control, counter_host: Control, over_cat_host: Control) -> void:
		_back_host = back_host
		_counter_host = counter_host
		_over_cat_host = over_cat_host

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		if _back_host == null:
			_back_host = self
		if _counter_host == null:
			_counter_host = self
		if _over_cat_host == null:
			_over_cat_host = self
		_build_slots()
		call_deferred("_sync_pivots")

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			_sync_pivots()

	func _sync_pivots() -> void:
		for strip in [_curtain_l, _curtain_r, _banner_l, _banner_r, _cat_canopy]:
			if strip != null:
				strip.pivot_offset = Vector2(strip.size.x * 0.5, 4.0)
		if _herbs_btn != null:
			_herbs_btn.pivot_offset = Vector2(_herbs_btn.size.x * 0.5, 4.0)
		if _windchime_btn != null:
			_windchime_btn.pivot_offset = Vector2(_windchime_btn.size.x * 0.5, 4.0)
		if _lantern_btn != null:
			_lantern_btn.pivot_offset = Vector2(_lantern_btn.size.x * 0.5, 4.0)
		if _shelves_btn != null:
			_shelves_btn.pivot_offset = Vector2(_shelves_btn.size.x * 0.5, _shelves_btn.size.y * 0.85)
			if _shelves_steam != null:
				_shelves_steam.position = Vector2(_shelves_btn.size.x * 0.5, _shelves_btn.size.y * 0.22)

	func _process(delta: float) -> void:
		_time += delta
		if _gust_strength > 0.0:
			_gust_strength = maxf(0.0, _gust_strength - delta * 1.4)

		var gust_wave: float = sin(_time * 7.5) * _gust_strength * 0.14

		# Continuous gentle sway for hanging herbs & crystal windchime
		if _herbs_btn != null and _herbs_btn.visible:
			_herbs_btn.rotation = sin(_time * 1.6) * 0.05 + gust_wave * 0.6
		if _windchime_btn != null and _windchime_btn.visible:
			var storm_mult: float = 1.65 if _is_stormy else 1.0
			_windchime_btn.rotation = sin(_time * 2.1 + 0.7) * 0.06 * storm_mult + gust_wave * 1.15

		# Continuous flowing sway for linen curtains (reacts strongly to breeze / door openings)
		if _curtain_l != null and _curtain_l.visible:
			_curtain_l.rotation = sin(_time * 1.4) * 0.045 + gust_wave
		if _curtain_r != null and _curtain_r.visible:
			_curtain_r.rotation = -sin(_time * 1.5 + 0.8) * 0.045 - gust_wave

		# Subtle wave for silk banners
		if _banner_l != null and _banner_l.visible:
			_banner_l.rotation = sin(_time * 1.8 + 0.4) * 0.038 + gust_wave * 0.5
		if _banner_r != null and _banner_r.visible:
			_banner_r.rotation = -sin(_time * 1.8 + 1.4) * 0.038 - gust_wave * 0.5

		# Canopy sway for Cat Bed Tier 3+
		if _cat_canopy != null and _cat_canopy.visible:
			_cat_canopy.rotation = sin(_time * 1.3) * 0.032 + gust_wave * 0.3

		# Floating lighting orbs Tier 4 gentle bobbing
		if _orbs_btn != null and _orbs_btn.visible:
			for i in range(_orb_nodes.size()):
				var orb: Control = _orb_nodes[i]
				orb.position.y = 10.0 + sin(_time * 2.2 + float(i) * 2.1) * 5.5

		# Tabletop astrolabe Tier 4 gentle rotation
		if _astrolabe_ring != null and _astrolabe_btn != null and _astrolabe_btn.visible:
			_astrolabe_ring.rotation = fmod(_time * 0.55, TAU)

	func trigger_breeze_gust() -> void:
		_gust_strength = 1.0

	func set_weather_mood(stormy: bool) -> void:
		_is_stormy = stormy
		if _chandelier_glow != null:
			_chandelier_glow.glow_color = Color(0.55, 0.82, 1.0, 0.38) if stormy else Color(1.0, 0.86, 0.52, 0.34)

	func _build_slots() -> void:
		# =====================================================================
		# BACK LAYER (_back_host): Behind customer, speech bubble, and counter
		# =====================================================================

		# 1. Theme color grading tint & ceiling/wall theme props
		_theme_tint = ColorRect.new()
		_theme_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_theme_tint.color = Color(0, 0, 0, 0)
		_theme_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_back_host.add_child(_theme_tint)

		# Floor rug (sits flat on the wooden shop floor behind the counter)
		_rug_rect = _make_anchored_prop(
			_back_host,
			UITheme.get_sheet_cell("res://assets/sprites/shop_decor_interior_4x1.png", 4, 3),
			0.22, 0.76, 0.64, 0.90,
			TextureRect.STRETCH_SCALE
		)

		# Shelves & Alchemy Tiers (aligned directly over the right-center back bookcase)
		_shelves_glow = CandleLight.new()
		_shelves_glow.anchor_left = 0.40
		_shelves_glow.anchor_top = 0.33
		_shelves_glow.anchor_right = 0.60
		_shelves_glow.anchor_bottom = 0.76
		_shelves_glow.glow_radius = 54.0
		_shelves_glow.glow_color = Color(0.45, 0.90, 1.0, 0.28)
		_shelves_glow.visible = false
		_back_host.add_child(_shelves_glow)

		_shelves_btn = _make_anchored_interactive_prop(
			_back_host,
			UITheme.get_sheet_cell("res://assets/sprites/shop_decor_interior_4x1.png", 4, 1),
			0.41, 0.35, 0.59, 0.75,
			"glass_clink", "wobble", Color("#72f0ff"), _shelves_glow
		)

		_shelves_steam = CPUParticles2D.new()
		_shelves_steam.position = Vector2(60, 26)
		_shelves_steam.emitting = false
		_shelves_steam.amount = 10
		_shelves_steam.lifetime = 1.4
		_shelves_steam.direction = Vector2(0, -1)
		_shelves_steam.spread = 32.0
		_shelves_steam.initial_velocity_min = 10.0
		_shelves_steam.initial_velocity_max = 22.0
		_shelves_steam.gravity = Vector2(0, -6)
		_shelves_steam.scale_amount_min = 2.4
		_shelves_steam.scale_amount_max = 4.2
		_shelves_steam.color = Color(0.86, 0.96, 1.0, 0.55)
		_shelves_btn.add_child(_shelves_steam)

		# Wall Frontier Map ("Карта окраин") mounted on the left stone wall above the side shelves
		_map_btn = Button.new()
		_map_btn.text = "🗺"
		_map_btn.focus_mode = Control.FOCUS_NONE
		_map_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_map_btn.anchor_left = 0.03
		_map_btn.anchor_top = 0.15
		_map_btn.anchor_right = 0.12
		_map_btn.anchor_bottom = 0.31
		_map_btn.visible = false
		_map_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(_map_btn, Color("#dcc294"), Color("#7d4f28"), 22, Color("#4a2410"))
		_map_btn.pressed.connect(func() -> void:
			if get_viewport().gui_is_dragging():
				return
			SaveManager.trigger_haptic(14)
			var note: String = MAP_ARCHMAGE_NOTES[_map_note_idx % MAP_ARCHMAGE_NOTES.size()]
			_map_note_idx += 1
			prop_interacted.emit("paper")
			map_pin_clicked.emit(note)
		)
		_back_host.add_child(_map_btn)

		# Silk wall banners hanging neatly on the upper back stone pillars (above the wall candles)
		_banner_l = _make_anchored_fabric_strip(_back_host, Color("#7a2834"), UITheme.COL_GOLD, 0.356, 0.17, 0.392, 0.35)
		_banner_r = _make_anchored_fabric_strip(_back_host, Color("#25455c"), UITheme.COL_GOLD, 0.606, 0.17, 0.642, 0.35)

		# Linen curtains framing the bay window edges cleanly (clear of the cat canopy below)
		_curtain_l = _make_anchored_fabric_strip(_back_host, Color("#e8dcc4"), Color("#a68f6d"), 0.674, 0.25, 0.702, 0.68)
		_curtain_r = _make_anchored_fabric_strip(_back_host, Color("#e8dcc4"), Color("#a68f6d"), 0.844, 0.25, 0.872, 0.68)

		# Theme props mounted neatly along the upper-left and upper-right beams
		_theme_prop_l = _make_anchored_prop(
			_back_host,
			UITheme.get_sheet_region("res://assets/sprites/shop_themes_props_2x1.png", Rect2(58, 0, 182, 128)),
			0.02, 0.02, 0.17, 0.22,
			TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		)
		_theme_prop_r = _make_anchored_prop(
			_back_host,
			UITheme.get_sheet_region("res://assets/sprites/shop_themes_props_2x1.png", Rect2(259, 0, 250, 128)),
			0.66, 0.02, 0.85, 0.22,
			TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		)

		# Hanging herbs bundle on the left ceiling beam (cleanly cropped without rug sliver)
		_herbs_btn = _make_anchored_interactive_prop(
			_back_host,
			UITheme.get_sheet_region("res://assets/sprites/shop_decor_interior_4x1.png", Rect2(648, 30, 155, 285)),
			0.26, 0.01, 0.37, 0.29,
			"herb_rustle", "sway", Color("#8fd16a")
		)

		# Lighting Tiers (Tier 2 Lantern, Tier 3 Chandelier, Tier 4 Floating Orbs)
		_lantern_glow = CandleLight.new()
		_lantern_glow.anchor_left = 0.71
		_lantern_glow.anchor_top = 0.01
		_lantern_glow.anchor_right = 0.85
		_lantern_glow.anchor_bottom = 0.29
		_lantern_glow.glow_radius = 48.0
		_lantern_glow.glow_color = Color(1.0, 0.72, 0.28, 0.30)
		_lantern_glow.visible = false
		_back_host.add_child(_lantern_glow)

		_lantern_btn = _make_anchored_interactive_prop(
			_back_host,
			UITheme.get_sheet_cell("res://assets/sprites/shop_decor_interior_4x1.png", 4, 0),
			0.72, 0.02, 0.84, 0.27,
			"flame_flare", "sway", UITheme.COL_GOLD, _lantern_glow
		)

		_chandelier_glow = CandleLight.new()
		_chandelier_glow.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		_chandelier_glow.offset_left = 290
		_chandelier_glow.offset_right = -290
		_chandelier_glow.offset_top = 0
		_chandelier_glow.offset_bottom = 110
		_chandelier_glow.glow_radius = 68.0
		_chandelier_glow.glow_color = Color(1.0, 0.86, 0.52, 0.34)
		_chandelier_glow.visible = false
		_back_host.add_child(_chandelier_glow)

		_chandelier_panel = PanelContainer.new()
		_chandelier_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_chandelier_panel.offset_left = -46
		_chandelier_panel.offset_right = 46
		_chandelier_panel.offset_top = 4
		_chandelier_panel.offset_bottom = 40
		_chandelier_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_chandelier_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.32, 0.24, 0.14, 0.82), Color("#ffe9a6"), 2, 12, 8, 4))
		_chandelier_panel.visible = false
		var ch_lbl := Label.new()
		ch_lbl.text = "✦ ✧ ✦"
		ch_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ch_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		ch_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(ch_lbl, 16)
		ch_lbl.add_theme_color_override("font_color", Color("#fff5cc"))
		_chandelier_panel.add_child(ch_lbl)
		_back_host.add_child(_chandelier_panel)

		# Tier 4 Floating Lighting Orbs (flanking and below chandelier, interactive on tap)
		_orbs_btn = Button.new()
		_orbs_btn.flat = true
		_orbs_btn.focus_mode = Control.FOCUS_NONE
		_orbs_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_orbs_btn.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_orbs_btn.offset_left = -126
		_orbs_btn.offset_right = 126
		_orbs_btn.offset_top = 34
		_orbs_btn.offset_bottom = 86
		_orbs_btn.visible = false
		_orbs_btn.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		_orbs_btn.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		_orbs_btn.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		_orb_nodes.clear()
		for ox in [22.0, 115.0, 208.0]:
			var orb := PanelContainer.new()
			orb.position = Vector2(ox, 12.0)
			orb.custom_minimum_size = Vector2(22, 22)
			orb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			orb.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#d8ffff"), Color("#6cf0ff"), 2, 11, 2, 2))
			_orbs_btn.add_child(orb)
			_orb_nodes.append(orb)
		var orb_sparks := CPUParticles2D.new()
		orb_sparks.position = Vector2(126, 26)
		orb_sparks.emitting = false
		orb_sparks.one_shot = true
		orb_sparks.amount = 16
		orb_sparks.lifetime = 0.7
		orb_sparks.spread = 180.0
		orb_sparks.initial_velocity_min = 20.0
		orb_sparks.initial_velocity_max = 58.0
		orb_sparks.gravity = Vector2(0, 10)
		orb_sparks.scale_amount_min = 2.2
		orb_sparks.scale_amount_max = 4.0
		orb_sparks.color = Color("#9bf8ff")
		_orbs_btn.add_child(orb_sparks)
		_orbs_btn.pressed.connect(func() -> void:
			if get_viewport().gui_is_dragging():
				return
			orb_sparks.restart()
			orb_sparks.emitting = true
			if _chandelier_glow != null:
				_chandelier_glow.trigger_flare(1.1, 0.7)
			SaveManager.trigger_haptic(16)
			prop_interacted.emit("connect")
			floating_orbs_clicked.emit()
		)
		_back_host.add_child(_orbs_btn)

		# =====================================================================
		# COUNTER LAYER (_counter_host): On counter surface, UNDER the cat
		# =====================================================================

		# Cat Bed Tiers (drawn UNDER _cat_anim so the velvet cushion & tassels frame the cat)
		_cat_archmage_glow = CandleLight.new()
		_cat_archmage_glow.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		_cat_archmage_glow.offset_left = -168
		_cat_archmage_glow.offset_right = -2
		_cat_archmage_glow.offset_top = -124
		_cat_archmage_glow.offset_bottom = -4
		_cat_archmage_glow.glow_radius = 58.0
		_cat_archmage_glow.glow_color = Color(0.85, 0.65, 1.0, 0.34)
		_cat_archmage_glow.visible = false
		_counter_host.add_child(_cat_archmage_glow)

		_cat_bed_rect = _make_prop(
			_counter_host,
			"res://assets/sprites/shop_decor_cat_3x1.png", 3, 0,
			Control.PRESET_BOTTOM_RIGHT, -162, -92, -4, -10
		)

		_cat_archmage_btn = Button.new()
		_cat_archmage_btn.text = "✦"
		_cat_archmage_btn.focus_mode = Control.FOCUS_NONE
		_cat_archmage_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_cat_archmage_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		_cat_archmage_btn.offset_left = -152
		_cat_archmage_btn.offset_right = -116
		_cat_archmage_btn.offset_top = -116
		_cat_archmage_btn.offset_bottom = -80
		_cat_archmage_btn.visible = false
		_cat_archmage_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(_cat_archmage_btn, Color("#4c2366"), UITheme.COL_GOLD, 16, UITheme.COL_GOLD)
		_cat_archmage_btn.pressed.connect(func() -> void:
			if get_viewport().gui_is_dragging():
				return
			SaveManager.trigger_haptic(20)
			_cat_archmage_glow.trigger_flare(1.0, 0.7)
			cat_daily_bonus_clicked.emit()
		)
		_counter_host.add_child(_cat_archmage_btn)

		# Counter Tiers (non-overlapping slots along the 720px counter surface):
		# [10..78 inkwell] [80..136 bell] [140..198 quill] [202..254 samovar]
		# [258..314 hourglass] [318..444 town plaque] [448..500 astrolabe] [504..574 vials] [576..708 cat]
		_quill_btn = _make_interactive_prop(
			_counter_host,
			"res://assets/sprites/shop_decor_counter_3x1.png", 3, 1,
			Control.PRESET_BOTTOM_LEFT, 140, -92, 198, -18,
			"herb_rustle", "wobble", UITheme.COL_AMBER
		)

		# Samovar button (Tier 3+) -> puff of cozy steam!
		_samovar_btn = Button.new()
		_samovar_btn.text = "♨"
		_samovar_btn.focus_mode = Control.FOCUS_NONE
		_samovar_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_samovar_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		_samovar_btn.offset_left = 202
		_samovar_btn.offset_right = 254
		_samovar_btn.offset_top = -68
		_samovar_btn.offset_bottom = -20
		_samovar_btn.visible = false
		_samovar_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(_samovar_btn, Color("#8a5822"), UITheme.COL_GOLD, 22, Color("#fff5d4"))
		_samovar_steam = CPUParticles2D.new()
		_samovar_steam.position = Vector2(26, 8)
		_samovar_steam.emitting = false
		_samovar_steam.one_shot = true
		_samovar_steam.amount = 14
		_samovar_steam.lifetime = 0.9
		_samovar_steam.direction = Vector2(0, -1)
		_samovar_steam.spread = 35.0
		_samovar_steam.initial_velocity_min = 18.0
		_samovar_steam.initial_velocity_max = 42.0
		_samovar_steam.gravity = Vector2(0, -12)
		_samovar_steam.scale_amount_min = 3.0
		_samovar_steam.scale_amount_max = 5.5
		_samovar_steam.color = Color(0.95, 0.96, 1.0, 0.75)
		_samovar_btn.add_child(_samovar_steam)
		_samovar_btn.pressed.connect(func() -> void:
			if get_viewport().gui_is_dragging():
				return
			_samovar_steam.restart()
			_samovar_steam.emitting = true
			SaveManager.trigger_haptic(16)
			prop_interacted.emit("breeze_window")
			samovar_clicked.emit()
		)
		_counter_host.add_child(_samovar_btn)

		# Clickable Brass Hourglass (Counter Tier 2+)
		_hourglass_btn = TextureButton.new()
		_hourglass_btn.texture_normal = UITheme.get_sheet_cell("res://assets/sprites/shop_decor_counter_3x1.png", 3, 0)
		_hourglass_btn.ignore_texture_size = true
		_hourglass_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		_hourglass_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_hourglass_btn.focus_mode = Control.FOCUS_NONE
		_hourglass_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_hourglass_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		_hourglass_btn.offset_left = 258
		_hourglass_btn.offset_right = 314
		_hourglass_btn.offset_top = -84
		_hourglass_btn.offset_bottom = -16
		_hourglass_btn.pivot_offset = Vector2(28, 34)
		_hourglass_btn.visible = false
		_hourglass_btn.mouse_entered.connect(func() -> void:
			_hourglass_btn.modulate = Color(1.18, 1.14, 1.0, 1.0)
			_hourglass_btn.scale = Vector2(1.06, 1.06)
		)
		_hourglass_btn.mouse_exited.connect(func() -> void:
			_hourglass_btn.modulate = Color(1, 1, 1, 1)
			_hourglass_btn.scale = Vector2.ONE
		)
		_hourglass_btn.button_down.connect(func() -> void:
			_hourglass_btn.scale = Vector2(0.93, 0.93)
		)
		_hourglass_btn.pressed.connect(func() -> void:
			if get_viewport().gui_is_dragging():
				return
			play_hourglass_sand_anim()
			hourglass_clicked.emit()
		)
		_counter_host.add_child(_hourglass_btn)

		_hourglass_sand = CPUParticles2D.new()
		_hourglass_sand.position = Vector2(28, 22)
		_hourglass_sand.emitting = false
		_hourglass_sand.one_shot = true
		_hourglass_sand.amount = 16
		_hourglass_sand.lifetime = 0.85
		_hourglass_sand.direction = Vector2(0, 1)
		_hourglass_sand.spread = 22.0
		_hourglass_sand.initial_velocity_min = 12.0
		_hourglass_sand.initial_velocity_max = 28.0
		_hourglass_sand.gravity = Vector2(0, 34)
		_hourglass_sand.scale_amount_min = 2.0
		_hourglass_sand.scale_amount_max = 3.5
		_hourglass_sand.color = Color("#ffde73")
		_hourglass_btn.add_child(_hourglass_sand)

		# Tabletop Astrolabe (Counter Tier 4, cleanly between town plaque and glowing vials)
		_astrolabe_glow = CandleLight.new()
		_astrolabe_glow.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		_astrolabe_glow.offset_left = 428
		_astrolabe_glow.offset_right = 520
		_astrolabe_glow.offset_top = -104
		_astrolabe_glow.offset_bottom = -8
		_astrolabe_glow.glow_radius = 40.0
		_astrolabe_glow.glow_color = Color(0.45, 0.92, 1.0, 0.30)
		_astrolabe_glow.visible = false
		_counter_host.add_child(_astrolabe_glow)

		_astrolabe_btn = Button.new()
		_astrolabe_btn.flat = true
		_astrolabe_btn.focus_mode = Control.FOCUS_NONE
		_astrolabe_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_astrolabe_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		_astrolabe_btn.offset_left = 448
		_astrolabe_btn.offset_right = 500
		_astrolabe_btn.offset_top = -74
		_astrolabe_btn.offset_bottom = -22
		_astrolabe_btn.visible = false
		_astrolabe_btn.add_theme_stylebox_override("normal", UITheme.make_panel_style(Color(0.14, 0.22, 0.28, 0.85), UITheme.COL_GOLD, 2, 26, 4, 4))
		_astrolabe_btn.add_theme_stylebox_override("hover", UITheme.make_panel_style(Color(0.20, 0.30, 0.38, 0.92), Color("#ffe999"), 2, 26, 4, 4))
		_astrolabe_btn.add_theme_stylebox_override("pressed", UITheme.make_panel_style(Color(0.10, 0.16, 0.22, 0.95), UITheme.COL_CYAN, 2, 26, 4, 4))
		_astrolabe_ring = PanelContainer.new()
		_astrolabe_ring.position = Vector2(10, 10)
		_astrolabe_ring.custom_minimum_size = Vector2(32, 32)
		_astrolabe_ring.pivot_offset = Vector2(16, 16)
		_astrolabe_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_astrolabe_ring.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0, 0, 0, 0), UITheme.COL_CYAN, 2, 16, 2, 2))
		var astro_lbl := Label.new()
		astro_lbl.text = "✶"
		astro_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		astro_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		astro_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		astro_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(astro_lbl, 16)
		astro_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		_astrolabe_ring.add_child(astro_lbl)
		_astrolabe_btn.add_child(_astrolabe_ring)
		_astrolabe_btn.pressed.connect(func() -> void:
			if get_viewport().gui_is_dragging():
				return
			_astrolabe_glow.trigger_flare(1.0, 0.65)
			SaveManager.trigger_haptic(16)
			prop_interacted.emit("connect")
		)
		_counter_host.add_child(_astrolabe_btn)

		# Glowing Moon-Moss Terrarium (standalone decor sitting neatly on left-mid counter)
		_terrarium_glow = CandleLight.new()
		_terrarium_glow.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		_terrarium_glow.offset_left = 104
		_terrarium_glow.offset_right = 196
		_terrarium_glow.offset_top = -112
		_terrarium_glow.offset_bottom = -12
		_terrarium_glow.glow_radius = 44.0
		_terrarium_glow.glow_color = Color(0.42, 0.96, 0.78, 0.30)
		_terrarium_glow.visible = false
		_counter_host.add_child(_terrarium_glow)

		_terrarium_btn = _make_interactive_prop(
			_counter_host,
			"res://assets/sprites/supply_extras_4x1.png", 4, 3,
			Control.PRESET_BOTTOM_LEFT, 120, -86, 180, -18,
			"glass_clink", "wobble", Color("#7cf2d0"), _terrarium_glow
		)

		# Cat Yarn Toy with Bell (sitting next to the cat bed on the counter)
		_cat_toy_btn = _make_interactive_prop(
			_counter_host,
			"res://assets/sprites/shop_decor_cat_3x1.png", 3, 1,
			Control.PRESET_BOTTOM_RIGHT, -196, -64, -148, -16,
			"bell", "wobble", UITheme.COL_GOLD
		)

		# =====================================================================
		# OVER-CAT LAYER (_over_cat_host): Canopy draped above the cat bed
		# =====================================================================
		_cat_canopy = PanelContainer.new()
		_cat_canopy.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		_cat_canopy.offset_left = -152
		_cat_canopy.offset_right = -10
		_cat_canopy.offset_top = -142
		_cat_canopy.offset_bottom = -120
		_cat_canopy.pivot_offset = Vector2(71.0, 4.0)
		_cat_canopy.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cat_canopy.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#6b2442"), UITheme.COL_GOLD, 2, 8, 4, 4))
		_cat_canopy.visible = false
		_over_cat_host.add_child(_cat_canopy)

	func _make_anchored_fabric_strip(host: Control, fill_col: Color, border_col: Color, al: float, at: float, ar: float, ab: float) -> PanelContainer:
		var p := PanelContainer.new()
		p.anchor_left = al
		p.anchor_top = at
		p.anchor_right = ar
		p.anchor_bottom = ab
		p.offset_left = 0
		p.offset_top = 0
		p.offset_right = 0
		p.offset_bottom = 0
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", UITheme.make_panel_style(fill_col, border_col, 2, 6, 4, 4))
		p.visible = false
		host.add_child(p)
		return p

	func play_hourglass_sand_anim() -> void:
		if _hourglass_btn == null:
			return
		_hourglass_btn.pivot_offset = _hourglass_btn.size * 0.5
		if _hourglass_tween != null and _hourglass_tween.is_valid():
			_hourglass_tween.kill()
		_hourglass_btn.rotation = 0.0
		_hourglass_tween = create_tween()
		_hourglass_tween.tween_property(_hourglass_btn, "rotation", PI, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		_hourglass_tween.parallel().tween_property(_hourglass_btn, "modulate", Color(1.32, 1.24, 0.95, 1.0), 0.20)
		_hourglass_tween.tween_callback(func() -> void:
			if _hourglass_sand != null:
				_hourglass_sand.restart()
				_hourglass_sand.emitting = true
		)
		_hourglass_tween.tween_interval(0.35)
		_hourglass_tween.tween_property(_hourglass_btn, "rotation", TAU, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_hourglass_tween.parallel().tween_property(_hourglass_btn, "modulate", Color(1, 1, 1, 1), 0.32)
		_hourglass_tween.parallel().tween_property(_hourglass_btn, "scale", Vector2.ONE, 0.20)
		_hourglass_tween.tween_callback(func() -> void:
			_hourglass_btn.rotation = 0.0
		)

	func _make_anchored_interactive_prop(
		host: Control, tex: Texture2D, al: float, at: float, ar: float, ab: float,
		sfx_kind: String, motion_kind: String, spark_col: Color, linked_glow: CandleLight = null
	) -> TextureButton:
		var btn := TextureButton.new()
		btn.texture_normal = tex
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.anchor_left = al
		btn.anchor_top = at
		btn.anchor_right = ar
		btn.anchor_bottom = ab
		btn.offset_left = 0
		btn.offset_top = 0
		btn.offset_right = 0
		btn.offset_bottom = 0
		btn.visible = false
		_wire_interactive_prop(btn, sfx_kind, motion_kind, spark_col, linked_glow)
		host.add_child(btn)
		return btn

	func _make_interactive_prop(
		host: Control, sheet: String, cols: int, idx: int, preset: Control.LayoutPreset,
		l: float, t: float, r: float, b: float,
		sfx_kind: String, motion_kind: String, spark_col: Color, linked_glow: CandleLight = null
	) -> TextureButton:
		var btn := TextureButton.new()
		btn.texture_normal = UITheme.get_sheet_cell(sheet, cols, idx)
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.set_anchors_and_offsets_preset(preset)
		btn.offset_left = l
		btn.offset_top = t
		btn.offset_right = r
		btn.offset_bottom = b
		btn.visible = false
		var w: float = absf(r - l)
		var h: float = absf(b - t)
		btn.pivot_offset = Vector2(w * 0.5, 4.0 if motion_kind == "sway" else h * 0.85)
		_wire_interactive_prop(btn, sfx_kind, motion_kind, spark_col, linked_glow)
		host.add_child(btn)
		return btn

	func _wire_interactive_prop(btn: TextureButton, sfx_kind: String, motion_kind: String, spark_col: Color, linked_glow: CandleLight) -> void:
		var sparks := CPUParticles2D.new()
		sparks.position = Vector2(28, 28)
		sparks.emitting = false
		sparks.one_shot = true
		sparks.amount = 10
		sparks.lifetime = 0.65
		sparks.explosiveness = 0.75
		sparks.direction = Vector2(0, -1 if motion_kind != "sway" else 1)
		sparks.spread = 85.0
		sparks.initial_velocity_min = 16.0
		sparks.initial_velocity_max = 42.0
		sparks.gravity = Vector2(0, 14 if motion_kind == "sway" else -10)
		sparks.scale_amount_min = 2.0
		sparks.scale_amount_max = 3.8
		sparks.color = spark_col
		btn.add_child(sparks)

		btn.mouse_entered.connect(func() -> void:
			btn.modulate = Color(1.16, 1.13, 1.04, 1.0)
			btn.scale = Vector2(1.05, 1.05)
		)
		btn.mouse_exited.connect(func() -> void:
			btn.modulate = Color(1, 1, 1, 1)
			btn.scale = Vector2.ONE
		)
		btn.button_down.connect(func() -> void:
			btn.scale = Vector2(0.94, 0.94)
		)
		btn.pressed.connect(func() -> void:
			if get_viewport().gui_is_dragging():
				return
			SaveManager.trigger_haptic(14)
			sparks.position = btn.size * Vector2(0.5, 0.45)
			sparks.restart()
			sparks.emitting = true
			if linked_glow != null:
				linked_glow.trigger_flare(0.95, 0.65)
			if motion_kind == "sway":
				if btn == _herbs_btn:
					_gust_strength = maxf(_gust_strength, 0.95)
				else:
					var tw := btn.create_tween()
					tw.tween_property(btn, "rotation", 0.16, 0.12).set_ease(Tween.EASE_OUT)
					tw.tween_property(btn, "rotation", -0.13, 0.18).set_trans(Tween.TRANS_SINE)
					tw.tween_property(btn, "rotation", 0.08, 0.16).set_trans(Tween.TRANS_SINE)
					tw.tween_property(btn, "rotation", 0.0, 0.16)
			else:
				var tw := btn.create_tween()
				tw.tween_property(btn, "rotation", -0.12, 0.08)
				tw.parallel().tween_property(btn, "scale", Vector2(1.08, 0.94), 0.08)
				tw.parallel().tween_property(btn, "modulate", Color(1.30, 1.26, 1.15, 1.0), 0.08)
				tw.tween_property(btn, "rotation", 0.10, 0.10)
				tw.parallel().tween_property(btn, "scale", Vector2(0.97, 1.06), 0.10)
				tw.tween_property(btn, "rotation", 0.0, 0.12)
				tw.parallel().tween_property(btn, "scale", Vector2.ONE, 0.12)
				tw.parallel().tween_property(btn, "modulate", Color(1, 1, 1, 1), 0.25)
			prop_interacted.emit(sfx_kind)
		)

	func _make_anchored_prop(host: Control, tex: Texture2D, al: float, at: float, ar: float, ab: float, stretch: TextureRect.StretchMode) -> TextureRect:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.anchor_left = al
		tr.anchor_top = at
		tr.anchor_right = ar
		tr.anchor_bottom = ab
		tr.offset_left = 0
		tr.offset_top = 0
		tr.offset_right = 0
		tr.offset_bottom = 0
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = stretch
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.visible = false
		host.add_child(tr)
		return tr

	func _make_prop(host: Control, sheet: String, cols: int, idx: int, preset: Control.LayoutPreset, l: float, t: float, r: float, b: float) -> TextureRect:
		var tr := TextureRect.new()
		tr.texture = UITheme.get_sheet_cell(sheet, cols, idx)
		tr.set_anchors_and_offsets_preset(preset)
		tr.offset_left = l
		tr.offset_top = t
		tr.offset_right = r
		tr.offset_bottom = b
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.visible = false
		host.add_child(tr)
		return tr

	func apply_state(purchased: Dictionary, active_theme: String, tiers: Dictionary = {}, cat_bonus_claimed: bool = false) -> void:
		_purchased = purchased
		_tiers = tiers if not tiers.is_empty() else SupplyShop.make_default_tiers()

		var t_cat: int = SupplyShop.get_tier(_tiers, "cat_bed")
		var t_light: int = SupplyShop.get_tier(_tiers, "lighting")
		var t_shelves: int = SupplyShop.get_tier(_tiers, "shelves")
		var t_counter: int = SupplyShop.get_tier(_tiers, "counter")

		# Cat bed tiers
		_cat_bed_rect.visible = (t_cat >= 2)
		_cat_bed_rect.modulate = Color(1.18, 0.95, 1.25, 1.0) if t_cat >= 4 else Color(1, 1, 1, 1)
		_cat_canopy.visible = (t_cat >= 3)
		_cat_archmage_glow.visible = (t_cat >= 4)
		_cat_archmage_btn.visible = (t_cat >= 4 and not cat_bonus_claimed)

		# Lighting tiers
		_lantern_btn.visible = (t_light >= 2)
		_lantern_glow.visible = (t_light >= 2)
		_chandelier_panel.visible = (t_light >= 3)
		_chandelier_glow.visible = (t_light >= 3)
		_orbs_btn.visible = (t_light >= 4)

		# Shelves tiers
		_shelves_btn.visible = (t_shelves >= 2)
		_shelves_glow.visible = (t_shelves >= 3)
		_shelves_steam.emitting = (t_shelves >= 4)

		# Counter tiers
		_hourglass_btn.visible = (t_counter >= 2)
		_quill_btn.visible = (t_counter >= 3)
		_samovar_btn.visible = (t_counter >= 3)
		_astrolabe_btn.visible = (t_counter >= 4)
		_astrolabe_glow.visible = (t_counter >= 4)

		# Standalone swaying/interactive decor
		_herbs_btn.visible = bool(purchased.get("decor_herbs", false)) or bool(purchased.get("interior_herbs_amulets", false))
		var show_curtains: bool = bool(purchased.get("decor_curtains", false))
		_curtain_l.visible = show_curtains
		_curtain_r.visible = show_curtains
		var show_banners: bool = bool(purchased.get("decor_banners", false))
		_banner_l.visible = show_banners
		_banner_r.visible = show_banners
		_rug_rect.visible = bool(purchased.get("decor_rug", false)) or bool(purchased.get("interior_hearth_rug", false))
		_map_btn.visible = bool(purchased.get("decor_map", false))
		if _windchime_btn != null:
			_windchime_btn.visible = bool(purchased.get("decor_windchime", false))
		var show_terr: bool = bool(purchased.get("decor_terrarium", false))
		if _terrarium_btn != null:
			_terrarium_btn.visible = show_terr
		if _terrarium_glow != null:
			_terrarium_glow.visible = show_terr
		if _cat_toy_btn != null:
			_cat_toy_btn.visible = bool(purchased.get("decor_cat_toy", false))

		# Switchable interior themes (using cleanly cropped single-sprite regions)
		if active_theme == "theme_observatory":
			_theme_tint.color = Color(0.10, 0.14, 0.36, 0.22)
			_theme_prop_l.texture = UITheme.get_sheet_region("res://assets/sprites/shop_themes_props_2x1.png", Rect2(58, 0, 182, 128))
			_theme_prop_r.texture = UITheme.get_sheet_region("res://assets/sprites/shop_themes_props_2x1.png", Rect2(18, 134, 224, 125))
			_theme_prop_l.visible = true
			_theme_prop_r.visible = true
		elif active_theme == "theme_herbalist":
			_theme_tint.color = Color(0.24, 0.42, 0.18, 0.15)
			_theme_prop_l.texture = UITheme.get_sheet_region("res://assets/sprites/shop_themes_props_2x1.png", Rect2(259, 0, 250, 128))
			_theme_prop_r.texture = UITheme.get_sheet_region("res://assets/sprites/shop_themes_props_2x1.png", Rect2(260, 132, 258, 127))
			_theme_prop_l.visible = true
			_theme_prop_r.visible = true
		elif active_theme == "theme_capital_study":
			_theme_tint.color = Color(0.32, 0.09, 0.12, 0.18)
			_theme_prop_l.texture = UITheme.get_sheet_cell("res://assets/sprites/shop_decor_counter_3x1.png", 3, 1)
			_theme_prop_r.texture = UITheme.get_sheet_region("res://assets/sprites/shop_themes_props_2x1.png", Rect2(58, 0, 182, 128))
			_theme_prop_l.visible = true
			_theme_prop_r.visible = true
		else:
			_theme_tint.color = Color(0, 0, 0, 0)
			_theme_prop_l.visible = false
			_theme_prop_r.visible = false
		call_deferred("_sync_pivots")


class SupplyShopModal extends ColorRect:
	signal item_bought(item_id: String, price: int)
	signal tier_upgraded(track_id: String, next_tier: int, price: int)
	signal theme_toggled(theme_id: String)
	signal layer_style_bought(layer_id: String, style_id: String, price: int)
	signal layer_style_equipped(layer_id: String, style_id: String)
	signal closed()

	var _gold_lbl: Label
	var _tab_workshop: Button
	var _tab_cozy: Button
	var _list_vb: VBoxContainer
	var _active_tab: String = "workshop"
	var _cozy_subtab: String = "layers"
	var _active_layer_filter: String = InteriorLayers.LAYER_WALLS
	var _current_gold: int = 0
	var _purchased: Dictionary = {}
	var _tiers: Dictionary = SupplyShop.make_default_tiers()
	var _active_theme: String = "default"
	var _owned_layers: Dictionary = InteriorLayers.make_default_owned()
	var _equipped_layers: Dictionary = InteriorLayers.make_default_equipped()

	func _ready() -> void:
		color = Color(0.05, 0.03, 0.02, 0.90)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(center)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(648, 920)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#2a1912"), UITheme.COL_BORDER_GOLD, 4, 14, 18, 16))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 10)
		card.add_child(vb)

		# Header row: Title + Current Gold pouch
		var hdr_hb := HBoxContainer.new()
		hdr_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hdr_hb.add_theme_constant_override("separation", 12)
		vb.add_child(hdr_hb)

		var title := Label.new()
		title.text = "Лавка поставок"
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		title.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(title, 30)
		title.add_theme_color_override("font_color", UITheme.COL_GOLD)
		hdr_hb.add_child(title)

		var gold_plaque := PanelContainer.new()
		gold_plaque.add_theme_stylebox_override("panel", UITheme.make_brass_plaque_style(12, 5))
		hdr_hb.add_child(gold_plaque)

		var g_hb := HBoxContainer.new()
		g_hb.add_theme_constant_override("separation", 6)
		gold_plaque.add_child(g_hb)

		var g_ico := TextureRect.new()
		g_ico.texture = UITheme.get_sheet_cell("res://assets/sprites/hud_diegetic_3x1.png", 3, 1)
		g_ico.custom_minimum_size = Vector2(28, 28)
		g_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g_hb.add_child(g_ico)

		_gold_lbl = Label.new()
		_gold_lbl.text = "50 зол."
		_gold_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_gold_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_gold_lbl, 21)
		_gold_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		g_hb.add_child(_gold_lbl)

		# Two Tabs: "Мастерская" and "Уют лавки"
		var tabs_hb := HBoxContainer.new()
		tabs_hb.add_theme_constant_override("separation", 10)
		vb.add_child(tabs_hb)

		_tab_workshop = Button.new()
		_tab_workshop.text = "Мастерская"
		_tab_workshop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tab_workshop.custom_minimum_size = Vector2(0, 52)
		_tab_workshop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_tab_workshop.pressed.connect(func() -> void: _switch_tab("workshop"))
		tabs_hb.add_child(_tab_workshop)

		_tab_cozy = Button.new()
		_tab_cozy.text = "Уют лавки"
		_tab_cozy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_tab_cozy.custom_minimum_size = Vector2(0, 52)
		_tab_cozy.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_tab_cozy.pressed.connect(func() -> void: _switch_tab("cozy"))
		tabs_hb.add_child(_tab_cozy)

		# Scrollable catalog list
		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		vb.add_child(scroll)

		_list_vb = VBoxContainer.new()
		_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_list_vb.add_theme_constant_override("separation", 10)
		scroll.add_child(_list_vb)

		var close_btn := Button.new()
		close_btn.text = "Вернуться к итогам"
		close_btn.custom_minimum_size = Vector2(280, 58)
		close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(close_btn, Color("#5c3818"), UITheme.COL_GOLD, 21, UITheme.COL_TEXT_LIGHT)
		close_btn.pressed.connect(func() -> void:
			visible = false
			closed.emit()
		)
		vb.add_child(close_btn)

	func open_shop(
		cur_gold: int, purchased_map: Dictionary, active_theme_id: String,
		tiers_map: Dictionary = {}, owned_layers: Dictionary = {}, equipped_layers: Dictionary = {}
	) -> void:
		_current_gold = cur_gold
		_purchased = purchased_map
		_active_theme = active_theme_id
		_tiers = tiers_map if not tiers_map.is_empty() else SupplyShop.make_default_tiers()
		_owned_layers = owned_layers if not owned_layers.is_empty() else InteriorLayers.make_default_owned()
		_equipped_layers = equipped_layers if not equipped_layers.is_empty() else InteriorLayers.make_default_equipped()
		visible = true
		_refresh_view()

	func update_state(
		cur_gold: int, purchased_map: Dictionary, active_theme_id: String,
		tiers_map: Dictionary = {}, owned_layers: Dictionary = {}, equipped_layers: Dictionary = {}
	) -> void:
		_current_gold = cur_gold
		_purchased = purchased_map
		_active_theme = active_theme_id
		if not tiers_map.is_empty():
			_tiers = tiers_map
		if not owned_layers.is_empty():
			_owned_layers = owned_layers
		if not equipped_layers.is_empty():
			_equipped_layers = equipped_layers
		if visible:
			_refresh_view()

	func _switch_tab(tab_id: String) -> void:
		_active_tab = tab_id
		_refresh_view()

	func _switch_cozy_subtab(sub_id: String) -> void:
		_cozy_subtab = sub_id
		_refresh_view()

	func _switch_layer_filter(layer_id: String) -> void:
		_active_layer_filter = layer_id
		_refresh_view()

	func _add_section_header(title_ru: String) -> void:
		var glbl := Label.new()
		glbl.text = "— " + title_ru + " —"
		glbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		glbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(glbl, 17)
		glbl.add_theme_color_override("font_color", UITheme.COL_AMBER)
		_list_vb.add_child(glbl)

	func _refresh_view() -> void:
		_gold_lbl.text = "%d зол." % _current_gold
		var w_active: bool = (_active_tab == "workshop")
		UITheme.style_button(_tab_workshop, Color("#5e3c1a") if w_active else Color("#362016"), UITheme.COL_GOLD if w_active else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)
		UITheme.style_button(_tab_cozy, Color("#24444a") if not w_active else Color("#362016"), UITheme.COL_CYAN if not w_active else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)

		for c in _list_vb.get_children():
			c.queue_free()

		if w_active:
			for item in SupplyShop.get_workshop_items():
				_list_vb.add_child(_make_item_card(item, false))
		else:
			# Sub-section bar inside "Уют лавки": Отделка лавки | Улучшения | Декор и темы
			var sub_hb := HBoxContainer.new()
			sub_hb.add_theme_constant_override("separation", 8)
			_list_vb.add_child(sub_hb)
			for sub_def in [
				{"id": "layers", "label": "Отделка лавки"},
				{"id": "tiers", "label": "Улучшения"},
				{"id": "decor", "label": "Декор и темы"},
			]:
				var sid: String = String(sub_def["id"])
				var active_s: bool = (_cozy_subtab == sid)
				var sbtn := Button.new()
				sbtn.text = String(sub_def["label"])
				sbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				sbtn.custom_minimum_size = Vector2(0, 44)
				sbtn.focus_mode = Control.FOCUS_NONE
				sbtn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				UITheme.style_button(
					sbtn,
					Color("#593718") if active_s else Color("#2f1c14"),
					UITheme.COL_GOLD if active_s else UITheme.COL_BORDER_DIM,
					16,
					Color("#fff6da") if active_s else UITheme.COL_TEXT_MUTED
				)
				sbtn.pressed.connect(func() -> void: _switch_cozy_subtab(sid))
				sub_hb.add_child(sbtn)

			if _cozy_subtab == "layers":
				# 5 architectural layer filter chips
				var chip_hb := HBoxContainer.new()
				chip_hb.add_theme_constant_override("separation", 6)
				_list_vb.add_child(chip_hb)
				var active_cat_title: String = "Стены"
				for cat in InteriorLayers.get_categories():
					var cid: String = String(cat["id"])
					var is_sel: bool = (_active_layer_filter == cid)
					if is_sel:
						active_cat_title = String(cat["title"])
					var cbtn := Button.new()
					cbtn.text = String(cat["short"])
					cbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					cbtn.custom_minimum_size = Vector2(0, 42)
					cbtn.focus_mode = Control.FOCUS_NONE
					cbtn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
					UITheme.style_button(
						cbtn,
						Color("#24444a") if is_sel else Color("#291913"),
						UITheme.COL_CYAN if is_sel else UITheme.COL_BORDER_DIM,
						14,
						Color("#e8ffff") if is_sel else UITheme.COL_TEXT_LIGHT
					)
					cbtn.pressed.connect(func() -> void: _switch_layer_filter(cid))
					chip_hb.add_child(cbtn)

				_add_section_header(active_cat_title)
				var hint_lbl := Label.new()
				hint_lbl.text = "Каждый слой отделки можно сочетать независимо с остальными и с темами лавки."
				hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				hint_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				hint_lbl.add_theme_font_override("font", UITheme.get_font_regular())
				UITheme.set_font_size(hint_lbl, 13)
				hint_lbl.add_theme_color_override("font_color", UITheme.COL_TEXT_MUTED)
				_list_vb.add_child(hint_lbl)

				for style_def in InteriorLayers.get_styles_for_layer(_active_layer_filter):
					_list_vb.add_child(_make_layer_style_card(style_def))
			elif _cozy_subtab == "tiers":
				_add_section_header("Улучшения интерьера (уровни 1–4)")
				for track in SupplyShop.get_tier_tracks():
					_list_vb.add_child(_make_tier_card(track))
			else:
				_add_section_header("Живой декор лавки")
				for d_item in SupplyShop.get_decor_items():
					_list_vb.add_child(_make_item_card(d_item, false))

				_add_section_header("Стиль интерьера")
				for t_item in SupplyShop.get_theme_items():
					_list_vb.add_child(_make_item_card(t_item, true))

	func _make_layer_style_card(style_def: Dictionary) -> PanelContainer:
		var style_id: String = String(style_def["id"])
		var layer_id: String = String(style_def["layer"])
		var price: int = int(style_def["price"])
		var owned: bool = bool(style_def.get("is_default", false)) or bool(_owned_layers.get(style_id, false))
		var equipped: bool = (String(_equipped_layers.get(layer_id, "")) == style_id)

		var card := PanelContainer.new()
		var bg := Color("#e2d7bc") if equipped else (Color("#dfd0ad") if owned else Color("#f2e1be"))
		var border := UITheme.COL_GOOD if equipped else Color("#8c653e")
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(bg, border, 3 if equipped else 2, 8, 12, 10))

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		card.add_child(hb)

		var ico_frame := PanelContainer.new()
		ico_frame.custom_minimum_size = Vector2(64, 64)
		ico_frame.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#24150e"), Color("#6e4c2e"), 2, 6, 3, 3))
		hb.add_child(ico_frame)

		var ico := TextureRect.new()
		var icon_path: String = String(style_def.get("icon", ""))
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			ico.texture = load(icon_path)
		ico.custom_minimum_size = Vector2(56, 56)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico_frame.add_child(ico)

		var info_vb := VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 3)
		hb.add_child(info_vb)

		var name_l := Label.new()
		name_l.text = String(style_def["name"])
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		name_l.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(name_l, 17)
		name_l.add_theme_color_override("font_color", Color("#471f0e"))
		info_vb.add_child(name_l)

		var desc_l := Label.new()
		desc_l.text = String(style_def["desc"])
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		desc_l.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(desc_l, 14)
		desc_l.add_theme_color_override("font_color", UITheme.COL_INK)
		info_vb.add_child(desc_l)

		var act_btn := Button.new()
		act_btn.custom_minimum_size = Vector2(142, 54)
		act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_btn.focus_mode = Control.FOCUS_NONE
		act_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if owned:
			act_btn.text = "Установлено" if equipped else "Установить"
			act_btn.disabled = equipped
			UITheme.style_button(
				act_btn,
				Color("#245238") if equipped else Color("#284252"),
				UITheme.COL_GOOD if equipped else UITheme.COL_CYAN,
				15,
				UITheme.COL_TEXT_LIGHT
			)
			if not equipped:
				act_btn.pressed.connect(func() -> void: layer_style_equipped.emit(layer_id, style_id))
		else:
			act_btn.text = "%d зол." % price
			act_btn.disabled = _current_gold < price
			UITheme.style_button(act_btn, Color("#6e4318"), UITheme.COL_GOLD, 18, Color("#fff8e0"))
			act_btn.pressed.connect(func() -> void: layer_style_bought.emit(layer_id, style_id, price))
		hb.add_child(act_btn)
		return card

	func _make_tier_card(track: Dictionary) -> PanelContainer:
		var track_id: String = String(track["id"])
		var cur_tier: int = SupplyShop.get_tier(_tiers, track_id)
		var tiers_arr: Array = track["tiers"]
		var cur_def: Dictionary = tiers_arr[clampi(cur_tier - 1, 0, tiers_arr.size() - 1)]
		var is_max: bool = (cur_tier >= tiers_arr.size())
		var next_def: Dictionary = cur_def if is_max else tiers_arr[cur_tier]

		var card := PanelContainer.new()
		var bg := Color("#f2e1be") if not is_max else Color("#dfd0ad")
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(bg, Color("#8c653e"), 2, 8, 12, 10))

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		card.add_child(hb)

		var ico := TextureRect.new()
		ico.texture = UITheme.get_sheet_cell(String(track["sheet"]), int(track["cols"]), int(track["index"]))
		ico.custom_minimum_size = Vector2(58, 58)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hb.add_child(ico)

		var info_vb := VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 3)
		hb.add_child(info_vb)

		var name_l := Label.new()
		if is_max:
			name_l.text = "%s · Ур. 4/4 (%s)" % [String(track["track_name"]), String(cur_def["name"])]
		else:
			name_l.text = "%s (Ур. %d/4) → %s" % [String(track["track_name"]), cur_tier, String(next_def["name"])]
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		name_l.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(name_l, 17)
		name_l.add_theme_color_override("font_color", Color("#471f0e"))
		info_vb.add_child(name_l)

		var desc_l := Label.new()
		if is_max:
			desc_l.text = "Максимум: " + String(cur_def["desc"])
		else:
			desc_l.text = "Сейчас: %s.\nСледующий: %s" % [String(cur_def["name"]), String(next_def["desc"])]
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		desc_l.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(desc_l, 14)
		desc_l.add_theme_color_override("font_color", UITheme.COL_INK)
		info_vb.add_child(desc_l)

		var act_btn := Button.new()
		act_btn.custom_minimum_size = Vector2(142, 54)
		act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if is_max:
			act_btn.text = "Макс. ур."
			act_btn.disabled = true
			UITheme.style_button(act_btn, Color("#3a4d38"), UITheme.COL_GOOD, 16, UITheme.COL_TEXT_LIGHT)
		else:
			var next_t: int = cur_tier + 1
			var price: int = int(next_def["price"])
			act_btn.text = "%d зол." % price
			act_btn.disabled = _current_gold < price
			UITheme.style_button(act_btn, Color("#6e4318"), UITheme.COL_GOLD, 18, Color("#fff8e0"))
			act_btn.pressed.connect(func() -> void: tier_upgraded.emit(track_id, next_t, price))
		hb.add_child(act_btn)
		return card

	func _make_item_card(item: Dictionary, is_theme: bool) -> PanelContainer:
		var item_id: String = String(item["id"])
		var price: int = int(item["price"])
		var is_default_theme: bool = is_theme and bool(item.get("is_default", false))
		var owned: bool = is_default_theme or bool(_purchased.get(item_id, false))
		var prereq: String = String(item.get("prereq", ""))
		var prereq_ok: bool = prereq.is_empty() or bool(_purchased.get(prereq, false))

		var card := PanelContainer.new()
		var bg := Color("#f2e1be") if not owned else Color("#dfd0ad")
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(bg, Color("#8c653e"), 2, 8, 12, 10))

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		card.add_child(hb)

		var ico := TextureRect.new()
		if item.has("region"):
			ico.texture = UITheme.get_sheet_region(String(item["sheet"]), item["region"])
		else:
			ico.texture = UITheme.get_sheet_cell(String(item["sheet"]), int(item["cols"]), int(item["index"]))
		ico.custom_minimum_size = Vector2(58, 58)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hb.add_child(ico)

		var info_vb := VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 3)
		hb.add_child(info_vb)

		var name_l := Label.new()
		name_l.text = String(item["name"])
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		name_l.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(name_l, 17)
		name_l.add_theme_color_override("font_color", Color("#471f0e"))
		info_vb.add_child(name_l)

		var desc_l := Label.new()
		desc_l.text = String(item["desc"])
		desc_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		desc_l.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(desc_l, 14)
		desc_l.add_theme_color_override("font_color", UITheme.COL_INK)
		info_vb.add_child(desc_l)

		var act_btn := Button.new()
		act_btn.custom_minimum_size = Vector2(142, 54)
		act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if owned:
			if is_theme:
				var is_active: bool = (_active_theme == item_id)
				act_btn.text = "Активен" if is_active else "Включить"
				act_btn.disabled = is_active
				UITheme.style_button(act_btn, Color("#245238") if is_active else Color("#284252"), UITheme.COL_GOOD if is_active else UITheme.COL_CYAN, 16, UITheme.COL_TEXT_LIGHT)
				if not is_active:
					act_btn.pressed.connect(func() -> void: theme_toggled.emit(item_id))
			else:
				act_btn.text = "Куплено"
				act_btn.disabled = true
				UITheme.style_button(act_btn, Color("#3a4d38"), UITheme.COL_GOOD, 16, UITheme.COL_TEXT_LIGHT)
		elif not prereq_ok:
			act_btn.text = "Нужен 5×5"
			act_btn.disabled = true
			UITheme.style_button(act_btn, Color("#4a3a30"), UITheme.COL_BORDER_DIM, 15, UITheme.COL_TEXT_MUTED)
		else:
			act_btn.text = "%d зол." % price
			act_btn.disabled = _current_gold < price
			UITheme.style_button(act_btn, Color("#6e4318"), UITheme.COL_GOLD, 18, Color("#fff8e0"))
			act_btn.pressed.connect(func() -> void: item_bought.emit(item_id, price))
		hb.add_child(act_btn)
		return card
