class_name StoryCampaign
extends RefCounted

# Cozy, lightly ironic three-act slice-of-life storyline ("Побег со Шпиля")
# integrated across Days 1–18 with seamless transition to Endless Mode on Day 19+.
# All UI text, letters, orders, and choices are in Russian.

const ACT_1 := 1
const ACT_2 := 2
const ACT_3 := 3
const ACT_ENDLESS := 4

static func get_act_for_day(day_num: int) -> int:
	if day_num <= 5:
		return ACT_1
	if day_num <= 12:
		return ACT_2
	if day_num <= 18:
		return ACT_3
	return ACT_ENDLESS

static func serialize_act(act_num: int) -> Variant:
	if act_num >= ACT_ENDLESS:
		return "endless"
	return clampi(act_num, ACT_1, ACT_3)

static func deserialize_act(raw_val: Variant, fallback_day: int) -> int:
	if raw_val is String:
		var s: String = String(raw_val).to_lower()
		if s == "endless":
			return ACT_ENDLESS
		if s.is_valid_int():
			return clampi(int(s), ACT_1, ACT_ENDLESS)
	elif raw_val is int or raw_val is float:
		var v: int = int(raw_val)
		if v >= ACT_1 and v <= ACT_ENDLESS:
			return v
	return get_act_for_day(fallback_day)

static func get_act_title_ru(act_num: int) -> String:
	match act_num:
		ACT_1:
			return "Акт I · Тихая гавань"
		ACT_2:
			return "Акт II · Чудеса на окраине"
		ACT_3:
			return "Акт III · Эхо Шпиля"
		_:
			return "Вольная жизнь"

static func get_act_short_ru(act_num: int) -> String:
	match act_num:
		ACT_1:
			return "Акт I"
		ACT_2:
			return "Акт II"
		ACT_3:
			return "Акт III"
		_:
			return "Вольная жизнь"

static func get_cat_affinity_label(cat_aff: int) -> String:
	if cat_aff >= 8:
		return "Хранитель очага и тайный соавтор"
	if cat_aff >= 5:
		return "Полноправный совладелец лавки"
	if cat_aff >= 2:
		return "Благосклонный сосед по прилавку"
	return "Наблюдательный рыжий жилец"

static func get_town_affinity_label(town_aff: int) -> String:
	if town_aff >= 12:
		return "Любимец всего Тиховодья"
	if town_aff >= 7:
		return "Свой мастер на краю империи"
	if town_aff >= 3:
		return "Уважаемый ремесленник"
	return "Тихий приезжий рунолог"

# ==================== 1. INTRO, ACT TRANSITIONS & FINALE LETTERS ====================

static func get_intro_letter() -> Dictionary:
	return {
		"badge": "✦ ПРОЛОГ · ПОБЕГ СО ШПИЛЯ ✦",
		"title": "Купчая на лавку в Тиховодье",
		"subtitle": "Запись на полях · Утро дня 1",
		"body": (
			"Десять лет ты носил мантию Первого Архимага столичного Шпиля. "
			+ "Десять лет советов до полуночи, споров о границах на чужих картах и записок «срочно предскажите исход битвы до обеда».\n\n"
			+ "В один дождливый вторник ты повесил парадный колпак на гвоздь, ушёл по-английски — без прощальных речей и обратного адреса — "
			+ "и купил покосившуюся лавку в сонном городке Тиховодье.\n\n"
			+ "Один подвох: к дому уже прилагался упитанный рыжий кот на прилавке. "
			+ "Выгонять старожила не поднялась рука, так что вы заключили молчаливое перемирие.\n\n"
			+ "Все твои руны по-прежнему в дорожном сундучке — только теперь они будут греть пироги, отпирать кладовки и беречь тишину."
		),
		"footer": "Рыжий сосед приоткрыл один глаз и одобрительно дёрнул хвостом.",
		"button": "Открыть ставни и начать День 1",
	}

static func get_act_transition_letter(new_act: int) -> Dictionary:
	if new_act == ACT_2:
		return {
			"badge": "✦ ПЕРЕХОД К АКТУ II ✦",
			"title": "Чудеса на окраине",
			"subtitle": "День 6 · Акт II",
			"body": (
				"Пять дней в Тиховодье пролетели без единого столичного указа — "
				+ "удивительно, как быстро привыкаешь к запаху свежих плюшек вместо сургуча.\n\n"
				+ "Соседи уже распробовали твои свитки и несут заказы похитрее: "
				+ "то просят смастерить «дальнее зеркало» для таверны, то хитрый двойной контур.\n\n"
				+ "А рыжий сосед, похоже, знает в этом доме каждую скрипящую половицу и каждую руну подозрительно хорошо..."
			),
			"footer": "Впереди сложные заказы и маленькие тайны старой лавки.",
			"button": "Открыть лавку · Акт II",
		}
	if new_act == ACT_3:
		return {
			"badge": "✦ ПЕРЕХОД К АКТУ III ✦",
			"title": "Эхо Шпиля",
			"subtitle": "День 13 · Акт III",
			"body": (
				"Как ни старайся жить тихо, а слухи о «деревенском рунологе, который собирает дальние зеркала на коленке», "
				+ "всё-таки перевалили через перевал и долетели до столичных башен.\n\n"
				+ "Утром почтальон Гриша шепнул, что на дальней дороге видели карету с позолоченными колёсами и гербом Шпиля. "
				+ "Старая жизнь решила постучаться в дверь и напомнить о «высоких государственных делах».\n\n"
				+ "Рыжий кот невозмутимо улёгся поперёк порога — переезжать обратно в столицу он явно не собирается."
			),
			"footer": "Пора дать ответ Шпилю и выполнить главный заказ Тиховодья.",
			"button": "Встретить день · Акт III",
		}
	return {}

