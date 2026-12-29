class_name NarrativeSystems
extends RefCounted

# Narrative depth, customer affinity & memory callbacks, circuit side-effects ("Побочные эффекты"),
# morning letters slipped under the shop door, dynamic daily town events, and deal bargaining
# ("Скидка для своих" / "Обычная цена" / "Наценка мастера"). All UI text is in Russian.

const DEAL_DISCOUNT := "discount"
const DEAL_NORMAL := "normal"
const DEAL_MARKUP := "markup"

# ==================== 1. DYNAMIC DAILY TOWN EVENTS ====================

static func get_all_town_events() -> Array[Dictionary]:
	return [
		{
			"id": "town_fair",
			"icon": "🎪",
			"badge": "Ярмарка",
			"title": "Городская ярмарка",
			"short": "Ярмарка: +20% зол.",
			"desc": "На площади шумит ярмарка! Горожане сегодня при деньгах: все удачные заказы приносят +20% золота.",
			"weather_hint": "",
		},
		{
			"id": "long_rain",
			"icon": "🌧",
			"badge": "Ливень",
			"title": "Затяжной ливень",
			"short": "Ливень: спрос на тепло/свет",
			"desc": "С утра льёт как из ведра! Высокий спрос на тепло, свет и защиту: +12 зол. за схемы с огнём, светом, ветром или водой.",
			"weather_hint": "rain",
		},
		{
			"id": "starfall",
			"icon": "🌠",
			"badge": "Звездопад",
			"title": "Ночь звездопада",
			"short": "Звездопад: датчики и проекции",
			"desc": "Небо осыпано падающими звёздами! Руны датчиков (касание, голос, движение) и проекций (свет, иллюзия) стабильнее и дают +10 зол.",
			"weather_hint": "twilight",
		},
		{
			"id": "quiet_craft",
			"icon": "✒",
			"badge": "Ремесло",
			"title": "День тихого ремесла",
			"short": "Тихое ремесло: бонус чистоты",
			"desc": "Ценители тонкой работы заглядывают в лавку: безупречные схемы без побочных эффектов приносят +10 зол. и +0.1 ★.",
			"weather_hint": "",
		},
		{
			"id": "harvest_fest",
			"icon": "🌾",
			"badge": "Урожай",
			"title": "Праздник урожая",
			"short": "Урожай: щедрые чаевые",
			"desc": "В квартале празднуют сбор урожая! Довольные клиенты оставляют +15% чаевых, особенно за тёплые и ароматные свитки.",
			"weather_hint": "",
		},
		{
			"id": "clockwork_parade",
			"icon": "⚙",
			"badge": "Часовщики",
			"title": "Смотр часовщиков",
			"short": "Часовщики: точность и цикл",
			"desc": "На ратушной площади сверяют башенные часы! Схемы с Циклом, Повтором, Задержкой или Холодным расчётом приносят +12 зол. и +0.1 ★.",
			"weather_hint": "clear",
		},
		{
			"id": "river_mist",
			"icon": "🌫",
			"badge": "Туман",
			"title": "Речной туман",
			"short": "Туман: свет, ветер и фокус",
			"desc": "С реки наползла густая белая дымка! Горожане охотно доплачивают +12 зол. за свитки со Светом, Ветром или Фокусом.",
			"weather_hint": "twilight",
		},
		{
			"id": "honey_market",
			"icon": "🍯",
			"badge": "Медовый",
			"title": "Медовый базар",
			"short": "Базар: аромат и мягкое тепло",
			"desc": "Пасечники привезли свежие соты! За свитки с Ароматом, Мягкостью или Сердцевиной угля сегодня дают +12 зол. и +1 к дружбе.",
			"weather_hint": "clear",
		},
		{
			"id": "storm_front",
			"icon": "⛈",
			"badge": "Шторм",
			"title": "Грозовой фронт",
			"short": "Шторм: стихия воды и молнии",
			"desc": "Над Тиховодьем ходят грозовые тучи! Вода, Молния и Грозовой заряд особенно востребованы (+14 зол.), а кот прячется под печкой.",
			"weather_hint": "thunderstorm",
		},
	]

static func get_town_event_by_id(event_id: String) -> Dictionary:
	for ev in get_all_town_events():
		if String(ev["id"]) == event_id:
			return ev
	return get_all_town_events()[0]

