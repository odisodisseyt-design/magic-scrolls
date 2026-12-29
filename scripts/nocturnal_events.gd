class_name NocturnalEvents
extends RefCounted

# Nocturnal Events system ("Ночные события") between days in "Магия Свитков".
# Three atmospheric categories:
#   - Редкий странник (Rare Wanderers)
#   - Таинственная посылка (Mysterious Parcels)
#   - Знак судьбы (Signs of Fate)
# Includes 15 handcrafted Russian events with 2-3 meaningful choices and a moody
# moonlit/candlelit nighttime overlay modal.

const CAT_WANDERER := "wanderer"
const CAT_PARCEL := "parcel"
const CAT_OMEN := "omen"

const CAT_META := {
	CAT_WANDERER: {
		"label": "Редкий странник",
		"icon_idx": 0,
		"accent": Color("#f5c156"),
	},
	CAT_PARCEL: {
		"label": "Таинственная посылка",
		"icon_idx": 1,
		"accent": Color("#4de8e8"),
	},
	CAT_OMEN: {
		"label": "Знак судьбы",
		"icon_idx": 2,
		"accent": Color("#c4a6ff"),
	},
}

const MILESTONE_NIGHTS := [1, 3, 5, 8, 12]

static func should_trigger_event(day_finished: int) -> bool:
	if day_finished in MILESTONE_NIGHTS:
		return true
	return randf() < 0.65