static func get_finale_letter(choices: Dictionary, cat_aff: int, town_aff: int, rep: float) -> Dictionary:
	var refusal: String = String(choices.get("envoy_reply", "polite_retirement"))
	var refusal_line: String = "Твой вежливый отказ столице до сих пор цитируют в городской ратуше."
	if refusal == "cat_paw_seal":
		refusal_line = "Говорят, в Совете Шпиля до сих пор спорят, что означает отпечаток рыжей кошачьей лапы на имперской грамоте."
	elif refusal == "marta_bun":
		refusal_line = "Твои слова о том, что одна тёплая булка Марты ценнее всех столичных интриг, стали любимой поговоркой Тиховодья."

	var cat_line: String = "Рыжий сосед всё так же важно дремлет у печки, время от времени подсказывая лапой верную руну."
	if cat_aff >= 6:
		cat_line = "Рыжий сосед окончательно признал тебя равным: теперь он мурлычет за двоих и лично встречает у двери лучших клиентов."

	return {
		"badge": "✦ ФИНАЛ ИСТОРИИ · ПОБЕГ УДАЛСЯ ✦",
		"title": "Дом на краю империи",
		"subtitle": "День 18 завершён · Начало вольной жизни",
		"body": (
			"Над площадью Тиховодья мягко сияет праздничный фонарь, зажжённый твоим свитком. "
			+ "Шпиль остался далеко за горами — со всеми его комитетами, войнами и позолоченной суетой.\n\n"
			+ refusal_line + "\n\n"
			+ cat_line + "\n\n"
			+ "Городок собрал для тебя благодарственный гостинец (+100 зол.), а лавка открыта столько, сколько душе угодно — "
			+ "впереди вольная бесконечная жизнь, старые друзья и тихие вечера при свечах."
		),
		"footer": "Итоги пути: Репутация %.1f ★ · Рыжий сосед: %s · Городок: %s" % [
			rep,
			get_cat_affinity_label(cat_aff),
			get_town_affinity_label(town_aff),
		],
		"button": "Продолжить вольную жизнь",
	}

# ==================== 2. STORY MORNING LETTERS ====================