static func pick_town_event(day_num: int) -> Dictionary:
	var all_ev: Array[Dictionary] = get_all_town_events()
	var idx: int = (maxi(1, day_num) - 1) % all_ev.size()
	return all_ev[idx]

# ==================== 2. RETURNING CUSTOMER MEMORY & AFFINITY ====================

static func get_affinity_badge_ru(affinity: int) -> String:
	if affinity >= 4:
		return "♥♥♥ Верный друг"
	if affinity >= 2:
		return "♥♥ Свой клиент"
	if affinity >= 1:
		return "♥ Знакомый"
	if affinity <= -2:
		return "⚡ Насторожен"
	return ""

static func get_returning_dialogue_prefix(char_id: String, history_entry: Dictionary, affinity: int) -> String:
	if history_entry.is_empty():
		return ""
	var last_grade: String = String(history_entry.get("last_grade", ""))
	var last_se: String = String(history_entry.get("last_side_effect", ""))
	var orders_cnt: int = int(history_entry.get("orders_count", 1))

	if last_grade == "side_effect" and not last_se.is_empty():
		match char_id:
			"ignat":
				return "Хех, прошлый свиток дело сделал, хотя караул потом долго смеялся — «%s»! " % last_se
			"vasilisa":
				return "Прошлый твой свиток выручил, хоть и вышел курьёз — «%s». Сегодня давай поаккуратнее! " % last_se
			"marta":
				return "Ох, прошлый свиток помог, но пекарня ещё день гудела — «%s»! " % last_se
			"boris":
				return "Тот свиток сработал, хоть жена до сих пор вспоминает — «%s»! " % last_se
			"kuzma":
				return "Ха, работящий вышел свиток, хоть и с сюрпризом — «%s»! " % last_se
			"gerasim":
				return "Тик-так! Прошлый свиток дело сделал, хотя пружинки дрожали от смеха — «%s»! " % last_se
			"saveliy":
				return "Прошлый твой свиток на переправе выручил, хоть и вышел курьёз — «%s»! " % last_se
			"serafima":
				return "Публика была в восторге от прошлого свитка, особенно от эффекта «%s»! " % last_se
			"pakhom":
				return "Ух, прошлый свиток помог, хоть пчёлы ещё день гудели про «%s»! " % last_se
			"dunyasha":
				return "Я даже записала в летопись, как прошлый свиток сработал — ну и «%s»! " % last_se
			_:
				return "Прошлый свиток помог, хоть и не без приключений — «%s»! " % last_se

	if last_grade == "bad":
		match char_id:
			"ignat":
				return "После прошлого конфуза я ещё полсмены проветривал плащ, но дам тебе второй шанс! "
			"boris":
				return "После прошлого переполоха я едва откупился от тёщи, но верю — сегодня всё выйдет чисто! "
			"marta":
				return "После прошлой осечки пришлось отмывать кухню, но без мастера мне не справиться! "
			"vasilisa":
				return "В прошлый раз вышло неладно, но я верю в твоё искусство — выручи сегодня! "
			"gerasim":
				return "В прошлый раз у меня маятник закрутился в обратную сторону, но я верю в точность науки! "
			"pakhom":
				return "Ох, после прошлой осечки я трижды постучал по дереву, но без тебя не обойтись! "
			_:
				return "После прошлого конфуза я немного волнуюсь, но верю — сегодня твой свиток не подведёт! "

	if last_grade == "great":
		if affinity >= 3 or orders_cnt >= 3:
			return "Снова к тебе, мой лучший мастер — прошлый свиток был просто произведением искусства! "
		match char_id:
			"ignat":
				return "Твой прошлый свиток на посту отработал на славу! "
			"vasilisa":
				return "Твой прошлый свиток вышел чистым, как роса — спасибо! "
			"marta":
				return "После твоего прошлого свитка вся улица спрашивает, где я беру такие чудеса! "
			"kuzma":
				return "Прошлый свиток сработал крепко и точно, уважаю! "
			"evstafiy":
				return "Прошлый свиток сработал с астрономической точностью! "
			"gerasim":
				return "Точность твоего прошлого свитка — секунда в секунду, браво! "
			"saveliy":
				return "Твой прошлый свиток до сих пор бережёт мою переправу — низкий поклон! "
			"serafima":
				return "После твоего прошлого свитка у нашего балагана аншлаг каждый вечер! "
			"pakhom":
				return "Пчёлы после твоего прошлого свитка прямо поют — добрая примета! "
			"dunyasha":
				return "Твой прошлый свиток я зарисовала на полях летописи — чистая красота! "
			_:
				return "Прошлый твой свиток сработал безупречно — снова к тебе за помощью! "

	# partial
	return "Прошлый твой свиток выручил, хоть и с мелкой шероховатостью — снова заглядываю к тебе! "