static func get_all_events() -> Array[Dictionary]:
	return [
		# ==================== 1. РЕДКИЕ СТРАННИКИ (5) ====================
		{
			"id": "wanderer_alchemist",
			"category": CAT_WANDERER,
			"title": "Алхимик в капюшоне",
			"story": "За полночь в дверь тихо стучится путник в пропитанном травами плаще. Из-под капюшона блестят усталые глаза: он предлагает редкий фиал звёздной эссенции для твоей витрины — за тридцать золотых.",
			"choices": [
				{
					"label": "Купить эссенцию (30 зол.)",
					"cost_gold": 30,
					"outcome_title": "Звёздный блеск на полках",
					"outcome_story": "Алхимик оставляет мерцающий фиал и растворяется в тумане. К рассвету вся лавка пахнет озоном и лавандой — покупатели завтра точно не поскупятся!",
					"gold_delta": -30,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.20,
					"next_tip_bonus": 0.0,
					"buff_summary": "+20% к золоту на весь завтрашний день",
				},
				{
					"label": "Угостить путника чаем у печки",
					"cost_gold": 0,
					"outcome_title": "Тёплая беседа до рассвета",
					"outcome_story": "Странник греет озябшие ладони, делится парой секретов о составе чернил и обещает рассказать о твоей гостеприимной лавке на ярмарке.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.10,
					"next_tip_bonus": 0.0,
					"buff_summary": "+10% к золоту завтра",
				},
				{
					"label": "Вежливо запереть ставни",
					"cost_gold": 0,
					"outcome_title": "Тихая ночь",
					"outcome_story": "Ты проверяешь засов и гасишь лишние свечи. За окном стихают шаги, а рыжий кот спокойно сворачивается клубком у очага.",
					"gold_delta": 0,
					"rep_delta": 0.0,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "wanderer_watchman",
			"category": CAT_WANDERER,
			"title": "Заблудившийся дозорный",
			"story": "В окошко осторожно скребётся промокший ночной страж. Его фонарь погас в сыром переулке, а впереди ещё обход старых складов у реки.",
			"choices": [
				{
					"label": "Начертить свиток света даром",
					"cost_gold": 0,
					"outcome_title": "Благодарность ночной стражи",
					"outcome_story": "Фонарь вспыхивает ровным тёплым светом. Дозорный жмёт тебе руку и обещает, что утром весь караул узнает о лучшем рунологе города!",
					"gold_delta": 0,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.0,
					"buff_summary": "+15% к золоту завтра",
				},
				{
					"label": "Продать дежурный огонёк",
					"cost_gold": 0,
					"outcome_title": "Честная ночная сделка",
					"outcome_story": "Страж отсчитывает звонкие монеты из поясного кошеля, благодарит за выручку и бодро шагает обратно в туман.",
					"gold_delta": 22,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
				{
					"label": "Указать короткий путь к ратуше",
					"cost_gold": 0,
					"outcome_title": "Добрый совет",
					"outcome_story": "Страж кивает и уходит по освещённой аллее. Ночь в лавке вновь погружается в уютную тишину.",
					"gold_delta": 0,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "wanderer_collector",
			"category": CAT_WANDERER,
			"title": "Таинственный коллекционер",
			"story": "Высокий незнакомец в бархатном плаще заглядывает в приоткрытую дверь. Его интересуют твои неудачные обрезки пергамента с остатками рунической пыли.",
			"choices": [
				{
					"label": "Продать обрезки за монеты",
					"cost_gold": 0,
					"outcome_title": "Тяжёлый кошель",
					"outcome_story": "Коллекционер выкладывает на прилавок горсть золота и исчезает в темноте. Правда, соседка напротив подозрительно звякнула ставнями...",
					"gold_delta": 35,
					"rep_delta": -0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
				{
					"label": "Обменять на старинную заметку",
					"cost_gold": 0,
					"outcome_title": "Забытый штрих мастера",
					"outcome_story": "На потёртом листке описан изящный способ запечатывать свитки — твои идеальные работы завтра вызовут настоящий восторг!",
					"gold_delta": 0,
					"rep_delta": 0.3,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.25,
					"buff_summary": "+25% чаевых за идеальные свитки завтра",
				},
				{
					"label": "Отказать незнакомцу",
					"cost_gold": 0,
					"outcome_title": "Принципы дороже золота",
					"outcome_story": "Незнакомец лишь уважительно приподнимает шляпу. Рыжий кот одобрительно трётся о твою ногу.",
					"gold_delta": 0,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "wanderer_bard",
			"category": CAT_WANDERER,
			"title": "Запоздалый менестрель",
			"story": "Под окном слышен мягкий перебор струн. Прозябший музыкант просит пустить его погреться у печки до утра — взамен обещает сложить песню о твоей лавке.",
			"choices": [
				{
					"label": "Угостить ужином и дать ночлег (15 зол.)",
					"cost_gold": 15,
					"outcome_title": "Баллада о мастере свитков",
					"outcome_story": "К утру бард сочиняет такой весёлый куплет о твоих чудесах, что напевать его начинает даже булочник через дорогу!",
					"gold_delta": -15,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.20,
					"next_tip_bonus": 0.0,
					"buff_summary": "+20% к золоту завтра",
				},
				{
					"label": "Подарить тёплый угольный оберег",
					"cost_gold": 0,
					"outcome_title": "Тёплая благодарность",
					"outcome_story": "Менестрель прячет тёплый листок за пазуху и уходит, напевая мелодию, от которой даже ночные тучи расходятся.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "Завтра гарантирован ясный день",
				},
				{
					"label": "Пожелать доброй дороги",
					"cost_gold": 0,
					"outcome_title": "Тихий перебор вдали",
					"outcome_story": "Звук лютни медленно удаляется по мостовой. Ты спокойно засыпаешь под потрескивание свечи.",
					"gold_delta": 0,
					"rep_delta": 0.0,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "wanderer_cat_lady",
			"category": CAT_WANDERER,
			"title": "Старушка с блюдцем сливок",
			"story": "В тихий час у крыльца появляется седая соседка. Она принесла тёплых сливок для твоего рыжего кота и шепчет, что кошачье мурлыканье притягивает удачу.",
			"choices": [
				{
					"label": "Угостить кота и поблагодарить",
					"cost_gold": 0,
					"outcome_title": "Счастливое мурлыканье",
					"outcome_story": "Рыжий кот вылизывает блюдце до блеска и всю ночь мурлычет так уютно, что утром его обаяние покорит каждого посетителя!",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.25,
					"buff_summary": "+25% чаевых за идеальные свитки завтра",
				},
				{
					"label": "Подарить ей оберег от простуды (10 зол.)",
					"cost_gold": 10,
					"outcome_title": "Добрая слава по кварталу",
					"outcome_story": "Старушка растроганно прижимает свёрток к сердцу. Утром о твоей доброте заговорят все хозяйки на рынке!",
					"gold_delta": -10,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.10,
					"next_tip_bonus": 0.0,
					"buff_summary": "+10% к золоту завтра",
				},
			],
		},

		# ==================== 2. ТАИНСТВЕННЫЕ ПОСЫЛКИ (5) ====================
		{
			"id": "parcel_ticking",
			"category": CAT_PARCEL,
			"title": "Тикающая шкатулка на пороге",
			"story": "На ступеньках лавки лежит резная шкатулка, перевязанная бечёвкой. Внутри что-то мерно тикает — тик-так, тик-так — и едва заметно подрагивает.",
			"choices": [
				{
					"label": "Осмотреть через рунную линзу",
					"cost_gold": 0,
					"outcome_title": "Заводной хронометр часовщика",
					"outcome_story": "Линза показывает безобидный пружинный механизм! Внутри — позолоченные часы и записка от благодарного клиента с горстью монет.",
					"gold_delta": 30,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
				{
					"label": "Открыть сразу на верстаке",
					"cost_gold": 0,
					"outcome_title": "Хлопок с золотым конфетти!",
					"outcome_story": "ЩЁЛК — ПРУЖИНА! Из коробки вылетает облако блестящей мишуры (кот в панике запрыгивает на полку!), а на дне лежит мешочек с монетами.",
					"gold_delta": 22,
					"rep_delta": 0.0,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.15,
					"buff_summary": "+15% чаевых за идеальные свитки завтра",
				},
				{
					"label": "Оставить до рассвета",
					"cost_gold": 0,
					"outcome_title": "Утренний сюрприз",
					"outcome_story": "Утром шкатулка исчезла, но на крыльце осталась записка «Осторожность красит мастера» и десяток серебряных монет.",
					"gold_delta": 12,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "parcel_glowing",
			"category": CAT_PARCEL,
			"title": "Светящийся свёрток в рогожке",
			"story": "У самой двери лежит грубый свёрток, сквозь ткань которого пробивается пульсирующий бирюзовый свет. Воздух вокруг пахнет летней грозой.",
			"choices": [
				{
					"label": "Развернуть в перчатках",
					"cost_gold": 0,
					"outcome_title": "Осколок грозового кристалла!",
					"outcome_story": "Синий разряд пляшет по верстаку и притягивает тучи со всего побережья! Завтра над городом разразится настоящая гроза, а осколок стоит звонкой монеты.",
					"gold_delta": 20,
					"rep_delta": 0.1,
					"next_weather": ShopAtmosphere.WEATHER_THUNDERSTORM,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "Завтра Гроза (вода и молния усилены!)",
				},
				{
					"label": "Разрядить рунным пером",
					"cost_gold": 0,
					"outcome_title": "Заряд вдохновения",
					"outcome_story": "Энергия мягко перетекает в твои инструменты и пергамент. Завтра каждый удачный свиток будет блестеть особенно ярко!",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.20,
					"next_tip_bonus": 0.0,
					"buff_summary": "+20% к золоту завтра",
				},
				{
					"label": "Убрать в железный сундук",
					"cost_gold": 0,
					"outcome_title": "Светящийся песок",
					"outcome_story": "К утру кристалл рассыпался в горсть мерцающей пыли, которую с радостью скупят переплётчики.",
					"gold_delta": 15,
					"rep_delta": 0.0,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "parcel_herbs",
			"category": CAT_PARCEL,
			"title": "Мешок с душистыми травами",
			"story": "Кто-то оставил на подоконнике тугой холщовый мешок. От него по всей лавке разливается тёплый аромат мяты, корицы и сушёного клевера.",
			"choices": [
				{
					"label": "Развесить пучки под потолком",
					"cost_gold": 0,
					"outcome_title": "Уютный аромат в лавке",
					"outcome_story": "К рассвету в лавке дышится так легко и приятно, что покупатели будут улыбаться с самого порога!",
					"gold_delta": 0,
					"rep_delta": 0.3,
					"next_weather": "",
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.0,
					"buff_summary": "+15% к золоту завтра",
				},
				{
					"label": "Заварить вечерний отвар",
					"cost_gold": 0,
					"outcome_title": "Ясная голова мастера",
					"outcome_story": "Чай получается восхитительным! Усталость снимает как рукой — завтра твои лучшие свитки принесут особенно щедрые чаевые.",
					"gold_delta": 0,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.25,
					"buff_summary": "+25% чаевых за идеальные свитки завтра",
				},
				{
					"label": "Продать мешок на рассвете",
					"cost_gold": 0,
					"outcome_title": "Выгодная утренняя продажа",
					"outcome_story": "Рано утром за травами заглядывает аптекарь и без торга отсчитывает добрую плату.",
					"gold_delta": 28,
					"rep_delta": 0.0,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "parcel_guild_letter",
			"category": CAT_PARCEL,
			"title": "Конверт с печатью гильдии",
			"story": "Под дверью белеет плотный конверт с алой восковой печатью. Внутри — записка от Гильдии Писарей с предложением аванса за образцовую работу.",
			"choices": [
				{
					"label": "Принять аванс и расписаться",
					"cost_gold": 0,
					"outcome_title": "Золото от гильдии",
					"outcome_story": "Из конверта высыпаются тяжёлые золотые кругляши! О твоей лавке уже знают в самом центре города.",
					"gold_delta": 38,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
				{
					"label": "Отправить в ответ образец руны",
					"cost_gold": 0,
					"outcome_title": "Признание старейшин",
					"outcome_story": "Твоё мастерство впечатляет совет гильдии! По городу быстро разносится весть о твоём искусстве.",
					"gold_delta": 10,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.0,
					"buff_summary": "+15% к золоту завтра",
				},
			],
		},
		{
			"id": "parcel_cat_bundle",
			"category": CAT_PARCEL,
			"title": "Находка рыжего кота",
			"story": "Посреди ночи твой кот с гордым видом спрыгивает с чердачной балки и кладёт на прилавок запылённый шёлковый узелок.",
			"choices": [
				{
					"label": "Развязать узелок и похвалить кота",
					"cost_gold": 0,
					"outcome_title": "Чердачный клад!",
					"outcome_story": "Внутри поблёскивают старинные монеты прежнего хозяина лавки! Кот довольно жмурится, принимая почёсывание за ухом.",
					"gold_delta": 32,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
				{
					"label": "Повесить шёлк как талисман",
					"cost_gold": 0,
					"outcome_title": "Удача на пороге",
					"outcome_story": "Вышитый звёздами платок красиво колышется над дверью, привлекая любопытных и щедрых гостей.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.20,
					"next_tip_bonus": 0.0,
					"buff_summary": "+20% к золоту завтра",
				},
				{
					"label": "Отблагодарить кота кусочком сыра",
					"cost_gold": 0,
					"outcome_title": "Верный помощник",
					"outcome_story": "Кот мурлычет до самого рассвета! Завтра он будет очаровывать каждого довольного клиента на двойные чаевые.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.25,
					"buff_summary": "+25% чаевых за идеальные свитки завтра",
				},
			],
		},

		# ==================== 3. ЗНАКИ СУДЬБЫ (5) ====================
		{
			"id": "omen_shooting_star",
			"category": CAT_OMEN,
			"title": "Падающая звезда над шпилями",
			"story": "За ночным окном небо прочерчивает яркий изумрудный метеор. На одно мгновение все склянки на полках отзываются тонким хрустальным звоном.",
			"choices": [
				{
					"label": "Загадать ясное утро и богатую выручку",
					"cost_gold": 0,
					"outcome_title": "Благосклонность неба",
					"outcome_story": "Облака послушно тают, открывая чистый горизонт. Утром торговля обещает быть особенно удачной!",
					"gold_delta": 0,
					"rep_delta": 0.1,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.20,
					"next_tip_bonus": 0.0,
					"buff_summary": "Завтра ясный день и +20% к золоту",
				},
				{
					"label": "Зарисовать след звезды в гримуаре",
					"cost_gold": 0,
					"outcome_title": "Небесная линия",
					"outcome_story": "Очертание метеора подсказывает тебе редкий поворот пера — твоё имя завтра прогремит среди знатоков!",
					"gold_delta": 0,
					"rep_delta": 0.3,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.20,
					"buff_summary": "+20% чаевых за идеальные свитки завтра",
				},
				{
					"label": "Полюбоваться знаком в тишине",
					"cost_gold": 0,
					"outcome_title": "Счастливая монетка",
					"outcome_story": "На душе становится светло и спокойно. А утром на подоконнике ты находишь блестящий золотой, будто упавший с неба.",
					"gold_delta": 18,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "omen_blue_flame",
			"category": CAT_OMEN,
			"title": "Синее пламя в очаге",
			"story": "Угасающие угли в печке вдруг вспыхивают холодным лазурным светом. По стенам бегут причудливые тени, похожие на древние руны бури.",
			"choices": [
				{
					"label": "Бросить щепоть соли и закрепить знак",
					"cost_gold": 0,
					"outcome_title": "Зов грозового неба",
					"outcome_story": "В трубе гулко вздыхает ветер. Завтра над городом грянет гроза — идеальный день для рун воды и молнии!",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": ShopAtmosphere.WEATHER_THUNDERSTORM,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.15,
					"buff_summary": "Завтра Гроза и +15% чаевых",
				},
				{
					"label": "Погреть над пламенем чистый пергамент",
					"cost_gold": 0,
					"outcome_title": "Заговорённые листы",
					"outcome_story": "Бумага впитывает мягкое сияние и становится шёлковой на ощупь. Завтрашние свитки выйдут на загляденье!",
					"gold_delta": 0,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.20,
					"next_tip_bonus": 0.0,
					"buff_summary": "+20% к золоту завтра",
				},
				{
					"label": "Прикрыть заслонку и отдыхать",
					"cost_gold": 0,
					"outcome_title": "Мирный сон",
					"outcome_story": "Синее пламя послушно затухает, оставляя лишь мягкое тепло в комнате.",
					"gold_delta": 10,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "omen_lunar_eclipse",
			"category": CAT_OMEN,
			"title": "Медное лунное затмение",
			"story": "За оконным переплётом полная луна медленно наливается тёплым медным светом. Город замирает в благоговейной тишине — ни шагов, ни лая собак.",
			"choices": [
				{
					"label": "Провести обряд тихого благословения",
					"cost_gold": 0,
					"outcome_title": "Благословение сумерек",
					"outcome_story": "Тонкая нить серебряного света обходит всю лавку. Завтра день пройдёт в уютных тихих сумерках, а слава о твоём спокойствии вырастет.",
					"gold_delta": 0,
					"rep_delta": 0.4,
					"next_weather": ShopAtmosphere.WEATHER_TWILIGHT,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "Завтра тихие сумерки",
				},
				{
					"label": "Собрать «лунную росу» на стекле",
					"cost_gold": 0,
					"outcome_title": "Редкий алхимический сбор",
					"outcome_story": "Несколько серебристых капель в чистом пузырьке — на рассвете аптекарь с радостью заплатит за них звонким золотом!",
					"gold_delta": 30,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
				{
					"label": "Задёрнуть шторы и зажечь свечу",
					"cost_gold": 0,
					"outcome_title": "Уютная тишина",
					"outcome_story": "В лавке тепло и спокойно. Утром клиенты почувствуют этот уют и будут чуть щедрее обычного.",
					"gold_delta": 0,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.12,
					"next_tip_bonus": 0.0,
					"buff_summary": "+12% к золоту завтра",
				},
			],
		},
		{
			"id": "omen_cat_prediction",
			"category": CAT_OMEN,
			"title": "Вещий знак рыжего кота",
			"story": "Кот сидит на подоконнике, пристально глядя в звёздное небо, и трижды стучит лапой по стеклу. Старые рунологи говорят — это верная примета к перемене погоды.",
			"choices": [
				{
					"label": "Поверить коту и подготовить громоотвод",
					"cost_gold": 0,
					"outcome_title": "Кот не ошибся!",
					"outcome_story": "К рассвету небо затягивают лиловые тучи! Гроза заряжает лавку энергией, а кот гордо ждёт двойных чаевых.",
					"gold_delta": 0,
					"rep_delta": 0.1,
					"next_weather": ShopAtmosphere.WEATHER_THUNDERSTORM,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.25,
					"buff_summary": "Завтра Гроза и +25% чаевых",
				},
				{
					"label": "Погладить кота и пообещать солнце",
					"cost_gold": 0,
					"outcome_title": "Ясное утро",
					"outcome_story": "Кот примирительно мурлычет, и к утру над крышами разливается тёплый золотой свет.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.10,
					"next_tip_bonus": 0.0,
					"buff_summary": "Завтра ясный день и +10% к золоту",
				},
				{
					"label": "Приоткрыть форточку свежему ветру",
					"cost_gold": 0,
					"outcome_title": "Грибной дождь и находка",
					"outcome_story": "В окно залетает тёплый влажный ветер, принося засушенный золотой лист и предвестие тихого грибного дождя.",
					"gold_delta": 20,
					"rep_delta": 0.1,
					"next_weather": ShopAtmosphere.WEATHER_RAIN,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "Завтра грибной дождь",
				},
			],
		},
		{
			"id": "omen_chimney_wind",
			"category": CAT_OMEN,
			"title": "Шепчущий ветер в дымоходе",
			"story": "В дымоходе тянется мелодичный свист — будто ветер приносит со всего города обрывки завтрашних разговоров и чужих забот.",
			"choices": [
				{
					"label": "Прислушаться к городским слухам",
					"cost_gold": 0,
					"outcome_title": "Шаг на опережение",
					"outcome_story": "Ты заранее раскладываешь нужные чернила и чистые свитки. Утром покупатели будут поражены твоей готовностью!",
					"gold_delta": 0,
					"rep_delta": 0.3,
					"next_weather": "",
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.0,
					"buff_summary": "+15% к золоту завтра",
				},
				{
					"label": "Настроить колокольчик в тон ветру",
					"cost_gold": 0,
					"outcome_title": "Мелодичный звон",
					"outcome_story": "Латунный колокольчик над дверью начинает звенеть особенно мягко и приветливо — завтрашние гости расщедрятся на чаевые!",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.20,
					"buff_summary": "+20% чаевых за идеальные свитки завтра",
				},
				{
					"label": "Потушить свечи и лечь пораньше",
					"cost_gold": 0,
					"outcome_title": "Бережливость и крепкий сон",
					"outcome_story": "Ты экономишь воск и высыпаешься на славу — в кассе остаётся лишний запас монет.",
					"gold_delta": 16,
					"rep_delta": 0.0,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		# ==================== 4. НОВЫЕ НОЧНЫЕ СОБЫТИЯ (6) ====================
		{
			"id": "wanderer_clockmaker_lantern",
			"category": CAT_WANDERER,
			"title": "Часовщик с ночным фонарём",
			"story": "В третьем часу ночи у витрины останавливается Герасим с набором латунных отвёрток. Он клянётся, что поймал «лишнюю секунду» между ударами башенных часов, и просит твоего совета при свече.",
			"choices": [
				{
					"label": "Помочь откалибровать маятник",
					"cost_gold": 0,
					"outcome_title": "Выверенный ход времени",
					"outcome_story": "Две точные руны — и хронометр запел ровно, как сердце. Герасим в восторге оставляет тебе горсть монет и обещает рассказать о твоём мастерстве всей ратуше!",
					"gold_delta": 24,
					"rep_delta": 0.3,
					"next_weather": "",
					"next_gold_mult": 0.10,
					"next_tip_bonus": 0.0,
					"buff_summary": "+10% к золоту завтра · +1 к доверию городка",
					"town_delta": 1,
				},
				{
					"label": "Угостить чаем и послушать байку о часах",
					"cost_gold": 0,
					"outcome_title": "Ночная беседа мастеров",
					"outcome_story": "Рыжий кот внимательно следит за качающимся маятником и мурлычет в такт. К рассвету в лавке царит удивительный покой.",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.20,
					"buff_summary": "Ясный день · +20% чаевых завтра",
					"cat_delta": 1,
				},
			],
		},
		{
			"id": "wanderer_puppet_wagon",
			"category": CAT_WANDERER,
			"title": "Кукольный фургон у ворот",
			"story": "Под окном мягко поскрипывают колёса расписного фургона: бродячая труппа Серафимы чинит оборванную нить главной марионетки под дождливым небом и просит на час укрыться под твоим навесом.",
			"choices": [
				{
					"label": "Пригласить артистов к тёплой печке (12 зол.)",
					"cost_gold": 12,
					"outcome_title": "Полуночное представление",
					"outcome_story": "В благодарность Серафима разыгрывает для тебя и кота крошечную пьесу про сбежавшего Архимага! Утром труппа расхвалит твою лавку на всю площадь.",
					"gold_delta": -12,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.18,
					"next_tip_bonus": 0.0,
					"buff_summary": "+18% к золоту завтра · +2 к доверию городка",
					"cat_delta": 1,
					"town_delta": 2,
				},
				{
					"label": "Вынести тёплый фонарь и шёлковые нити",
					"cost_gold": 0,
					"outcome_title": "Починка на скорую руку",
					"outcome_story": "Серафима ловко связывает нити и дарит тебе билет на премьеру вместе с парой счастливых монет.",
					"gold_delta": 18,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.10,
					"buff_summary": "+10% чаевых завтра",
					"town_delta": 1,
				},
			],
		},
		{
			"id": "parcel_honey_keg",
			"category": CAT_PARCEL,
			"title": "Бочонок липового мёда",
			"story": "На крыльце стоит маленький дубовый бочонок, обвязанный соломенной лентой. В записке пасечника Пахома сказано: «От сглаза и простуды — пчёлы велели передать доброму мастеру!»",
			"choices": [
				{
					"label": "Поставить угощение на прилавок для гостей",
					"cost_gold": 0,
					"outcome_title": "Сладкий приём в лавке",
					"outcome_story": "Каждый завтрашний посетитель получит ложечку душистого мёда к чаю — настроение у всех будет просто золотым!",
					"gold_delta": 0,
					"rep_delta": 0.3,
					"next_weather": "",
					"next_gold_mult": 0.12,
					"next_tip_bonus": 0.15,
					"buff_summary": "+12% к золоту и +15% чаевых завтра",
					"town_delta": 1,
				},
				{
					"label": "Продать излишек Марте в пекарню на рассвете",
					"cost_gold": 0,
					"outcome_title": "Медовые пряники",
					"outcome_story": "Марта с радостью забирает бочонок для утренних пряников и щедро расплачивается звонкой монетой.",
					"gold_delta": 32,
					"rep_delta": 0.1,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.0,
					"buff_summary": "",
				},
			],
		},
		{
			"id": "parcel_river_bottle",
			"category": CAT_PARCEL,
			"title": "Послание в бутылке с реки",
			"story": "Старый паромщик Савелий оставил на подоконнике позеленевшую стеклянную бутылку, выловленную у переправы. Внутри — промасленный свиток со старинной схемой речных течений и пара потускневших серебряников.",
			"choices": [
				{
					"label": "Изучить рунные пометки на полях",
					"cost_gold": 0,
					"outcome_title": "Забытый приём навигаторов",
					"outcome_story": "Оказывается, старые лоцманы чертили руны воды прямо на дубовых вёслах! Утром ты чувствуешь небывалую лёгкость в руке.",
					"gold_delta": 12,
					"rep_delta": 0.3,
					"next_weather": ShopAtmosphere.WEATHER_RAIN,
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.0,
					"buff_summary": "Грибной дождь · +15% к золоту завтра",
				},
				{
					"label": "Высушить и отдать в архив Дуняше",
					"cost_gold": 0,
					"outcome_title": "Ценная находка для летописи",
					"outcome_story": "Юная писарша в восторге переписывает старинную карту в городскую хронику и упоминает там твою лавку самыми тёплыми словами!",
					"gold_delta": 0,
					"rep_delta": 0.4,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.15,
					"buff_summary": "+15% чаевых · +2 к доверию городка",
					"town_delta": 2,
				},
			],
		},
		{
			"id": "omen_aurora_sky",
			"category": CAT_OMEN,
			"title": "Изумрудное сияние над Тиховодьем",
			"story": "Редчайшее чудо: над крышами городка разворачиваются медленные бирюзовые и золотые ленты северного сияния. Склянки на полках лавки отзываются мягким радужным светом.",
			"choices": [
				{
					"label": "Наполнить сиянием чернильницу на прилавке",
					"cost_gold": 0,
					"outcome_title": "Сияющие чернила",
					"outcome_story": "Каждая руна завтра будет ложиться на пергамент ровно и ярко, словно сама ночь помогает тебе за верстаком!",
					"gold_delta": 0,
					"rep_delta": 0.3,
					"next_weather": ShopAtmosphere.WEATHER_TWILIGHT,
					"next_gold_mult": 0.18,
					"next_tip_bonus": 0.0,
					"buff_summary": "Тихие сумерки · +18% к золоту завтра",
				},
				{
					"label": "Посмотреть на небо вдвоём с рыжим котом",
					"cost_gold": 0,
					"outcome_title": "Счастливая тишина",
					"outcome_story": "Вы сидите на подоконнике, пока огни медленно тают к рассвету. Кот доверчиво прижимается тёплым боком к твоему плечу.",
					"gold_delta": 14,
					"rep_delta": 0.2,
					"next_weather": ShopAtmosphere.WEATHER_CLEAR,
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.20,
					"buff_summary": "+2 к дружбе с котом · +20% чаевых завтра",
					"cat_delta": 2,
				},
			],
		},
		{
			"id": "omen_hearth_cricket",
			"category": CAT_OMEN,
			"title": "Сверчок за тёплой печкой",
			"story": "За кирпичной стенкой очага вдруг запел золотистый сверчок. Рыжий кот насторожил уши, но трогать певца не стал — в Тиховодье верят, что сверчок в доме поёт к достатку и добрым вестям.",
			"choices": [
				{
					"label": "Оставить крошку пряника у очага",
					"cost_gold": 0,
					"outcome_title": "Хранитель домашнего тепла",
					"outcome_story": "Сверчок выводит особенно весёлую трель, а утром под половицей блестит закатившаяся когда-то золотая монета!",
					"gold_delta": 26,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.0,
					"next_tip_bonus": 0.15,
					"buff_summary": "+15% чаевых завтра · +1 к дружбе с котом",
					"cat_delta": 1,
				},
				{
					"label": "Подложить поленьев, чтобы печка грела до утра",
					"cost_gold": 0,
					"outcome_title": "Уют до самого рассвета",
					"outcome_story": "Мягкий жар очага наполняет лавку ароматом сосны — утром даже в непогоду гости не захотят уходить без покупки!",
					"gold_delta": 0,
					"rep_delta": 0.2,
					"next_weather": "",
					"next_gold_mult": 0.15,
					"next_tip_bonus": 0.0,
					"buff_summary": "+15% к золоту завтра",
					"cat_delta": 1,
					"town_delta": 1,
				},
			],
		},
	]

static func pick_event(seen_ids: Array[String]) -> Dictionary:
	var all_events: Array[Dictionary] = get_all_events()
	var unseen: Array[Dictionary] = []
	for ev in all_events:
		if not (String(ev["id"]) in seen_ids):
			unseen.append(ev)
	if unseen.is_empty():
		var last_id: String = seen_ids[seen_ids.size() - 1] if not seen_ids.is_empty() else ""
		for ev in all_events:
			if String(ev["id"]) != last_id:
				unseen.append(ev)
	if unseen.is_empty():
		return all_events[0]
	return unseen[randi() % unseen.size()]


class NocturnalEventModal extends Control:
	signal event_finished(result: Dictionary)

	var _cat_lbl: Label
	var _icon_rect: TextureRect
	var _icon_frame: PanelContainer
	var _title_lbl: Label
	var _body_lbl: Label
	var _choices_vb: VBoxContainer
	var _outcome_box: VBoxContainer
	var _outcome_rewards_lbl: Label
	var _dawn_btn: Button
	var _card: PanelContainer

	var _current_event: Dictionary = {}
	var _chosen_result: Dictionary = {}

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		# Full-screen moody nighttime shop interior backdrop
		var bg := TextureRect.new()
		if ResourceLoader.exists("res://assets/backgrounds/shop_interior_bg.png"):
			bg.texture = load("res://assets/backgrounds/shop_interior_bg.png")
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(bg)

		# Deep midnight-indigo wash over the shop
		var night_tint := ColorRect.new()
		night_tint.color = Color(0.03, 0.04, 0.12, 0.82)
		night_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		night_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(night_tint)

		# Moonlit cool glow near the right window
		var moon_glow := CandleLight.new()
		moon_glow.anchor_left = 0.82
		moon_glow.anchor_right = 0.82
		moon_glow.anchor_top = 0.24
		moon_glow.anchor_bottom = 0.24
		moon_glow.offset_left = -160
		moon_glow.offset_right = 160
		moon_glow.offset_top = -160
		moon_glow.offset_bottom = 160
		moon_glow.glow_radius = 150.0
		moon_glow.glow_color = Color(0.45, 0.65, 1.0, 0.22)
		add_child(moon_glow)

		# Dim warm solitary candle glow at bottom-left
		var candle := CandleLight.new()
		candle.anchor_left = 0.18
		candle.anchor_right = 0.18
		candle.anchor_top = 0.80
		candle.anchor_bottom = 0.80
		candle.offset_left = -120
		candle.offset_right = 120
		candle.offset_top = -120
		candle.offset_bottom = 120
		candle.glow_radius = 110.0
		candle.glow_color = Color(1.0, 0.68, 0.24, 0.28)
		add_child(candle)

		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 28)
		margin.add_theme_constant_override("margin_right", 28)
		margin.add_theme_constant_override("margin_top", 40)
		margin.add_theme_constant_override("margin_bottom", 40)
		add_child(margin)

		var center := CenterContainer.new()
		center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		margin.add_child(center)

		_card = PanelContainer.new()
		_card.custom_minimum_size = Vector2(600, 0)
		_card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#181626"), Color("#8e7ab5"), 3, 16, 28, 24))
		center.add_child(_card)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 14)
		_card.add_child(vb)

		_cat_lbl = Label.new()
		_cat_lbl.text = "✦ НОЧНОЕ СОБЫТИЕ ✦"
		_cat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_cat_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_cat_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_cat_lbl, 16)
		_cat_lbl.add_theme_color_override("font_color", Color("#b8c4ff"))
		vb.add_child(_cat_lbl)

		var ico_center := CenterContainer.new()
		vb.add_child(ico_center)

		_icon_frame = PanelContainer.new()
		_icon_frame.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#11101d"), Color("#c89848"), 3, 14, 14, 14))
		ico_center.add_child(_icon_frame)

		_icon_rect = TextureRect.new()
		_icon_rect.custom_minimum_size = Vector2(124, 124)
		_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_icon_frame.add_child(_icon_rect)

		_title_lbl = Label.new()
		_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_title_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_title_lbl, 28)
		_title_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(_title_lbl)

		var div := ColorRect.new()
		div.custom_minimum_size = Vector2(0, 2)
		div.color = Color("#584c78")
		vb.add_child(div)

		_body_lbl = Label.new()
		_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_body_lbl.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_body_lbl, 19)
		_body_lbl.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
		vb.add_child(_body_lbl)

		_choices_vb = VBoxContainer.new()
		_choices_vb.add_theme_constant_override("separation", 10)
		vb.add_child(_choices_vb)

		_outcome_box = VBoxContainer.new()
		_outcome_box.alignment = BoxContainer.ALIGNMENT_CENTER
		_outcome_box.add_theme_constant_override("separation", 14)
		_outcome_box.visible = false
		vb.add_child(_outcome_box)

		var rew_panel := PanelContainer.new()
		rew_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#231f38"), UITheme.COL_BORDER_GOLD, 2, 10, 16, 10))
		_outcome_box.add_child(rew_panel)

		_outcome_rewards_lbl = Label.new()
		_outcome_rewards_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_outcome_rewards_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_outcome_rewards_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_outcome_rewards_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_outcome_rewards_lbl, 18)
		_outcome_rewards_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		rew_panel.add_child(_outcome_rewards_lbl)

		_dawn_btn = Button.new()
		_dawn_btn.text = "Встретить рассвет"
		_dawn_btn.custom_minimum_size = Vector2(320, 64)
		_dawn_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_dawn_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(_dawn_btn, Color("#5e3916"), UITheme.COL_GOLD, 22, Color("#fff7dc"))
		_dawn_btn.pressed.connect(func() -> void:
			visible = false
			event_finished.emit(_chosen_result)
		)
		_outcome_box.add_child(_dawn_btn)

	func open_event(ev: Dictionary, player_gold: int, night_num: int) -> void:
		_current_event = ev
		_chosen_result = {}
		var cat_id: String = String(ev.get("category", NocturnalEvents.CAT_WANDERER))
		var meta: Dictionary = NocturnalEvents.CAT_META.get(cat_id, NocturnalEvents.CAT_META[NocturnalEvents.CAT_WANDERER])
		var accent: Color = meta["accent"]

		_cat_lbl.text = "✦ НОЧЬ %d · %s ✦" % [night_num, String(meta["label"]).to_upper()]
		_cat_lbl.add_theme_color_override("font_color", accent)
		_card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#181626"), accent.darkened(0.15), 3, 16, 28, 24))
		_icon_frame.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#11101d"), accent, 3, 14, 14, 14))
		_icon_rect.texture = UITheme.get_sheet_cell("res://assets/sprites/night_events_3x1.png", 3, int(meta["icon_idx"]))

		_title_lbl.text = String(ev.get("title", "Ночное событие"))
		_title_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		_body_lbl.text = String(ev.get("story", ""))

		for c in _choices_vb.get_children():
			c.queue_free()

		var choices: Variant = ev.get("choices", [])
		if choices is Array:
			for i in range(choices.size()):
				var ch: Dictionary = choices[i]
				var cost: int = int(ch.get("cost_gold", 0))
				var can_afford: bool = (player_gold >= cost)
				var btn := Button.new()
				btn.text = String(ch.get("label", "Выбрать"))
				btn.custom_minimum_size = Vector2(0, 62)
				btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				btn.disabled = not can_afford
				if i == 0:
					UITheme.style_button(btn, Color("#2c2548"), accent, 19, Color("#fff7dc"))
				else:
					UITheme.style_button(btn, Color("#241e36"), Color("#786aa3"), 19, UITheme.COL_TEXT_LIGHT)
				if not can_afford:
					btn.text += " (не хватает золота)"
				var choice_copy: Dictionary = ch
				btn.pressed.connect(func() -> void: _on_choice_picked(choice_copy))
				_choices_vb.add_child(btn)

		_choices_vb.visible = true
		_outcome_box.visible = false
		visible = true

	func _on_choice_picked(choice: Dictionary) -> void:
		SaveManager.trigger_haptic(24)
		_chosen_result = {
			"event_id": String(_current_event.get("id", "")),
			"event_title": String(_current_event.get("title", "")),
			"outcome_title": String(choice.get("outcome_title", "")),
			"outcome_story": String(choice.get("outcome_story", "")),
			"gold_delta": int(choice.get("gold_delta", 0)),
			"rep_delta": float(choice.get("rep_delta", 0.0)),
			"next_weather": String(choice.get("next_weather", "")),
			"next_gold_mult": float(choice.get("next_gold_mult", 0.0)),
			"next_tip_bonus": float(choice.get("next_tip_bonus", 0.0)),
			"buff_summary": String(choice.get("buff_summary", "")),
			"story_choice_key": String(choice.get("story_choice_key", "")),
			"story_choice_val": String(choice.get("story_choice_val", "")),
			"story_milestone": String(choice.get("story_milestone", "")),
			"cat_delta": int(choice.get("cat_delta", 0)),
			"town_delta": int(choice.get("town_delta", 0)),
		}

		_title_lbl.text = String(_chosen_result["outcome_title"])
		_body_lbl.text = String(_chosen_result["outcome_story"])

		var parts: Array[String] = []
		var gd: int = int(_chosen_result["gold_delta"])
		if gd > 0:
			parts.append("+%d зол." % gd)
		elif gd < 0:
			parts.append("%d зол." % gd)
		var rd: float = float(_chosen_result["rep_delta"])
		if rd > 0.01:
			parts.append("+%.1f ★" % rd)
		elif rd < -0.01:
			parts.append("%.1f ★" % rd)
		var bs: String = String(_chosen_result["buff_summary"])
		if not bs.is_empty():
			parts.append(bs)
		if parts.is_empty():
			parts.append("Ночь прошла тихо и спокойно")

		_outcome_rewards_lbl.text = "  •  ".join(parts)
		_choices_vb.visible = false
		_outcome_box.visible = true