static func get_story_morning_letter(day_num: int, milestones: Dictionary) -> Dictionary:
	match day_num:
		2:
			return {
				"from": "Газета «Вестник Шпиля» (обёртка от селёдки)",
				"sprite": "res://assets/sprites/customer_grisha.png",
				"body": "«СРОЧНО! Первый Архимаг бесследно исчез! Совет подозревает заговор, похищение драконом или внезапный приступ здравого смысла...» Ты улыбаешься и сворачиваешь газету — выйдет отличный кулёк для сушёной мяты.",
				"gift_gold": 0,
				"gift_rep": 0.0,
			}
		4:
			return {
				"from": "Записка соседа и след рыжей лапы",
				"sprite": "res://assets/sprites/shop_cat.png",
				"body": "На пороге лежит тёплый калач от соседей, а рядом на приходной книге — аккуратный чернильный отпечаток кошачьей лапы прямо напротив графы «Расходы на сливки».",
				"gift_gold": 10,
				"gift_rep": 0.1,
			}
		6:
			return {
				"from": "Часовщик Герасим (записка на обрывке чертежа)",
				"sprite": "res://assets/sprites/customer_gerasim.png",
				"body": "«Коллега! Говорят, в вашей лавке светят самые ровные свечи во всём Тиховодье. Не пугайтесь, если на днях загляну с тикающим чемоданом — пружины нынче капризные!»",
				"gift_gold": 10,
				"gift_rep": 0.1,
			}
		9:
			return {
				"from": "Евстафий (из обсерватории на холме)",
				"sprite": "res://assets/sprites/customer_evstafiy.png",
				"body": "«Мастер, я вчера видел, как ваш рыжий кот сидел на крыше и совершенно осмысленно следил за движением созвездий! Неужто он и правда помнит прежнего хозяина этой лавки? Загляну завтра с хитрым заказом!»",
				"gift_gold": 0,
				"gift_rep": 0.1,
			}
		11:
			return {
				"from": "Ученица писаря Дуняша (ровным почерком)",
				"sprite": "res://assets/sprites/customer_dunyasha.png",
				"body": "«Мастер! Я разбирала старые книги ратуши и нашла запись двадцатилетней давности: вашу лавку построил маг, тоже сбежавший из столицы! А ещё там нарисован точно такой же рыжий кот!»",
				"gift_gold": 12,
				"gift_rep": 0.1,
			}
		13:
			return {
				"from": "Старый паромщик Савелий",
				"sprite": "res://assets/sprites/customer_saveliy.png",
				"body": "«Предупреждаю по-соседски: нынче утром перевозил через реку важного господина в бархатной мантии. Всё выспрашивал про лучшего рунолога Тиховодья. Я ему сказал, что тут только пироги пекут, да он, видать, не поверил...»",
				"gift_gold": 0,
				"gift_rep": 0.1,
			}
		15:
			return {
				"from": "Пасечник Пахом (с капелькой мёда на уголке)",
				"sprite": "res://assets/sprites/customer_pakhom.png",
				"body": "«Мастер, слышал я, что столичные важные птицы тебя обратно сманивают! Ты уж не уезжай от нас — пчёлы мои говорят, что без твоих свитков в Тиховодье и мёд не такой сладкий!»",
				"gift_gold": 14,
				"gift_rep": 0.1,
			}
		16:
			if bool(milestones.get("envoy_refused", false)):
				return {
					"from": "Почтальон Гриша (передал на бегу)",
					"sprite": "res://assets/sprites/customer_grisha.png",
					"body": "«Мастер, столичная карета умчалась обратно через перевал так резво, что едва не потеряла колесо! Весь городок хохочет и шепчется, что к Осеннему празднику готовит для тебя самый важный заказ!»",
					"gift_gold": 20,
					"gift_rep": 0.2,
				}
		17:
			return {
				"from": "Кукольница Серафима (в цветном конверте)",
				"sprite": "res://assets/sprites/customer_serafima.png",
				"body": "«Завтра Осенний праздник! Я уже сшила крошечную марионетку твоего рыжего кота в мантии Архимага — дети на площади будут в полном восторге!»",
				"gift_gold": 12,
				"gift_rep": 0.1,
			}
		19:
			return {
				"from": "Жители Тиховодья",
				"sprite": "res://assets/sprites/customer_agafya.png",
				"body": "«Доброго утра, наш хранитель Тиховодья! Праздник удался на славу, а твоя лавка стала сердцем улицы. Заходи к нам на чай в любое время — и мы к тебе ещё не раз заглянем!»",
				"gift_gold": 15,
				"gift_rep": 0.1,
			}
		21:
			return {
				"from": "Газета «Вестник Шпиля» (свежий выпуск)",
				"sprite": "res://assets/sprites/customer_grisha.png",
				"body": "«Сенсация! Совет Шпиля официально признал Первого Архимага “почётным пенсионером в бессрочном отпуске”, после чего двое советников тут же подали прошение переехать в Тиховодье — им отказали!»",
				"gift_gold": 16,
				"gift_rep": 0.1,
			}
		24:
			return {
				"from": "Трактир «Сытый барсук» и вся улица",
				"sprite": "res://assets/sprites/customer_glafira.png",
				"body": "«Мастер, наше “дальнее зеркало” стало главной диковинкой округи! Проезжие купцы специально сворачивают в Тиховодье, чтобы поглядеть на чудеса и заглянуть в твою уютную лавку!»",
				"gift_gold": 20,
				"gift_rep": 0.1,
			}
		28:
			return {
				"from": "Отпечаток рыжей лапы на свитке",
				"sprite": "res://assets/sprites/shop_cat.png",
				"body": "Утром ты находишь на верстаке безупречно ровный кружок из трёх рун, выложенный мягкой лапой, и рядом — свежую ленточку от Марты. Похоже, в Тиховодье ты действительно дома.",
				"gift_gold": 18,
				"gift_rep": 0.1,
			}
	# Rotating slice-of-life chronicle letters in Endless Mode (Day 32, 36, 40...)
	if day_num >= 32 and (day_num % 4 == 0):
		var endless_pool: Array[Dictionary] = [
			{
				"from": "Хроника Тиховодья · Дуняша",
				"sprite": "res://assets/sprites/customer_dunyasha.png",
				"body": "«Вписала в городскую летопись ещё одну главу о твоих свитках! Бургомистр велел выделить тебе почётную полку в архиве — и маленькую подушку для рыжего кота.»",
				"gift_gold": 15,
				"gift_rep": 0.1,
			},
			{
				"from": "Вести с переправы · Савелий",
				"sprite": "res://assets/sprites/customer_saveliy.png",
				"body": "«Ночью река была тиха, как зеркало, а фонари на причале горели ровным золотом. Передаю к твоему утреннему чаю горсть речного янтаря!»",
				"gift_gold": 18,
				"gift_rep": 0.1,
			},
			{
				"from": "Письмо со Шпиля (от бывшего ученика)",
				"sprite": "res://assets/sprites/customer_foma.png",
				"body": "«Учитель, в столице всё по-старому: спорят о длине мантий и теряют ключи от башен. Все тайком завидуют вашей тихой лавке и шлют поклон!»",
				"gift_gold": 16,
				"gift_rep": 0.1,
			},
			{
				"from": "Медовый привет · Пахом",
				"sprite": "res://assets/sprites/customer_pakhom.png",
				"body": "«Новый сбор липового мёда вышел прозрачным, как янтарь! Оставил баночку у крыльца — пусть в твоей лавке всегда будет сладко и тепло!»",
				"gift_gold": 16,
				"gift_rep": 0.1,
			},
		]
		var eidx: int = ((day_num - 32) / 4) % endless_pool.size()
		return endless_pool[eidx]
	return {}

# ==================== 3. STORY NOCTURNAL EVENTS ====================