# ==================== 3. CIRCUIT SIDE-EFFECTS & DEAL BARGAINING ====================

static func _detect_side_effect(props: Dictionary, town_event: Dictionary) -> Dictionary:
	var heat: int = int(props.get("heat", 0))
	var kinetic: int = int(props.get("kinetic", 0))
	var light: int = int(props.get("light", 0))
	var sound: int = int(props.get("sound", 0))
	var water: int = int(props.get("water", 0))
	var electric: int = int(props.get("electric", 0))
	var cold: int = int(props.get("cold", 0))
	var wind: int = int(props.get("wind", 0))
	var power: int = int(props.get("power", 1))

	var focused: bool = bool(props.get("focused", false))
	var silent: bool = bool(props.get("silent", false))
	var gentle: bool = bool(props.get("gentle", false))
	var precise: bool = bool(props.get("precise", false))
	var thermal: bool = bool(props.get("thermal_source", false))
	var loud: bool = bool(props.get("loud", false))
	var smoky: bool = bool(props.get("smoky", false))
	var blinding: bool = bool(props.get("blinding", false))
	var careful: bool = focused or silent or gentle or precise

	# Starfall town event stabilizes sensor & projection runes (reduces blinding/loud side-effects)
	var starfall_stable: bool = String(town_event.get("id", "")) == "starfall" and (
		bool(props.get("touch_triggered", false)) or
		bool(props.get("voice_triggered", false)) or
		bool(props.get("motion_triggered", false)) or
		light >= 1 or int(props.get("illusion", 0)) >= 1
	)

	if smoky or (heat >= 3 and not careful) or (heat >= 2 and not careful and not thermal):
		return {
			"has": true,
			"short": "подпалённые брови и убежавший суп",
			"desc": "Побочный эффект: от лишнего жара у клиента подпалились брови, а суп в кастрюле закипел и убежал на стол!",
		}
	# Intentional Sound scrolls (power 1-2) should not trigger accidental-bang side-effects
	if loud and not silent and not starfall_stable and (sound == 0 or (sound >= 3 and not careful)):
		return {
			"has": true,
			"short": "грохот, напугавший соседей",
			"desc": "Побочный эффект: от громкого хлопка перепугались все соседи, а с крыши взмыла стая голубей!",
		}
	if blinding and not gentle and not starfall_stable:
		return {
			"has": true,
			"short": "зайчики в глазах на пять минут",
			"desc": "Побочный эффект: слишком яркая вспышка озарила всю улицу — прохожие ещё пять минут ходили с зайчиками в глазах!",
		}
	if electric >= 2 and not careful:
		return {
			"has": true,
			"short": "волосы дыбом от статики",
			"desc": "Побочный эффект: от лишнего разряда у клиента и всех кошек в округе волосы встали дыбом!",
		}
	if cold >= 2 and not careful:
		return {
			"has": true,
			"short": "иней на усах и чайнике",
			"desc": "Побочный эффект: перебор с холодом — вместе с делом инеем покрылись и усы клиента, и чайник на столе!",
		}
	if (wind >= 2 or kinetic >= 2) and not careful:
		return {
			"has": true,
			"short": "шляпа улетела на люстру",
			"desc": "Побочный эффект: порыв оказался лихим — сдул шляпу прямо на люстру и разметал газеты по комнате!",
		}
	if water >= 2 and not careful:
		return {
			"has": true,
			"short": "весёлая лужа посреди комнаты",
			"desc": "Побочный эффект: лишний всплеск окатил тапочки и оставил на полу бодрую лужицу!",
		}
	if power >= 3 and not careful:
		return {
			"has": true,
			"short": "свиток загудел, как самовар",
			"desc": "Побочный эффект: избыток маны заставил свиток басовито гудеть и дрожать на столе ещё полминуты!",
		}
	return {"has": false, "short": "", "desc": ""}

