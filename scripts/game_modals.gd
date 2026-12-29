class_name GameModals
extends RefCounted

# Modular Russian-language UI screens and overlays for "РњР°РіРёСЏ РЎРІРёС‚РєРѕРІ":
# - Full-screen animated Main Menu (cozy shop background, flickering candles, sleeping cat, dust motes)
# - Pause Menu (opened by gear icon or Android Back button)
# - Settings Panel (music/SFX sliders, haptics toggle, text speed toggle -> user://settings.cfg)
# - Book of Knowledge ("РљРЅРёРіР° Р·РЅР°РЅРёР№": runes, scroll presets, customer feedback)
# - End-of-Day Ledger ("РС‚РѕРіРё РґРЅСЏ": earnings, upkeep, net profit, reputation delta, town rumor)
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

		# Subtle warm darkening vignette for legible buttons
		var tint := ColorRect.new()
		tint.color = Color(0.08, 0.04, 0.02, 0.34)
		tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tint)

		# Floating dust motes + hearth glow + steam
		_atmo = ShopAtmosphere.new()
		_atmo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_atmo.show_window_tint = false
		_atmo.set_weather(ShopAtmosphere.WEATHER_CLEAR)
		add_child(_atmo)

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
		title.text = "РњРђР“РРЇ РЎР’РРўРљРћР’"
		title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		title.add_theme_font_override("font", UITheme.get_font_bold())
		title.add_theme_font_size_override("font_size", 42)
		title.add_theme_color_override("font_color", UITheme.COL_GOLD)
		title.add_theme_constant_override("outline_size", 5)
		title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.92))
		title_hb.add_child(title)

		var sub := Label.new()
		sub.text = "РЈСЋС‚РЅР°СЏ Р»Р°РІРєР° СЂСѓРЅРЅРѕРіРѕ РјР°СЃС‚РµСЂР°"
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sub.add_theme_font_override("font", UITheme.get_font_regular())
		sub.add_theme_font_size_override("font_size", 21)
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
		hdr.add_theme_font_size_override("font_size", 34)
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

	var _music_slider: HSlider
	var _sfx_slider: HSlider
	var _haptic_btn: Button
	var _speed_btn: Button
	var _silent_update_btn: Button
	var _channel_opt: OptionButton
	var _check_update_btn: Button
	var _update_status: Label

	func _ready() -> void:
		color = Color(0.05, 0.03, 0.02, 0.86)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		visible = false
		_build()

	func _build() -> void:
		var center := CenterContainer.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(center)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(560, 0)
		card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#2a1912"), UITheme.COL_BORDER_GOLD, 4, 14, 28, 24))
		center.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 14)
		card.add_child(vb)

		var hdr := Label.new()
		hdr.text = "РќР°СЃС‚СЂРѕР№РєРё"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hdr.add_theme_font_override("font", UITheme.get_font_bold())
		hdr.add_theme_font_size_override("font_size", 32)
		hdr.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(hdr)

		# Music slider
		vb.add_child(_lbl("Р“СЂРѕРјРєРѕСЃС‚СЊ РјСѓР·С‹РєРё"))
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
		vb.add_child(_lbl("Р“СЂРѕРјРєРѕСЃС‚СЊ СЌС„С„РµРєС‚РѕРІ"))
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
		upd_hdr.text = "РћР±РЅРѕРІР»РµРЅРёСЏ"
		upd_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		upd_hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		upd_hdr.add_theme_font_override("font", UITheme.get_font_bold())
		upd_hdr.add_theme_font_size_override("font_size", 22)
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

		var ch_row := HBoxContainer.new()
		ch_row.add_theme_constant_override("separation", 10)
		vb.add_child(ch_row)

		var ch_lbl := _lbl("РљР°РЅР°Р»:")
		ch_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ch_row.add_child(ch_lbl)

		_channel_opt = OptionButton.new()
		_channel_opt.custom_minimum_size = Vector2(260, 48)
		_channel_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_channel_opt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_channel_opt.add_item("Р РµР»РёР·", 0)
		_channel_opt.add_item("Р”РµР±Р°Рі (РґР»СЏ С‚РµСЃС‚Р°)", 1)
		_channel_opt.item_selected.connect(func(idx: int) -> void:
			SaveManager.update_channel = "debug" if idx == 1 else "release"
			_refresh_toggles()
		)
		ch_row.add_child(_channel_opt)

		_check_update_btn = Button.new()
		_check_update_btn.text = "РџСЂРѕРІРµСЂРёС‚СЊ РѕР±РЅРѕРІР»РµРЅРёСЏ"
		_check_update_btn.custom_minimum_size = Vector2(0, 54)
		_check_update_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(_check_update_btn, Color("#2a3a46"), UITheme.COL_CYAN, 20, UITheme.COL_TEXT_LIGHT)
		_check_update_btn.pressed.connect(func() -> void:
			check_updates_requested.emit()
		)
		vb.add_child(_check_update_btn)

		_update_status = Label.new()
		_update_status.text = ""
		_update_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_update_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_update_status.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_update_status.add_theme_font_override("font", UITheme.get_font_regular())
		_update_status.add_theme_font_size_override("font_size", 17)
		_update_status.add_theme_color_override("font_color", UITheme.COL_TEXT_MUTED)
		vb.add_child(_update_status)

		var close_btn := Button.new()
		close_btn.text = "РЎРѕС…СЂР°РЅРёС‚СЊ Рё Р·Р°РєСЂС‹С‚СЊ"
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
		l.add_theme_font_size_override("font_size", 20)
		l.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
		return l

	func open_panel() -> void:
		SaveManager.load_settings()
		_music_slider.set_value_no_signal(SaveManager.music_volume)
		_sfx_slider.set_value_no_signal(SaveManager.sfx_volume)
		_channel_opt.select(1 if SaveManager.update_channel == "debug" else 0)
		set_update_status("РўРµРєСѓС‰Р°СЏ РІРµСЂСЃРёСЏ: %s" % str(ProjectSettings.get_setting("application/config/version", "1.0")))
		_refresh_toggles()
		visible = true

	func _refresh_toggles() -> void:
		_haptic_btn.text = "Р’РёР±СЂР°С†РёСЏ: " + ("Р’РљР›" if SaveManager.haptics_enabled else "Р’Р«РљР›")
		UITheme.style_button(_haptic_btn, Color("#244234") if SaveManager.haptics_enabled else Color("#3b261e"), UITheme.COL_GOOD if SaveManager.haptics_enabled else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)
		_speed_btn.text = "РЎРєРѕСЂРѕСЃС‚СЊ С‚РµРєСЃС‚Р°: " + ("Р‘Р«РЎРўР РђРЇ" if SaveManager.fast_text else "РћР‘Р«Р§РќРђРЇ")
		UITheme.style_button(_speed_btn, Color("#223a46") if SaveManager.fast_text else Color("#3b261e"), UITheme.COL_CYAN if SaveManager.fast_text else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)
		_silent_update_btn.text = "Р‘РµСЃС€СѓРјРЅС‹Рµ РѕР±РЅРѕРІР»РµРЅРёСЏ: " + ("Р’РљР›" if SaveManager.silent_updates else "Р’Р«РљР›")
		UITheme.style_button(_silent_update_btn, Color("#244234") if SaveManager.silent_updates else Color("#3b261e"), UITheme.COL_GOOD if SaveManager.silent_updates else UITheme.COL_BORDER_DIM, 20, UITheme.COL_TEXT_LIGHT)

	func set_update_status(text: String, is_error: bool = false) -> void:
		if _update_status == null:
			return
		_update_status.text = text
		_update_status.add_theme_color_override("font_color", UITheme.COL_BAD if is_error else UITheme.COL_TEXT_MUTED)

	func set_check_busy(busy: bool) -> void:
		if _check_update_btn == null:
			return
		_check_update_btn.disabled = busy
		_check_update_btn.text = "РџСЂРѕРІРµСЂРєР°..." if busy else "РџСЂРѕРІРµСЂРёС‚СЊ РѕР±РЅРѕРІР»РµРЅРёСЏ"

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
		hdr.text = "РљРЅРёРіР° Р·РЅР°РЅРёР№ СЂСѓРЅРѕР»РѕРіР°"
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hdr.add_theme_font_override("font", UITheme.get_font_bold())
		hdr.add_theme_font_size_override("font_size", 28)
		hdr.add_theme_color_override("font_color", Color("#4f2310"))
		vb.add_child(hdr)

		var tabs := HBoxContainer.new()
		tabs.add_theme_constant_override("separation", 6)
		vb.add_child(tabs)

		for tdef in [{"id": "runes", "t": "Р СѓРЅС‹"}, {"id": "presets", "t": "РЎС…РµРјС‹"}, {"id": "feedback", "t": "РћС‚Р·С‹РІС‹"}, {"id": "chronicle", "t": "РҐСЂРѕРЅРёРєР°"}]:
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
		close_btn.text = "Р—Р°РєСЂС‹С‚СЊ РєРЅРёРіСѓ"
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
				txt.add_theme_font_size_override("font_size", 16)
				txt.add_theme_color_override("font_color", UITheme.COL_INK)
				hb.add_child(txt)
				_content_vb.add_child(row)
		elif tid == "presets":
			if _can_edit_presets:
				var save_btn := Button.new()
				var can_save_more: bool = _presets_ref.size() < _max_presets
				save_btn.text = "в… РЎРѕС…СЂР°РЅРёС‚СЊ С‚РµРєСѓС‰СѓСЋ СЃС…РµРјСѓ СЃ РІРµСЂСЃС‚Р°РєР° (%d / %d)" % [_presets_ref.size(), _max_presets]
				save_btn.custom_minimum_size = Vector2(0, 50)
				save_btn.disabled = not can_save_more
				save_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				UITheme.style_button(save_btn, Color("#244c36") if can_save_more else Color("#6e5b48"), UITheme.COL_GOOD if can_save_more else Color("#8c735b"), 16, UITheme.COL_TEXT_LIGHT)
				save_btn.pressed.connect(func() -> void: save_preset_requested.emit())
				_content_vb.add_child(save_btn)

			var defaults: Array[Dictionary] = [
				{"name": "РўРёС…РёР№ РЅР°РіСЂРµРІ Р·Р°РјРєР°", "formula": "РЎРѕСЃСѓРґ РјР°РЅС‹ в†’ Р¤РѕРєСѓСЃ в†’ РћРіРѕРЅСЊ (РёР»Рё РўРёС€РёРЅР° в†’ РўРѕР»С‡РѕРє)"},
				{"name": "РЎРёРіРЅР°Р» РґР»СЏ СЃС‚РѕСЂРѕР¶Р°", "formula": "РўРµРїР»Рѕ С‚РµР»Р° / РСЃРєСЂР° РґРІРёР¶РµРЅРёСЏ в†’ Р—РІСѓРє РёР»Рё РЎРІРµС‚"},
				{"name": "РЈСЋС‚РЅС‹Р№ СЃРІРµС‚ РїРѕРґРїРѕР»Р°", "formula": "Р›СѓРЅРЅС‹Р№ СЃРІРµС‚ в†’ РњСЏРіРєРѕСЃС‚СЊ в†’ РЎРІРµС‚"},
				{"name": "Р‘РµСЂРµР¶РЅР°СЏ СЃСѓС€РєР° С‚СЂР°РІ", "formula": "РЎРµСЂРґС†РµРІРёРЅР° СѓРіР»СЏ в†’ РўРёС€РёРЅР° в†’ РњСЏРіРєРѕСЃС‚СЊ в†’ РћРіРѕРЅСЊ / Р’РµС‚РµСЂ"},
			]
			for d in defaults:
				_add_note_card("вњ¦ " + String(d["name"]), String(d["formula"]))
			for idx in range(_presets_ref.size()):
				var p: Variant = _presets_ref[idx]
				if p is Dictionary:
					var has_grid: bool = p.has("grid") and p["grid"] is Array and not (p["grid"] as Array).is_empty()
					if _can_edit_presets and has_grid:
						_add_preset_card(idx, String(p.get("name", "РЎРІРёС‚РѕРє")), String(p.get("formula", "")))
					else:
						_add_note_card("в… " + String(p.get("name", "РЎРІРёС‚РѕРє")), String(p.get("formula", "")))
		elif tid == "chronicle":
			var s_day: int = int(_story_info_ref.get("day", 1))
			var s_act: int = int(_story_info_ref.get("act", 1))
			var cat_aff: int = int(_story_info_ref.get("cat_affinity", 0))
			var town_aff: int = int(_story_info_ref.get("town_affinity", 0))
			var milestones: Dictionary = _story_info_ref.get("milestones", {})
			_add_note_card(
				"вњ¦ РџРѕР±РµРі СЃРѕ РЁРїРёР»СЏ В· Р”РµРЅСЊ %d (%s)" % [s_day, StoryCampaign.get_act_title_ru(s_act)],
				"Р‘С‹РІС€РёР№ РџРµСЂРІС‹Р№ РђСЂС…РёРјР°Рі СЃРјРµРЅРёР» РёРЅС‚СЂРёРіРё СЃС‚РѕР»РёС†С‹ РЅР° С‚РёС…СѓСЋ Р»Р°РІРєСѓ РІ РўРёС…РѕРІРѕРґСЊРµ вЂ” Рё РЅР° СЂС‹Р¶РµРіРѕ СЃРѕСЃРµРґР°, РєРѕС‚РѕСЂС‹Р№ СѓР¶Рµ Р¶РёР» РЅР° РїСЂРёР»Р°РІРєРµ."
			)
			_add_note_card(
				"рџђѕ Р С‹Р¶РёР№ СЃРѕСЃРµРґ: %s (%d)" % [StoryCampaign.get_cat_affinity_label(cat_aff), cat_aff],
				"Р“Р»Р°РґСЊС‚Рµ РєРѕС‚Р° РЅР° РїСЂРёР»Р°РІРєРµ Рё РїСЂРёСЃР»СѓС€РёРІР°Р№С‚РµСЃСЊ Рє РµРіРѕ РЅРѕС‡РЅС‹Рј РЅР°С…РѕРґРєР°Рј вЂ” РѕРЅ Р·РЅР°РµС‚ СЌС‚РѕС‚ РґРѕРј Р»СѓС‡С€Рµ РІСЃРµС…."
			)
			_add_note_card(
				"рџЏ Р”РѕРІРµСЂРёРµ РўРёС…РѕРІРѕРґСЊСЏ: %s (%d)" % [StoryCampaign.get_town_affinity_label(town_aff), town_aff],
				"Р”РѕР±СЂС‹Рµ СЃРІРёС‚РєРё, СЃРєРёРґРєРё РґР»СЏ СЃРІРѕРёС… Рё СѓС‡Р°СЃС‚РёРµ РІ Р¶РёР·РЅРё РіРѕСЂРѕРґРєР° СѓРєСЂРµРїР»СЏСЋС‚ РІР°С€Сѓ СЃР»Р°РІСѓ РЅР° РѕРєСЂР°РёРЅРµ."
			)
			var ms_lines: Array[String] = []
			if bool(milestones.get("night_owl_done", false)):
				ms_lines.append("вЂў РљР°Р·С‘РЅРЅР°СЏ СЃРѕРІР° СЃРѕ РЁРїРёР»СЏ РїРѕР»СѓС‡РёР»Р° РґРѕСЃС‚РѕР№РЅС‹Р№ РѕС‚РїРѕСЂ.")
			if bool(milestones.get("magic_tv_done", false)):
				ms_lines.append("вЂў РЎРѕР±СЂР°РЅРѕ В«РґР°Р»СЊРЅРµРµ Р·РµСЂРєР°Р»РѕВ» РґР»СЏ С‚Р°РІРµСЂРЅС‹ Р“Р»Р°С„РёСЂС‹.")
			if bool(milestones.get("night_cat_secret_done", false)):
				ms_lines.append("вЂў РќР°Р№РґРµРЅР° РїРѕС‚Р°Р№РЅР°СЏ РїРѕР»РѕРІРёС†Р° Рё С‡РµСЂС‚С‘Р¶ РїСЂРµР¶РЅРµРіРѕ С…РѕР·СЏРёРЅР°.")
			if bool(milestones.get("cat_circuit_done", false)):
				ms_lines.append("вЂў РЎРѕР±СЂР°РЅ РґРІРѕР№РЅРѕР№ РєРѕРЅС‚СѓСЂ РѕР±СЃРµСЂРІР°С‚РѕСЂРёРё РїРѕ РїРѕРґСЃРєР°Р·РєРµ РєРѕС‚Р°.")
			if bool(milestones.get("envoy_refused", false)):
				ms_lines.append("вЂў РџРѕСЃР»Р°РЅРЅРёРє РЎРѕРІРµС‚Р° РЁРїРёР»СЏ РїРѕР»СѓС‡РёР» С‚РІС‘СЂРґС‹Р№ РѕС‚РєР°Р·.")
			if bool(milestones.get("grand_town_order_done", false)):
				ms_lines.append("вЂў Р’С‹РїРѕР»РЅРµРЅ Р‘РѕР»СЊС€РѕР№ РЎРІРёС‚РѕРє РџР»РѕС‰Р°РґРё РўРёС…РѕРІРѕРґСЊСЏ.")
			if bool(milestones.get("finale_seen", false)):
				ms_lines.append("вЂў РџРѕР±РµРі СЃРѕ РЁРїРёР»СЏ Р·Р°РІРµСЂС€С‘РЅ вЂ” РёРґС‘С‚ РІРѕР»СЊРЅР°СЏ Р±РµСЃРєРѕРЅРµС‡РЅР°СЏ Р¶РёР·РЅСЊ!")
			if ms_lines.is_empty():
				ms_lines.append("вЂў РСЃС‚РѕСЂРёСЏ С‚РѕР»СЊРєРѕ РЅР°С‡РёРЅР°РµС‚СЃСЏ вЂ” РѕР±Р¶РёРІР°Р№С‚РµСЃСЊ РІ Р»Р°РІРєРµ Рё Р·РЅР°РєРѕРјСЊС‚РµСЃСЊ СЃ СЃРѕСЃРµРґСЏРјРё.")
			_add_note_card("рџ“њ Р’РµС…Рё С…СЂРѕРЅРёРєРё", "\n".join(ms_lines))
		else:
			if _feedback_ref.is_empty():
				_add_note_card("РџРѕРєР° С‚РёС…Рѕ РІ Р»Р°РІРєРµ", "Р—РґРµСЃСЊ РїРѕСЏРІСЏС‚СЃСЏ РѕС‚Р·С‹РІС‹ Р¶РёС‚РµР»РµР№ Рѕ РІР°С€РёС… СЃРІРёС‚РєР°С…!")
			else:
				for i in range(_feedback_ref.size() - 1, -1, -1):
					var entry: Variant = _feedback_ref[i]
					if entry is Dictionary:
						_add_note_card(String(entry.get("title", "РћС‚Р·С‹РІ")), String(entry.get("story", "")))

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
		l.add_theme_font_size_override("font_size", 16)
		l.add_theme_color_override("font_color", UITheme.COL_INK)
		hb.add_child(l)

		var load_btn := Button.new()
		load_btn.text = "Р’С‹Р»РѕР¶РёС‚СЊ"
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
		l.add_theme_font_size_override("font_size", 17)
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
		_title_lbl.text = "РС‚РѕРіРё РґРЅСЏ 1"
		_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_title_lbl.add_theme_font_override("font", UITheme.get_font_bold())
		_title_lbl.add_theme_font_size_override("font_size", 30)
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
		_ledger_lbl.add_theme_font_size_override("font_size", 21)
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
		_rumor_lbl.add_theme_font_size_override("font_size", 18)
		_rumor_lbl.add_theme_color_override("font_color", Color("#472714"))
		rumor_box.add_child(_rumor_lbl)

		var shop_btn := Button.new()
		shop_btn.text = "Р›Р°РІРєР° РїРѕСЃС‚Р°РІРѕРє"
		shop_btn.custom_minimum_size = Vector2(340, 62)
		shop_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		shop_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(shop_btn, Color("#243f48"), UITheme.COL_CYAN, 22, Color("#e4ffff"))
		shop_btn.pressed.connect(func() -> void: supply_shop_requested.emit())
		vb.add_child(shop_btn)

		var next_btn := Button.new()
		next_btn.text = "РќР°С‡Р°С‚СЊ СЃР»РµРґСѓСЋС‰РёР№ РґРµРЅСЊ"
		next_btn.custom_minimum_size = Vector2(340, 66)
		next_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		next_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		UITheme.style_button(next_btn, Color("#5e3916"), UITheme.COL_GOLD, 23, Color("#fff7dc"))
		next_btn.pressed.connect(func() -> void: next_day_requested.emit())
		vb.add_child(next_btn)

	func show_summary(day_num: int, earned: int, upkeep: int, net: int, rep_delta: float, cur_rep: float, rumor: String, act_badge: String = "") -> void:
		if act_badge.is_empty():
			_title_lbl.text = "РС‚РѕРіРё РґРЅСЏ %d" % day_num
		else:
			_title_lbl.text = "РС‚РѕРіРё РґРЅСЏ %d В· %s" % [day_num, act_badge]
		var net_sign := "+" if net >= 0 else ""
		var rep_sign := "+" if rep_delta >= 0.0 else ""
		_ledger_lbl.text = (
			"Р—Р°СЂР°Р±РѕС‚Р°РЅРѕ Р·Р° РґРµРЅСЊ: +%d Р·РѕР».\n" % earned
			+ "Р Р°СЃС…РѕРґС‹ (СЃРІРµС‡Рё Рё Р°СЂРµРЅРґР°): -%d Р·РѕР».\n" % upkeep
			+ "Р§РёСЃС‚Р°СЏ РїСЂРёР±С‹Р»СЊ: %s%d Р·РѕР».\n\n" % [net_sign, net]
			+ "Р РµРїСѓС‚Р°С†РёСЏ: %s%.1f в…  (РІСЃРµРіРѕ %.1f / 5.0)" % [rep_sign, rep_delta, cur_rep]
		)
		_rumor_lbl.text = "РЎР»СѓС…Рё РЅР° СѓР»РёС†Рµ:\nВ«%sВ»" % rumor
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
		_title_lbl.add_theme_font_size_override("font_size", 28)
		_title_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
		vb.add_child(_title_lbl)

		_body_lbl = Label.new()
		_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_body_lbl.add_theme_font_override("font", UITheme.get_font_regular())
		_body_lbl.add_theme_font_size_override("font_size", 19)
		_body_lbl.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
		vb.add_child(_body_lbl)

		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.add_theme_constant_override("separation", 16)
		vb.add_child(hb)

		var yes_btn := Button.new()
		yes_btn.text = "Р”Р°"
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
		no_btn.text = "РћС‚РјРµРЅР°"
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
