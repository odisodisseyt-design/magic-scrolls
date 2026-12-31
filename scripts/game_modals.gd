class_name GameModals
extends RefCounted

# Modular Russian-language UI screens and overlays for "Магия Свитков":
# - Full-screen animated Main Menu (cozy shop background, flickering candles, sleeping cat, dust motes)
# - Pause Menu (opened by gear icon or Android Back button)
# - Settings Panel (music/SFX sliders, haptics toggle, text speed toggle -> user://settings.cfg)
# - Book of Knowledge ("Книга знаний": runes, scroll presets, customer feedback)
# - End-of-Day Ledger ("Итоги дня": earnings, upkeep, net profit, reputation delta, town rumor)
# - Confirmation Dialog (new game overwrite / quit confirmation)


class MainMenuScreen extends Control:
	signal continue_requested()
	signal new_game_requested()
	signal knowledge_requested()
	signal settings_requested()
	signal quit_requested()

	var _continue_btn: Button
	var _cat: ShopCatAnimator
	var _atmo: ShopAtmosphere

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_build()

	func _build() -> void:
		# Full-screen cozy magic shop background
		var bg := TextureRect.new()
		if ResourceLoader.exists("res://assets/backgrounds/shop_interior_bg.png"):
			bg.texture = load("res://assets/backgrounds/shop_interior_bg.png")
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)

		# Living exterior window view + floating dust motes + hearth glow + steam
		_atmo = ShopAtmosphere.new()
		_atmo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_atmo.show_window_tint = true
		_atmo.set_time_of_day(ShopAtmosphere.TIME_EVENING, true)
		_atmo.set_weather(ShopAtmosphere.WEATHER_CLEAR, true)
		add_child(_atmo)

		# Subtle warm darkening vignette for legible buttons
		var tint := ColorRect.new()
		tint.color = Color(0.08, 0.04, 0.02, 0.30)
		tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tint)

		# Flickering wall sconce candlelights
		for sp in [Vector2(0.10, 0.36), Vector2(0.38, 0.40), Vector2(0.64, 0.40)]:
			var sc := CandleLight.new()
			sc.anchor_left = sp.x
			sc.anchor_right = sp.x
			sc.anchor_top = sp.y
			sc.anchor_bottom = sp.y
			sc.offset_left = -70
			sc.offset_right = 70
			sc.offset_top = -70
			sc.offset_bottom = 70
			sc.glow_radius = 68.0
			sc.glow_color = Color(1.0, 0.72, 0.26, 0.42)
			add_child(sc)

		# Cozy wooden counter strip at bottom with animated sleeping/waking orange tabby cat
		var counter := DiegeticPanels.WoodenCounterEdge.new()
		counter.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		counter.offset_top = -86
		counter.offset_bottom = 0
		add_child(counter)

		_cat = ShopCatAnimator.new()
		_cat.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		_cat.offset_left = -195
		_cat.offset_right = -25
		_cat.offset_top = -175
		_cat.offset_bottom = -35
		add_child(_cat)

		# Main centered menu column
		var safe_top: int = _get_safe_top_px()
		var safe_bottom: int = _get_safe_bottom_px()
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 36)
		margin.add_theme_constant_override("margin_right", 36)
		margin.add_theme_constant_override("margin_top", 54 + safe_top)
		margin.add_theme_constant_override("margin_bottom", 120 + safe_bottom)
		add_child(margin)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 20)
		margin.add_child(vb)

		# Carved wooden & gold pixel-art title banner at the top
		var banner_wrap := Control.new()
		banner_wrap.custom_minimum_size = Vector2(0, 148)
		banner_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(banner_wrap)

		var signboard := DiegeticPanels.CarvedSignboard.new()
		signboard.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		banner_wrap.add_child(signboard)

		var b_vb := VBoxContainer.new()
		b_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		b_vb.add_theme_constant_override("separation", 6)
		banner_wrap.add_child(b_vb)

		var title_hb := HBoxContainer.new()
		title_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		title_hb.add_theme_constant_override("separation", 12)
		b_vb.add_child(title_hb)

		var scroll_ico := TextureRect.new()
		scroll_ico.texture = UITheme.get_sheet_cell("res://assets/sprites/icons_hud_4x1.png", 4, 3)
		scroll_ico.custom_minimum_size = Vector2(56, 56)
		scroll_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		scroll_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		scroll_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		title_hb.add_child(scroll_ico)

		var title := Label.new()
		title.text = "МАГИЯ СВИТКОВ"
		title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		title.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(title, 42)
		title.add_theme_color_override("font_color", UITheme.COL_GOLD)
		title.add_theme_constant_override("outline_size", 5)
		title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
		title_hb.add_child(title)

		var sub := Label.new()
		sub.text = "Уютная лавка рунного мастера"
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sub.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(sub, 21)
		sub.add_theme_color_override("font_color", UITheme.COL_PARCHMENT)
		sub.add_theme_constant_override("outline_size", 3)
		sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		b_vb.add_child(sub)

		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(0, 14)
		vb.add_child(spacer)

		# Large touch-friendly carved wooden buttons
		var btn_box := VBoxContainer.new()
		btn_box.alignment = BoxContainer.ALIGNMENT_CENTER
		btn_box.add_theme_constant_override("separation", 14)
		btn_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		vb.add_child(btn_box)

		_continue_btn = _make_menu_btn("Продолжить", Color("#5c3d18"), UITheme.COL_GOLD, Color("#fff7dc"))
		_continue_btn.pressed.connect(func() -> void: continue_requested.emit())
		btn_box.add_child(_continue_btn)

		var new_btn := _make_menu_btn("Новая игра", Color("#4a2b18"), UITheme.COL_BORDER_GOLD, UITheme.COL_TEXT_LIGHT)
		new_btn.pressed.connect(func() -> void: new_game_requested.emit())
		btn_box.add_child(new_btn)

		var book_btn := _make_menu_btn("Книга знаний", Color("#243942"), UITheme.COL_CYAN, Color("#e4ffff"))
		book_btn.pressed.connect(func() -> void: knowledge_requested.emit())
		btn_box.add_child(book_btn)

		var set_btn := _make_menu_btn("Настройки", Color("#3a2418"), UITheme.COL_BORDER_GOLD, UITheme.COL_TEXT_LIGHT)
		set_btn.pressed.connect(func() -> void: settings_requested.emit())
		btn_box.add_child(set_btn)

		var quit_btn := _make_menu_btn("Выйти из игры", Color("#471b19"), Color("#b84b44"), Color("#ffdcd8"))
		quit_btn.pressed.connect(func() -> void: quit_requested.emit())
		btn_box.add_child(quit_btn)

		refresh_save_state()

	func _make_menu_btn(text_ru: String, bg: Color, border: Color, fg: Color) -> Button:
		var b := Button.new()
		b.text = text_ru
		b.custom_minimum_size = Vector2(360, 72)
		b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(b, bg, border, 25, fg)
		return b

	func refresh_save_state() -> void:
		if _continue_btn != null:
			_continue_btn.disabled = not SaveManager.has_save()

	func _get_safe_top_px() -> int:
		var safe := DisplayServer.get_display_safe_area()
		var win_sz := DisplayServer.window_get_size()
		if win_sz.y > 0 and safe.position.y > 0:
			return int(clampf(float(safe.position.y) * (1280.0 / float(win_sz.y)), 0.0, 96.0))
		return 0

	func _get_safe_bottom_px() -> int:
		var safe := DisplayServer.get_display_safe_area()
		var win_sz := DisplayServer.window_get_size()
		var bottom_inset: int = win_sz.y - safe.end.y
		if win_sz.y > 0 and bottom_inset > 0:
			return int(clampf(float(bottom_inset) * (1280.0 / float(win_sz.y)), 0.0, 84.0))
		return 0