static func get_story_nocturnal_event(day_finished: int, milestones: Dictionary) -> Dictionary:
	if day_finished == 3 and not bool(milestones.get("night_owl_done", false)):
		return {
			"id": "story_night_capital_owl",
			"category": NocturnalEvents.CAT_PARCEL,
			"title": "Сова со столичной печатью",
			"story": "За полночь в ставню стучится взъерошенная казённая сова. В лапах у неё тубус с алой печатью Шпиля и грифом «СОВЕРШЕННО СРОЧНО · ВЕРНУТЬСЯ К СОВЕТУ». Рыжий кот смотрит на пакет с глубоким философским презрением.",
			"choices": [
				{
					"label": "Растопить письмом печку и заварить чай",
					"cost_gold": 0,
					"outcome_title": "Самый дорогой растопочный лист",
					"outcome_story": "Казённый пергамент горит ровным тёплым пламенем. Кот одобрительно мурлычет, а чай с чабрецом сегодня особенно вкусный.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "+1 к дружбе с котом и городком",
					"story_choice_key": "capital_seal_choice",
					"story_choice_val": "burn_tea",
					"story_milestone": "night_owl_done",
					"cat_delta": 1,
					"town_delta": 1,
				},
				{
					"label": "Сложить из указа бумажную мышь для кота",
					"cost_gold": 0,
					"outcome_title": "Государственная игрушка",
					"outcome_story": "Грозное предписание Совета превращается в шуршащую мышь. Рыжий сосед гоняет её по прилавку до рассвета — утром его очарование принесёт щедрые чаевые!",
					"gold_delta": 0,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.25,
					"buff_summary": "+2 к дружбе с котом · +25% чаевых завтра",
					"story_choice_key": "capital_seal_choice",
					"story_choice_val": "paper_mouse",
					"story_milestone": "night_owl_done",
					"cat_delta": 2,
					"town_delta": 0,
				},
				{
					"label": "Прочитать сплетни о Совете и усмехнуться",
					"cost_gold": 0,
					"outcome_title": "Хорошо, что я уже не там",
					"outcome_story": "Из письма ясно: два магистра поссорились из-за расписания чаепитий, а третий случайно наколдовал метель в архиве. В конверте ещё и завалялся дорожный золотой на «срочные расходы»!",
					"gold_delta": 18,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.10,
					"next_tip_bonus": 0.0,
					"buff_summary": "+10% к золоту завтра",
					"story_choice_key": "capital_seal_choice",
					"story_choice_val": "read_gossip",
					"story_milestone": "night_owl_done",
					"cat_delta": 0,
					"town_delta": 1,
				},
			],
		}

	if day_finished == 8 and not bool(milestones.get("night_cat_secret_done", false)):
		return {
			"id": "story_night_cat_floorboard",
			"category": NocturnalEvents.CAT_OMEN,
			"title": "Кот и потайная половица",
			"story": "В тихий час рыжий кот настойчиво царапает доску за печкой. Под половицей обнаруживается старый латунный колокольчик и пожелтевший чертёж этой самой лавки с подписью: «Тому, кто устал от башен. Кота не обижать — он тут главный архитектор».",
			"choices": [
				{
					"label": "Угостить кота рыбкой и пожать лапу",
					"cost_gold": 0,
					"outcome_title": "Союз двух отшельников",
					"outcome_story": "Рыжий сосед важно принимает угощение и бережно касается твоей ладони тёплой лапой. Кажется, вы оба выбрали это тихое место не случайно.",
					"gold_delta": 0,
					"rep_delta": 0.3,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.25,
					"buff_summary": "+2 к дружбе с котом · +25% чаевых завтра",
					"story_choice_key": "cat_secret_choice",
					"story_choice_val": "cat_truce",
					"story_milestone": "night_cat_secret_done",
					"cat_delta": 2,
					"town_delta": 0,
				},
				{
					"label": "Изучить старинный чертёж при свече",
					"cost_gold": 0,
					"outcome_title": "Заметки прежнего мастера",
					"outcome_story": "На полях чертежа записаны хитрости экономии маны и аккуратного соединения ветвящихся рун. Кот сидит рядом и щурится, словно проверяя, всё ли ты понял.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.20,
					"next_tip_bonus": 0.0,
					"buff_summary": "+1 к дружбе с котом · +20% к золоту завтра",
					"story_choice_key": "cat_secret_choice",
					"story_choice_val": "study_blueprint",
					"story_milestone": "night_cat_secret_done",
					"cat_delta": 1,
					"town_delta": 0,
				},
				{
					"label": "Убрать тайник обратно — чужие секреты святы",
					"cost_gold": 0,
					"outcome_title": "Тихое уважение",
					"outcome_story": "Ты аккуратно закрываешь половицу. Кот благодарно мурлычет и сворачивается клубком у самой печки — утром над Тиховодьем встанет ясное солнце.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "+1 к дружбе с котом · Ясная погода завтра",
					"story_choice_key": "cat_secret_choice",
					"story_choice_val": "respect_secret",
					"story_milestone": "night_cat_secret_done",
					"cat_delta": 1,
					"town_delta": 1,
				},
			],
		}

	if day_finished == 14 and not bool(milestones.get("envoy_refused", false)):
		return {
			"id": "story_night_spire_ultimatum",
			"category": NocturnalEvents.CAT_WANDERER,
			"title": "Ультиматум со Шпиля",
			"story": "Магистр Велемир оставил на прилавке бархатную грамоту с требованием явиться в столицу к рассвету: обещает «высокую башню, три комитета и ежедневные доклады». Рыжий кот демонстративно уселся прямо на сургучную печать. Как ответить Совету?",
			"choices": [
				{
					"label": "Вежливо отказать: «Ушёл на пенсию, варю чай, чиню замки»",
					"cost_gold": 0,
					"outcome_title": "Окончательная отставка",
					"outcome_story": "Ты выводишь каллиграфический отказ и приписываешь рецепт мятного чая от нервов. Гонец уезжает ошеломлённым, а на душе становится легко и спокойно.",
					"gold_delta": 0,
					"rep_delta": 0.4,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.0,
					"buff_summary": "Шпиль отступил · +15% к золоту завтра",
					"story_choice_key": "envoy_reply",
					"story_choice_val": "polite_retirement",
					"story_milestone": "envoy_refused",
					"cat_delta": 1,
					"town_delta": 2,
				},
				{
					"label": "Поставить печать кошачьей лапой и вернуть гонцу",
					"cost_gold": 0,
					"outcome_title": "Ответ главного архитектора",
					"outcome_story": "Рыжий сосед с достоинством макает лапу в синие чернила и ставит безупречный оттиск поверх герба Шпиля. Магистр Велемир увозит грамоту с дёргающимся глазом!",
					"gold_delta": 0,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.30,
					"buff_summary": "+3 к дружбе с котом · +30% чаевых завтра",
					"story_choice_key": "envoy_reply",
					"story_choice_val": "cat_paw_seal",
					"story_milestone": "envoy_refused",
					"cat_delta": 3,
					"town_delta": 1,
				},
				{
					"label": "Ответить: «Ваши интриги не стоят одной булки Марты»",
					"cost_gold": 0,
					"outcome_title": "Выбор сердца",
					"outcome_story": "Утром фраза разлетается по всему Тиховодью — Марта смеётся до слёз и приносит корзину плюшек, а весь квартал чувствует, что ты теперь по-настоящему свой!",
					"gold_delta": 25,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.20,
					"next_tip_bonus": 0.0,
					"buff_summary": "+3 к доверию городка · +20% к золоту завтра",
					"story_choice_key": "envoy_reply",
					"story_choice_val": "marta_bun",
					"story_milestone": "envoy_refused",
					"cat_delta": 1,
					"town_delta": 3,
				},
			],
		}

	if day_finished == 11 and not bool(milestones.get("night_apprentice_parcel_done", false)):
		return {
			"id": "story_night_apprentice_parcel",
			"category": NocturnalEvents.CAT_PARCEL,
			"title": "Посылка от бывшего ученика со Шпиля",
			"story": "Поздним вечером на пороге оказывается аккуратный тубус без обратного адреса — только знакомый неровный почерк твоего бывшего младшего ученика: «Учитель, я никому не сказал, где вы! Передаю ваш любимый дорожный чехол с перьями. Совет до сих пор ищет ваш парадный колпак!»",
			"choices": [
				{
					"label": "Написать ответ с шуткой и советом беречь нервы",
					"cost_gold": 0,
					"outcome_title": "Тёплое эхо прошлого",
					"outcome_story": "Ты отправляешь назад короткую записку и щепотку сушёного чабреца. Рыжий кот одобрительно трётся о тубус — приятно знать, что на Шпиле остались добрые люди.",
					"gold_delta": 15,
					"rep_delta": 0.3,
					"next_weather": "",
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.0,
					"buff_summary": "+15% к золоту завтра · +1 к дружбе с котом",
					"story_choice_key": "apprentice_reply",
					"story_choice_val": "warm_letter",
					"story_milestone": "night_apprentice_parcel_done",
					"cat_delta": 1,
					"town_delta": 1,
				},
				{
					"label": "Подарить лишние перья Дуняше в ратушный архив",
					"cost_gold": 0,
					"outcome_title": "Подарок новому поколению",
					"outcome_story": "Столичные гусиные перья находят лучшего хозяина в Тиховодье! Утром весь городок узнаёт о твоей щедрости.",
					"gold_delta": 0,
					"rep_delta": 0.4,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.20,
					"buff_summary": "Ясное утро · +20% чаевых · +2 к доверию городка",
					"story_choice_key": "apprentice_reply",
					"story_choice_val": "gift_dunyasha",
					"story_milestone": "night_apprentice_parcel_done",
					"cat_delta": 0,
					"town_delta": 2,
				},
			],
		}

	if day_finished == 22 and not bool(milestones.get("night_endless_tea_done", false)):
		return {
			"id": "story_night_endless_tea",
			"category": NocturnalEvents.CAT_WANDERER,
			"title": "Вечерний чай с соседями Тиховодья",
			"story": "После закрытия лавки в дверь весело стучатся Марта с горячим пирогом, Герасим с музыкальной шкатулкой и Савелий с термосом речного сбитня. «Ну что, хранитель Тиховодья, посидим при свечах — просто так, без единого заказа?»",
			"choices": [
				{
					"label": "Разжечь самовар и устроить долгие посиделки",
					"cost_gold": 0,
					"outcome_title": "Самый уютный вечер года",
					"outcome_story": "До самой полуночи в лавке звучит смех, трещат дрова, а рыжий кот важно обходит каждого гостя за почёсыванием за ухом. Никакая столичная башня не стоит этого тепла.",
					"gold_delta": 20,
					"rep_delta": 0.4,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.15,
					"buff_summary": "+15% к золоту и +15% чаевых завтра",
					"story_choice_key": "endless_tea",
					"story_choice_val": "cozy_party",
					"story_milestone": "night_endless_tea_done",
					"cat_delta": 2,
					"town_delta": 3,
				},
			],
		}

	return {}

