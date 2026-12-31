class_name TutorialOverlay
extends Control

# Interactive step-by-step onboarding tutorial for "Магия Свитков".
# Triggers ONLY when starting a brand-new game via "Новая игра" (never on loaded saves).
# Uses MOUSE_FILTER_IGNORE on the overlay root so players interact directly with the
# real rune tray, 4x4 grid, and action buttons while guided by crisp pixel highlights.

signal tutorial_finished()
signal tutorial_skipped()

enum Step {
	NONE = -1,
	READ_REQUEST = 0,
	PLACE_SOURCE = 1,
	CONNECT_CHAIN = 2,
	TEST_SCROLL = 3,
	SELL_SCROLL = 4,
}

var current_step: int = Step.NONE
var _time: float = 0.0
var _target_controls: Array[Control] = []
var _card: PanelContainer
var _step_lbl: Label
var _title_lbl: Label
var _body_lbl: Label
var _next_btn: Button
var _skip_btn: Button
var _is_touch: bool = false

func _ready() -> void:
	_is_touch = DisplayServer.is_touchscreen_available() or OS.has_feature("web_android") or OS.has_feature("web_ios")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	_build_card()

func _build_card() -> void:
	_card = PanelContainer.new()
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_card.custom_minimum_size = Vector2(560, 0)
	_card.add_theme_stylebox_override("panel", UITheme.make_panel_style(
		Color("#2b1911", 0.96), UITheme.COL_GOLD, 3, 12, 18, 12
	))
	add_child(_card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_card.add_child(vb)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(top_hb)

	_step_lbl = Label.new()
	_step_lbl.text = "ОБУЧЕНИЕ · ШАГ 1/5"
	_step_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_step_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_step_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	_step_lbl.add_theme_font_size_override("font_size", 13)
	_step_lbl.add_theme_color_override("font_color", UITheme.COL_CYAN)
	top_hb.add_child(_step_lbl)

	_skip_btn = Button.new()
	_skip_btn.text = "Пропустить обучение"
	_skip_btn.focus_mode = Control.FOCUS_NONE
	_skip_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_skip_btn.custom_minimum_size = Vector2(170, 34 if _is_touch else 30)
	_skip_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(_skip_btn, Color("#3d2219"), Color("#8c5e42"), 13, UITheme.COL_TEXT_MUTED)
	_skip_btn.pressed.connect(skip_tutorial)
	top_hb.add_child(_skip_btn)

	_title_lbl = Label.new()
	_title_lbl.text = "Заказ первого гостя"
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_title_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	_title_lbl.add_theme_font_size_override("font_size", 19 if _is_touch else 18)
	_title_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	vb.add_child(_title_lbl)

	_body_lbl = Label.new()
	_body_lbl.text = ""
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_body_lbl.add_theme_font_override("font", UITheme.get_font_regular())
	_body_lbl.add_theme_font_size_override("font_size", 16 if _is_touch else 15)
	_body_lbl.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
	vb.add_child(_body_lbl)

	_next_btn = Button.new()
	_next_btn.text = "Понятно, приступим →"
	_next_btn.focus_mode = Control.FOCUS_NONE
	_next_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_next_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	_next_btn.custom_minimum_size = Vector2(210, 42 if _is_touch else 36)
	_next_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(_next_btn, Color("#5e3916"), UITheme.COL_GOLD, 15, Color("#fff7de"))
	_next_btn.pressed.connect(func() -> void:
		if current_step == Step.READ_REQUEST:
			advance_to_step(Step.PLACE_SOURCE)
	)
	vb.add_child(_next_btn)

func is_active() -> bool:
	return visible and current_step != Step.NONE

func start_tutorial(targets: Dictionary) -> void:
	_store_targets_map(targets)
	visible = true
	advance_to_step(Step.READ_REQUEST)

var _targets_map: Dictionary = {}

func _store_targets_map(targets: Dictionary) -> void:
	_targets_map = targets

func update_targets(targets: Dictionary) -> void:
	_targets_map = targets
	if is_active():
		_refresh_step_visuals()

func advance_to_step(step: int) -> void:
	current_step = step
	_refresh_step_visuals()
	if _card != null:
		_card.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(_card, "modulate:a", 1.0, 0.20).set_ease(Tween.EASE_OUT)

func _refresh_step_visuals() -> void:
	_target_controls.clear()
	_next_btn.visible = false

	match current_step:
		Step.READ_REQUEST:
			_step_lbl.text = "ОБУЧЕНИЕ · ШАГ 1 ИЗ 5"
			_title_lbl.text = "Прочитай просьбу гостя"
			_body_lbl.text = "Борис хочет тихо открыть замок кладовки — без грохота и дыма. Внимательно читай пожелания каждого клиента!"
			_next_btn.visible = true
			_add_target_by_key("bubble")
			_position_card("middle")

		Step.PLACE_SOURCE:
			_step_lbl.text = "ОБУЧЕНИЕ · ШАГ 2 ИЗ 5"
			_title_lbl.text = "Поставь руну Источника"
			var verb: String = "Коснись" if _is_touch else "Нажми"
			_body_lbl.text = "Выбери бирюзовую руну Источника в лотке внизу (например, «Сосуд маны») и %s на клетку свитка 4×4." % verb.to_lower()
			_add_target_by_key("tray")
			_add_target_by_key("grid")
			_position_card("top")

		Step.CONNECT_CHAIN:
			_step_lbl.text = "ОБУЧЕНИЕ · ШАГ 3 ИЗ 5"
			_title_lbl.text = "Соедини Модификатор и Эффект"
			_body_lbl.text = "Добавь Модификатор («Фокус» или «Тишина») и Эффект («Огонь» или «Толчок») по направлению стрелки. Нажми на поставленную руну, чтобы повернуть стрелку на 90°."
			_add_target_by_key("grid")
			_add_target_by_key("tray")
			_position_card("top")

		Step.TEST_SCROLL:
			_step_lbl.text = "ОБУЧЕНИЕ · ШАГ 4 ИЗ 5"
			_title_lbl.text = "Проверь схему свитка"
			_body_lbl.text = "Отлично, цепь замкнулась! Взгляни на «Теги свитка» под сеткой и нажми «Проверить», чтобы пустить пробный импульс маны."
			_add_target_by_key("tags")
			_add_target_by_key("test_btn")
			_position_card("top")

		Step.SELL_SCROLL:
			_step_lbl.text = "ОБУЧЕНИЕ · ШАГ 5 ИЗ 5"
			_title_lbl.text = "Запечатай и продай свиток"
			_body_lbl.text = "Свиток готов! Нажми «Продать свиток», чтобы поставить сургучную печать и вручить заказ Борису."
			_add_target_by_key("sell_btn")
			_position_card("top")

		_:
			visible = false
	queue_redraw()

func _add_target_by_key(key: String) -> void:
	if _targets_map.has(key):
		var c: Variant = _targets_map[key]
		if c is Control and is_instance_valid(c):
			_target_controls.append(c)

func _position_card(zone: String) -> void:
	if _card == null:
		return
	_card.reset_size()
	if zone == "top":
		_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_card.offset_left = -286
		_card.offset_right = 286
		_card.offset_top = 86
		_card.offset_bottom = 248
	elif zone == "middle":
		_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_card.offset_left = -286
		_card.offset_right = 286
		_card.offset_top = -90
		_card.offset_bottom = 110
	else:
		_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		_card.offset_left = -286
		_card.offset_right = 286
		_card.offset_top = -280
		_card.offset_bottom = -120

func finish_tutorial() -> void:
	current_step = Step.NONE
	_target_controls.clear()
	visible = false
	queue_redraw()
	tutorial_finished.emit()

func skip_tutorial() -> void:
	current_step = Step.NONE
	_target_controls.clear()
	visible = false
	queue_redraw()
	tutorial_skipped.emit()

func _process(delta: float) -> void:
	if not is_active():
		return
	_time += delta
	queue_redraw()

func _draw() -> void:
	if not is_active():
		return
	var pulse: float = 0.5 + 0.5 * sin(_time * 5.2)
	var expand: float = floor(2.0 + pulse * 4.0)
	var gold_outer := Color(UITheme.COL_GOLD.r, UITheme.COL_GOLD.g, UITheme.COL_GOLD.b, 0.55 + 0.40 * pulse)
	var cyan_inner := Color(UITheme.COL_CYAN.r, UITheme.COL_CYAN.g, UITheme.COL_CYAN.b, 0.45 + 0.35 * pulse)

	for idx in range(_target_controls.size()):
		var ctrl: Control = _target_controls[idx]
		if not is_instance_valid(ctrl) or not ctrl.is_visible_in_tree():
			continue
		var gr: Rect2 = ctrl.get_global_rect()
		if gr.size.x < 8.0 or gr.size.y < 8.0:
			continue
		var local_pos: Vector2 = gr.position - global_position
		var r := Rect2(
			floor(local_pos.x - expand),
			floor(local_pos.y - expand),
			floor(gr.size.x + expand * 2.0),
			floor(gr.size.y + expand * 2.0)
		)
		# Crisp pixel-art double highlight frame
		_draw_pixel_frame(r, 3, gold_outer)
		var inner_r := Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 6))
		_draw_pixel_frame(inner_r, 2, cyan_inner)

		# Pixel corner stars on primary highlight
		if idx == 0:
			var sc := Color(1.0, 0.96, 0.80, 0.85 + 0.15 * pulse)
			_draw_pixel_star(r.position, 4, 2, sc)
			_draw_pixel_star(Vector2(r.end.x, r.position.y), 4, 2, sc)
			_draw_pixel_star(Vector2(r.position.x, r.end.y), 4, 2, sc)
			_draw_pixel_star(r.end, 4, 2, sc)

			# Bouncing pointer triangle above the primary target
			var bounce_y: float = floor(sin(_time * 6.5) * 5.0)
			var cx: float = floor(r.position.x + r.size.x * 0.5)
			var tip_y: float = floor(r.position.y - 6.0 + bounce_y)
			if tip_y > 24.0:
				var pts := PackedVector2Array([
					Vector2(cx, tip_y),
					Vector2(cx - 10.0, tip_y - 12.0),
					Vector2(cx + 10.0, tip_y - 12.0),
				])
				draw_colored_polygon(pts, UITheme.COL_GOLD)