class PauseModal extends ColorRect:
	signal resume_requested()
	signal knowledge_requested()
	signal settings_requested()
	signal save_and_menu_requested()

	func _ready() -> void:
		color = Color(0.05, 0.03, 0.02, 0.84)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(center)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(480, 0)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#2a1912"), UITheme.COL_BORDER_GOLD, 4, 14, 28, 26))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 14)
		card.add_child(vb)

		var hdr := Label.new()
		hdr.text = "Пауза"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hdr.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(hdr, 34)
		hdr.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(hdr)

		var b_res := _btn("Продолжить", Color("#5c3d18"), UITheme.COL_GOLD)
		b_res.pressed.connect(func() -> void: resume_requested.emit())
		vb.add_child(b_res)

		var b_book := _btn("Книга знаний", Color("#243942"), UITheme.COL_CYAN)
		b_book.pressed.connect(func() -> void: knowledge_requested.emit())
		vb.add_child(b_book)

		var b_set := _btn("Настройки", Color("#3d2518"), UITheme.COL_BORDER_GOLD)
		b_set.pressed.connect(func() -> void: settings_requested.emit())
		vb.add_child(b_set)

		var b_menu := _btn("Сохранить и в меню", Color("#4a1c19"), Color("#c7544a"))
		b_menu.pressed.connect(func() -> void: save_and_menu_requested.emit())
		vb.add_child(b_menu)

	func _btn(t: String, bg: Color, br: Color) -> Button:
		var b := Button.new()
		b.text = t
		b.custom_minimum_size = Vector2(360, 64)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(b, bg, br, 22, UITheme.COL_TEXT_LIGHT)
		return b


