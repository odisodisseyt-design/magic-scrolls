class_name CustomerData
extends RefCounted

# Expanded character roster & multi-chapter narrative database for "Магия Свитков".
# 14 distinct townsfolk x 3-4 interconnected story chapters = 52 handcrafted situations,
# designed for 10+ hours of varied, non-repetitive rune crafting.

static var _cached_characters: Array[Dictionary] = []
static var _char_map: Dictionary = {}
static var _situation_map: Dictionary = {}

static func get_all_characters() -> Array[Dictionary]:
	if not _cached_characters.is_empty():
		return _cached_characters
	_cached_characters = [
		# ==================== 1. БОРИС (4 главы) ====================
		{
			"id": "boris",
			"name": "Борис",
			"role": "Взволнованный горожанин",
			"sprite": "res://assets/sprites/customer_boris.png",
			"chapters": [
				{
					"situation_id": "boris_ch1",
					"request": "Завтра приезжает тёща, а замок на кладовке намертво заклинило. Ломать дверь нельзя — жена убьёт, да и соседи на шум сбегутся!",
					"hint": "Нужен точечный нагрев, тихий толчок, магнит или точный лёд — без шума и разрушений.",
					"base_gold": 25,
					"bonus_gold": 45,
				},
				{
					"situation_id": "boris_ch2",
					"request": "Помнишь ту кладовку? Тёща в восторге от варенья и теперь требует заваривать ей «особенный ароматный чай» прямо за столом, без дыма и копоти!",
					"hint": "Мягкий или тихий нагрев (или Уголь) вместе с Ароматом, либо тёплый аромат без дыма.",
					"base_gold": 32,
					"bonus_gold": 56,
				},
				{
					"situation_id": "boris_ch3",
					"request": "Беда! Тёща заподозрила магию в доме и по ночам бродит с кочергой. Сделай тихий безобидный мираж или мягкий лунный огонёк — скажу, что это добрый домовой!",
					"hint": "Тихая или мягкая Иллюзия (либо мягкий Лунный свет) — без громкого шума и ослепления.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "boris_ch4",
					"request": "Ура, тёща наконец собирает чемоданы! Но напоследок испекла огромный горячий пирог и не уедет, пока он не остынет. Помоги остудить его бережно!",
					"hint": "Мягкий или точный Лёд либо спокойный Ветер — без жара и разрушений.",
					"base_gold": 38,
					"bonus_gold": 65,
				},
			],
		},

		# ==================== 2. ИГНАТ (4 главы) ====================
		{
			"id": "ignat",
			"name": "Игнат",
			"role": "Ночной сторож",
			"sprite": "res://assets/sprites/customer_ignat.png",
			"chapters": [
				{
					"situation_id": "ignat_ch1",
					"request": "В хозяйском погребе кто-то по ночам таскает вино. Сам я к полуночи клюю носом — вот бы узнать, как только вор тронет засов или войдёт внутрь!",
					"hint": "Сработает от касания или движения и подаст громкий сигнал, вспышку или мираж.",
					"base_gold": 30,
					"bonus_gold": 50,
				},
				{
					"situation_id": "ignat_ch2",
					"request": "После того вора меня повысили — теперь стерегу склад шёлка! Но там завелись наглые крысы. Надо отпугивать их при движении, только без огня — шёлк мигом вспыхнет!",
					"hint": "Движение или Касание + Звук, Ветер, Молния или Иллюзия — строго без Огня.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "ignat_ch3",
					"request": "На пристани сегодня густой туман, обычный фонарь не пробивает и двух шагов. Нужен яркий направленный луч света, чтобы проверять тёмные закоулки!",
					"hint": "Свет с Фокусом, Усилением или Отражением — без открытого огня.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "ignat_ch4",
					"request": "Сырые ночные обходы совсем пробирают до костей. Сделай карманную грелку — чтобы грела, когда сжимаю в ладони, но тихо и без дыма из-под плаща!",
					"hint": "Касание + мягкий, тихий или точечный Огонь (можно с Углём) без дыма и взрыва.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
			],
		},

		# ==================== 3. БАБУШКА АГАФЬЯ (4 главы) ====================
		{
			"id": "agafya",
			"name": "Бабушка Агафья",
			"role": "Соседка с корзинкой",
			"sprite": "res://assets/sprites/customer_agafya.png",
			"chapters": [
				{
					"situation_id": "agafya_ch1",
					"request": "Сынок, в подполе за соленьями темнотища, а свечи там тухнут от сквозняка. Только чтоб не слепило старые глаза и пожара не наделало!",
					"hint": "Спокойный ровный свет (можно с Лунным светом, Мягкостью или Рассеиванием) без огня.",
					"base_gold": 25,
					"bonus_gold": 42,
				},
				{
					"situation_id": "agafya_ch2",
					"request": "Свет твой в подполе — просто чудо! Только сырость там осталась, пахнет затхло. Вот бы пустить туда мягкий ветерок или душистый травяной дух!",
					"hint": "Мягкий или широкий Ветер либо Аромат — без огня и разрушений.",
					"base_gold": 30,
					"bonus_gold": 52,
				},
				{
					"situation_id": "agafya_ch3",
					"request": "Ох, растяпа я старая — закатилась серебряная иголка под дубовый сундук! Двигать его сил нет, а иголка памятная, ещё от матушки...",
					"hint": "Точное или бережное Притяжение (Магнит) без разрушений.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "agafya_ch4",
					"request": "На выходные приехали внуки! Хочу устроить им перед сном тихую сказку на потолке — живые картинки или нежное лунное сияние, чтоб сладко уснули.",
					"hint": "Мягкая или тихая Иллюзия либо Лунный свет + Свет — без шума и резких вспышек.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
			],
		},

		# ==================== 4. МАРТА (4 главы) ====================
		{
			"id": "marta",
			"name": "Марта",
			"role": "Местная пекарша",
			"sprite": "res://assets/sprites/customer_marta.png",
			"chapters": [
				{
					"situation_id": "marta_ch1",
					"request": "Утром тесто ставить, а дрова в печке отсырели после ливня — никак не разжечь! Главное, чтобы кухня не взлетела на воздух.",
					"hint": "Нужен контролируемый жар (Огонь, Уголь, Фокус, Расчёт или Ветер для раздува) без взрыва.",
					"base_gold": 30,
					"bonus_gold": 50,
				},
				{
					"situation_id": "marta_ch2",
					"request": "После твоей растопки плюшки разошлись за час! Теперь хочу, чтобы сладкий аромат корицы и сдобы разлетался по всей улице и зазывал прохожих!",
					"hint": "Аромат с Рассеиванием, Повтором, Циклом или Ветром — без дыма.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "marta_ch3",
					"request": "Заказали свадебный торт в три яруса, а на кухне жара — сливочный крем тает на глазах! Нужен ровный холод для шкафа с коржами.",
					"hint": "Бережный, циклический или точный Лёд — строго без Огня.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "marta_ch4",
					"request": "Торт удался на славу, но вся пекарня теперь по колено в мучной пыли! Нужен аккуратный широкий поток воздуха или сбор пыли без погрома.",
					"hint": "Широкий или мягкий Ветер либо Притяжение — без воды, огня и разрушений.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
			],
		},

		# ==================== 5. ТИМОФЕЙ (4 главы) ====================
		{
			"id": "timofey",
			"name": "Тимофей",
			"role": "Садовник",
			"sprite": "res://assets/sprites/customer_timofey.png",
			"chapters": [
				{
					"situation_id": "timofey_ch1",
					"request": "Наглые вороны клюют мою вишню! Выйду в сад — улетают, вернусь в дом — снова тут. Надо их шугануть, когда меня рядом уже не будет!",
					"hint": "Задержка, цикл или датчик движения + шум, ветер, вода, толчок, вспышка или иллюзия.",
					"base_gold": 35,
					"bonus_gold": 55,
				},
				{
					"situation_id": "timofey_ch2",
					"request": "Ворон и след простыл, спасибо! Но теперь ударила сушь — грядки трескаются, а спина не даёт таскать лейки. Нужен мерный бережный полив!",
					"hint": "Вода с Циклом, Повтором, Рассеиванием или Мягкостью — без жара и разрушений.",
					"base_gold": 36,
					"bonus_gold": 60,
				},
				{
					"situation_id": "timofey_ch3",
					"request": "К ночи обещают неожиданный заморозок, а в теплице проклюнулась редкая рассада! Нужно мягко и ровно прогревать воздух, не спалив нежные ростки.",
					"hint": "Мягкий, широкий или угольный Огонь (можно с Циклом) — без дыма и разрушений.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "timofey_ch4",
					"request": "В моём саду расцвели ночные лилии! Хочу устроить соседям прогулку — подсветить садовую дорожку мягким лунным светом, чтобы не слепил глаза.",
					"hint": "Лунный свет или Движение + мягкий/рассеянный Свет — без жара и ослепления.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
			],
		},

		# ==================== 6. ВАСИЛИСА (4 главы) ====================
		{
			"id": "vasilisa",
			"name": "Василиса",
			"role": "Травница",
			"sprite": "res://assets/sprites/customer_vasilisa.png",
			"chapters": [
				{
					"situation_id": "vasilisa_ch1",
					"request": "Мне нужно бережно высушить редкую лунную траву, но от малейшего дыма или громкого хлопка нежные лепестки осыплются и потеряют силу.",
					"hint": "Тихий или мягкий нагрев, либо тёплый ветерок без дыма и шума.",
					"base_gold": 35,
					"bonus_gold": 60,
				},
				{
					"situation_id": "vasilisa_ch2",
					"request": "Лунная трава вышла отменной! Теперь варю из неё сонный эликсир — его нужно быстро и точно остудить, не дав стеклянной реторте лопнуть от мороза.",
					"hint": "Точный, мягкий или сфокусированный Лёд (можно с Лунным светом) без разрушений.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "vasilisa_ch3",
					"request": "В мою сушильню по ночам пробирается любопытная куница и таскает сушёную мяту! Прогони её тихо, когда залезет — только без вреда зверьку!",
					"hint": "Движение или Касание + Иллюзия, Ветер или Вода — без огня, взрывов и шума.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
				{
					"situation_id": "vasilisa_ch4",
					"request": "Сам бургомистр заказал у меня благовония для приёма! Нужен стойкий, тонкий аромат, который будет мягко расходиться по залу весь вечер.",
					"hint": "Аромат с Рассеиванием, Циклом, Повтором или Мягкостью — без дыма.",
					"base_gold": 42,
					"bonus_gold": 72,
				},
			],
		},

		# ==================== 7. ПРОХОР — СТАРЫЙ МАЯЧНИК (4 главы) ====================
		{
			"id": "prokhor",
			"name": "Прохор",
			"role": "Старый маячник",
			"sprite": "res://assets/sprites/customer_prokhor.png",
			"chapters": [
				{
					"situation_id": "prokhor_ch1",
					"request": "На скалах разыгрался шторм, а линза на маяке треснула! Нужен мощный дальнобойный луч света, который пробьёт мглу для судов в бухте!",
					"hint": "Свет с Усилением, Фокусом или Отражением (можно с Грозовым зарядом).",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "prokhor_ch2",
					"request": "Две шхуны вчера благополучно вошли в гавань благодаря твоему лучу! Только я сам промок до нитки, а морской ветер задувает печку. Согрей мою сторожку!",
					"hint": "Ровный жар (Огонь + Уголь, Фокус, Мягкость или Расчёт) без дыма и воды.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "prokhor_ch3",
					"request": "Сегодня с моря ползёт такой молочный туман, что даже луч не виден. Нужен гулкий ритмичный туманный гудок, чтобы корабли слышали скалы издалека!",
					"hint": "Звук с Циклом, Повтором, Усилением или Отражением — не тихий.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
				{
					"situation_id": "prokhor_ch4",
					"request": "Хочу подзарядить медный грозовой накопитель на вершине башни, чтобы маяк работал даже в бурю. Нужен чистый, выверенный электрический разряд!",
					"hint": "Молния с Фокусом или Расчётом (можно добавить Усиление или Грозовой заряд) — без воды, огня и разрушений.",
					"base_gold": 44,
					"bonus_gold": 75,
				},
			],
		},

		# ==================== 8. ЛУКА — БРОДЯЧИЙ БАРД (4 главы) ====================
		{
			"id": "luka",
			"name": "Лука",
			"role": "Бродячий бард",
			"sprite": "res://assets/sprites/customer_luka.png",
			"chapters": [
				{
					"situation_id": "luka_ch1",
					"request": "Вечером мой концерт на рыночной площади, а голос после сырой дороги совсем сел! Сделай свиток, который подхватит моё пение и разнесёт его звонко!",
					"hint": "Зов голоса + Звук (можно с Усилением, Рассеиванием или Отражением) — не тихий.",
					"base_gold": 32,
					"bonus_gold": 55,
				},
				{
					"situation_id": "luka_ch2",
					"request": "Публика хлопала до мозолей! Теперь для баллады о звёздном драконе хочу выпускать над сценой сказочные миражи по слову или в такт музыке!",
					"hint": "Иллюзия (или Свет) с Зовом голоса, Циклом, Повтором или Рассеиванием — без разрушений.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "luka_ch3",
					"request": "Меня позвали петь в лучшей зале трактира, но там вечно душно и пахнет жареным луком. Подари моим слушательницам лёгкий ароматный ветерок!",
					"hint": "Мягкий или широкий Аромат либо Ветер — без дыма и громкого шума.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "luka_ch4",
					"request": "Ох, досада: моя счастливая серебряная фибула от плаща провалилась в узкую щель под сценой! Вытянуть бы её тихо, пока хозяин не прогнал!",
					"hint": "Точное, тихое или бережное Притяжение (Магнит) без разрушений.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
			],
		},

		# ==================== 9. ФОМА — УЧЕНИК АЛХИМИКА (4 главы) ====================
		{
			"id": "foma",
			"name": "Фома",
			"role": "Ученик алхимика",
			"sprite": "res://assets/sprites/customer_foma.png",
			"chapters": [
				{
					"situation_id": "foma_ch1",
					"request": "Скорее, мастер ушёл на совет, а мой котёл с ртутной настойкой вот-вот перекипит! Нужно точно и бережно охладить колбу, иначе лаборатории конец!",
					"hint": "Лёд с Фокусом, Расчётом или Мягкостью — строго без Огня и разрушений.",
					"base_gold": 32,
					"bonus_gold": 56,
				},
				{
					"situation_id": "foma_ch2",
					"request": "Котёл спасён, фух! Но я с перепугу опрокинул железные опилки прямо в банку с дорогим сухим шафраном. Вытянуть бы металл, не рассыпав пряность!",
					"hint": "Притяжение с Фокусом, Расчётом или Мягкостью — без Ветра и Воды.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "foma_ch3",
					"request": "Завтра мой экзамен у магистра! Нужно зажечь в стеклянной сфере аккуратную, управляемую электрическую дугу — без грохота и трещин в стекле!",
					"hint": "Молния с Фокусом, Расчётом, Тишиной или Мягкостью — без разрушений.",
					"base_gold": 42,
					"bonus_gold": 72,
				},
				{
					"situation_id": "foma_ch4",
					"request": "Я сдал экзамен и получил свою первую лабораторию! Собери мне образцовый двойной контур — например, Лёд и Свет или Воду с Холодным расчётом и Разделением, чтобы всё работало чисто и без копоти!",
					"hint": "Разделение или Холодный расчёт + любой чистый эффект (Свет, Лёд, Вода или Притяжение) — без дыма и разрушений.",
					"base_gold": 44,
					"bonus_gold": 74,
				},
			],
		},

		# ==================== 10. ГРИША — ГОРОДСКОЙ ПОЧТАЛЬОН (4 главы) ====================
		{
			"id": "grisha",
			"name": "Гриша",
			"role": "Городской почтальон",
			"sprite": "res://assets/sprites/customer_grisha.png",
			"chapters": [
				{
					"situation_id": "grisha_ch1",
					"request": "Срочная депеша в ратушу, а на улице сырость — спички не чиркают, сургуч не плавится! Нужен аккуратный точечный нагрев, чтобы не поджечь конверт!",
					"hint": "Огонь с Фокусом, Расчётом, Мягкостью или Углём — без дыма и воды.",
					"base_gold": 30,
					"bonus_gold": 52,
				},
				{
					"situation_id": "grisha_ch2",
					"request": "На дальней улице за мной вечно гоняются вредные псы — уже третью штанину порвали! Сделай свиток с задержкой или на движение, чтобы шугануть их без вреда!",
					"hint": "Движение, Касание или Задержка + Звук, Ветер, Вода или Иллюзия — без огня и разрушений.",
					"base_gold": 35,
					"bonus_gold": 60,
				},
				{
					"situation_id": "grisha_ch3",
					"request": "Ливень промочил мою кожаную сумку — боюсь, чернила на письмах расплывутся! Нужен тёплый и бережный поток воздуха, чтобы просушить почту на ходу.",
					"hint": "Ветер с Углём, Мягкостью, Фокусом или мягким Огнём — без Воды и разрушений.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "grisha_ch4",
					"request": "Меня назначили на вечернюю экспресс-почту к переправе! Нужен умный путевой огонёк — чтобы включался от движения или касания и светил ровно, не слепя прохожих!",
					"hint": "Движение, Касание или Лунный свет + Свет (можно с Фокусом или Мягкостью) — без огня и ослепления.",
					"base_gold": 42,
					"bonus_gold": 70,
				},
			],
		},

		# ==================== 11. ГЛАФИРА — ВЛАДЕЛИЦА ТАВЕРНЫ (4 главы) ====================
		{
			"id": "glafira",
			"name": "Глафира",
			"role": "Владелица таверны",
			"sprite": "res://assets/sprites/customer_glafira.png",
			"chapters": [
				{
					"situation_id": "glafira_ch1",
					"request": "В погребе «Сытого барсука» потеплело — бочки с медовым элём портятся! Нужен ровный, постоянный холод на весь вечер, но чтоб напиток не промёрз в глыбу.",
					"hint": "Лёд с Циклом, Повтором, Мягкостью или Рассеиванием — без жара и разрушений.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "glafira_ch2",
					"request": "Поварёнок пережарил чесночную похлёбку, а в зале битком гостей! Надо мигом проветрить комнату и наполнить её приятным уютным ароматом!",
					"hint": "Широкий или мягкий Ветер либо Аромат — без дыма и огня.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "glafira_ch3",
					"request": "В пятницу у нас день рождения таверны! Хочу развесить под балками мягкий, рассеянный или лунный свет — чтобы лица гостей сияли, а глаза не уставали.",
					"hint": "Свет с Рассеиванием, Мягкостью, Лунным светом или Циклом — без ослепления и жара.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "glafira_ch4",
					"request": "В дальнем углу двое забияк вечно спорят и бьют кружки. Сделай свиток на мой окрик — чтобы окатил их водой, толкнул или пугнул миражом без драки!",
					"hint": "Зов голоса + Вода, Толчок, Звук или Иллюзия — без огня и разрушений.",
					"base_gold": 42,
					"bonus_gold": 72,
				},
			],
		},

		# ==================== 12. ЕВСТАФИЙ — ЗАБЫВЧИВЫЙ ЗВЕЗДОЧЁТ (4 главы) ====================
		{
			"id": "evstafiy",
			"name": "Евстафий",
			"role": "Забывчивый звездочёт",
			"sprite": "res://assets/sprites/customer_evstafiy.png",
			"chapters": [
				{
					"situation_id": "evstafiy_ch1",
					"request": "Я опять зачитался трактатами и чуть не пропустил комету! Нужен мерный будильник — ритмичный перезвон или мягкий огонёк по циклу, чтобы не уснуть!",
					"hint": "Цикл, Повтор или Задержка + Звук или Свет — без ослепления и разрушений.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "evstafiy_ch2",
					"request": "Ох, на главной линзе моего телескопа осел морозный иней! Нужен ювелирный, тихий и точечный нагрев — если хрустнет хрусталь, я этого не переживу!",
					"hint": "Огонь с Фокусом, Расчётом, Мягкостью или Тишиной — без дыма, шума и разрушений.",
					"base_gold": 38,
					"bonus_gold": 66,
				},
				{
					"situation_id": "evstafiy_ch3",
					"request": "Завтра ко мне придут юные ученики. Хочу показать им под куполом живую небесную карту — чистую лунную иллюзию или отражённый звёздный свет!",
					"hint": "Иллюзия или Свет с Лунным светом, Отражением, Рассеиванием или Мягкостью — без ослепления.",
					"base_gold": 42,
					"bonus_gold": 74,
				},
				{
					"situation_id": "evstafiy_ch4",
					"request": "В ночь лунного затмения на башне пробирает до дрожи, а коптилка сбивает мне зрение! Нужен мягкий угольный жар или тихий лунный огонёк для стола с записями — без дыма и ослепления!",
					"hint": "Уголь/Мягкость/Тишина + Огонь или Лунный свет + Свет — без дыма и ослепления.",
					"base_gold": 44,
					"bonus_gold": 76,
				},
			],
		},

		# ==================== 13. КУЗЬМА — КУЗНЕЦ (4 главы) ====================
		{
			"id": "kuzma",
			"name": "Кузьма",
			"role": "Кузнец",
			"sprite": "res://assets/sprites/customer_kuzma.png",
			"chapters": [
				{
					"situation_id": "kuzma_ch1",
					"request": "Меха в кузнице прохудились, а срочный заказ на подковы горит! Нужен мощный направленный поток ветра или жаркий угольный пыл, чтобы раздуть горн!",
					"hint": "Ветер или Огонь с Усилением, Фокусом, Повтором или Углём — без воды и льда.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "kuzma_ch2",
					"request": "Горн гудит как надо! Теперь нужно закалить стальной клинок — подать точную струю воды или выверенный холод, чтобы металл стал упругим и не треснул.",
					"hint": "Вода или Лёд с Фокусом, Расчётом, Мягкостью или Усилением — без огня и разрушений.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "kuzma_ch3",
					"request": "После недели ковки пол в мастерской усыпан острыми железными опилками — не пройти! Собери их одним махом широким магнитным вихрем!",
					"hint": "Притяжение с Рассеиванием, Усилением или Мягкостью — без разрушений.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
				{
					"situation_id": "kuzma_ch4",
					"request": "Выковал церемониальный меч для капитана стражи и хочу испытать его прочность чистой, сфокусированной искрой молнии! Только чтоб наковальня уцелела!",
					"hint": "Молния с Фокусом или Расчётом (можно добавить Усиление или Грозовой заряд) — без воды и разрушений.",
					"base_gold": 45,
					"bonus_gold": 76,
				},
			],
		},

		# ==================== 14. ЗОЯ — ЛОВКАЯ ПЛУТОВКА (4 главы) ====================
		{
			"id": "zoya",
			"name": "Зоя",
			"role": "Ловкая плутовка",
			"sprite": "res://assets/sprites/customer_zoya.png",
			"chapters": [
				{
					"situation_id": "zoya_ch1",
					"request": "Только между нами, мастер: мне нужно незаметно проскользнуть мимо скучающего стражника. Дай отвлекающую иллюзию или звон с задержкой, чтоб он обернулся!",
					"hint": "Задержка или Цикл + Иллюзия, Звук или Свет — без разрушений.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "zoya_ch2",
					"request": "Твой фокус сработал блестяще! Но на старом чердаке заклинило ржавую задвижку. Нужен абсолютно бесшумный толчок или магнит — ни единого скрипа!",
					"hint": "Толчок или Притяжение с Тишиной (можно с Расчётом или Мягкостью) — строго без шума.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
				{
					"situation_id": "zoya_ch3",
					"request": "Для эффектного ухода с крыш мне нужен фирменный трюк — лёгкая завеса из ветра или миража по касанию, чтобы исчезнуть красиво и без единого ожога!",
					"hint": "Касание или Задержка + Иллюзия, Ветер или Свет — без огня и разрушений.",
					"base_gold": 44,
					"bonus_gold": 75,
				},
				{
					"situation_id": "zoya_ch4",
					"request": "Знаешь, я решила завязать с крышами и стать частным ночным сыщиком Тиховодья! Сделай тихий сигнальный оберег на движение — мягкий огонёк или мираж, строго без шума!",
					"hint": "Движение или Касание + тихая/мягкая Иллюзия, Свет или Притяжение — без громкого шума и разрушений.",
					"base_gold": 44,
					"bonus_gold": 76,
				},
			],
		},

		# ==================== 15. ГЕРАСИМ — ЧУДАКОВАТЫЙ ЧАСОВЩИК (4 главы) ====================
		{
			"id": "gerasim",
			"name": "Герасим",
			"role": "Чудаковатый часовщик",
			"sprite": "res://assets/sprites/customer_gerasim.png",
			"chapters": [
				{
					"situation_id": "gerasim_ch1",
					"request": "Тик-так, катастрофа! Главная пружина башенных часов застыла от сырости ровно на без пяти двенадцать! Нужен ювелирный толчок или точечный нагрев — иначе шестерни посыплются!",
					"hint": "Толчок или Огонь с Холодным расчётом, Фокусом или Мягкостью — без дыма и разрушений.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "gerasim_ch2",
					"request": "Башня снова идёт минута в минуту! Теперь хочу подарить городку «музыкальный бой» — мерный, ритмичный и мелодичный перезвон без оглушительного грохота!",
					"hint": "Цикл или Повтор + Звук (можно с Мягкостью или Отражением) — без разрушений.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "gerasim_ch3",
					"request": "Ох, чихнул над верстаком, и двадцать крошечных стальных винтиков улетели прямо в ящик с древесной стружкой! Вытяни их аккуратно магнитом, не разметав весь стол!",
					"hint": "Притяжение с Фокусом, Холодным расчётом или Мягкостью — без Ветра и Воды.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
				{
					"situation_id": "gerasim_ch4",
					"request": "Дело всей моей жизни — вечный грозовой хронометр! Ему нужен выверенный, ритмичный или точечный электрический импульс, чтобы стрелки не знали усталости!",
					"hint": "Молния с Холодным расчётом, Фокусом или Циклом (можно с Грозовым зарядом) — без Воды и разрушений.",
					"base_gold": 44,
					"bonus_gold": 76,
				},
			],
		},

		# ==================== 16. САВЕЛИЙ — СТАРЫЙ ПАРОМЩИК (4 главы) ====================
		{
			"id": "saveliy",
			"name": "Савелий",
			"role": "Старый паромщик",
			"sprite": "res://assets/sprites/customer_saveliy.png",
			"chapters": [
				{
					"situation_id": "saveliy_ch1",
					"request": "С рассвета на переправе висит туман гуще сметаны — ни берега, ни бакена не видать! Пробей мне дорожку ярким лучом света или свежим ветром!",
					"hint": "Свет или Ветер с Фокусом, Рассеиванием, Усилением или Отражением — без Огня и разрушений.",
					"base_gold": 32,
					"bonus_gold": 56,
				},
				{
					"situation_id": "saveliy_ch2",
					"request": "После ночного заморозка сходни на пароме превратились в каток — старики поскальзываются! Растопи наледь ровным, бережным теплом без копоти и пожара!",
					"hint": "Огонь с Углём, Мягкостью, Фокусом или Расчётом — без дыма и разрушений.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "saveliy_ch3",
					"request": "Годы берут своё — тяжело одному тягать тяжёлый паром против течения. Собери мне мерный попутный ветерок или мягкий водный толчок по циклу!",
					"hint": "Цикл или Повтор + Ветер, Вода или мягкий Толчок — без разрушений.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
				{
					"situation_id": "saveliy_ch4",
					"request": "Молодые влюблённые просят вечернюю прогулку по тихой заводи. Хочу украсить борта парома нежным лунным сиянием или тихими речными огоньками-миражами!",
					"hint": "Лунный свет, Мягкость или Отражение + Свет или Иллюзия — без ослепления и жара.",
					"base_gold": 42,
					"bonus_gold": 72,
				},
			],
		},

		# ==================== 17. СЕРАФИМА — БРОДЯЧАЯ КУКОЛЬНИЦА (4 главы) ====================
		{
			"id": "serafima",
			"name": "Серафима",
			"role": "Бродячая кукольница",
			"sprite": "res://assets/sprites/customer_serafima.png",
			"chapters": [
				{
					"situation_id": "serafima_ch1",
					"request": "Вечером на площади премьера «Спящего дракона»! Мне нужны живые сказочные миражи, которые оживают прямо по моему голосу или в такт представлению!",
					"hint": "Зов голоса, Цикл или Отражение + Иллюзия — без дыма и разрушений.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "serafima_ch2",
					"request": "Дети визжали от восторга! Теперь ставлю зимнюю сказку — нужен лёгкий, нежный морозный блеск или лунное сияние над ширмой, только чтоб зрители не замёрзли!",
					"hint": "Мягкость, Лунный свет или Рассеивание + Лёд или Свет — без жара, ослепления и разрушений.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "serafima_ch3",
					"request": "Для большого финала хочу настоящее чудо балагана: чтобы по сцене разом разлились и волшебный свет или мираж, и сказочный аромат — либо двойной контур!",
					"hint": "Иллюзия/Свет + Аромат или Звук (либо Разделение/Отражение/Рассеивание) — без дыма и разрушений.",
					"base_gold": 42,
					"bonus_gold": 72,
				},
				{
					"situation_id": "serafima_ch4",
					"request": "После недели гастролей бархатные наряды моих кукол запылились в дороге. Нужен совсем деликатный ветерок или мягкая роса, чтобы освежить ткани без вреда!",
					"hint": "Ветер или Вода с Мягкостью, Тишиной или Расчётом — без Огня и разрушений.",
					"base_gold": 42,
					"bonus_gold": 72,
				},
			],
		},

		# ==================== 18. ПАХОМ — СУЕВЕРНЫЙ ПАСЕЧНИК (4 главы) ====================
		{
			"id": "pakhom",
			"name": "Пахом",
			"role": "Суеверный пасечник",
			"sprite": "res://assets/sprites/customer_pakhom.png",
			"chapters": [
				{
					"situation_id": "pakhom_ch1",
					"request": "Тьфу-тьфу, не к добру пчёлы нынче расшумелись перед дождём! Успокой мне ульи тихим травяным благоуханием — только чур без дыма, огня и громкого шума!",
					"hint": "Аромат с Мягкостью, Рассеиванием, Тишиной или Циклом — строго без Огня, дыма и шума.",
					"base_gold": 32,
					"bonus_gold": 56,
				},
				{
					"situation_id": "pakhom_ch2",
					"request": "Пчёлы поют, как шёлковые! Но повадился ночью на пасеку старый медведь-сладкоежка. Сделай отпугиватель на движение — звон, свет или мираж, чтоб прогнать мишку без вреда!",
					"hint": "Движение или Касание + Звук, Свет, Ветер или Иллюзия — без Огня и разрушений.",
					"base_gold": 36,
					"bonus_gold": 62,
				},
				{
					"situation_id": "pakhom_ch3",
					"request": "К ярмарке свежий липовый мёд загустел в бочонках от ночной прохлады. Нужен самый бережный, мягкий нагрев без дыма — чтобы стал жидким, как янтарь!",
					"hint": "Огонь с Мягкостью, Углём, Тишиной или Расчётом — без дыма и разрушений.",
					"base_gold": 38,
					"bonus_gold": 66,
				},
				{
					"situation_id": "pakhom_ch4",
					"request": "А теперь, как назло, припекло солнце — восковые соты в погребе начали подтаивать! Подари им ровную, бережную прохладу на весь день!",
					"hint": "Лёд с Мягкостью, Циклом, Повтором или Лунным светом — без жара и разрушений.",
					"base_gold": 42,
					"bonus_gold": 70,
				},
			],
		},

		# ==================== 19. ДУНЯША — УЧЕНИЦА ПИСАРЯ (4 главы) ====================
		{
			"id": "dunyasha",
			"name": "Дуняша",
			"role": "Ученица писаря",
			"sprite": "res://assets/sprites/customer_dunyasha.png",
			"chapters": [
				{
					"situation_id": "dunyasha_ch1",
					"request": "Мне до рассвета переписывать городскую летопись, а от сальной свечи глаза слезятся и воск капает на буквы! Дай мягкий, ровный свет строго без огня!",
					"hint": "Свет с Мягкостью, Лунным светом, Фокусом или Тишиной — без Огня и ослепления.",
					"base_gold": 30,
					"bonus_gold": 52,
				},
				{
					"situation_id": "dunyasha_ch2",
					"request": "Ой, я нечаянно задела чернильницу — свежие страницы ещё блестят! Нужен бережный тёплый ветерок, чтобы быстро высушить чернила и не сдуть листы со стола!",
					"hint": "Ветер с Мягкостью, Углём, Фокусом или Тишиной — без Воды, дыма и разрушений.",
					"base_gold": 34,
					"bonus_gold": 58,
				},
				{
					"situation_id": "dunyasha_ch3",
					"request": "В подвале ратушного архива пахнет старой пылью так, что бургомистр чихает с порога! Освежи полки мягким травяным ароматом или тихим проветриванием!",
					"hint": "Аромат или Ветер с Рассеиванием, Циклом, Мягкостью или Тишиной — без Воды и Огня.",
					"base_gold": 38,
					"bonus_gold": 64,
				},
				{
					"situation_id": "dunyasha_ch4",
					"request": "Беда! Бронзовый ключик от сундука с городскими печатями провалился в узкую щель за тяжёлым шкафом! Вытяни его тихо магнитом, пока старший писарь не заметил!",
					"hint": "Притяжение с Фокусом, Расчётом, Тишиной или Мягкостью — без шума и разрушений.",
					"base_gold": 40,
					"bonus_gold": 68,
				},
			],
		},
	]

	_char_map.clear()
	_situation_map.clear()
	for ch in _cached_characters:
		var cid: String = String(ch["id"])
		_char_map[cid] = ch
		var chapters: Array = ch["chapters"]
		for idx in range(chapters.size()):
			var st: Dictionary = chapters[idx]
			_situation_map[String(st["situation_id"])] = {
				"char_id": cid,
				"chapter_index": idx,
			}
	return _cached_characters

static func get_all_customers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ch in get_all_characters():
		out.append(get_customer_visit(String(ch["id"]), 0))
	return out

static func get_character_by_id(char_id: String) -> Dictionary:
	if _char_map.is_empty():
		get_all_characters()
	if _char_map.has(char_id):
		return _char_map[char_id]
	return {}

static func get_total_story_chapters() -> int:
	var total: int = 0
	for ch in get_all_characters():
		var chapters: Array = ch["chapters"]
		total += chapters.size()
	return total

static func get_customer_visit(char_id: String, chapter_index: int) -> Dictionary:
	var ch: Dictionary = get_character_by_id(char_id)
	if ch.is_empty():
		var all_ch: Array[Dictionary] = get_all_characters()
		ch = all_ch[0]
	var chapters: Array = ch["chapters"]
	var total_ch: int = chapters.size()
	var is_epilogue: bool = chapter_index >= total_ch
	var safe_idx: int = chapter_index % total_ch if total_ch > 0 else 0
	var st: Dictionary = chapters[safe_idx]
	var role_str: String = String(ch["role"])
	if is_epilogue:
		role_str = role_str + " · Постоянный клиент"
	elif safe_idx > 0:
		role_str = "%s · Глава %d" % [role_str, safe_idx + 1]
	return {
		"id": String(ch["id"]),
		"situation_id": String(st["situation_id"]),
		"name": String(ch["name"]),
		"role": role_str,
		"sprite": String(ch["sprite"]),
		"chapter": safe_idx + 1,
		"chapter_index": safe_idx,
		"total_chapters": total_ch,
		"is_epilogue": is_epilogue,
		"request": String(st["request"]),
		"hint": String(st["hint"]),
		"base_gold": int(st["base_gold"]),
		"bonus_gold": int(st["bonus_gold"]),
	}

static func get_visit_by_situation_id(sit_id: String, customer_chapters: Dictionary = {}) -> Dictionary:
	if sit_id.begins_with("story_"):
		return StoryCampaign.get_story_order_by_situation_id(sit_id)
	if _situation_map.is_empty():
		get_all_characters()
	if _situation_map.has(sit_id):
		var info: Dictionary = _situation_map[sit_id]
		return get_customer_visit(String(info["char_id"]), int(info["chapter_index"]))
	if _char_map.has(sit_id):
		var idx: int = int(customer_chapters.get(sit_id, 0))
		return get_customer_visit(sit_id, idx)
	return {}

# Builds a balanced daily customer queue that naturally advances multi-chapter stories,
# introduces new townsfolk over the first several days, and avoids repeating yesterday's faces.
static func build_day_queue(
	day_num: int,
	count: int,
	customer_chapters: Dictionary,
	last_day_ids: Array[String]
) -> Array[Dictionary]:
	var all_chars: Array[Dictionary] = get_all_characters()
	var queue: Array[Dictionary] = []

	# Day 1: welcoming curated introduction
	if day_num == 1:
		var starters := ["boris", "ignat", "agafya", "marta", "timofey"]
		for i in range(count):
			var cid: String = starters[i % starters.size()]
			queue.append(get_customer_visit(cid, int(customer_chapters.get(cid, 0))))
		return queue

	# Unlock pool gradually over Days 1-5 so the town feels like it's discovering the shop
	var unlocked_pool: Array[Dictionary] = []
	for idx in range(all_chars.size()):
		var unlock_day: int = 1
		if idx >= 6 and idx < 10:
			unlock_day = 2
		elif idx >= 10 and idx < 14:
			unlock_day = 3
		elif idx >= 14 and idx < 17:
			unlock_day = 4
		elif idx >= 17:
			unlock_day = 5
		if day_num >= unlock_day:
			unlocked_pool.append(all_chars[idx])

	var story_fresh: Array[String] = []
	var story_recent: Array[String] = []
	var epilogue_fresh: Array[String] = []
	var epilogue_recent: Array[String] = []

	for ch in unlocked_pool:
		var cid: String = String(ch["id"])
		var ch_idx: int = int(customer_chapters.get(cid, 0))
		var total_ch: int = (ch["chapters"] as Array).size()
		var visited_yesterday: bool = (cid in last_day_ids)
		if ch_idx < total_ch:
			if visited_yesterday:
				story_recent.append(cid)
			else:
				story_fresh.append(cid)
		else:
			if visited_yesterday:
				epilogue_recent.append(cid)
			else:
				epilogue_fresh.append(cid)

	story_fresh.shuffle()
	story_recent.shuffle()
	epilogue_fresh.shuffle()
	epilogue_recent.shuffle()

	var picked_ids: Array[String] = []
	for bucket in [story_fresh, epilogue_fresh, story_recent, epilogue_recent]:
		for cid in bucket:
			if picked_ids.size() >= count:
				break
			if not (cid in picked_ids):
				picked_ids.append(cid)

	for cid in picked_ids:
		var ch_idx: int = int(customer_chapters.get(cid, 0))
		queue.append(get_customer_visit(cid, ch_idx))

	return queue

# ==================== CIRCUIT EVALUATION FOR ALL 76 SITUATIONS ====================

static func evaluate_sale(customer: Dictionary, props: Dictionary) -> Dictionary:
	var cid: String = String(customer.get("id", ""))
	var sid: String = String(customer.get("situation_id", cid + "_ch1"))
	if sid.begins_with("story_"):
		return StoryCampaign.evaluate_story_sale(customer, props)
	var base_g: int = int(customer.get("base_gold", 30))
	var bonus_g: int = int(customer.get("bonus_gold", 50))

	if not bool(props.get("has_effect", false)):
		return {
			"grade": "bad",
			"title": "Пустышка!",
			"story": "%s разворачивает свиток и встряхивает его — ничего не происходит! Пришлось вернуть деньги с извинениями." % String(customer.get("name", "Клиент")),
			"gold": 0,
			"rep_delta": -0.5,
		}

	var heat: int = int(props.get("heat", 0))
	var kinetic: int = int(props.get("kinetic", 0))
	var light: int = int(props.get("light", 0))
	var sound: int = int(props.get("sound", 0))
	var water: int = int(props.get("water", 0))
	var electric: int = int(props.get("electric", 0))
	var cold: int = int(props.get("cold", 0))
	var wind: int = int(props.get("wind", 0))
	var pull: int = int(props.get("pull", 0))
	var aroma: int = int(props.get("aroma", 0))
	var illusion: int = int(props.get("illusion", 0))
	var shield: int = int(props.get("shield", 0))
	var bloom: int = int(props.get("bloom", 0))

	var focused: bool = bool(props.get("focused", false))
	var silent: bool = bool(props.get("silent", false))
	var delayed: bool = bool(props.get("delayed", false))
	var gentle: bool = bool(props.get("gentle", false))
	var precise: bool = bool(props.get("precise", false))
	var stabilized: bool = bool(props.get("stabilized", false))
	var repeating: bool = bool(props.get("repeating", false))
	var wide: bool = bool(props.get("wide", false))
	var reflected: bool = bool(props.get("reflected", false))
	var split_sig: bool = bool(props.get("split_signal", false))
	var touch: bool = bool(props.get("touch_triggered", false))
	var motion: bool = bool(props.get("motion_triggered", false))
	var voice: bool = bool(props.get("voice_triggered", false))
	var periodic: bool = bool(props.get("periodic", false))
	var moon: bool = bool(props.get("moon_powered", false))
	var thermal: bool = bool(props.get("thermal_source", false))
	var storm: bool = bool(props.get("storm_charged", false))

	var loud: bool = bool(props.get("loud", false))
	var destructive: bool = bool(props.get("destructive", false))
	var smoky: bool = bool(props.get("smoky", false))
	var blinding: bool = bool(props.get("blinding", false))
	var power: int = int(props.get("power", 1))

	var careful: bool = focused or precise or gentle or silent or stabilized
	var auto_timing: bool = delayed or periodic or motion or repeating or touch

	match sid:
		# ---------- БОРИС ----------
		"boris_ch1":
			if destructive or loud:
				return _res("bad", "Грохот на весь квартал!", "БАБАХ! Дверь кладовки вылетела в коридор, на шум сбежались соседи, а жена Бориса схватилась за скалку. Тёща в ярости!", 0, -0.5)
			if (heat >= 1 and (focused or precise)) or (kinetic >= 1 and (silent or gentle or precise)) or (pull >= 1 and careful) or (cold >= 1 and (focused or precise)):
				return _res("great", "Ювелирная работа!", "Замок тихо щёлкнул и поддался без единой царапины! Борис успел прибрать кладовку до приезда тёщи и отсыпал щедрые чаевые.", bonus_g, 0.4)
			if heat >= 1 or kinetic >= 1 or pull >= 1 or cold >= 1:
				return _res("partial", "Почти идеально", "Замок открылся, но с лёгким дымком и подозрительным скрипом. Жена Бориса прищурилась, но дверь осталась цела!", base_g, 0.1)
			return _res("bad", "Не сработало", "Свиток подействовал совсем не на замок — Борис простоял перед кладовкой до самого приезда тёщи.", 5, -0.5)

		"boris_ch2":
			if destructive or smoky or cold >= 1:
				return _res("bad", "Чай с копотью!", "Заварник окутало едким дымом или коркой льда! Тёща демонстративно поджала губы и потребовала простой кипяток.", 0, -0.5)
			if (heat >= 1 and aroma >= 1 and not smoky) or (aroma >= 1 and (thermal or gentle or moon)) or (heat >= 1 and (gentle or thermal or silent)):
				return _res("great", "Королевское чаепитие!", "Чайник закипел без дыминки, а по гостиной поплыл дивный аромат жасмина! Тёща растаяла и даже похвалила Бориса.", bonus_g, 0.4)
			if heat >= 1 or aroma >= 1 or water >= 1:
				return _res("partial", "Неплохой напиток", "Чай вышел тёплым, хотя тёща заметила, что «аромату можно было бы и побольше».", base_g, 0.1)
			return _res("bad", "Холодный чайник", "Вода в чайнике даже не шелохнулась — Борис спешно побежал разводить самовар.", 5, -0.5)

		"boris_ch3":
			if destructive or loud or blinding or heat >= 2:
				return _res("bad", "Тёща в боевой готовности!", "Яркая вспышка и грохот напугали всю улицу! Тёща пошла с кочергой проверять чердак, а Борис спрятался под кровать.", 0, -0.5)
			if (illusion >= 1 and not loud) or (light >= 1 and (moon or gentle or silent) and not blinding):
				return _res("great", "Добрый домовой!", "В углу тихо проплыл уютный силуэт в мягком сиянии. Тёща умилилась, поставила ему блюдце молока и забыла о подозрениях!", bonus_g, 0.4)
			if light >= 1 or sound >= 1:
				return _res("partial", "Почти поверила", "Огонёк вышел ярковат, но тёща решила, что это просто лунный зайчик на буфете.", base_g, 0.1)
			return _res("bad", "Никого не видно", "В коридоре ничего не появилось — тёща всю ночь караулила подозрительные звуки.", 5, -0.5)

		"boris_ch4":
			if destructive or heat >= 1:
				return _res("bad", "Уголёк вместо пирога!", "Пирог запёкся до состояния кирпича! Тёща обиделась и решила остаться ещё на неделю, чтобы испечь новый!", 0, -0.5)
			if (cold >= 1 and (gentle or focused or precise or moon)) or (wind >= 1 and (gentle or focused or silent)):
				return _res("great", "Счастливого пути, тёща!", "Пирог остыл ровно за минуту, сохранив хрустящую корочку! Тёща уехала довольная, а Борис готов носить тебя на руках.", bonus_g, 0.4)
			if cold >= 1 or wind >= 1:
				return _res("partial", "Чуть-чуть перестарались", "Пирог остыл, но ягодная начинка слегка прихватилась инеем. Зато чемоданы уже в карете!", base_g, 0.1)
			return _res("bad", "Всё ещё кипяток", "От пирога по-прежнему шёл пар — прощание затянулось до самой ночи.", 5, -0.5)

		# ---------- ИГНАТ ----------
		"ignat_ch1":
			if destructive or heat >= 2:
				return _res("bad", "Винный погреб в огне!", "Свиток подпалил дубовые бочки! Вор сбежал, а Игнату пришлось тушить хозяйское вино ведром воды.", 0, -0.5)
			if (touch or motion) and (sound >= 1 or light >= 1 or electric >= 1 or illusion >= 1) and not silent:
				return _res("great", "Вор пойман с поличным!", "Едва жулик появился у засова, свиток сработал точно в срок! Игнат вскочил и скрутил негодяя.", bonus_g, 0.4)
			if sound >= 1 or light >= 1 or electric >= 1 or illusion >= 1:
				return _res("partial", "Не хватает чуткости", "Сигнал получился хороший, но сработал не от касания и не от движения — Игнату пришлось караулить самому.", base_g, 0.1)
			return _res("bad", "Тишина в погребе", "Игнат так и не проснулся — к утру пропали ещё две бочки лучшего виноградного!", 5, -0.5)

		"ignat_ch2":
			if heat >= 1 or destructive:
				return _res("bad", "Шёлк под угрозой!", "Искры и жар чуть не спалили тюки с шёлком! Хозяин склада вычел ущерб из жалованья Игната.", 0, -0.5)
			if (motion or touch or voice) and (sound >= 1 or wind >= 1 or electric >= 1 or illusion >= 1 or water >= 1 or shield >= 1):
				return _res("great", "Крысы бегут со склада!", "Едва серые хвосты показались у тюков, свиток мгновенно шуганул их без единой царапины на шёлке!", bonus_g, 0.4)
			if sound >= 1 or wind >= 1 or illusion >= 1 or electric >= 1 or shield >= 1:
				return _res("partial", "Сработало вручную", "Крысы разбежались, но Игнату пришлось запускать свиток самому каждый час.", base_g, 0.1)
			return _res("bad", "Крысиный пир", "Хвостатые даже не заметили магии и прогрызли самую дорогую ленту.", 5, -0.5)

		"ignat_ch3":
			if heat >= 2 or destructive:
				return _res("bad", "Пожар на причале!", "Вместо луча из свитка вырвалось пламя, чуть не спалив канаты на пристани!", 0, -0.5)
			if light >= 1 and (focused or reflected or power >= 2 or storm):
				return _res("great", "Сквозь густой туман!", "Ровный яркий луч прорезал туман на сотню шагов — Игнат с первого раза заметил заблудившегося моряка.", bonus_g, 0.4)
			if light >= 1:
				return _res("partial", "Светит, но близко", "Свет разогнал мрак вокруг Игната, хотя вдаль луч пробивался слабовато.", base_g, 0.1)
			return _res("bad", "Ни зги не видно", "Туман остался непроглядным — Игнат чуть не шагнул прямо в воду.", 5, -0.5)

		"ignat_ch4":
			if destructive or smoky or water >= 1 or cold >= 1:
				return _res("bad", "Дым из кармана!", "Из-под плаща Игната повалил дым или хлынула сырость! Прохожие решили, что сторож загорелся.", 0, -0.5)
			if heat >= 1 and (touch or thermal) and (gentle or silent or focused or precise or thermal):
				return _res("great", "Уютнее печки!", "Стоило Игнату сжать свиток в ладони, как по пальцам разлилось мягкое тепло — лучшая смена за всю зиму!", bonus_g, 0.4)
			if heat >= 1:
				return _res("partial", "Греет, но не по касанию", "Карман стал тёплым, хотя свиток грел даже тогда, когда лежал на столе.", base_g, 0.1)
			return _res("bad", "Зуб на зуб не попадает", "Свиток остался холодным, и Игнат продрог до самого рассвета.", 5, -0.5)

		# ---------- БАБУШКА АГАФЬЯ ----------
		"agafya_ch1":
			if heat >= 1 or destructive or electric >= 2:
				return _res("bad", "Чуть не сгорел подпол!", "От жара и искр задымились полки, а банки с огурцами едва не лопнули! Бабушка Агафья страшно перепугалась.", 0, -0.5)
			if light >= 1 and not blinding and not loud:
				return _res("great", "Уютный свет!", "Мягкое ровное сияние озарило подпол — никакому сквозняку его не задуть! Агафья угостила тебя горячим пирожком.", bonus_g, 0.4)
			if light >= 1 or illusion >= 1:
				return _res("partial", "Не совсем удобно", "В подполе стало видно полки, но бабушке пришлось прищуриться. Зато огурцы нашлись!", base_g, 0.1)
			return _res("bad", "Всё ещё темно", "Света свиток не дал — Агафья в темноте перепутала банку варенья с солёными груздями.", 5, -0.5)

		"agafya_ch2":
			if destructive or heat >= 2 or smoky or water >= 1:
				return _res("bad", "В подполе стало ещё хуже!", "Склянки зазвенели от удара, а сырость никуда не делась — бабушка расстроилась.", 0, -0.5)
			if (wind >= 1 or aroma >= 1) and (gentle or wide or periodic or repeating or silent):
				return _res("great", "Свежесть и травы!", "Мягкий ветерок выгнал всю сырость, а в подполе запахло сушёным чабрецом! Агафья не нарадуется.", bonus_g, 0.4)
			if wind >= 1 or aroma >= 1:
				return _res("partial", "Стало свежее", "Затхлый запах почти исчез, хотя сквозняк чуть не сдул крышки с банок.", base_g, 0.1)
			return _res("bad", "Всё ещё сыро", "Воздух в подполе даже не шелохнулся.", 5, -0.5)

		"agafya_ch3":
			if destructive or loud or heat >= 2:
				return _res("bad", "Сундук подпрыгнул!", "От резкого удара сундук подскочил, а иголка закатилась ещё глубже в щель!", 0, -0.5)
			if pull >= 1 and (focused or precise or gentle or silent):
				return _res("great", "Вот она, серебряная!", "Иголка послушно скользнула из-под сундука прямо в ладонь Агафьи! Бабушка расцеловала тебя в обе щеки.", bonus_g, 0.4)
			if pull >= 1 or kinetic >= 1:
				return _res("partial", "Нашлась вместе с пылью", "Вместе с иголкой вытянулся целый клубок старых пуговиц, но главное — пропажа дома!", base_g, 0.1)
			return _res("bad", "Иголка осталась там", "Сундук не сдвинулся, а иголка так и осталась лежать в темноте.", 5, -0.5)

		"agafya_ch4":
			if destructive or loud or blinding or heat >= 1:
				return _res("bad", "Внуки перепугались!", "Вместо сказки под потолком громыхнула яркая вспышка — теперь внуков не уложить до полуночи!", 0, -0.5)
			if (illusion >= 1 and (gentle or silent or moon or wide or periodic)) or (light >= 1 and moon and not blinding):
				return _res("great", "Сказка под потолком!", "По потолку поплыли тихие серебристые кораблики и звёзды — внуки уснули с улыбками за пять минут!", bonus_g, 0.4)
			if illusion >= 1 or light >= 1:
				return _res("partial", "Симпатичный огонёк", "Сказка вышла скромной, но внуки всё равно смотрели во все глаза.", base_g, 0.1)
			return _res("bad", "Пустой потолок", "Над кроватями ничего не появилось — пришлось Агафье рассказывать сказку про репку.", 5, -0.5)

		# ---------- МАРТА ----------
		"marta_ch1":
			if water >= 1 or cold >= 1:
				return _res("bad", "Дрова промокли насквозь!", "Вместо жара в печку ударил холод и сырость — последние угли потухли! Марта в ужасе всплеснула руками.", 0, -0.5)
			if destructive or kinetic >= 2:
				return _res("bad", "Мука до потолка!", "Печку тряхнуло так, что всё тесто улетело на потолок, а Марта покрылась сажей и мукой!", 0, -0.5)
			if heat >= 1 and (focused or silent or precise or gentle or thermal or wind >= 1 or not smoky):
				return _res("great", "Аромат свежих булочек!", "Сырые поленья мигом разгорелись ровным жаром! Утром вся улица сбежалась на запах тёплых плюшек Марты.", bonus_g, 0.4)
			if heat >= 1 or (wind >= 1 and thermal):
				return _res("partial", "С дымком, но горит", "Дрова занялись, хотя кухня немного наполнилась дымом. Зато хлеб спёкся вовремя!", base_g, 0.1)
			return _res("bad", "Печка холодная", "Дрова даже не нагрелись — Марта осталась без утренней выпечки.", 5, -0.5)

		"marta_ch2":
			if destructive or smoky or heat >= 2:
				return _res("bad", "Запахло гарью!", "Над пекарней повалил дым — прохожие решили, что пироги сгорели, и обошли лавку стороной!", 0, -0.5)
			if aroma >= 1 and (wide or wind >= 1 or periodic or repeating or gentle):
				return _res("great", "Очередь до угла!", "Нежный аромат ванили и корицы разнёсся по всему кварталу — к полудню у Марты раскупили всё до крошки!", bonus_g, 0.4)
			if aroma >= 1 or wind >= 1:
				return _res("partial", "Пахнет приятно", "Вкусный запах чувствуется у самой двери, но до соседней улицы не долетает.", base_g, 0.1)
			return _res("bad", "Никакого аромата", "Прохожие шли мимо, даже не поворачивая головы к прилавку.", 5, -0.5)

		"marta_ch3":
			if heat >= 1 or destructive:
				return _res("bad", "Крем превратился в суп!", "От жара сливочный крем мгновенно потёк по столу — свадебный торт пришлось начинать заново!", 0, -0.5)
			if cold >= 1 and (gentle or periodic or repeating or focused or precise):
				return _res("great", "Идеальный крем!", "В шкафчике воцарилась ровная прохлада — крем держал форму как шёлковый, а торт вышел на загляденье!", bonus_g, 0.4)
			if cold >= 1 or wind >= 1:
				return _res("partial", "Почти как надо", "Крем остыл, хотя по краям слегка схватился хрусткой корочкой.", base_g, 0.1)
			return _res("bad", "Жара в пекарне", "Шкафчик остался тёплым, и розочки из крема грустно сползли набок.", 5, -0.5)

		"marta_ch4":
			if destructive or water >= 1 or heat >= 1:
				return _res("bad", "Тесто на стенах!", "Вода превратила муку в липкую кашу, а жар поджарил пол! Уборки прибавилось втрое!", 0, -0.5)
			if (wind >= 1 or pull >= 1) and (wide or gentle or silent or focused):
				return _res("great", "Чистота за минуту!", "Вся мучная пыль послушно собралась в аккуратный совок — Марта даже присела от удивления!", bonus_g, 0.4)
			if wind >= 1 or pull >= 1:
				return _res("partial", "Облако муки", "Пыль сдуло с прилавка, правда часть осела на люстре.", base_g, 0.1)
			return _res("bad", "Веник надёжнее", "Мука так и осталась лежать белым ковром по всей кухне.", 5, -0.5)

		# ---------- ТИМОФЕЙ ----------
		"timofey_ch1":
			if destructive or heat >= 2 or cold >= 2:
				return _res("bad", "Прощай, вишня!", "Вороны улетели, но вместе с ними пострадала половина вишнёвого дерева! Тимофей чуть не заплакал.", 0, -0.5)
			var scare: bool = sound >= 1 or kinetic >= 1 or light >= 1 or wind >= 1 or water >= 1 or illusion >= 1
			if auto_timing and scare and (not silent or illusion >= 1 or wind >= 1 or water >= 1):
				return _res("great", "Вороны в панике!", "Тимофей спокойно ушёл в дом, а в ветвях вовремя сработала хитрая ловушка! Наглые вороны унеслись за тридевять земель.", bonus_g, 0.4)
			if scare:
				return _res("partial", "Сработало слишком рано", "Свиток сработал прямо в руках у Тимофея, пока он стоял под деревом! Зато часть ворон перепугалась.", base_g, 0.1)
			return _res("bad", "Воронам хоть бы что", "Птицы даже не моргнули и спокойно доели самую спелую вишню.", 5, -0.5)

		"timofey_ch2":
			if destructive or heat >= 1 or cold >= 2:
				return _res("bad", "Грядки пострадали!", "Вместо полива по клумбам ударил жар или мороз — листья пожухли на глазах!", 0, -0.5)
			if (water >= 1 or bloom >= 1) and (periodic or repeating or wide or gentle or delayed or (water >= 1 and bloom >= 1)):
				return _res("great", "Сад ожил!", "Над грядками прошёл ровный, ласковый дождик и ростки потянулись к солнцу — к вечеру зелень поднялась стеной!", bonus_g, 0.4)
			if water >= 1 or bloom >= 1:
				return _res("partial", "Лужа на одной грядке", "Вода полила только один угол, но всё же спасла самую дорогую клубнику.", base_g, 0.1)
			return _res("bad", "Земля сухая", "Ни капли влаги не упало — Тимофей вздохнул и снова взялся за лейку.", 5, -0.5)

		"timofey_ch3":
			if destructive or smoky or cold >= 1:
				return _res("bad", "Рассада погибла!", "Дым или холод погубили нежные ростки в теплице! Тимофей в отчаянии.", 0, -0.5)
			if (heat >= 1 or bloom >= 1 or shield >= 1) and (gentle or wide or thermal or periodic or repeating or stabilized):
				return _res("great", "Тёплая теплица!", "Под стеклом всю ночь держалось мягкое, ровное тепло — рассада не только выжила, но и пошла в рост!", bonus_g, 0.4)
			if heat >= 1 or bloom >= 1 or shield >= 1:
				return _res("partial", "Слегка подпекло край", "Большая часть рассады спасена, хотя ближние листья слегка подвяли.", base_g, 0.1)
			return _res("bad", "Иней на стёклах", "Ночью ударил мороз, а в теплице так и не потеплело.", 5, -0.5)

		"timofey_ch4":
			if destructive or blinding or heat >= 1:
				return _res("bad", "Слишком ярко!", "Ослепляющая вспышка заставила ночные лилии свернуть лепестки раньше времени!", 0, -0.5)
			if (light >= 1 or bloom >= 1) and (moon or gentle or wide or motion) and not blinding:
				return _res("great", "Волшебная аллея!", "Дорожка озарилась серебристым лунным сиянием, а белые лилии засветились как звёзды — соседи ахнули!", bonus_g, 0.4)
			if light >= 1 or illusion >= 1 or bloom >= 1:
				return _res("partial", "Скромная подсветка", "Дорожку было видно, хотя свет оказался чуть резковат для нежных цветов.", base_g, 0.1)
			return _res("bad", "Темнота в саду", "Гости так и не разглядели лилий в темноте.", 5, -0.5)

		# ---------- ВАСИЛИСА ----------
		"vasilisa_ch1":
			if destructive or loud or smoky or water >= 1:
				return _res("bad", "Лепестки испорчены!", "От дыма, влаги или резкого хлопка редкая лунная трава мгновенно потеряла силу. Василиса в отчаянии!", 0, -0.5)
			var del: bool = silent or gentle or precise or moon or stabilized
			if (heat >= 1 and del and (focused or precise or gentle or thermal or heat == 1)) or (wind >= 1 and del and (thermal or aroma >= 1 or heat >= 1)):
				return _res("great", "Идеальная сушка!", "Ни дыминки, ни шороха — лунные лепестки высохли ровно и сохранили всё серебристое сияние! Василиса в восторге.", bonus_g, 0.4)
			if heat >= 1 or (wind >= 1 and del):
				return _res("partial", "Почти бережно", "Большая часть травы уцелела и просохла, хотя крайние листики чуть подсохли сильнее нужного.", base_g, 0.1)
			return _res("bad", "Трава осталась сырой", "Свиток совсем не просушил пучок лунной травы — к утру она завяла.", 5, -0.5)

		"vasilisa_ch2":
			if destructive or heat >= 1:
				return _res("bad", "Реторта лопнула!", "От жара или грубого удара стеклянная колба треснула, и сонный эликсир вытек на стол!", 0, -0.5)
			if cold >= 1 and (gentle or precise or focused or moon or stabilized):
				return _res("great", "Кристальный эликсир!", "Отвар остыл ровно до нужной прохлады, засветился мягким голубым светом и сохранил все целебные свойства!", bonus_g, 0.4)
			if cold >= 1 or wind >= 1:
				return _res("partial", "Немного мутновато", "Эликсир остыл, хотя сверху успела появиться тонкая корочка льда.", base_g, 0.1)
			return _res("bad", "Зелье переварилось", "Колба оставалась горячей слишком долго — отвар потерял силу.", 5, -0.5)

		"vasilisa_ch3":
			if destructive or heat >= 1 or electric >= 2:
				return _res("bad", "Бедный зверёк!", "Свиток сработал слишком грубо — напугал полквартала и чуть не спалил сушёные травы!", 0, -0.5)
			if (motion or touch or shield >= 1) and (illusion >= 1 or wind >= 1 or water >= 1 or shield >= 1) and not loud:
				return _res("great", "Вежливое выдворение!", "Едва куница сунула нос в сушильню, её мягко обдал ветерок и защитный барьер — зверёк стремглав унёсся в лес!", bonus_g, 0.4)
			if illusion >= 1 or wind >= 1 or water >= 1 or sound >= 1 or shield >= 1:
				return _res("partial", "Куница ушла не сразу", "Зверёк испугался, но успел утащить один пучок мяты.", base_g, 0.1)
			return _res("bad", "Мята пропала", "Утром Василиса нашла лишь пустые завязки и довольные следы лапок.", 5, -0.5)

		"vasilisa_ch4":
			if destructive or smoky or loud:
				return _res("bad", "Дым на приёме!", "Гости бургомистра закашлялись от едкого дыма! Василиса краснела весь вечер.", 0, -0.5)
			if aroma >= 1 and (wide or periodic or repeating or gentle or thermal or moon):
				return _res("great", "Благовония для знати!", "Тонкий шлейф горных трав и луноцвета мягко витал по залу до полуночи — бургомистр попросил ещё три набора!", bonus_g, 0.4)
			if aroma >= 1:
				return _res("partial", "Нежный, но недолгий", "Аромат понравился гостям, хотя выветрился чуть быстрее, чем хотелось.", base_g, 0.1)
			return _res("bad", "Без запаха", "Курильницы остались пустыми — никакого благоухания не появилось.", 5, -0.5)

		# ---------- ПРОХОР (МАЯЧНИК) ----------
		"prokhor_ch1":
			if destructive:
				return _res("bad", "Фонарь разлетелся!", "Слишком грубый импульс разбил остатки стекла на вершине маяка!", 0, -0.5)
			if light >= 1 and (focused or reflected or power >= 2 or storm):
				return _res("great", "Путеводный луч!", "Мощный золотой луч пробил штормовую мглу на мили в море — корабли дружно ответили гудками благодарности!", bonus_g, 0.4)
			if light >= 1:
				return _res("partial", "Тускловатый маяк", "Огонёк зажёгся и помог рыбацким лодкам у берега, но до дальних скал свет не добил.", base_g, 0.1)
			return _res("bad", "Тьма над скалами", "На башне так и не зажёгся свет — Прохору пришлось жечь просмолённые факелы.", 5, -0.5)

		"prokhor_ch2":
			if destructive or water >= 1 or cold >= 1 or smoky:
				return _res("bad", "Сырость и копоть!", "В башне стало ещё холоднее или повалил едкий дым — Прохор закашлялся и открыл все ставни.", 0, -0.5)
			if heat >= 1 and (thermal or focused or gentle or precise or silent):
				return _res("great", "Сухо и тепло!", "Штормовой плащ высох за полчаса, а в сторожке разлилось такое уютное тепло, что Прохор впервые за неделю выспался.", bonus_g, 0.4)
			if heat >= 1:
				return _res("partial", "Тепло, но с дымком", "Плащ просох, хотя слегка пропах дымом от печки.", base_g, 0.1)
			return _res("bad", "Ветер гуляет по башне", "В сторожке по-прежнему гулял ледяной сквозняк.", 5, -0.5)

		"prokhor_ch3":
			if destructive or silent:
				return _res("bad", "Маяк молчит!", "Никакого гудка в тумане не раздалось — шкиперы ругались на чём свет стоит!", 0, -0.5)
			if sound >= 1 and (periodic or repeating or power >= 2 or reflected):
				return _res("great", "Голос старого маяка!", "Глубокий ритмичный гудок разнёсся над всей бухтой — ни один корабль не сбился с курса в густой мгле!", bonus_g, 0.4)
			if sound >= 1:
				return _res("partial", "Одиночный звон", "Сигнал прозвучал громко, но Прохору пришлось запускать его снова и снова вручную.", base_g, 0.1)
			return _res("bad", "Тишина в тумане", "Туман поглотил бухту без единого звука.", 5, -0.5)

		"prokhor_ch4":
			if water >= 1 or heat >= 2 or destructive:
				return _res("bad", "Короткое замыкание!", "Искры и влага вывели медные катушки из строя — Прохору пришлось чинить контакты до утра!", 0, -0.5)
			if electric >= 1 and (focused or precise or storm or power >= 2):
				return _res("great", "Заряд на весь сезон!", "Медный накопитель ровно загудел и наполнился чистой энергией бури — маяк будет светить всю осень!", bonus_g, 0.4)
			if electric >= 1:
				return _res("partial", "Половина заряда", "Искры хватило на пару ночей, но для настоящей бури маловато.", base_g, 0.1)
			return _res("bad", "Стрелка на нуле", "Накопитель даже не щёлкнул — электричества в свитке не было.", 5, -0.5)

		# ---------- ЛУКА (БАРД) ----------
		"luka_ch1":
			if destructive or silent:
				return _res("bad", "Беззвучный концерт!", "Лука открывал рот, но вместо песни слышался лишь шёпот — публика разошлась по домам!", 0, -0.5)
			if sound >= 1 and (voice or reflected or power >= 2 or wide):
				return _res("great", "Овации на всю площадь!", "Голос Луки зазвучал чисто и раскатисто — на балладу сбежалась вся площадь, и шляпа доверху наполнилась монетами!", bonus_g, 0.4)
			if sound >= 1:
				return _res("partial", "Слышно в первых рядах", "Звук усилился, хотя до конца площади долетали не все куплеты.", base_g, 0.1)
			return _res("bad", "Севший голос", "Свиток не усилил пение — Луке пришлось играть лишь на лютне.", 5, -0.5)

		"luka_ch2":
			if destructive or heat >= 2:
				return _res("bad", "Дракон подпалил занавес!", "Вместо сказочного миража вспыхнул настоящий жар — зрители кинулись тушить занавес!", 0, -0.5)
			if (illusion >= 1 or light >= 1) and (voice or periodic or repeating or wide or reflected):
				return _res("great", "Звёздный дракон в небе!", "Под перебор лютни над сценой взмыл сияющий мираж дракона — зрители ахнули и требовали на бис трижды!", bonus_g, 0.4)
			if illusion >= 1 or light >= 1:
				return _res("partial", "Небольшая искорка", "Картинка мелькнула разок, но публика всё равно захлопала.", base_g, 0.1)
			return _res("bad", "Пустая сцена", "Ни миражей, ни огней — зрителям пришлось лишь представлять дракона.", 5, -0.5)

		"luka_ch3":
			if destructive or smoky or loud or heat >= 1:
				return _res("bad", "Испорченный вечер!", "Вместо свежести в зале поднялся шум или дым — дамы поспешили к выходу!", 0, -0.5)
			if (aroma >= 1 or wind >= 1) and (gentle or wide or silent):
				return _res("great", "Благоуханный сонет!", "Зал наполнился свежим ветерком с нотками цветущей липы — слушательницы засыпали Луку лентами и монетами!", bonus_g, 0.4)
			if aroma >= 1 or wind >= 1:
				return _res("partial", "Стало полегче дышать", "Духота немного отступила, хотя ветерок растрепал Луке перо на берете.", base_g, 0.1)
			return _res("bad", "Всё ещё душно", "В трактире по-прежнему висел густой запах жареного лука.", 5, -0.5)

		"luka_ch4":
			if destructive or loud:
				return _res("bad", "Сцена затрещала!", "Доски подскочили с таким грохотом, что хозяин выбежал с метлой!", 0, -0.5)
			if pull >= 1 and (focused or precise or gentle or silent):
				return _res("great", "Серебро вернулось!", "Фибула тихо звякнула и выскочила из щели прямо в руку Луки — бард сочинил о тебе весёлый куплет!", bonus_g, 0.4)
			if pull >= 1 or kinetic >= 1:
				return _res("partial", "С гвоздями в придачу", "Фибула нашлась, правда вместе с тремя ржавыми гвоздями.", base_g, 0.1)
			return _res("bad", "Глубокая щель", "Украшение так и осталось лежать под половицами.", 5, -0.5)

		# ---------- ФОМА (УЧЕНИК АЛХИМИКА) ----------
		"foma_ch1":
			if heat >= 1 or destructive:
				return _res("bad", "БУМ в лаборатории!", "Котёл выплеснул зелёную пену до самого потолка! Магистр заставил Фому отмывать стены неделю.", 0, -0.5)
			if cold >= 1 and (focused or precise or gentle):
				return _res("great", "Лаборатория спасена!", "Кипение стихло за секунду, а ртутная настойка вышла идеально прозрачной — магистр даже похвалил Фому!", bonus_g, 0.4)
			if cold >= 1 or wind >= 1:
				return _res("partial", "Успел в последний миг", "Котёл остыл, хотя пар чуть не сдул очки с носа Фомы.", base_g, 0.1)
			return _res("bad", "Пена через край", "Охлаждения не хватило — зелье убежало на пол.", 5, -0.5)

		"foma_ch2":
			if destructive or wind >= 1 or water >= 1:
				return _res("bad", "Шафран разлетелся!", "Ветер или вода разметали дорогую пряность по всей комнате! Фома схватился за голову.", 0, -0.5)
			if pull >= 1 and (focused or precise or gentle):
				return _res("great", "Ни соринки железа!", "Все опилки до единой притянулись в чистую кучку, не тронув ни одного золотистого лепестка шафрана!", bonus_g, 0.4)
			if pull >= 1:
				return _res("partial", "Почти чисто", "Почти весь металл собран, но пару крошек Фоме пришлось добирать пинцетом.", base_g, 0.1)
			return _res("bad", "Всё перемешалось", "Опилки так и остались лежать в банке с шафраном.", 5, -0.5)

		"foma_ch3":
			if destructive or water >= 1 or heat >= 2:
				return _res("bad", "Сфера вдребезги!", "Стеклянный шар треснул от перегрузки прямо на глазах экзаменаторов!", 0, -0.5)
			if electric >= 1 and (focused or precise or gentle or silent):
				return _res("great", "Экзамен сдан с отличием!", "Внутри сферы заплясала изящная сиреневая дуга — магистр снял шляпу и вручил Фоме диплом подмастерья!", bonus_g, 0.4)
			if electric >= 1:
				return _res("partial", "Слишком трескуче", "Искра проскочила и зачёт поставили, но у всех в комнате встали дыбом волосы.", base_g, 0.1)
			return _res("bad", "Пустая сфера", "Внутри стекла не промелькнуло ни единой искорки.", 5, -0.5)

		# ---------- ГРИША (ПОЧТАЛЬОН) ----------
		"grisha_ch1":
			if water >= 1 or destructive or smoky:
				return _res("bad", "Депеша испорчена!", "Конверт намок или подгорел по краям — Грише пришлось переписывать адрес под дождём!", 0, -0.5)
			if heat >= 1 and (focused or precise or gentle or thermal):
				return _res("great", "Печать как с картинки!", "Сургуч расплавился ровной алой каплей прямо под дождём — депеша доставлена в ратушу минута в минуту!", bonus_g, 0.4)
			if heat >= 1:
				return _res("partial", "Чуть подкоптило край", "Печать схватилась, хотя уголок конверта слегка потемнел.", base_g, 0.1)
			return _res("bad", "Твёрдый сургуч", "Сургуч даже не размягчился — письма ушли незапечатанными.", 5, -0.5)

		"grisha_ch2":
			if destructive or heat >= 1:
				return _res("bad", "Переполох на окраине!", "Слишком опасный эффект перепугал и собак, и их хозяев — Гриша едва унёс ноги!", 0, -0.5)
			if (motion or delayed or touch) and (sound >= 1 or wind >= 1 or water >= 1 or illusion >= 1):
				return _res("great", "Дорога свободна!", "Едва псы бросились вдогонку, свиток мигом остудил их пыл — теперь Гриша разносит почту с песней!", bonus_g, 0.4)
			if sound >= 1 or wind >= 1 or water >= 1 or illusion >= 1:
				return _res("partial", "Еле успел развернуть", "Собак отпугнуло, но без задержки или датчика Грише пришлось вертеться на бегу.", base_g, 0.1)
			return _res("bad", "Снова порвана штанина", "Псы даже не сбавили шаг — Гриша добежал до почты на одной скорости с ветром.", 5, -0.5)

		"grisha_ch3":
			if water >= 1 or destructive or heat >= 2:
				return _res("bad", "Почта пропала!", "Вместо сушки на письма обрушилась влага или жар — чернила потекли рекой!", 0, -0.5)
			if (wind >= 1 and (thermal or heat >= 1 or gentle or focused)) or (heat >= 1 and gentle and not smoky):
				return _res("great", "Письма хрустят свежестью!", "Тёплый бережный ветерок высушил сумку за пару минут — ни одна буква не смазалась!", bonus_g, 0.4)
			if wind >= 1 or heat >= 1:
				return _res("partial", "Почти сухо", "Сумка подсохла, хотя ветер чуть не выдул пару открыток.", base_g, 0.1)
			return _res("bad", "Сырая сумка", "Письма так и остались влажными до самого вечера.", 5, -0.5)

		# ---------- ГЛАФИРА (ТАВЕРНА) ----------
		"glafira_ch1":
			if heat >= 1 or destructive:
				return _res("bad", "Эль скис!", "От жара пробки вылетели из бочек, и весь погреб залило тёплой пеной!", 0, -0.5)
			if cold >= 1 and (periodic or repeating or gentle or wide):
				return _res("great", "Лучший эль в городе!", "В погребе держалась идеальная свежесть всю неделю — гости «Сытого барсука» требовали добавки!", bonus_g, 0.4)
			if cold >= 1:
				return _res("partial", "Немного с ледком", "Эль остыл, хотя в первой кружке плавала льдинка.", base_g, 0.1)
			return _res("bad", "Тёплые бочки", "Прохлады не появилось — пришлось подавать гостям горячий сбитень.", 5, -0.5)

		"glafira_ch2":
			if destructive or smoky or heat >= 1:
				return _res("bad", "Дым коромыслом!", "В зале запахло гарью ещё сильнее — постояльцы потянулись к выходу!", 0, -0.5)
			if (wind >= 1 or aroma >= 1) and (wide or gentle or silent):
				return _res("great", "Снова пахнет уютом!", "Миг — и вместо гари по залу поплыл аппетитный аромат свежих трав! Гости ничего даже не заметили.", bonus_g, 0.4)
			if wind >= 1 or aroma >= 1:
				return _res("partial", "Почти выветрилось", "Запах ослаб, хотя скатерти на столах слегка взметнулись.", base_g, 0.1)
			return _res("bad", "Запах не ушёл", "Пришлось Глафире распахивать все окна настежь.", 5, -0.5)

		"glafira_ch3":
			if destructive or blinding or heat >= 1:
				return _res("bad", "Гости щурятся!", "Свет ударил по глазам как молния — праздник чуть не сорвался!", 0, -0.5)
			if light >= 1 and (wide or gentle or moon or periodic) and not blinding:
				return _res("great", "Праздник до рассвета!", "Под балками замерцал тёплый, уютный свет — таверна выглядела как сказочный терем, а выручка побила рекорд!", bonus_g, 0.4)
			if light >= 1 or illusion >= 1:
				return _res("partial", "Уютно, но скромно", "Света хватило на пару столов, остальные досветили свечами.", base_g, 0.1)
			return _res("bad", "Полумрак", "Под потолком так ничего и не засветилось.", 5, -0.5)

		"glafira_ch4":
			if destructive or heat >= 1:
				return _res("bad", "Погром в таверне!", "Стол разлетелся в щепки, а забияки лишь сильнее разозлились!", 0, -0.5)
			if voice and (water >= 1 or kinetic >= 1 or sound >= 1 or illusion >= 1):
				return _res("great", "Тишина по одному слову!", "Едва Глафира прикрикнула, на драчунов обрушился отрезвляющий сюрприз — оба мигом сели смирно и заплатили за кружки!", bonus_g, 0.4)
			if water >= 1 or kinetic >= 1 or sound >= 1 or illusion >= 1:
				return _res("partial", "Подействовало не сразу", "Забияки присмирели, но Глафире пришлось бежать к их столу самой.", base_g, 0.1)
			return _res("bad", "Спор продолжается", "Драчуны даже не заметили свитка — пришлось звать стражу.", 5, -0.5)

		# ---------- ЕВСТАФИЙ (ЗВЕЗДОЧЁТ) ----------
		"evstafiy_ch1":
			if destructive or blinding:
				return _res("bad", "Ослеплён перед кометой!", "Резкая вспышка сбила звездочёту ночное зрение — комету он так и не разглядел!", 0, -0.5)
			if (periodic or repeating or delayed) and (sound >= 1 or light >= 1) and not blinding:
				return _res("great", "Комета поймана!", "Мерный перезвон разбудил Евстафия ровно за пять минут до восхода кометы — он даже назвал новую звезду в твою честь!", bonus_g, 0.4)
			if sound >= 1 or light >= 1:
				return _res("partial", "Проснулся чуть раньше", "Сигнал сработал сразу, без цикла, но Евстафий всё же выпил кофе и дождался кометы.", base_g, 0.1)
			return _res("bad", "Проспал до утра", "Звездочёт сладко проспал над чертежами до самого рассвета.", 5, -0.5)

		"evstafiy_ch2":
			if destructive or smoky or loud or cold >= 1:
				return _res("bad", "Линза в копоти!", "Дым или резкий удар испортили хрустальное стекло — Евстафий схватился за бороду!", 0, -0.5)
			if heat >= 1 and (focused or precise or gentle or silent):
				return _res("great", "Кристальная ясность!", "Иней растаял без единой капли и трещинки — кольца далёких планет видны как на ладони!", bonus_g, 0.4)
			if heat >= 1:
				return _res("partial", "Слегка запотело", "Иней сошёл, но линзу пришлось дополнительно протереть шёлковым платком.", base_g, 0.1)
			return _res("bad", "Всё ещё во льду", "Хрусталь остался мутным — наблюдения перенесли на завтра.", 5, -0.5)

		"evstafiy_ch3":
			if destructive or blinding or heat >= 1:
				return _res("bad", "Слишком ослепительно!", "Под куполом вспыхнул резкий свет, и ученики ничего не смогли разглядеть!", 0, -0.5)
			if (illusion >= 1 or light >= 1) and (moon or reflected or wide or gentle):
				return _res("great", "Небо под куполом!", "Над головами учеников плавно закружились сияющие созвездия — весь класс сидел с открытыми ртами!", bonus_g, 0.4)
			if illusion >= 1 or light >= 1:
				return _res("partial", "Пара звёздочек", "Созвездия вышли скромными, но ученикам всё равно понравилось.", base_g, 0.1)
			return _res("bad", "Пустой купол", "Ни одной звёздочки не зажглось — пришлось показывать рисунки мелом.", 5, -0.5)

		# ---------- КУЗЬМА (КУЗНЕЦ) ----------
		"kuzma_ch1":
			if water >= 1 or cold >= 1:
				return _res("bad", "Горн погас!", "Вместо жара в угли ударила вода или стужа — кузницу заволокло паром!", 0, -0.5)
			if (wind >= 1 or heat >= 1) and (power >= 2 or focused or thermal or repeating or periodic):
				return _res("great", "Горн ревёт как дракон!", "Угли раскалились добела за полминуты — Кузьма успел отковать все подковы до заката!", bonus_g, 0.4)
			if wind >= 1 or heat >= 1:
				return _res("partial", "Жара хватило впритык", "Горн разгорелся, хотя Кузьме всё равно пришлось подмахивать старыми мехами.", base_g, 0.1)
			return _res("bad", "Холодные угли", "Горн так и не раздулся — заказ пришлось отложить.", 5, -0.5)

		"kuzma_ch2":
			if destructive or heat >= 1:
				return _res("bad", "Клинок перегрелся!", "Сталь осталась мягкой или треснула от удара — заготовку придётся переплавлять!", 0, -0.5)
			if (water >= 1 or cold >= 1) and (focused or precise or gentle or power >= 2):
				return _res("great", "Булатная закалка!", "Сталь зашипела ровной волной пара и зазвенела чистым звоном — лучший клинок в жизни Кузьмы!", bonus_g, 0.4)
			if water >= 1 or cold >= 1:
				return _res("partial", "Закалилось неровно", "Лезвие окрепло, хотя у рукояти металл остыл чуть быстрее нужного.", base_g, 0.1)
			return _res("bad", "Ни воды, ни холода", "Клинок остывал сам по себе и не набрал твёрдости.", 5, -0.5)

		"kuzma_ch3":
			if destructive:
				return _res("bad", "Полетели молотки!", "Слишком грубый импульс перевернул полку с инструментами!", 0, -0.5)
			if pull >= 1 and (wide or power >= 2 or gentle or focused):
				return _res("great", "Чистый пол за секунду!", "Все железные стружки с шелестом слетелись в ведро — Кузьма расхохотался и отсыпал золотых!", bonus_g, 0.4)
			if pull >= 1 or wind >= 1:
				return _res("partial", "Собрана половина", "Часть опилок собралась в кучку, но углы пришлось подметать веником.", base_g, 0.1)
			return _res("bad", "Стружки на месте", "Пол по-прежнему блестел острыми железками.", 5, -0.5)

		"kuzma_ch4":
			if destructive or water >= 1:
				return _res("bad", "Слишком бурный разряд!", "Молния шарахнула в стену, оставив чёрную подпалину на любимой наковальне!", 0, -0.5)
			if electric >= 1 and (focused or precise or power >= 2 or storm):
				return _res("great", "Меч выдержал бурю!", "Яркая синяя дуга пробежала точно по лезвию, не оставив ни щербинки — капитан стражи пришёл в восторг!", bonus_g, 0.4)
			if electric >= 1:
				return _res("partial", "Слабая искорка", "Меч проверили, но Кузьма ожидал более внушительного разряда.", base_g, 0.1)
			return _res("bad", "Ни одной искры", "Никакой молнии не появилось — пришлось проверять клинок по старинке.", 5, -0.5)

		# ---------- ЗОЯ (ПЛУТОВКА) ----------
		"zoya_ch1":
			if destructive:
				return _res("bad", "Слишком громкий провал!", "Вместо тонкой уловки прогремел взрыв — на шум сбежалась вся городская стража!", 0, -0.5)
			if (delayed or periodic or repeating) and (illusion >= 1 or sound >= 1 or light >= 1):
				return _res("great", "Чистая работа!", "Стражник обернулся на хитрую обманку точно через пять секунд, а Зои уже и след простыл!", bonus_g, 0.4)
			if illusion >= 1 or sound >= 1 or light >= 1:
				return _res("partial", "Без задержки рискованно", "Сработало прямо у ног Зои — еле успела шмыгнуть в тень!", base_g, 0.1)
			return _res("bad", "Стражник не моргнул", "Никто не отвлёкся — Зое пришлось отложить вылазку.", 5, -0.5)

		"zoya_ch2":
			if destructive or loud:
				return _res("bad", "Слишком шумно!", "Задвижка лязгнула на весь дом — в окнах зажглись свечи, и Зоя еле унесла ноги!", 0, -0.5)
			if (kinetic >= 1 or pull >= 1) and silent:
				return _res("great", "Тише мыши!", "Ржавая задвижка отодвинулась без единого скрипа — Зоя подмигнула и оставила щедрый мешочек монет!", bonus_g, 0.4)
			if (kinetic >= 1 or pull >= 1) and (gentle or precise):
				return _res("partial", "Лёгкий скрип", "Задвижка открылась, хотя тихий щелчок заставил Зою замереть на минуту.", base_g, 0.1)
			return _res("bad", "Засов не поддался", "Задвижка даже не шелохнулась.", 5, -0.5)

		"zoya_ch3":
			if destructive or heat >= 1:
				return _res("bad", "Плащ подпалило!", "Вместо красивой завесы полыхнул жар — Зоя едва успела сбить искру с капюшона!", 0, -0.5)
			if (touch or delayed or motion) and (illusion >= 1 or wind >= 1 or light >= 1):
				return _res("great", "Исчезла как тень!", "Лёгкий вихрь и серебристый мираж укрыли Зою на крыше — к утру она уже оставила тебе записку с золотом!", bonus_g, 0.4)
			if illusion >= 1 or wind >= 1 or light >= 1:
				return _res("partial", "Эффектно, но вручную", "Завеса вышла красивой, хотя срабатывала не по касанию.", base_g, 0.1)
			return _res("bad", "Никакой завесы", "Зое пришлось просто быстро бежать по черепице.", 5, -0.5)

		"zoya_ch4":
			if destructive or loud or heat >= 1:
				return _res("bad", "Слишком громко для сыщика!", "Оберег громыхнул на всю улицу — нарушитель сбежал ещё до того, как Зоя вышла из тени!", 0, -0.5)
			if (motion or touch) and (illusion >= 1 or light >= 1 or pull >= 1) and not loud and not blinding:
				return _res("great", "Лучший сыщик Тиховодья!", "Оберег тихо подал знак, едва нарушитель переступил порог — Зоя раскрыла дело без единого шума!", bonus_g, 0.4)
			if illusion >= 1 or light >= 1 or pull >= 1:
				return _res("partial", "Пригодилось в засаде", "Оберег помог, хотя без датчика движения Зое пришлось дежурить у окна самой.", base_g, 0.1)
			return _res("bad", "Пустой оберег", "Ни знака, ни сигнала — ночной след остыл до рассвета.", 5, -0.5)

		# ---------- НОВЫЕ 4-Е ГЛАВЫ (ФОМА, ГРИША, ЕВСТАФИЙ) ----------
		"foma_ch4":
			if destructive or smoky:
				return _res("bad", "Дым в новой лаборатории!", "От копоти и перегрузки на новых полках Фомы потемнели все склянки!", 0, -0.5)
			if (split_sig or precise) and (light >= 1 or cold >= 1 or water >= 1 or pull >= 1 or heat >= 1) and not destructive:
				return _res("great", "Образцовый двойной контур!", "Свиток заработал с ювелирной чистотой — Фома в восхищении повесил твою схему в рамочку над столом!", bonus_g, 0.4)
			if light >= 1 or cold >= 1 or water >= 1 or pull >= 1:
				return _res("partial", "Почти как по учебнику", "Схема вышла рабочей, хотя Фома мечтал о Разделении или Холодном расчёте.", base_g, 0.1)
			return _res("bad", "Лаборатория ждёт", "Свиток не подошёл для алхимического стенда.", 5, -0.5)

		"grisha_ch4":
			if destructive or heat >= 1 or blinding:
				return _res("bad", "Переполох на вечерней тропе!", "Вместо путевого огонька вспыхнул слепящий жар — лошади у переправы шарахнулись в сторону!", 0, -0.5)
			if light >= 1 and (motion or touch or moon or focused or gentle) and not blinding:
				return _res("great", "Экспресс-почта сияет!", "Огонёк мягко зажигался на каждом повороте тропы — Гриша доставил все письма раньше срока!", bonus_g, 0.4)
			if light >= 1:
				return _res("partial", "Светит, но простовато", "Фонарик выручил в пути, хотя Грише пришлось включать его вручную.", base_g, 0.1)
			return _res("bad", "Темно хоть глаз выколи", "Никакого света не появилось — пришлось Грише идти на ощупь.", 5, -0.5)

		"evstafiy_ch4":
			if destructive or smoky or blinding:
				return _res("bad", "Затмение испорчено!", "Копоть или слепящая вспышка сбили все расчёты Евстафия прямо в разгар затмения!", 0, -0.5)
			if (heat >= 1 and (thermal or gentle or silent or focused)) or (light >= 1 and (moon or gentle or silent or periodic)):
				return _res("great", "Затмение записано идеально!", "На башне было тепло и тихо, а лунное сияние не сбило ночного зрения — Евстафий посвятил тебе целую главу трактата!", bonus_g, 0.4)
			if heat >= 1 or light >= 1:
				return _res("partial", "Неплохо для ночи", "Записи удались, хотя звёздная башня осталась чуть прохладной.", base_g, 0.1)
			return _res("bad", "Озябший звездочёт", "Ни тепла, ни света — Евстафий продрог и ушёл пить чай.", 5, -0.5)

		# ---------- ГЕРАСИМ (ЧАСОВЩИК) ----------
		"gerasim_ch1":
			if destructive or smoky or water >= 1:
				return _res("bad", "Шестерёнки разлетелись!", "От резкого удара или дыма главная пружина соскочила с оси — Герасим схватился за монокль!", 0, -0.5)
			if (kinetic >= 1 or heat >= 1) and (precise or focused or gentle or silent):
				return _res("great", "Тик-так, секунда в секунду!", "Застывшая пружина мягко ожила, и башенные часы снова пошли с идеальной точностью! Герасим в восторге!", bonus_g, 0.4)
			if kinetic >= 1 or heat >= 1 or pull >= 1:
				return _res("partial", "Часы спешат на минутку", "Механизм тронулся с места, хотя Герасиму пришлось ещё немного подкрутить маятник.", base_g, 0.1)
			return _res("bad", "Стрелки замерли", "Пружина даже не шелохнулась — ратуша осталась без боя часов.", 5, -0.5)

		"gerasim_ch2":
			if destructive or heat >= 1:
				return _res("bad", "Колокол треснул!", "Слишком бурный импульс оглушил всю площадь — голуби разлетелись до самой реки!", 0, -0.5)
			if sound >= 1 and (periodic or repeating or gentle or reflected):
				return _res("great", "Музыкальный бой Тиховодья!", "Над площадью поплыл чистый, мелодичный перезвон — горожане останавливались послушать каждый час!", bonus_g, 0.4)
			if sound >= 1:
				return _res("partial", "Звонко, но без ритма", "Колокол прозвенел приятно, хотя повторять бой Герасиму пришлось вручную.", base_g, 0.1)
			return _res("bad", "Тишина на башне", "Ни единой ноты — башня так и простояла без голоса.", 5, -0.5)

		"gerasim_ch3":
			if destructive or wind >= 1 or water >= 1:
				return _res("bad", "Винтики разлетелись по углам!", "Ветер или вода разметали крошечные детали по всей мастерской — искать до утра!", 0, -0.5)
			if pull >= 1 and (focused or precise or gentle or silent):
				return _res("great", "Все двадцать винтиков на месте!", "Стальные винтики послушно выпрыгнули из опилок ровным рядком прямо на ладонь Герасима!", bonus_g, 0.4)
			if pull >= 1:
				return _res("partial", "Собрались с гвоздиками", "Винтики нашлись, правда вместе с ними прилипли ещё и очки часовщика.", base_g, 0.1)
			return _res("bad", "Опилки не отдали клад", "Винтики так и остались прятаться в стружке.", 5, -0.5)

		"gerasim_ch4":
			if destructive or water >= 1:
				return _res("bad", "Короткое замыкание!", "Разряд пережёг медные спирали хронометра — из корпуса пошёл синий дымок!", 0, -0.5)
			if electric >= 1 and (precise or focused or periodic or repeating or storm):
				return _res("great", "Вечный грозовой хронометр!", "Чистая электрическая искра зажгла золотые стрелки — Герасим клянётся, что эти часы прослужат сто лет!", bonus_g, 0.4)
			if electric >= 1:
				return _res("partial", "Тикает с перебоями", "Хронометр завёлся, но без точной настройки стрелка чуть подрагивала.", base_g, 0.1)
			return _res("bad", "Хронометр молчит", "Ни единой искры — вечный механизм остался спать.", 5, -0.5)

		# ---------- САВЕЛИЙ (ПАРОМЩИК) ----------
		"saveliy_ch1":
			if destructive or heat >= 2:
				return _res("bad", "Пожар на причале!", "Вместо ясного пути полыхнуло пламя — Савелий едва успел окатить доски речной водой!", 0, -0.5)
			if (light >= 1 or wind >= 1) and (focused or wide or power >= 2 or reflected):
				return _res("great", "Чистый путь через заводь!", "Луч света и свежий поток прорезали речной туман насквозь — переправа работала как часы!", bonus_g, 0.4)
			if light >= 1 or wind >= 1:
				return _res("partial", "Берег едва виден", "Туман немного рассеялся у самого носа парома, и Савелий благополучно причалил.", base_g, 0.1)
			return _res("bad", "Молочная стена", "Туман не сдвинулся ни на вершок — переправу пришлось закрыть.", 5, -0.5)

		"saveliy_ch2":
			if destructive or smoky or cold >= 1:
				return _res("bad", "Наледь стала ещё крепче!", "Сходни окутало дымом или новым льдом — Савелий чуть не съехал прямо в воду!", 0, -0.5)
			if heat >= 1 and (thermal or gentle or focused or precise or silent):
				return _res("great", "Сухие и тёплые сходни!", "Лёд растаял за минуту без дыминки — старики и дети перешли реку без единой царапины!", bonus_g, 0.4)
			if heat >= 1:
				return _res("partial", "Слегка подпалило доску", "Наледь сошла, хотя край трапа немного закоптился.", base_g, 0.1)
			return _res("bad", "Каток у причала", "Лёд остался на месте — пришлось Савелию сыпать песок.", 5, -0.5)

		"saveliy_ch3":
			if destructive or heat >= 1:
				return _res("bad", "Паром едва не перевернулся!", "Слишком резкий удар чуть не смыл бочки с палубы!", 0, -0.5)
			if (periodic or repeating) and (wind >= 1 or water >= 1 or (kinetic >= 1 and (gentle or silent or precise))):
				return _res("great", "Плывёт сам, как лебедь!", "Мерный попутный поток плавно повёл паром от берега к берегу — у Савелия впервые за год не болели руки!", bonus_g, 0.4)
			if wind >= 1 or water >= 1 or kinetic >= 1:
				return _res("partial", "Помогло на полпути", "Толчок подсобил отчалить, а дальше Савелий догрёб сам.", base_g, 0.1)
			return _res("bad", "Паром стоит на месте", "Вода и воздух остались неподвижны.", 5, -0.5)

		"saveliy_ch4":
			if destructive or blinding or heat >= 1:
				return _res("bad", "Слишком ярко для прогулки!", "Резкая вспышка ослепила пассажиров — романтический вечер пришлось прервать!", 0, -0.5)
			if (light >= 1 or illusion >= 1) and (moon or gentle or reflected or wide) and not blinding:
				return _res("great", "Сказка на тихой воде!", "Вокруг парома заплясали нежные лунные отражения — молодые влюблённые запомнят этот вечер на всю жизнь!", bonus_g, 0.4)
			if light >= 1 or illusion >= 1:
				return _res("partial", "Милый огонёк", "Огоньки вышли скромными, но вода всё равно красиво блестела.", base_g, 0.1)
			return _res("bad", "Тёмная заводь", "Борта парома остались в темноте — светили обычной керосинкой.", 5, -0.5)

		# ---------- СЕРАФИМА (КУКОЛЬНИЦА) ----------
		"serafima_ch1":
			if destructive or smoky or heat >= 2:
				return _res("bad", "Ширма в дыму!", "От жара и копоти занавес балагана чуть не вспыхнул — зрители разбежались!", 0, -0.5)
			if illusion >= 1 and (voice or periodic or reflected or wide or gentle):
				return _res("great", "Овации на всю площадь!", "По одному слову Серафимы над ширмой взмыл сияющий мираж дракона — площадь рукоплескала стоя!", bonus_g, 0.4)
			if illusion >= 1 or light >= 1:
				return _res("partial", "Симпатичный фокус", "Картинка понравилась детям, хотя оживлять её пришлось вручную.", base_g, 0.1)
			return _res("bad", "Пустая сцена", "Над ширмой ничего не появилось — пришлось Серафиме импровизировать.", 5, -0.5)

		"serafima_ch2":
			if destructive or heat >= 1 or blinding:
				return _res("bad", "Снег растаял не начавшись!", "Вместо зимней сказки ударил жар или ослепительная вспышка!", 0, -0.5)
			if (cold >= 1 or light >= 1) and (gentle or moon or wide or reflected) and not blinding:
				return _res("great", "Зимняя сказка под звёздами!", "Над сценой закружились нежные ледяные искорки в лунном свете — зрители ахнули от красоты!", bonus_g, 0.4)
			if cold >= 1 or light >= 1 or illusion >= 1:
				return _res("partial", "Чуть прохладно в первом ряду", "Сказка удалась, хотя зрители в первом ряду застегнули воротники.", base_g, 0.1)
			return _res("bad", "Ни снежинки", "Никакого зимнего волшебства не случилось.", 5, -0.5)

		"serafima_ch3":
			if destructive or smoky:
				return _res("bad", "Занавес в копоти!", "Вместо сказочного финала повалил дым — куклы закашлялись!", 0, -0.5)
			if (illusion >= 1 or light >= 1) and (aroma >= 1 or sound >= 1 or split_sig or reflected or wide):
				return _res("great", "Триумф балагана!", "Сцена засияла переливами света, дивным ароматом и волшебными образами — Серафима обняла тебя на радостях!", bonus_g, 0.4)
			if illusion >= 1 or light >= 1 or aroma >= 1:
				return _res("partial", "Хороший финал", "Зрители хлопали от души, хотя двойного чуда чуть не хватило.", base_g, 0.1)
			return _res("bad", "Финал не задался", "Спектакль пришлось заканчивать под обычный звон бубенцов.", 5, -0.5)

		"serafima_ch4":
			if destructive or heat >= 1:
				return _res("bad", "Бархат испорчен!", "Слишком грубый эффект помял или подпалил наряды любимых кукол!", 0, -0.5)
			if (wind >= 1 or water >= 1) and (gentle or silent or precise):
				return _res("great", "Костюмы как новенькие!", "Деликатный ветерок и тонкая роса бережно сняли всю дорожную пыль — куклы сияют!", bonus_g, 0.4)
			if wind >= 1 or water >= 1 or aroma >= 1:
				return _res("partial", "Почти чисто", "Пыль сошла, хотя ленточки на шляпах немного спутались.", base_g, 0.1)
			return _res("bad", "Пыль осталась", "Наряды так и остались в дорожной пыли.", 5, -0.5)

		# ---------- ПАХОМ (ПАСЕЧНИК) ----------
		"pakhom_ch1":
			if destructive or smoky or heat >= 1 or loud:
				return _res("bad", "Пчёлы в ярости!", "От дыма, жара или шума рой поднялся тучей — Пахом три квартала бежал без оглядки!", 0, -0.5)
			if aroma >= 1 and (gentle or wide or silent or periodic):
				return _res("great", "Ульи поют, как шёлковые!", "Тонкий аромат мелиссы и клевера мигом утихомирил пасеку — Пахом принёс тебе банку первого мёда!", bonus_g, 0.4)
			if aroma >= 1:
				return _res("partial", "Пчёлы поутихли", "Ближние ульи успокоились, но дальние ещё немного пожужжали.", base_g, 0.1)
			return _res("bad", "Рой гудит пуще прежнего", "Никакого аромата не появилось — пчёлы не унялись.", 5, -0.5)

		"pakhom_ch2":
			if destructive or heat >= 1:
				return _res("bad", "Переполох на пасеке!", "Опасная вспышка напугала не только медведя, но и все ульи разом!", 0, -0.5)
			if (motion or touch or delayed) and (sound >= 1 or light >= 1 or wind >= 1 or illusion >= 1):
				return _res("great", "Мишка ушёл в лес!", "Едва косолапый сунул нос к забору, сработал хитрый оберег — медведь фыркнул и утопал восвояси!", bonus_g, 0.4)
			if sound >= 1 or light >= 1 or wind >= 1 or illusion >= 1:
				return _res("partial", "Пришлось караулить", "Оберег сработал неплохо, но без датчика движения Пахому пришлось не спать.", base_g, 0.1)
			return _res("bad", "Медвежий пир", "К утру пропали две рамки лучшего липового мёда!", 5, -0.5)

		"pakhom_ch3":
			if destructive or smoky or cold >= 1:
				return _res("bad", "Мёд подгорел!", "От лишнего жара и дыма душистый мёд потерял весь свой вкус!", 0, -0.5)
			if heat >= 1 and (gentle or thermal or silent or precise):
				return _res("great", "Жидкий золотой янтарь!", "Бочонки мягко согрелись без дыминки — на ярмарке весь мёд Пахома раскупили за час!", bonus_g, 0.4)
			if heat >= 1:
				return _res("partial", "Почти растаял", "Мёд стал мягче, хотя на дне бочонка остался густой слой.", base_g, 0.1)
			return _res("bad", "Как камень", "Мёд остался твёрдым, хоть топором руби.", 5, -0.5)

		"pakhom_ch4":
			if destructive or heat >= 1:
				return _res("bad", "Соты потекли!", "От жара восковые рамки растаяли прямо на полках погреба!", 0, -0.5)
			if cold >= 1 and (gentle or periodic or repeating or moon or wide):
				return _res("great", "Идеальная свежесть сот!", "В погребе воцарилась ровная бережная прохлада — соты сохранились как с картинки!", bonus_g, 0.4)
			if cold >= 1 or wind >= 1:
				return _res("partial", "Чуть с инеем", "Соты уцелели, хотя крышки банок слегка подмёрзли.", base_g, 0.1)
			return _res("bad", "Жара в погребе", "Прохлады так и не появилось.", 5, -0.5)

		# ---------- ДУНЯША (УЧЕНИЦА ПИСАРЯ) ----------
		"dunyasha_ch1":
			if destructive or heat >= 1 or blinding:
				return _res("bad", "Пергамент в опасности!", "От жара или слепящего блеска буквы поплыли перед глазами — Дуняша едва спасла летопись!", 0, -0.5)
			if light >= 1 and (gentle or moon or focused or silent) and not blinding:
				return _res("great", "Ровный свет для летописи!", "Мягкое сияние осветило каждую строчку без единой капли воска — Дуняша закончила главу до рассвета!", bonus_g, 0.4)
			if light >= 1:
				return _res("partial", "Светит, но резковато", "Страницы видно хорошо, хотя глаза немного устали.", base_g, 0.1)
			return _res("bad", "Тёмный стол", "Никакого света не появилось — пришлось дописывать при огарке.", 5, -0.5)

		"dunyasha_ch2":
			if destructive or water >= 1 or smoky or heat >= 2:
				return _res("bad", "Клякса на всю страницу!", "От влаги или дыма свежие чернила растеклись по всей летописи!", 0, -0.5)
			if wind >= 1 and (gentle or thermal or focused or silent or precise):
				return _res("great", "Чернила высохли за миг!", "Ласковый ветерок мгновенно подсушил рукопись, не сдвинув ни одного листка!", bonus_g, 0.4)
			if wind >= 1 or (heat >= 1 and gentle):
				return _res("partial", "Листы чуть пошелестели", "Чернила высохли, хотя пару страниц пришлось ловить у края стола.", base_g, 0.1)
			return _res("bad", "Сырые чернила", "Страница осталась влажной — пришлось дуть самой.", 5, -0.5)

		"dunyasha_ch3":
			if destructive or water >= 1 or heat >= 1:
				return _res("bad", "Архив пострадал!", "Влага или жар — главный враг старинных книг! Старший писарь в ужасе!", 0, -0.5)
			if (aroma >= 1 or wind >= 1) and (wide or periodic or gentle or silent):
				return _res("great", "Свежий воздух в архиве!", "Затхлость исчезла, а между полок поплыл тонкий аромат лаванды — бургомистр впервые улыбнулся в архиве!", bonus_g, 0.4)
			if aroma >= 1 or wind >= 1:
				return _res("partial", "Стало получше", "У входа запахло приятно, хотя в дальнем углу ещё чуть пахло пылью.", base_g, 0.1)
			return _res("bad", "Всё ещё пыльно", "Воздух в подвале остался прежним.", 5, -0.5)

		"dunyasha_ch4":
			if destructive or loud or heat >= 1:
				return _res("bad", "Шкаф загремел!", "На шум прибежал старший писарь, и Дуняше достался строгий выговор!", 0, -0.5)
			if pull >= 1 and (focused or precise or silent or gentle):
				return _res("great", "Ключик снова в кармане!", "Бронзовый ключик бесшумно вылетел из-за шкафа прямо в ладошку Дуняши — она сияет от счастья!", bonus_g, 0.4)
			if pull >= 1:
				return _res("partial", "Нашёлся со скрепками", "Ключ вытянулся вместе с горстью старых перьев, но главное — печати спасены!", base_g, 0.1)
			return _res("bad", "Ключ за шкафом", "Из щели ничего не вылетело — придётся звать кузнеца.", 5, -0.5)

	return _res("partial", "Сделка состоялась", "Покупатель забрал свиток и поблагодарил за помощь.", base_g, 0.1)

static func _res(grade: String, title: String, story: String, gold_val: int, rep_val: float) -> Dictionary:
	return {
		"grade": grade,
		"title": title,
		"story": story,
		"gold": gold_val,
		"rep_delta": rep_val,
	}