static func enrich_sale_outcome(
	base_res: Dictionary,
	customer: Dictionary,
	props: Dictionary,
	last_eval: Dictionary,
	town_event: Dictionary,
	deal_mode: String,
	affinity: int
) -> Dictionary:
	var out: Dictionary = base_res.duplicate(true)
	var grade: String = String(out.get("grade", "bad"))
	var earned: int = int(out.get("gold", 0))
	var rep_delta: float = float(out.get("rep_delta", 0.0))
	var story: String = String(out.get("story", ""))
	var ev_id: String = String(town_event.get("id", ""))

	var active_count: int = (last_eval.get("active_cells", []) as Array).size()
	var is_complex_or_elegant: bool = (active_count >= 3 and grade == "great")
	var se: Dictionary = _detect_side_effect(props, town_event)

	var outcome_kind: String = grade
	var side_effect_short: String = ""
	var side_effect_line: String = ""
	var notes: Array[String] = []
	var affinity_delta: int = 0

	if grade == "bad":
		affinity_delta = -1
		if bool(props.get("destructive", false)) or bool(props.get("smoky", false)):
			side_effect_line = "Побочный эффект: густой клуб едкого дыма и переполох в лавке!"
			side_effect_short = "клуб дыма и переполох"
		else:
			side_effect_line = ""
	else:
		if bool(se["has"]):
			# Solved core problem, but triggered humorous side-effect!
			outcome_kind = "side_effect"
			side_effect_short = String(se["short"])
			side_effect_line = String(se["desc"])
			affinity_delta = 1 if grade == "great" else 0
			if grade == "great":
				# Slight trim to perfection tip, still solid pay
				earned = maxi(12, earned - 4)
		else:
			# Clean / Elegant solution!
			if grade == "great":
				outcome_kind = "great"
				affinity_delta = 1
				var clean_tip: int = 8 if active_count <= 4 else 6
				earned += clean_tip
				notes.append("✦ Чистая схема (+%d зол.)" % clean_tip)
				if ev_id == "quiet_craft":
					earned += 10
					rep_delta += 0.1
					notes.append("✒ День тихого ремесла (+10 зол., +0.1 ★)")
			else:
				outcome_kind = "partial"
				affinity_delta = 0

		# Town Event bonuses for successful/partial scrolls
		if ev_id == "town_fair":
			var fair_b: int = int(round(float(earned) * 0.20))
			earned += fair_b
			notes.append("🎪 Ярмарка (+%d зол.)" % fair_b)
		elif ev_id == "long_rain":
			if int(props.get("heat", 0)) >= 1 or int(props.get("light", 0)) >= 1 or int(props.get("wind", 0)) >= 1 or int(props.get("water", 0)) >= 1:
				earned += 12
				notes.append("🌧 Спрос в ливень (+12 зол.)")
		elif ev_id == "starfall":
			if bool(props.get("touch_triggered", false)) or bool(props.get("voice_triggered", false)) or bool(props.get("motion_triggered", false)) or int(props.get("light", 0)) >= 1 or int(props.get("illusion", 0)) >= 1:
				earned += 10
				notes.append("🌠 Звездопад (+10 зол.)")
		elif ev_id == "harvest_fest":
			var harv_b: int = int(round(float(earned) * 0.15))
			if int(props.get("heat", 0)) >= 1 or int(props.get("aroma", 0)) >= 1:
				harv_b += 6
			earned += harv_b
			notes.append("🌾 Праздник урожая (+%d зол.)" % harv_b)
		elif ev_id == "clockwork_parade":
			if bool(props.get("periodic", false)) or bool(props.get("repeating", false)) or bool(props.get("delayed", false)) or bool(props.get("precise", false)):
				earned += 12
				rep_delta += 0.1
				notes.append("⚙ Смотр часовщиков (+12 зол., +0.1 ★)")
		elif ev_id == "river_mist":
			if int(props.get("light", 0)) >= 1 or int(props.get("wind", 0)) >= 1 or bool(props.get("focused", false)):
				earned += 12
				notes.append("🌫 Речной туман (+12 зол.)")
		elif ev_id == "honey_market":
			if int(props.get("aroma", 0)) >= 1 or bool(props.get("gentle", false)) or bool(props.get("thermal_source", false)):
				earned += 12
				affinity_delta += 1
				notes.append("🍯 Медовый базар (+12 зол., +1 к дружбе)")
		elif ev_id == "storm_front":
			if int(props.get("water", 0)) >= 1 or int(props.get("electric", 0)) >= 1 or bool(props.get("storm_charged", false)):
				earned += 14
				notes.append("⛈ Грозовой фронт (+14 зол.)")

		# Loyal customer affinity tip
		if affinity >= 2 and grade == "great":
			var aff_tip: int = mini(12, affinity * 3)
			earned += aff_tip
			notes.append("♥ Чаевые постоянного клиента (+%d зол.)" % aff_tip)

	# Deal bargaining adjustments ("Скидка для своих" / "Наценка мастера")
	if deal_mode == DEAL_DISCOUNT:
		if grade != "bad":
			earned = maxi(5, int(round(float(earned) * 0.75)))
			rep_delta += 0.15
			affinity_delta += 1
			notes.append("🤝 Скидка для своих (+0.15 ★, +1 к дружбе)")
		else:
			rep_delta = minf(0.0, rep_delta + 0.15)
			notes.append("🤝 Скидка смягчила недовольство")
	elif deal_mode == DEAL_MARKUP:
		if outcome_kind == "great" and is_complex_or_elegant:
			var mk_bonus: int = int(round(float(earned) * 0.35))
			earned += mk_bonus
			notes.append("👑 Наценка мастера принята (+%d зол.)" % mk_bonus)
		elif grade != "bad":
			# Client grumbles about paying master's premium for a noisy or simple scroll
			var mk_small: int = int(round(float(earned) * 0.15))
			earned += mk_small
			rep_delta -= 0.15
			affinity_delta -= 1
			notes.append("👑 Наценка показалась завышенной (-0.15 ★)")
		else:
			rep_delta -= 0.15
			notes.append("👑 Клиент возмущён ценой за брак (-0.15 ★)")

	if not side_effect_line.is_empty():
		story += "\n\n" + side_effect_line
	if not notes.is_empty():
		story += "\n" + " • ".join(notes)

	out["gold"] = maxi(0, earned)
	out["rep_delta"] = rep_delta
	out["story"] = story
	out["outcome_kind"] = outcome_kind
	out["side_effect_short"] = side_effect_short
	out["side_effect_line"] = side_effect_line
	out["affinity_delta"] = affinity_delta
	out["customer_name"] = String(customer.get("name", ""))
	return out