class SettingsModal extends ColorRect:
	signal closed()
	signal volumes_changed(music_v: float, sfx_v: float)
	signal check_updates_requested()
	signal install_update_requested()
	signal feedback_requested()

	var _pending_version: String = ""
	var _busy: bool = false
	var _busy_text: String = "Проверка..."
	var _music_slider: HSlider
	var _sfx_slider: HSlider
	var _font_btn: Button
	var _haptic_btn: Button
	var _speed_btn: Button
	var _silent_update_btn: Button
	var _channel_btn: Button
	var _check_update_btn: Button
	var _update_status: Label

	func _ready() -> void:
		color = Color(0.05, 0.03, 0.02, 0.86)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 20)
		margin.add_theme_constant_override("margin_right", 20)
		margin.add_theme_constant_override("margin_top", 20)
		margin.add_theme_constant_override("margin_bottom", 20)
		add_child(margin)

		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		margin.add_child(scroll)

		var center := CenterContainer.new()
		center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.add_child(center)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(600, 0)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#2a1912"), UITheme.COL_BORDER_GOLD, 4, 14, 24, 20))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 12)
		card.add_child(vb)

		var hdr := Label.new()
		hdr.text = "Настройки"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hdr.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(hdr, 32)
		hdr.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(hdr)

		# Music slider
		vb.add_child(_lbl("Громкость музыки"))
		_music_slider = HSlider.new()
		_music_slider.min_value = 0.0
		_music_slider.max_value = 1.0
		_music_slider.step = 0.05
		_music_slider.custom_minimum_size = Vector2(0, 36)
		_music_slider.value_changed.connect(func(v: float) -> void:
			SaveManager.music_volume = v
			volumes_changed.emit(v, SaveManager.sfx_volume)
		)
		vb.add_child(_music_slider)

		# SFX slider
		vb.add_child(_lbl("Громкость эффектов"))
		_sfx_slider = HSlider.new()
		_sfx_slider.min_value = 0.0
		_sfx_slider.max_value = 1.0
		_sfx_slider.step = 0.05
		_sfx_slider.custom_minimum_size = Vector2(0, 36)
		_sfx_slider.value_changed.connect(func(v: float) -> void:
			SaveManager.sfx_volume = v
			volumes_changed.emit(SaveManager.music_volume, v)
		)
		vb.add_child(_sfx_slider)

		# Font size selector (applies live)
		_font_btn = Button.new()
		_font_btn.custom_minimum_size = Vector2(0, 58)
		_font_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_font_btn.pressed.connect(func() -> void:
			SaveManager.font_size_index = (SaveManager.font_size_index + 1) % UITheme.FONT_SCALES.size()
			UITheme.font_scale = UITheme.get_scale_for_index(SaveManager.font_size_index)
			UITheme.apply_font_scale(get_tree().root)
			_refresh_toggles()
			SaveManager.save_settings()
		)
		vb.add_child(_font_btn)

		# Haptics toggle
		_haptic_btn = Button.new()
		_haptic_btn.custom_minimum_size = Vector2(0, 58)
		_haptic_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_haptic_btn.pressed.connect(func() -> void:
			SaveManager.haptics_enabled = not SaveManager.haptics_enabled
			SaveManager.trigger_haptic(25)
			_refresh_toggles()
		)
		vb.add_child(_haptic_btn)

		# Text speed toggle
		_speed_btn = Button.new()
		_speed_btn.custom_minimum_size = Vector2(0, 58)
		_speed_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_speed_btn.pressed.connect(func() -> void:
			SaveManager.fast_text = not SaveManager.fast_text
			_refresh_toggles()
		)
		vb.add_child(_speed_btn)

		# Updates section
		var sep := HSeparator.new()
		sep.modulate = Color(1, 1, 1, 0.35)
		vb.add_child(sep)

		var upd_hdr := Label.new()
		upd_hdr.text = "Обновления"
		upd_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		upd_hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		upd_hdr.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(upd_hdr, 22)
		upd_hdr.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(upd_hdr)

		_silent_update_btn = Button.new()
		_silent_update_btn.custom_minimum_size = Vector2(0, 54)
		_silent_update_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_silent_update_btn.pressed.connect(func() -> void:
			SaveManager.silent_updates = not SaveManager.silent_updates
			_refresh_toggles()
		)
		vb.add_child(_silent_update_btn)

		_channel_btn = Button.new()
		_channel_btn.custom_minimum_size = Vector2(0, 54)
		_channel_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_channel_btn.pressed.connect(func() -> void:
			SaveManager.update_channel = "release" if SaveManager.update_channel == "debug" else "debug"
			_pending_version = ""
			_refresh_toggles()
		)
		vb.add_child(_channel_btn)

		_check_update_btn = Button.new()
		_check_update_btn.text = "Проверить обновления"
		_check_update_btn.custom_minimum_size = Vector2(0, 54)
		_check_update_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(_check_update_btn, Color("#2a3a46"), UITheme.COL_CYAN, 20, UITheme.COL_TEXT_LIGHT)
		_check_update_btn.pressed.connect(func() -> void:
			if _pending_version != "":
				install_update_requested.emit()
			else:
				check_updates_requested.emit()
		)
		vb.add_child(_check_update_btn)

		_update_status = Label.new()
		_update_status.text = ""
		_update_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_update_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_update_status.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_update_status.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_update_status, 17)
		_update_status.add_theme_color_override("font_color", UITheme.COL_TEXT_MUTED)
		vb.add_child(_update_status)

		var fb_sep := HSeparator.new()
		fb_sep.modulate = Color(1, 1, 1, 0.35)
		vb.add_child(fb_sep)

		var feedback_btn := Button.new()
		feedback_btn.text = "Обратная связь"
		feedback_btn.custom_minimum_size = Vector2(0, 54)
		feedback_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(feedback_btn, Color("#3a2a46"), UITheme.COL_GOLD, 20, UITheme.COL_TEXT_LIGHT)
		feedback_btn.pressed.connect(func() -> void:
			feedback_requested.emit()
		)
		vb.add_child(feedback_btn)

		var close_btn := Button.new()
		close_btn.text = "Сохранить и закрыть"
		close_btn.custom_minimum_size = Vector2(280, 62)
		close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(close_btn, Color("#5c3d18"), UITheme.COL_GOLD, 22, UITheme.COL_TEXT_LIGHT)
		close_btn.pressed.connect(func() -> void:
			SaveManager.save_settings()
			visible = false
			closed.emit()
		)
		vb.add_child(close_btn)

	func _lbl(t: String) -> Label:
		var l := Label.new()
		l.text = t
		l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		l.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(l, 20)
		l.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
		return l

	func open_panel() -> void:
		SaveManager.load_settings()
		_music_slider.set_value_no_signal(SaveManager.music_volume)
		_sfx_slider.set_value_no_signal(SaveManager.sfx_volume)
		set_update_status("Текущая версия: %s" % str(ProjectSettings.get_setting("application/config/version", "1.0")))
		_refresh_toggles()
		visible = true

	func _refresh_toggles() -> void:
		_font_btn.text = "Размер шрифта: " + UITheme.get_scale_name(SaveManager.font_size_index)
		UITheme.style_button(_font_btn, Color("#3d2f46"), UITheme.COL_GOLD, 20, UITheme.COL_TEXT_LIGHT)
		_haptic_btn.text = "Вибрация: " + ("ВКЛ" if SaveManager.haptics_enabled else "ВЫКЛ")
		UITheme.style_button(_haptic_btn, Color("#244234") if SaveManager.haptics_enabled else Color("#3b261e"), UITheme.COL_GOOD if SaveManager.haptics_enabled else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)
		_speed_btn.text = "Скорость текста: " + ("БЫСТРАЯ" if SaveManager.fast_text else "ОБЫЧНАЯ")
		UITheme.style_button(_speed_btn, Color("#223a46") if SaveManager.fast_text else Color("#3b261e"), UITheme.COL_CYAN if SaveManager.fast_text else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)
		_silent_update_btn.text = "Бесшумные обновления: " + ("ВКЛ" if SaveManager.silent_updates else "ВЫКЛ")
		UITheme.style_button(_silent_update_btn, Color("#244234") if SaveManager.silent_updates else Color("#3b261e"), UITheme.COL_GOOD if SaveManager.silent_updates else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)
		var is_debug := SaveManager.update_channel == "debug"
		_channel_btn.text = "Канал обновлений: " + ("Дебаг (для теста)" if is_debug else "Релиз")
		UITheme.style_button(_channel_btn, Color("#2a3a46") if is_debug else Color("#3b261e"), UITheme.COL_CYAN if is_debug else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)
		_refresh_update_btn()

	func set_update_status(text: String, is_error: bool = false) -> void:
		if _update_status == null:
			return
		_update_status.text = text
		_update_status.add_theme_color_override("font_color", UITheme.COL_BAD if is_error else UITheme.COL_TEXT_MUTED)

	func set_update_available(version: String) -> void:
		_pending_version = version
		_refresh_update_btn()

	func set_check_busy(busy: bool, busy_text: String = "Проверка...") -> void:
		_busy = busy
		_busy_text = busy_text
		_refresh_update_btn()

	func _refresh_update_btn() -> void:
		if _check_update_btn == null:
			return
		_check_update_btn.disabled = _busy
		if _busy:
			_check_update_btn.text = _busy_text
			UITheme.style_button(_check_update_btn, Color("#2a3a46"), UITheme.COL_CYAN, 20, UITheme.COL_TEXT_LIGHT)
		elif _pending_version != "":
			_check_update_btn.text = "Скачать и установить %s" % _pending_version
			UITheme.style_button(_check_update_btn, Color("#2a5a3a"), UITheme.COL_GOOD, 20, UITheme.COL_TEXT_LIGHT)
		else:
			_check_update_btn.text = "Проверить обновления"
			UITheme.style_button(_check_update_btn, Color("#2a3a46"), UITheme.COL_CYAN, 20, UITheme.COL_TEXT_LIGHT)