# ==================== 4. SPECIAL STORY ORDERS (ACT 2 & ACT 3) ====================

static func get_all_story_orders() -> Array[Dictionary]:
	return [
		{
			"id": "glafira",
			"situation_id": "story_magic_tv",
			"story_day": 7,
			"milestone_key": "magic_tv_done",
			"name": "Глафира",
			"role": "Владелица таверны · Сюжетный заказ",
			"sprite": "res://assets/sprites/customer_glafira.png",
			"chapter": 1,
			"chapter_index": 0,
			"total_chapters": 1,
			"is_epilogue": false,
			"is_story_order": true,
			"request": "Мастер, у нас в таверне смелая мечта! До столицы три дня тряски, а народу хочется видеть столичную ярмарку и балаган прямо за кружкой сбитня. Собери «дальнее зеркало» — живую картинку со светом и звуком, как волшебный ящик!",
			"hint": "Многосоставная схема: Иллюзия + Свет или Звук (отлично подойдут Разделение, Отражение или Цикл) — без дыма и разрушений.",
			"base_gold": 52,
			"bonus_gold": 85,
		},
		{
			"id": "evstafiy",
			"situation_id": "story_cat_circuit",
			"story_day": 10,
			"milestone_key": "cat_circuit_done",
			"name": "Евстафий",
			"role": "Звездочёт · Сюжетный заказ",
			"sprite": "res://assets/sprites/customer_evstafiy.png",
			"chapter": 1,
			"chapter_index": 0,
			"total_chapters": 1,
			"is_epilogue": false,
			"is_story_order": true,
			"request": "Коллега... то есть мастер! Хочу соединить телескоп и небесную проекцию в один хитрый двойной контур без помех. Ой, поглядите — ваш рыжий кот только что лапой указал прямо на руну Разделения! Откуда он знает про ветвящиеся контуры?!",
			"hint": "Двойной или отражённый контур: Свет или Иллюзия + Разделение, Отражение, Холодный расчёт или Фокус — без ослепления.",
			"base_gold": 56,
			"bonus_gold": 90,
		},
		{
			"id": "envoy_velemir",
			"situation_id": "story_capital_envoy",
			"story_day": 14,
			"milestone_key": "envoy_visited",
			"name": "Магистр Велемир",
			"role": "Посланник Совета Шпиля",
			"sprite": "res://assets/sprites/customer_evstafiy.png",
			"chapter": 1,
			"chapter_index": 0,
			"total_chapters": 1,
			"is_epilogue": false,
			"is_story_order": true,
			"request": "Наконец-то я вас нашёл, Архимаг! Совет в панике, на границе опять прения, срочно возвращайтесь в столицу! Для начала соберите мне имперский сигнальный свиток — яркий, громогласный и с размахом, чтобы сам Шпиль услышал!",
			"hint": "Свет, Звук или Молния (с Усилением, Рассеиванием или Отражением) — или соберите что-нибудь тихое, чтобы чуть остудить пыл посланника.",
			"base_gold": 55,
			"bonus_gold": 88,
		},
		{
			"id": "agafya",
			"situation_id": "story_town_finale",
			"story_day": 18,
			"milestone_key": "grand_town_order_done",
			"name": "Бабушка Агафья",
			"role": "От имени всего Тиховодья",
			"sprite": "res://assets/sprites/customer_agafya.png",
			"chapter": 1,
			"chapter_index": 0,
			"total_chapters": 1,
			"is_epilogue": false,
			"is_story_order": true,
			"request": "Родной наш мастер! Раз уж ты остался с нами, весь городок просит тебя о главном чуде к Осеннему празднику: сотвори Большой Свиток Площади — мягкий, неслепящий свет, уютный аромат или сказочные огни на всю улицу!",
			"hint": "Праздничный свиток: Свет (или Иллюзия/Аромат) с Мягкостью, Рассеиванием, Лунным светом, Циклом или Разделением — без дыма и разрушений.",
			"base_gold": 75,
			"bonus_gold": 120,
		},
	]