# ==================== 4. MORNING LETTERS SLIPPED UNDER THE DOOR ====================

static func generate_morning_letters(yesterday_sales: Array) -> Array[Dictionary]:
	var letters: Array[Dictionary] = []
	if yesterday_sales.is_empty():
		return letters

	var pool: Array = yesterday_sales.duplicate()
	pool.shuffle()
	var count: int = mini(2, pool.size())
	for i in range(count):
		var rec: Dictionary = pool[i]
		var cname: String = String(rec.get("name", "Горожанин"))
		var crole: String = String(rec.get("role", "Сосед"))
		var kind: String = String(rec.get("outcome_kind", "partial"))
		var se_short: String = String(rec.get("side_effect_short", ""))
		var gift_gold: int = 0
		var gift_rep: float = 0.0
		var body: String = ""

		if kind == "great":
			gift_gold = randi_range(8, 16)
			if i == 0:
				gift_rep = 0.1
			body = "«Доброго утра, мастер! Свиток сработал просто на диво — весь дом теперь тебя хвалит. Оставляю под дверью небольшой гостинец к чаю!»"
		elif kind == "side_effect":
			gift_gold = randi_range(4, 10)
			body = "«Свиток задачу решил, за что спасибо! Правда, вышел смешной казус (%s) — соседи до сих пор пересказывают эту байку. Держи пару монет на свечи!»" % (se_short if not se_short.is_empty() else "немного лишней магии")
		elif kind == "partial":
			body = "«Спасибо за вчерашний свиток! Хоть и пришлось чуть-чуть подстроиться, дело сделано. Как понадобится новая помощь — я снова у тебя!»"
		else:
			body = "«Эх, мастер, вчера пришлось долго проветривать комнату после того свитка... Но зла не держу — в квартале говорят, и у лучших рунологов случаются осечки!»"

		letters.append({
			"from": "%s (%s)" % [cname, crole],
			"sprite": String(rec.get("sprite", "")),
			"body": body,
			"gift_gold": gift_gold,
			"gift_rep": gift_rep,
		})
	return letters


