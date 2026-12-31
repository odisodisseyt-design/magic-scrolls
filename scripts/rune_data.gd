class_name RuneData
extends RefCounted

const CAT_SOURCE := "source"
const CAT_MODIFIER := "modifier"
const CAT_EFFECT := "effect"

const CAT_LABELS := {
	CAT_SOURCE: "Источник",
	CAT_MODIFIER: "Модификатор",
	CAT_EFFECT: "Эффект",
}

const CAT_COLORS := {
	CAT_SOURCE: Color("#4de8e8"),
	CAT_MODIFIER: Color("#f2c14e"),
	CAT_EFFECT: Color("#ff884d"),
}

# Direction constants: 0=East (right), 1=South (down), 2=West (left), 3=North (up)
const DIR_E := 0
const DIR_S := 1
const DIR_W := 2
const DIR_N := 3

const DIR_VECS := [
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
	Vector2i(0, -1),
]

static var _cached_runes: Array[Dictionary] = []
static var _rune_map: Dictionary = {}

static func opposite_dir(d: int) -> int:
	return (d + 2) % 4

static func get_all_runes() -> Array[Dictionary]:
	if not _cached_runes.is_empty():
		return _cached_runes
	_cached_runes = [
		# ==================== SOURCES (8) ====================
		{
			"id": "mana_battery",
			"name": "Сосуд маны",
			"short": "Мана",
			"category": CAT_SOURCE,
			"desc": "Подаёт ровный поток маны по стрелке.",
			"sheet": "res://assets/sprites/runes_sources_2x1.png",
			"cols": 2,
			"index": 0,
			"color": Color("#4de8e8"),
		},
		{
			"id": "body_heat",
			"name": "Тепло тела",
			"short": "Касание",
			"category": CAT_SOURCE,
			"desc": "Срабатывает, когда кто-то коснётся свитка.",
			"sheet": "res://assets/sprites/runes_sources_2x1.png",
			"cols": 2,
			"index": 1,
			"color": Color("#ff9f43"),
		},
		{
			"id": "storm_charge",
			"name": "Грозовой заряд",
			"short": "Гроза",
			"category": CAT_SOURCE,
			"desc": "Мощный разряд бури: усиливает воду и молнию.",
			"sheet": "res://assets/sprites/runes_sources_ext1_4x1.png",
			"cols": 4,
			"index": 0,
			"color": Color("#4ecbff"),
		},
		{
			"id": "moonlight",
			"name": "Лунный свет",
			"short": "Луна",
			"category": CAT_SOURCE,
			"desc": "Мягкая ночная энергия без резкости, дыма и ослепления.",
			"sheet": "res://assets/sprites/runes_sources_ext1_4x1.png",
			"cols": 4,
			"index": 1,
			"color": Color("#b8dcff"),
		},
		{
			"id": "voice_call",
			"name": "Зов голоса",
			"short": "Голос",
			"category": CAT_SOURCE,
			"desc": "Активируется по голосовой команде владельца.",
			"sheet": "res://assets/sprites/runes_sources_ext1_4x1.png",
			"cols": 4,
			"index": 2,
			"color": Color("#42f2d2"),
		},
		{
			"id": "time_crystal",
			"name": "Кристалл времени",
			"short": "Цикл",
			"category": CAT_SOURCE,
			"desc": "Подаёт мерный периодический импульс по кругу.",
			"sheet": "res://assets/sprites/runes_sources_ext1_4x1.png",
			"cols": 4,
			"index": 3,
			"color": Color("#63e6e2"),
		},
		{
			"id": "motion_spark",
			"name": "Искра движения",
			"short": "Движение",
			"category": CAT_SOURCE,
			"desc": "Срабатывает, едва кто-то пройдёт рядом.",
			"sheet": "res://assets/sprites/runes_sources_ext2_2x1.png",
			"cols": 2,
			"index": 0,
			"color": Color("#66e0ff"),
		},
		{
			"id": "ember_core",
			"name": "Сердцевина угля",
			"short": "Уголь",
			"category": CAT_SOURCE,
			"desc": "Ровный тёплый источник: питает жар без лишнего дыма.",
			"sheet": "res://assets/sprites/runes_sources_ext2_2x1.png",
			"cols": 2,
			"index": 1,
			"color": Color("#ff7838"),
		},
		{
			"id": "sun_shard",
			"name": "Осколок солнца",
			"short": "Солнце",
			"category": CAT_SOURCE,
			"desc": "Дневная сила: усиливает Свет, Огонь и Рост, прогоняет сырость.",
			"sheet": "res://assets/sprites/runes_sources_ext3_2x1.png",
			"cols": 2,
			"index": 0,
			"color": Color("#ffd15c"),
		},
		{
			"id": "frost_dew",
			"name": "Роса стужи",
			"short": "Стужа",
			"category": CAT_SOURCE,
			"desc": "Прохладный источник: усиливает Лёд и Воду, гасит дым и остужает жар.",
			"sheet": "res://assets/sprites/runes_sources_ext3_2x1.png",
			"cols": 2,
			"index": 1,
			"color": Color("#7ce8ff"),
		},

		# ==================== MODIFIERS (12) ====================
		{
			"id": "amplify",
			"name": "Усиление",
			"short": "Сила+",
			"category": CAT_MODIFIER,
			"desc": "Увеличивает мощь эффекта на ступень (без контроля схема может стать шумной или опасной).",
			"sheet": "res://assets/sprites/runes_modifiers_4x1.png",
			"cols": 4,
			"index": 0,
			"color": Color("#f5c84c"),
		},
		{
			"id": "silence",
			"name": "Тишина",
			"short": "Тихо",
			"category": CAT_MODIFIER,
			"desc": "Убирает шум, дым и слепящий блеск.",
			"sheet": "res://assets/sprites/runes_modifiers_4x1.png",
			"cols": 4,
			"index": 1,
			"color": Color("#88d4f2"),
		},
		{
			"id": "delay",
			"name": "Задержка",
			"short": "5 сек",
			"category": CAT_MODIFIER,
			"desc": "Откладывает срабатывание на 5 секунд.",
			"sheet": "res://assets/sprites/runes_modifiers_4x1.png",
			"cols": 4,
			"index": 2,
			"color": Color("#e8b85a"),
		},
		{
			"id": "focus",
			"name": "Фокус",
			"short": "Точка",
			"category": CAT_MODIFIER,
			"desc": "Сужает действие до одной точной точки.",
			"sheet": "res://assets/sprites/runes_modifiers_4x1.png",
			"cols": 4,
			"index": 3,
			"color": Color("#f7d96e"),
		},
		{
			"id": "scatter",
			"name": "Рассеивание",
			"short": "Область",
			"category": CAT_MODIFIER,
			"desc": "Распространяет эффект по широкой области.",
			"sheet": "res://assets/sprites/runes_modifiers_ext1_4x1.png",
			"cols": 4,
			"index": 0,
			"color": Color("#ffe078"),
		},
		{
			"id": "repeat",
			"name": "Повтор",
			"short": "Повтор",
			"category": CAT_MODIFIER,
			"desc": "Повторяет импульс серией коротких волн.",
			"sheet": "res://assets/sprites/runes_modifiers_ext1_4x1.png",
			"cols": 4,
			"index": 1,
			"color": Color("#f5b642"),
		},
		{
			"id": "gentleness",
			"name": "Мягкость",
			"short": "Мягко",
			"category": CAT_MODIFIER,
			"desc": "Делает эффект бережным, ровным и неразрушительным.",
			"sheet": "res://assets/sprites/runes_modifiers_ext1_4x1.png",
			"cols": 4,
			"index": 2,
			"color": Color("#9ce8b8"),
		},
		{
			"id": "reflect",
			"name": "Отражение",
			"short": "Отраж.",
			"category": CAT_MODIFIER,
			"desc": "Отражает и преломляет поток: создаёт эхо, зеркальные лучи и отражения.",
			"sheet": "res://assets/sprites/runes_modifiers_ext1_4x1.png",
			"cols": 4,
			"index": 3,
			"color": Color("#ffd866"),
		},
		{
			"id": "cold_calc",
			"name": "Холодный расчёт",
			"short": "Расчёт",
			"category": CAT_MODIFIER,
			"desc": "Выверяет силу до мелочей: точно, чисто и безопасно.",
			"sheet": "res://assets/sprites/runes_modifiers_ext2_2x1.png",
			"cols": 2,
			"index": 0,
			"color": Color("#99d6f2"),
		},
		{
			"id": "split",
			"name": "Разделение",
			"short": "Раздел.",
			"category": CAT_MODIFIER,
			"desc": "Разделяет сигнал сразу на два выхода под углом 90°.",
			"sheet": "res://assets/sprites/runes_modifiers_ext2_2x1.png",
			"cols": 2,
			"index": 1,
			"color": Color("#ffdf5e"),
		},
		{
			"id": "stabilize",
			"name": "Равновесие",
			"short": "Баланс",
			"category": CAT_MODIFIER,
			"desc": "Укрощает дикую силу: снимает опасность, дым и ослепление, сохраняя мощь.",
			"sheet": "res://assets/sprites/runes_modifiers_ext3_2x1.png",
			"cols": 2,
			"index": 0,
			"color": Color("#78e8a8"),
		},
		{
			"id": "resonance",
			"name": "Резонанс",
			"short": "Резонанс",
			"category": CAT_MODIFIER,
			"desc": "Усиливает связки стихий и гармонизирует многорунные контуры.",
			"sheet": "res://assets/sprites/runes_modifiers_ext3_2x1.png",
			"cols": 2,
			"index": 1,
			"color": Color("#d896ff"),
		},

		# ==================== EFFECTS (13) ====================
		{
			"id": "fire",
			"name": "Огонь",
			"short": "Огонь",
			"category": CAT_EFFECT,
			"desc": "Создаёт жар, нагрев или пламя.",
			"sheet": "res://assets/sprites/runes_effects_4x1.png",
			"cols": 4,
			"index": 0,
			"color": Color("#ff6b3d"),
		},
		{
			"id": "push",
			"name": "Толчок",
			"short": "Толчок",
			"category": CAT_EFFECT,
			"desc": "Передаёт кинетический импульс и движение.",
			"sheet": "res://assets/sprites/runes_effects_4x1.png",
			"cols": 4,
			"index": 1,
			"color": Color("#5ce1e6"),
		},
		{
			"id": "light",
			"name": "Свет",
			"short": "Свет",
			"category": CAT_EFFECT,
			"desc": "Освещает пространство без открытого огня.",
			"sheet": "res://assets/sprites/runes_effects_4x1.png",
			"cols": 4,
			"index": 2,
			"color": Color("#ffe27a"),
		},
		{
			"id": "sound",
			"name": "Звук",
			"short": "Звук",
			"category": CAT_EFFECT,
			"desc": "Издаёт звонкий сигнал или тревогу.",
			"sheet": "res://assets/sprites/runes_effects_4x1.png",
			"cols": 4,
			"index": 3,
			"color": Color("#f5a642"),
		},
		{
			"id": "water",
			"name": "Вода",
			"short": "Вода",
			"category": CAT_EFFECT,
			"desc": "Создаёт влагу, смывает грязь или тушит искры.",
			"sheet": "res://assets/sprites/runes_effects_ext1_4x1.png",
			"cols": 4,
			"index": 0,
			"color": Color("#38c6ff"),
		},
		{
			"id": "lightning",
			"name": "Молния",
			"short": "Молния",
			"category": CAT_EFFECT,
			"desc": "Выпускает электрический разряд или резкую искру.",
			"sheet": "res://assets/sprites/runes_effects_ext1_4x1.png",
			"cols": 4,
			"index": 1,
			"color": Color("#d9ff4d"),
		},
		{
			"id": "ice",
			"name": "Лёд",
			"short": "Лёд",
			"category": CAT_EFFECT,
			"desc": "Охлаждает, подмораживает и сохраняет свежесть.",
			"sheet": "res://assets/sprites/runes_effects_ext1_4x1.png",
			"cols": 4,
			"index": 2,
			"color": Color("#99e6ff"),
		},
		{
			"id": "wind",
			"name": "Ветер",
			"short": "Ветер",
			"category": CAT_EFFECT,
			"desc": "Поднимает порыв воздуха, проветривает и обдувает.",
			"sheet": "res://assets/sprites/runes_effects_ext1_4x1.png",
			"cols": 4,
			"index": 3,
			"color": Color("#9ef5e6"),
		},
		{
			"id": "pull",
			"name": "Притяжение",
			"short": "Магнит",
			"category": CAT_EFFECT,
			"desc": "Притягивает мелкие предметы, засовы и пыль.",
			"sheet": "res://assets/sprites/runes_effects_ext2_3x1.png",
			"cols": 3,
			"index": 0,
			"color": Color("#e070ff"),
		},
		{
			"id": "aroma",
			"name": "Аромат",
			"short": "Аромат",
			"category": CAT_EFFECT,
			"desc": "Наполняет воздух тонким благоуханием трав и цветов.",
			"sheet": "res://assets/sprites/runes_effects_ext2_3x1.png",
			"cols": 3,
			"index": 1,
			"color": Color("#e89cc8"),
		},
		{
			"id": "illusion",
			"name": "Иллюзия",
			"short": "Иллюзия",
			"category": CAT_EFFECT,
			"desc": "Сотворяет зрительный мираж или обманку.",
			"sheet": "res://assets/sprites/runes_effects_ext2_3x1.png",
			"cols": 3,
			"index": 2,
			"color": Color("#a88cff"),
		},
		{
			"id": "shield",
			"name": "Барьер",
			"short": "Барьер",
			"category": CAT_EFFECT,
			"desc": "Создаёт защитный купол от влаги, ветра, искр и незваных гостей.",
			"sheet": "res://assets/sprites/runes_effects_ext3_2x1.png",
			"cols": 2,
			"index": 0,
			"color": Color("#66e6c4"),
		},
		{
			"id": "bloom",
			"name": "Рост",
			"short": "Рост",
			"category": CAT_EFFECT,
			"desc": "Пробуждает ростки, оживляет травы и возвращает свежесть цветам.",
			"sheet": "res://assets/sprites/runes_effects_ext3_2x1.png",
			"cols": 2,
			"index": 1,
			"color": Color("#7ae868"),
		},
	]
	_rune_map.clear()
	for r in _cached_runes:
		_rune_map[String(r["id"])] = r
	return _cached_runes