class FeedbackModal extends ColorRect:
	signal closed()

	var _text: TextEdit
	var _status: Label
	var _send_btn: Button

	func _ready() -> void:
		color = Color(0.05, 0.03, 0.02, 0.86)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 20)
		margin.add_theme_constant_override("margin_right", 20)
		margin.add_theme_constant_override("margin_top", 20)
		margin.add_theme_constant_override("margin_bottom", 20)
		add_child(margin)

		var center := CenterContainer.new()
		center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		margin.add_child(center)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(620, 0)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#2a1912"), UITheme.COL_BORDER_GOLD, 4, 14, 24, 20))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 12)
		card.add_child(vb)

		var hdr := Label.new()
		hdr.text = "Обратная связь"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hdr.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(hdr, 30)
		hdr.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(hdr)

		var hint := Label.new()
		hint.text = "Опишите баг, идею или пожелание. Пока это заглушка — сообщение никуда не отправляется."
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hint.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(hint, 17)
		hint.add_theme_color_override("font_color", UITheme.COL_TEXT_MUTED)
		vb.add_child(hint)

		_text = TextEdit.new()
		_text.custom_minimum_size = Vector2(0, 220)
		_text.placeholder_text = "Например: после покупки руны не обновляется список..."
		_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		_text.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_text.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_text, 18)
		vb.add_child(_text)

		_status = Label.new()
		_status.text = ""
		_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_status.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_status.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_status, 16)
		_status.add_theme_color_override("font_color", UITheme.COL_TEXT_MUTED)
		vb.add_child(_status)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 12)
		vb.add_child(row)

		_send_btn = Button.new()
		_send_btn.text = "Отправить"
		_send_btn.custom_minimum_size = Vector2(220, 58)
		_send_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(_send_btn, Color("#2a5a3a"), UITheme.COL_GOOD, 20, UITheme.COL_TEXT_LIGHT)
		_send_btn.pressed.connect(_on_send)
		row.add_child(_send_btn)

		var close_btn := Button.new()
		close_btn.text = "Закрыть"
		close_btn.custom_minimum_size = Vector2(180, 58)
		close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(close_btn, Color("#3b261e"), UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)
		close_btn.pressed.connect(func() -> void:
			visible = false
			closed.emit()
		)
		row.add_child(close_btn)

	func open_panel() -> void:
		_status.text = ""
		_status.add_theme_color_override("font_color", UITheme.COL_TEXT_MUTED)
		visible = true

	func _on_send() -> void:
		var msg := _text.text.strip_edges()
		if msg == "":
			_status.text = "Напишите сообщение перед отправкой."
			_status.add_theme_color_override("font_color", UITheme.COL_BAD)
			return
		# Stub: no network send yet.
		_status.text = "Спасибо! Сообщение сохранено локально (отправка на сервер пока не подключена)."
		_status.add_theme_color_override("font_color", UITheme.COL_GOOD)
		_text.text = ""