static func get_story_order_for_day(day_num: int, milestones: Dictionary) -> Dictionary:
	for ord_def in get_all_story_orders():
		if int(ord_def["story_day"]) == day_num:
			var mkey: String = String(ord_def.get("milestone_key", ""))
			if mkey.is_empty() or not bool(milestones.get(mkey, false)):
				return ord_def.duplicate(true)
	return {}

static func get_story_order_by_situation_id(sit_id: String) -> Dictionary:
	for ord_def in get_all_story_orders():
		if String(ord_def["situation_id"]) == sit_id:
			return ord_def.duplicate(true)
	return {}

static func evaluate_story_sale(customer: Dictionary, props: Dictionary) -> Dictionary:
	var sid: String = String(customer.get("situation_id", ""))
	var base_g: int = int(customer.get("base_gold", 50))
	var bonus_g: int = int(customer.get("bonus_gold", 85))

	if not bool(props.get("has_effect", false)):
		return {
			"grade": "bad",
			"title": "Пустышка!",
			"story": "%s разворачивает свиток, но руны молчат! Придётся попробовать ещё раз при следующей встрече." % String(customer.get("name", "Клиент")),
			"gold": 0,
			"rep_delta": -0.4,
		}

	var light: int = int(props.get("light", 0))
	var sound: int = int(props.get("sound", 0))
	var illusion: int = int(props.get("illusion", 0))
	var electric: int = int(props.get("electric", 0))
	var aroma: int = int(props.get("aroma", 0))
	var heat: int = int(props.get("heat", 0))
	var focused: bool = bool(props.get("focused", false))
	var gentle: bool = bool(props.get("gentle", false))
	var precise: bool = bool(props.get("precise", false))
	var wide: bool = bool(props.get("wide", false))
	var reflected: bool = bool(props.get("reflected", false))
	var split_sig: bool = bool(props.get("split_signal", false))
	var periodic: bool = bool(props.get("periodic", false))
	var repeating: bool = bool(props.get("repeating", false))
	var moon: bool = bool(props.get("moon_powered", false))
	var destructive: bool = bool(props.get("destructive", false))
	var smoky: bool = bool(props.get("smoky", false))
	var blinding: bool = bool(props.get("blinding", false))
	var power: int = int(props.get("power", 1))

	match sid:
		"story_magic_tv":
			if destructive or smoky:
				return {
					"grade": "bad",
					"title": "Экран в копоти!",
					"story": "Вместо столичной ярмарки в зеркале полыхнул густой дым! Гости в таверне рассмеялись: «Вот это столичные новости!»",
					"gold": 10,
					"rep_delta": -0.3,
				}
			if illusion >= 1 and (light >= 1 or sound >= 1 or reflected or split_sig or periodic or repeating or wide):
				return {
					"grade": "great",
					"title": "Волшебный ящик Тиховодья!",
					"story": "Над стойкой таверны ожило чёткое, цветное окно в далёкий праздник — со светом и переливами! Вся улица сбежалась смотреть, а Глафира назвала тебя гением!",
					"gold": bonus_g,
					"rep_delta": 0.5,
				}
			if illusion >= 1 or (light >= 1 and sound >= 1):
				return {
					"grade": "partial",
					"title": "Почти как на площади!",
					"story": "Картинка слегка рябила, как в дождь, но гости таверны всё равно в восторге угадывали столичных скоморохов!",
					"gold": base_g,
					"rep_delta": 0.2,
				}
			return {
				"grade": "partial",
				"title": "Необычный фокус",
				"story": "До настоящего «дальнего зеркала» не хватило иллюзии, но завсегдатаи таверны всё равно похлопали твоей выдумке.",
				"gold": maxi(20, base_g - 12),
				"rep_delta": 0.1,
			}

		"story_cat_circuit":
			if destructive or blinding:
				return {
					"grade": "bad",
					"title": "Слишком ярко для телескопа!",
					"story": "Вспышка ослепила и звездочёта, и линзу! Рыжий кот осуждающе фыркнул и отвернулся к печке.",
					"gold": 12,
					"rep_delta": -0.3,
				}
			if (light >= 1 or illusion >= 1) and (focused or precise or reflected or split_sig or moon or gentle or (light >= 1 and illusion >= 1)):
				return {
					"grade": "great",
					"title": "Архитектура старого мастера!",
					"story": "Двойной контур запел в унисон: на стене обсерватории расцвела точная карта неба! Евстафий ахнул, а рыжий кот самодовольно умылся — его подсказка сработала безупречно.",
					"gold": bonus_g,
					"rep_delta": 0.5,
				}
			if light >= 1 or illusion >= 1:
				return {
					"grade": "partial",
					"title": "Звёзды слегка дрожат",
					"story": "Проекция заработала, хотя звёздочки слегка подрагивали. Евстафий всё равно записал пару комет и погладил кота за ухом.",
					"gold": base_g,
					"rep_delta": 0.2,
				}
			return {
				"grade": "partial",
				"title": "Любопытный опыт",
				"story": "Звёздной карты не вышло, но Евстафий всё равно восхитился твоим необычным почерком рун.",
				"gold": maxi(22, base_g - 12),
				"rep_delta": 0.1,
			}

		"story_capital_envoy":
			if (light >= 1 or sound >= 1 or electric >= 1) and (power >= 2 or wide or reflected or focused):
				return {
					"grade": "great",
					"title": "Узнаю почерк Первого Архимага!",
					"story": "Сигнальный столб взмыл под облака с безупречной чёткостью! Магистр Велемир торжественно поклонился и оставил на прилавке бархатную грамоту Совета — ответа он будет ждать до ночи.",
					"gold": bonus_g,
					"rep_delta": 0.3,
				}
			return {
				"grade": "partial",
				"title": "«Вы нарочно скромничаете, Архимаг!»",
				"story": "Велемир прищурился на скромный свиток, фыркнул: «Всё равно я узнал ваш стиль!», оставил на прилавке грамоту с ультиматумом и удалился ждать вашего ответа.",
				"gold": base_g,
				"rep_delta": 0.2,
			}

		"story_town_finale":
			if destructive or smoky or blinding:
				return {
					"grade": "partial",
					"title": "Фейерверк с характером!",
					"story": "Праздничный свиток бабахнул чуть лихо, подкоптив пару гирлянд, но Тиховодье только громче засмеялось — такой праздник точно запомнят надолго!",
					"gold": base_g,
					"rep_delta": 0.2,
				}
			if (light >= 1 or illusion >= 1 or aroma >= 1) and (gentle or wide or moon or split_sig or periodic or repeating or (light >= 1 and (aroma >= 1 or illusion >= 1 or heat >= 1))):
				return {
					"grade": "great",
					"title": "Сияние Тиховодья!",
					"story": "Над всей площадью разлилось мягкое золотистое сияние и тонкий аромат осенних яблонь! Жители аплодировали стоя, а рыжий кот гордо восседал на резном крыльце, словно мэр городка.",
					"gold": bonus_g,
					"rep_delta": 0.5,
				}
			return {
				"grade": "partial",
				"title": "Тёплый праздник на площади",
				"story": "Свиток зажёг над площадью уютный огонёк — скромный, но душевный. Бабушка Агафья обняла тебя и сказала, что теперь ты навсегда часть Тиховодья.",
				"gold": base_g,
				"rep_delta": 0.3,
			}

	return {
		"grade": "partial",
		"title": "Сделка состоялась",
		"story": "Заказчик поблагодарил тебя и унёс свиток.",
		"gold": base_g,
		"rep_delta": 0.2,
	}