static func get_rune_by_id(rune_id: String) -> Dictionary:
	if _rune_map.is_empty():
		get_all_runes()
	if _rune_map.has(rune_id):
		return _rune_map[rune_id]
	return {}

static func get_category_count(cat_id: String) -> int:
	var all_r: Array[Dictionary] = get_all_runes()
	if cat_id == "all":
		return all_r.size()
	var cnt: int = 0
	for r in all_r:
		if String(r["category"]) == cat_id:
			cnt += 1
	return cnt

static func get_output_dirs(rune_id: String, rotation: int) -> Array[int]:
	var r: Dictionary = get_rune_by_id(rune_id)
	if r.is_empty():
		return []
	var cat: String = String(r["category"])
	if rune_id == "split":
		return [posmod(rotation, 4), posmod(rotation + 1, 4)]
	if cat == CAT_SOURCE or cat == CAT_MODIFIER:
		return [posmod(rotation, 4)]
	return []

static func get_input_dirs(rune_id: String, rotation: int) -> Array[int]:
	var r: Dictionary = get_rune_by_id(rune_id)
	if r.is_empty():
		return []
	var cat: String = String(r["category"])
	if cat == CAT_SOURCE:
		return []
	if cat == CAT_MODIFIER:
		var out_dirs: Array[int] = get_output_dirs(rune_id, rotation)
		var res: Array[int] = []
		for d in range(4):
			if not (d in out_dirs):
				res.append(d)
		return res
	if cat == CAT_EFFECT:
		return [0, 1, 2, 3]
	return []