class KnowledgeBookModal extends ColorRect:
	signal closed()
	signal save_preset_requested()
	signal load_preset_requested(preset_index: int)
	signal delete_preset_requested(preset_index: int)

	var _content_vb: VBoxContainer
	var _tab_btns: Dictionary = {}
	var _active_tab: String = "runes"
	var _presets_ref: Array = []
	var _feedback_ref: Array = []
	var _story_info_ref: Dictionary = {}
	var _can_edit_presets: bool = false
	var _max_presets: int = 3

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
		card.custom_minimum_size = Vector2(620, 820)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_PARCHMENT, Color("#6b4122"), 4, 14, 20, 18))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 10)
		card.add_child(vb)

		var hdr := Label.new()
		hdr.text = "Книга знаний рунолога"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hdr.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(hdr, 28)
		hdr.add_theme_color_override("font_color", Color("#4f2310"))
		vb.add_child(hdr)

		var tabs := HBoxContainer.new()
		tabs.add_theme_constant_override("separation", 6)
		vb.add_child(tabs)

		for tdef in [{"id": "runes", "t": "Руны"}, {"id": "presets", "t": "Схемы"}, {"id": "feedback", "t": "Отзывы"}, {"id": "chronicle", "t": "Хроника"}]:
			var tid: String = String(tdef["id"])
			var b := Button.new()
			b.text = String(tdef["t"])
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 48)
			b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			b.pressed.connect(func() -> void: _switch_tab(tid))
			tabs.add_child(b)
			_tab_btns[tid] = b

		var scroll := ScrollContainer.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		vb.add_child(scroll)

		_content_vb = VBoxContainer.new()
		_content_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_content_vb.add_theme_constant_override("separation", 8)
		scroll.add_child(_content_vb)

		var close_btn := Button.new()
		close_btn.text = "Закрыть книгу"
		close_btn.custom_minimum_size = Vector2(240, 56)
		close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(close_btn, Color("#5c3818"), UITheme.COL_GOLD, 21, UITheme.COL_TEXT_LIGHT)
		close_btn.pressed.connect(func() -> void:
			visible = false
			closed.emit()
		)
		vb.add_child(close_btn)

	func open_book(presets: Array, feedback_log: Array, story_info: Dictionary = {}, can_edit_presets: bool = false, max_presets: int = 3) -> void:
		_presets_ref = presets
		_feedback_ref = feedback_log
		_story_info_ref = story_info
		_can_edit_presets = can_edit_presets
		_max_presets = max_presets
		visible = true
		_switch_tab("runes")

	func refresh_presets(presets: Array, max_presets: int) -> void:
		_presets_ref = presets
		_max_presets = max_presets
		if visible and _active_tab == "presets":
			_switch_tab("presets")

	func _switch_tab(tid: String) -> void:
		_active_tab = tid
		for k in _tab_btns.keys():
			var b: Button = _tab_btns[k]
			var active: bool = (String(k) == tid)
			UITheme.style_button(b, Color("#5c3818") if active else Color("#c9ab7a"), UITheme.COL_GOLD if active else Color("#7a5534"), 17, UITheme.COL_TEXT_LIGHT if active else UITheme.COL_INK)
		for c in _content_vb.get_children():
			c.queue_free()

		if tid == "runes":
			for r in RuneData.get_all_runes():
				var row := PanelContainer.new()
				row.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#f4e5c8"), Color("#a68054"), 1, 6, 10, 8))
				var hb := HBoxContainer.new()
				hb.add_theme_constant_override("separation", 10)
				row.add_child(hb)

				var ico := TextureRect.new()
				ico.texture = UITheme.get_sheet_cell(r["sheet"], int(r["cols"]), int(r["index"]))
				ico.custom_minimum_size = Vector2(44, 44)
				ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				hb.add_child(ico)

				var txt := Label.new()
				txt.text = "%s (%s)\n%s" % [r["name"], RuneData.CAT_LABELS[r["category"]], r["desc"]]
				txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				txt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				txt.add_theme_font_override("font", UITheme.get_font_regular())
				UITheme.set_font_size(txt, 16)
				txt.add_theme_color_override("font_color", UITheme.COL_INK)
				hb.add_child(txt)
				_content_vb.add_child(row)
		elif tid == "presets":
			if _can_edit_presets:
				var save_btn := Button.new()
				var can_save_more: bool = _presets_ref.size() < _max_presets
				save_btn.text = "в… Сохранить текущую схему с верстака (%d / %d)" % [_presets_ref.size(), _max_presets]
				save_btn.custom_minimum_size = Vector2(0, 50)
				save_btn.disabled = not can_save_more
				save_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				UITheme.style_button(save_btn, Color("#244c36") if can_save_more else Color("#6e5b48"), UITheme.COL_GOOD if can_save_more else Color("#8c735b"), 16, UITheme.COL_TEXT_LIGHT)
				save_btn.pressed.connect(func() -> void: save_preset_requested.emit())
				_content_vb.add_child(save_btn)

			var defaults: Array[Dictionary] = [
				{"name": "Тихий нагрев замка", "formula": "Сосуд маны → Фокус → Огонь (или Тишина → Толчок)"},
				{"name": "Сигнал для сторожа", "formula": "Тепло тела / Искра движения → Звук или Свет"},
				{"name": "Уютный свет подпола", "formula": "Лунный свет → Мягкость → Свет"},
				{"name": "Бережная сушка трав", "formula": "Сердцевина угля → Тишина → Мягкость → Огонь / Ветер"},
			]
			for d in defaults:
				_add_note_card("вњ¦ " + String(d["name"]), String(d["formula"]))
			for idx in range(_presets_ref.size()):
				var p: Variant = _presets_ref[idx]
				if p is Dictionary:
					var has_grid: bool = p.has("grid") and p["grid"] is Array and not (p["grid"] as Array).is_empty()
					if _can_edit_presets and has_grid:
						_add_preset_card(idx, String(p.get("name", "Свиток")), String(p.get("formula", "")))
					else:
						_add_note_card("в… " + String(p.get("name", "Свиток")), String(p.get("formula", "")))
		elif tid == "chronicle":
			var s_day: int = int(_story_info_ref.get("day", 1))
			var s_act: int = int(_story_info_ref.get("act", 1))
			var cat_aff: int = int(_story_info_ref.get("cat_affinity", 0))
			var town_aff: int = int(_story_info_ref.get("town_affinity", 0))
			var milestones: Dictionary = _story_info_ref.get("milestones", {})
			_add_note_card(
				"✦ Побег со Шпиля · День %d (%s)" % [s_day, StoryCampaign.get_act_title_ru(s_act)],
				"Бывший Первый Архимаг сменил интриги столицы на тихую лавку в Тиховодье — и на рыжего соседа, который уже жил на прилавке."
			)
			_add_note_card(
				"🐾 Рыжий сосед: %s (%d)" % [StoryCampaign.get_cat_affinity_label(cat_aff), cat_aff],
				"Гладьте кота на прилавке и прислушивайтесь к его ночным находкам — он знает этот дом лучше всех."
			)
			_add_note_card(
				"рџЏ Доверие Тиховодья: %s (%d)" % [StoryCampaign.get_town_affinity_label(town_aff), town_aff],
				"Добрые свитки, скидки для своих и участие в жизни городка укрепляют вашу славу на окраине."
			)
			var ms_lines: Array[String] = []
			if bool(milestones.get("night_owl_done", false)):
				ms_lines.append("• Казённая сова со Шпиля получила достойный отпор.")
			if bool(milestones.get("magic_tv_done", false)):
				ms_lines.append("• Собрано «дальнее зеркало» для таверны Глафиры.")
			if bool(milestones.get("night_cat_secret_done", false)):
				ms_lines.append("• Найдена потайная половица и чертёж прежнего хозяина.")
			if bool(milestones.get("cat_circuit_done", false)):
				ms_lines.append("• Собран двойной контур обсерватории по подсказке кота.")
			if bool(milestones.get("envoy_refused", false)):
				ms_lines.append("• Посланник Совета Шпиля получил твёрдый отказ.")
			if bool(milestones.get("grand_town_order_done", false)):
				ms_lines.append("• Выполнен Большой Свиток Площади Тиховодья.")
			if bool(milestones.get("finale_seen", false)):
				ms_lines.append("• Побег со Шпиля завершён — идёт вольная бесконечная жизнь!")
			if ms_lines.is_empty():
				ms_lines.append("• История только начинается — обживайтесь в лавке и знакомьтесь с соседями.")
			_add_note_card("📜 Вехи хроники", "\n".join(ms_lines))
		else:
			if _feedback_ref.is_empty():
				_add_note_card("Пока тихо в лавке", "Здесь появятся отзывы жителей о ваших свитках!")
			else:
				for i in range(_feedback_ref.size() - 1, -1, -1):
					var entry: Variant = _feedback_ref[i]
					if entry is Dictionary:
						_add_note_card(String(entry.get("title", "Отзыв")), String(entry.get("story", "")))

	func _add_preset_card(idx: int, title_t: String, body_t: String) -> void:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#f4e5c8"), Color("#8c653e"), 2, 6, 12, 10))
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		card.add_child(hb)

		var l := Label.new()
		l.text = "в… " + title_t + "\n" + body_t
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		l.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(l, 16)
		l.add_theme_color_override("font_color", UITheme.COL_INK)
		hb.add_child(l)

		var load_btn := Button.new()
		load_btn.text = "Выложить"
		load_btn.custom_minimum_size = Vector2(114, 44)
		load_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		load_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(load_btn, Color("#243f48"), UITheme.COL_CYAN, 15, Color("#e4ffff"))
		load_btn.pressed.connect(func() -> void:
			visible = false
			load_preset_requested.emit(idx)
		)
		hb.add_child(load_btn)

		var del_btn := Button.new()
		del_btn.text = "Г—"
		del_btn.custom_minimum_size = Vector2(40, 44)
		del_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		del_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(del_btn, Color("#6e261f"), Color("#d95b52"), 18, Color("#ffe8e4"))
		del_btn.pressed.connect(func() -> void: delete_preset_requested.emit(idx))
		hb.add_child(del_btn)

		_content_vb.add_child(card)

	func _add_note_card(title_t: String, body_t: String) -> void:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#f4e5c8"), Color("#a68054"), 1, 6, 12, 10))
		var l := Label.new()
		l.text = title_t + "\n" + body_t
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		l.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(l, 17)
		l.add_theme_color_override("font_color", UITheme.COL_INK)
		card.add_child(l)
		_content_vb.add_child(card)