func _draw_pixel_frame(rect: Rect2, border_px: int, col: Color) -> void:
	var x: float = floor(rect.position.x)
	var y: float = floor(rect.position.y)
	var w: float = floor(rect.size.x)
	var h: float = floor(rect.size.y)
	var b: float = float(maxi(1, border_px))
	if w <= b * 2.0 or h <= b * 2.0:
		return
	draw_rect(Rect2(x, y, w, b), col)
	draw_rect(Rect2(x, y + h - b, w, b), col)
	draw_rect(Rect2(x, y + b, b, h - b * 2.0), col)
	draw_rect(Rect2(x + w - b, y + b, b, h - b * 2.0), col)

func _draw_pixel_star(center: Vector2, arm_len: int, core_px: int, col: Color) -> void:
	var cx: float = floor(center.x)
	var cy: float = floor(center.y)
	var c: float = float(maxi(1, core_px))
	var half_c: float = floor(c * 0.5)
	var a: float = float(maxi(1, arm_len))
	draw_rect(Rect2(cx - half_c - a, cy - half_c, c + a * 2.0, c), col)
	draw_rect(Rect2(cx - half_c, cy - half_c - a, c, c + a * 2.0), col)
	draw_rect(Rect2(cx - half_c, cy - half_c, c, c), Color(1.0, 0.99, 0.90, col.a))