# ==================== 5. STORY LETTER / TRANSITION / FINALE MODAL ====================

class StoryLetterModal extends ColorRect:
	signal dismissed(tag: String)

	var _badge_lbl: Label
	var _title_lbl: Label
	var _sub_lbl: Label
	var _body_lbl: Label
	var _footer_lbl: Label
	var _ok_btn: Button
	var _current_tag: String = ""

	func _ready() -> void:
		color = Color(0.04, 0.02, 0.015, 0.90)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		# Subtle candlelit ambiance behind the parchment letter (kept safely inside viewport)
		var candle_l := CandleLight.new()
		candle_l.anchor_left = 0.24
		candle_l.anchor_right = 0.24
		candle_l.anchor_top = 0.22
		candle_l.anchor_bottom = 0.22
		candle_l.offset_left = -100
		candle_l.offset_right = 100
		candle_l.offset_top = -100
		candle_l.offset_bottom = 100
		candle_l.glow_radius = 100.0
		candle_l.glow_color = Color(1.0, 0.72, 0.28, 0.28)
		add_child(candle_l)

		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 24)
		margin.add_theme_constant_override("margin_right", 24)
		margin.add_theme_constant_override("margin_top", 36)
		margin.add_theme_constant_override("margin_bottom", 36)
		add_child(margin)

		var center := CenterContainer.new()
		center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		margin.add_child(center)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(610, 0)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_PARCHMENT, Color("#7d4e24"), 4, 16, 26, 24))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 12)
		card.add_child(vb)

		var hdr_hb := HBoxContainer.new()
		hdr_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hdr_hb.add_theme_constant_override("separation", 10)
		vb.add_child(hdr_hb)

		var scroll_ico := TextureRect.new()
		scroll_ico.texture = UITheme.get_sheet_cell("res://assets/sprites/icons_hud_4x1.png", 4, 3)
		scroll_ico.custom_minimum_size = Vector2(44, 44)
		scroll_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		scroll_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		scroll_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hdr_hb.add_child(scroll_ico)

		_badge_lbl = Label.new()
		_badge_lbl.text = "✦ ПОБЕГ СО ШПИЛЯ ✦"
		_badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_badge_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_badge_lbl, 16)
		_badge_lbl.add_theme_color_override("font_color", Color("#7c3d16"))
		hdr_hb.add_child(_badge_lbl)

		_title_lbl = Label.new()
		_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_title_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_title_lbl, 30)
		_title_lbl.add_theme_color_override("font_color", Color("#4a1f0c"))
		vb.add_child(_title_lbl)

		_sub_lbl = Label.new()
		_sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_sub_lbl.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_sub_lbl, 16)
		_sub_lbl.add_theme_color_override("font_color", Color("#754c29"))
		vb.add_child(_sub_lbl)

		var div := ColorRect.new()
		div.custom_minimum_size = Vector2(0, 2)
		div.color = Color("#b58c5a")
		vb.add_child(div)

		var body_scroll := ScrollContainer.new()
		body_scroll.custom_minimum_size = Vector2(0, 470)
		body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		vb.add_child(body_scroll)

		_body_lbl = Label.new()
		_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_body_lbl.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_body_lbl, 19)
		_body_lbl.add_theme_color_override("font_color", UITheme.COL_INK)
		body_scroll.add_child(_body_lbl)

		var foot_box := PanelContainer.new()
		foot_box.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#e6cfa6"), Color("#9c7244"), 2, 8, 14, 10))
		vb.add_child(foot_box)

		_footer_lbl = Label.new()
		_footer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_footer_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_footer_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_footer_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_footer_lbl, 16)
		_footer_lbl.add_theme_color_override("font_color", Color("#542a12"))
		foot_box.add_child(_footer_lbl)

		_ok_btn = Button.new()
		_ok_btn.text = "Продолжить"
		_ok_btn.custom_minimum_size = Vector2(390, 66)
		_ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_ok_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(_ok_btn, Color("#5e3916"), UITheme.COL_GOLD, 21, Color("#fff7dc"))
		_ok_btn.pressed.connect(func() -> void:
			visible = false
			dismissed.emit(_current_tag)
		)
		vb.add_child(_ok_btn)

	func show_letter(letter: Dictionary, tag: String) -> void:
		_current_tag = tag
		_badge_lbl.text = String(letter.get("badge", "✦ ХРОНИКА ЛАВКИ ✦"))
		_title_lbl.text = String(letter.get("title", "Письмо"))
		_sub_lbl.text = String(letter.get("subtitle", ""))
		_body_lbl.text = String(letter.get("body", ""))
		_footer_lbl.text = String(letter.get("footer", ""))
		_ok_btn.text = String(letter.get("button", "Продолжить"))
		visible = true