class DaySummaryModal extends ColorRect:
	signal next_day_requested()
	signal supply_shop_requested()

	var _title_lbl: Label
	var _ledger_lbl: Label
	var _rumor_lbl: Label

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
		card.custom_minimum_size = Vector2(560, 0)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_PARCHMENT, Color("#6b4122"), 4, 14, 28, 26))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 14)
		card.add_child(vb)

		_title_lbl = Label.new()
		_title_lbl.text = "Итоги дня 1"
		_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_title_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_title_lbl, 30)
		_title_lbl.add_theme_color_override("font_color", Color("#542410"))
		vb.add_child(_title_lbl)

		var div := ColorRect.new()
		div.custom_minimum_size = Vector2(0, 2)
		div.color = Color("#a88254")
		vb.add_child(div)

		_ledger_lbl = Label.new()
		_ledger_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_ledger_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_ledger_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_ledger_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_ledger_lbl, 21)
		_ledger_lbl.add_theme_color_override("font_color", UITheme.COL_INK)
		vb.add_child(_ledger_lbl)

		var rumor_box := PanelContainer.new()
		rumor_box.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#e0c699"), Color("#8c653e"), 2, 8, 16, 12))
		vb.add_child(rumor_box)

		_rumor_lbl = Label.new()
		_rumor_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_rumor_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_rumor_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_rumor_lbl.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_rumor_lbl, 18)
		_rumor_lbl.add_theme_color_override("font_color", Color("#472714"))
		rumor_box.add_child(_rumor_lbl)

		var shop_btn := Button.new()
		shop_btn.text = "Лавка поставок"
		shop_btn.custom_minimum_size = Vector2(340, 62)
		shop_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		shop_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(shop_btn, Color("#243f48"), UITheme.COL_CYAN, 22, Color("#e4ffff"))
		shop_btn.pressed.connect(func() -> void: supply_shop_requested.emit())
		vb.add_child(shop_btn)

		var next_btn := Button.new()
		next_btn.text = "Начать следующий день"
		next_btn.custom_minimum_size = Vector2(340, 66)
		next_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		next_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(next_btn, Color("#5e3916"), UITheme.COL_GOLD, 23, Color("#fff7dc"))
		next_btn.pressed.connect(func() -> void: next_day_requested.emit())
		vb.add_child(next_btn)

	func show_summary(day_num: int, earned: int, upkeep: int, net: int, rep_delta: float, cur_rep: float, rumor: String, act_badge: String = "") -> void:
		if act_badge.is_empty():
			_title_lbl.text = "Итоги дня %d" % day_num
		else:
			_title_lbl.text = "Итоги дня %d · %s" % [day_num, act_badge]
		var net_sign := "+" if net >= 0 else ""
		var rep_sign := "+" if rep_delta >= 0.0 else ""
		_ledger_lbl.text = (
			"Заработано за день: +%d зол.\n" % earned
			+ "Расходы (свечи и аренда): -%d зол.\n" % upkeep
			+ "Чистая прибыль: %s%d зол.\n\n" % [net_sign, net]
			+ "Репутация: %s%.1f в…  (всего %.1f / 5.0)" % [rep_sign, rep_delta, cur_rep]
		)
		_rumor_lbl.text = "Слухи на улице:\n«%s»" % rumor
		visible = true