class MorningLettersModal extends ColorRect:
	signal letters_claimed(total_gold: int, total_rep: float)

	var _day_lbl: Label
	var _letters_vb: VBoxContainer
	var _gift_lbl: Label
	var _pending_gold: int = 0
	var _pending_rep: float = 0.0

	func _ready() -> void:
		color = Color(0.05, 0.03, 0.02, 0.88)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(center)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(610, 0)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#2a1a12"), UITheme.COL_BORDER_GOLD, 4, 14, 22, 20))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 12)
		card.add_child(vb)

		var hdr := Label.new()
		hdr.text = "✉ Утренние записки под дверью"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hdr.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(hdr, 26)
		hdr.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(hdr)

		_day_lbl = Label.new()
		_day_lbl.text = "Утро дня 2 · Вести от вчерашних посетителей"
		_day_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_day_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_day_lbl.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_day_lbl, 15)
		_day_lbl.add_theme_color_override("font_color", UITheme.COL_TEXT_MUTED)
		vb.add_child(_day_lbl)

		_letters_vb = VBoxContainer.new()
		_letters_vb.add_theme_constant_override("separation", 10)
		vb.add_child(_letters_vb)

		_gift_lbl = Label.new()
		_gift_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_gift_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_gift_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_gift_lbl, 18)
		_gift_lbl.add_theme_color_override("font_color", UITheme.COL_GOOD)
		vb.add_child(_gift_lbl)

		var ok_btn := Button.new()
		ok_btn.text = "Забрать письма и открыть лавку"
		ok_btn.custom_minimum_size = Vector2(360, 58)
		ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ok_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(ok_btn, Color("#5e3916"), UITheme.COL_GOLD, 20, UITheme.COL_TEXT_LIGHT)
		ok_btn.pressed.connect(func() -> void:
			visible = false
			letters_claimed.emit(_pending_gold, _pending_rep)
		)
		vb.add_child(ok_btn)

	func show_letters(day_num: int, letters: Array[Dictionary]) -> void:
		_day_lbl.text = "Утро дня %d · Вести от вчерашних посетителей" % day_num
		for c in _letters_vb.get_children():
			c.queue_free()

		_pending_gold = 0
		_pending_rep = 0.0

		for lt in letters:
			var g: int = int(lt.get("gift_gold", 0))
			var r: float = float(lt.get("gift_rep", 0.0))
			_pending_gold += g
			_pending_rep += r

			var slip := PanelContainer.new()
			slip.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_PARCHMENT, Color("#8c653e"), 2, 10, 14, 10))
			var hb := HBoxContainer.new()
			hb.add_theme_constant_override("separation", 12)
			slip.add_child(hb)

			var sp_path: String = String(lt.get("sprite", ""))
			if not sp_path.is_empty() and ResourceLoader.exists(sp_path):
				var ico := TextureRect.new()
				ico.texture = load(sp_path)
				ico.custom_minimum_size = Vector2(58, 58)
				ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				hb.add_child(ico)

			var tvb := VBoxContainer.new()
			tvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tvb.add_theme_constant_override("separation", 4)
			hb.add_child(tvb)

			var from_l := Label.new()
			from_l.text = String(lt.get("from", "Горожанин"))
			from_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			from_l.add_theme_font_override("font", UITheme.get_font_bold())
			UITheme.set_font_size(from_l, 17)
			from_l.add_theme_color_override("font_color", Color("#542510"))
			tvb.add_child(from_l)

			var body_l := Label.new()
			body_l.text = String(lt.get("body", ""))
			body_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body_l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			body_l.add_theme_font_override("font", UITheme.get_font_regular())
			UITheme.set_font_size(body_l, 15)
			body_l.add_theme_color_override("font_color", UITheme.COL_INK)
			tvb.add_child(body_l)

			if g > 0 or r > 0.0:
				var gl := Label.new()
				var parts: Array[String] = []
				if g > 0:
					parts.append("+%d зол." % g)
				if r > 0.0:
					parts.append("+%.1f ★" % r)
				gl.text = "🎁 Гостинец: " + ", ".join(parts)
				gl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				gl.add_theme_font_override("font", UITheme.get_font_bold())
				UITheme.set_font_size(gl, 14)
				gl.add_theme_color_override("font_color", Color("#256330"))
				tvb.add_child(gl)

			_letters_vb.add_child(slip)

		if _pending_gold > 0 or _pending_rep > 0.0:
			var sum_parts: Array[String] = []
			if _pending_gold > 0:
				sum_parts.append("+%d зол." % _pending_gold)
			if _pending_rep > 0.0:
				sum_parts.append("+%.1f ★" % _pending_rep)
			_gift_lbl.text = "Вложено в конверты: " + "  |  ".join(sum_parts)
			_gift_lbl.visible = true
		else:
			_gift_lbl.visible = false

		visible = true