class ConfirmModal extends ColorRect:
	var _title_lbl: Label
	var _body_lbl: Label
	var _confirm_cb: Callable

	func _ready() -> void:
		color = Color(0.04, 0.02, 0.01, 0.88)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(center)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(480, 0)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#2a1912"), UITheme.COL_BORDER_GOLD, 4, 14, 26, 24))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 16)
		card.add_child(vb)

		_title_lbl = Label.new()
		_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_title_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(_title_lbl, 28)
		_title_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(_title_lbl)

		_body_lbl = Label.new()
		_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_body_lbl.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(_body_lbl, 19)
		_body_lbl.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
		vb.add_child(_body_lbl)

		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 16)
		vb.add_child(hb)

		var yes_btn := Button.new()
		yes_btn.text = "Да"
		yes_btn.custom_minimum_size = Vector2(150, 58)
		yes_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(yes_btn, Color("#6e261f"), Color("#e0635a"), 22, Color("#fff2ec"))
		yes_btn.pressed.connect(func() -> void:
			visible = false
			if _confirm_cb.is_valid():
				_confirm_cb.call()
		)
		hb.add_child(yes_btn)

		var no_btn := Button.new()
		no_btn.text = "Отмена"
		no_btn.custom_minimum_size = Vector2(150, 58)
		no_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(no_btn, Color("#3d2518"), UITheme.COL_BORDER_GOLD, 22, UITheme.COL_TEXT_LIGHT)
		no_btn.pressed.connect(func() -> void: visible = false)
		hb.add_child(no_btn)

	func ask(title_ru: String, body_ru: String, on_confirm: Callable) -> void:
		_title_lbl.text = title_ru
		_body_lbl.text = body_ru
		_confirm_cb = on_confirm
		visible = true
