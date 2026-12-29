class_name RuneSlot
extends PanelContainer

signal slot_tapped(grid_pos: Vector2i)
signal slot_remove_requested(grid_pos: Vector2i)
signal slot_dropped_rune(grid_pos: Vector2i, rune_id: String)

var grid_pos: Vector2i = Vector2i.ZERO
var rune_id: String = ""
var rune_rot: int = 0
var is_powered: bool = false

var _icon_rect: TextureRect
var _name_lbl: Label
var _arrow_lbl: Label
var _remove_btn: Button
var _glow_overlay: Control
var _base_style: StyleBoxFlat
var _powered_style: StyleBoxFlat
var _empty_style: StyleBoxFlat
var _drag_hover_style: StyleBoxFlat
var _pop_tween: Tween
var _pulse_time: float = 0.0
var _is_drag_hovered: bool = false
var _is_effect_rune: bool = false
var _connect_pulse: float = 0.0
var _connect_is_effect: bool = false
var _glow_dirty: bool = false

func _ready() -> void:
	var touch_dev: bool = DisplayServer.is_touchscreen_available() or OS.has_feature("web_android") or OS.has_feature("web_ios")
	custom_minimum_size = Vector2(92, 78)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP

	# Embossed warm parchment recess for empty slots
	_empty_style = StyleBoxFlat.new()
	_empty_style.bg_color = Color(0.60, 0.48, 0.33, 0.24)
	_empty_style.border_color = Color(0.49, 0.36, 0.22, 0.48)
	_empty_style.set_border_width_all(2)
	_empty_style.set_corner_radius_all(6)
	_empty_style.set_content_margin_all(4)

	# Highlighted slot border when dragging a rune over it
	_drag_hover_style = StyleBoxFlat.new()
	_drag_hover_style.bg_color = Color(0.24, 0.56, 0.62, 0.36)
	_drag_hover_style.border_color = UITheme.COL_GOLD
	_drag_hover_style.set_border_width_all(3)
	_drag_hover_style.set_corner_radius_all(8)
	_drag_hover_style.set_content_margin_all(4)

	# Carved stone / amber tile resting on the parchment scroll
	_base_style = UITheme.make_stone_tile_style(Color("#3b281c"), Color("#b88a44"), 2, 4, 4)
	_powered_style = UITheme.make_stone_tile_style(Color("#432e20"), UITheme.COL_CYAN, 3, 4, 4)
	add_theme_stylebox_override("panel", _empty_style)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_glow_overlay = Control.new()
	_glow_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow_overlay.draw.connect(_draw_glow_overlay)
	root.add_child(_glow_overlay)

	_icon_rect = TextureRect.new()
	_icon_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_icon_rect.offset_left = 10
	_icon_rect.offset_right = -10
	_icon_rect.offset_top = 4
	_icon_rect.offset_bottom = -19
	_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_icon_rect)

	_name_lbl = Label.new()
	_name_lbl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_name_lbl.offset_top = -20
	_name_lbl.offset_bottom = -1
	_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_name_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_name_lbl, 13)
	_name_lbl.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
	_name_lbl.add_theme_constant_override("outline_size", 3)
	_name_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_name_lbl)

	_arrow_lbl = Label.new()
	_arrow_lbl.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_arrow_lbl.offset_left = 3
	_arrow_lbl.offset_top = 0
	_arrow_lbl.offset_right = 28
	_arrow_lbl.offset_bottom = 26
	_arrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arrow_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_arrow_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_arrow_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_arrow_lbl, 18)
	_arrow_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	_arrow_lbl.add_theme_constant_override("outline_size", 3)
	_arrow_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	_arrow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_arrow_lbl)

	var rem_sz: float = 30.0 if touch_dev else 24.0
	_remove_btn = Button.new()
	_remove_btn.text = "×"
	_remove_btn.focus_mode = Control.FOCUS_NONE
	_remove_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_remove_btn.offset_left = -rem_sz
	_remove_btn.offset_top = 1
	_remove_btn.offset_right = -1
	_remove_btn.offset_bottom = rem_sz
	_remove_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_remove_btn.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_remove_btn, 16 if touch_dev else 14)
	_remove_btn.add_theme_color_override("font_color", Color("#ffd6d0"))
	_remove_btn.add_theme_stylebox_override("normal", UITheme.make_panel_style(Color("#6e231e", 0.92), Color("#b84b44"), 1, 6, 0, 0))
	_remove_btn.add_theme_stylebox_override("hover", UITheme.make_panel_style(Color("#942d26"), Color("#ff7a70"), 1, 6, 0, 0))
	_remove_btn.add_theme_stylebox_override("pressed", UITheme.make_panel_style(Color("#541915"), UITheme.COL_GOLD, 1, 6, 0, 0))
	_remove_btn.visible = false
	_remove_btn.pressed.connect(func() -> void: slot_remove_requested.emit(grid_pos))
	root.add_child(_remove_btn)

	mouse_exited.connect(_clear_drag_hover)

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_clear_drag_hover()

func _clear_drag_hover() -> void:
	if _is_drag_hovered:
		_is_drag_hovered = false
		_refresh()

func trigger_connect_pulse(is_effect_activation: bool = false) -> void:
	_connect_pulse = 1.0
	_connect_is_effect = is_effect_activation
	_glow_dirty = true
	if _glow_overlay != null:
		_glow_overlay.queue_redraw()

func _draw_glow_overlay() -> void:
	if _glow_overlay == null:
		return
	if rune_id.is_empty() or (not is_powered and _connect_pulse <= 0.0):
		return
	var w: float = floor(_glow_overlay.size.x)
	var h: float = floor(_glow_overlay.size.y)
	if w < 8.0 or h < 8.0:
		return

	if is_powered:
		var wave: float = 0.5 + 0.5 * sin(_pulse_time * 4.4 + float(grid_pos.x * 2 + grid_pos.y))
		var base_col: Color = UITheme.COL_AMBER.lerp(UITheme.COL_GOLD, 0.55) if _is_effect_rune else UITheme.COL_GOLD.lerp(UITheme.COL_CYAN, 0.35)
		var fill_a: float = (0.10 + 0.09 * wave) if _is_effect_rune else (0.07 + 0.07 * wave)
		_glow_overlay.draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color(base_col.r, base_col.g, base_col.b, fill_a))

		var rim_a: float = (0.38 + 0.24 * wave) if _is_effect_rune else (0.28 + 0.20 * wave)
		var rim_col := Color(base_col.r, base_col.g, base_col.b, rim_a)
		_glow_overlay.draw_rect(Rect2(0.0, 0.0, w, 2.0), rim_col)
		_glow_overlay.draw_rect(Rect2(0.0, h - 2.0, w, 2.0), rim_col)
		_glow_overlay.draw_rect(Rect2(0.0, 2.0, 2.0, h - 4.0), rim_col)
		_glow_overlay.draw_rect(Rect2(w - 2.0, 2.0, 2.0, h - 4.0), rim_col)

	if _connect_pulse > 0.0:
		var p: float = _connect_pulse
		var flash_col: Color = UITheme.COL_GOLD if _connect_is_effect else UITheme.COL_AMBER.lerp(UITheme.COL_GOLD, 0.6)
		_glow_overlay.draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color(flash_col.r, flash_col.g, flash_col.b, (0.34 if _connect_is_effect else 0.24) * p))
		var b_col := Color(1.0, 0.94, 0.72, (0.90 if _connect_is_effect else 0.75) * p)
		_glow_overlay.draw_rect(Rect2(0.0, 0.0, w, 2.0), b_col)
		_glow_overlay.draw_rect(Rect2(0.0, h - 2.0, w, 2.0), b_col)
		_glow_overlay.draw_rect(Rect2(0.0, 2.0, 2.0, h - 4.0), b_col)
		_glow_overlay.draw_rect(Rect2(w - 2.0, 2.0, 2.0, h - 4.0), b_col)
		# Crisp 2x2 pixel corner glints
		_glow_overlay.draw_rect(Rect2(2.0, 2.0, 2.0, 2.0), b_col)
		_glow_overlay.draw_rect(Rect2(w - 4.0, 2.0, 2.0, 2.0), b_col)
		_glow_overlay.draw_rect(Rect2(2.0, h - 4.0, 2.0, 2.0), b_col)
		_glow_overlay.draw_rect(Rect2(w - 4.0, h - 4.0, 2.0, 2.0), b_col)

func _process(delta: float) -> void:
	if _connect_pulse > 0.0:
		_connect_pulse = maxf(0.0, _connect_pulse - delta * (1.15 if _connect_is_effect else 1.55))
		_glow_dirty = true

	if is_powered and not rune_id.is_empty():
		_pulse_time += delta
		var wave: float = sin(_pulse_time * 4.5 + float(grid_pos.x + grid_pos.y))
		var g: float = 0.96 + 0.14 * wave + _connect_pulse * (0.28 if _connect_is_effect else 0.18)
		_icon_rect.modulate = Color(g * (1.06 if _is_effect_rune else 1.02), g * 1.03, g * (0.98 if _is_effect_rune else 1.06), 1.0)
		if _glow_overlay != null:
			_glow_overlay.queue_redraw()
		_glow_dirty = true
	else:
		if _icon_rect != null and _icon_rect.modulate != Color(1, 1, 1, 1):
			_icon_rect.modulate = Color(1, 1, 1, 1)
		if _glow_dirty and _glow_overlay != null:
			_glow_overlay.queue_redraw()
			_glow_dirty = _connect_pulse > 0.0

func play_socket_pop() -> void:
	pivot_offset = size * 0.5
	if _pop_tween != null and _pop_tween.is_valid():
		_pop_tween.kill()
	scale = Vector2(0.80, 0.80)
	_pop_tween = create_tween()
	_pop_tween.tween_property(self, "scale", Vector2(1.08, 1.08), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pop_tween.tween_property(self, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT)

func set_cell_data(new_id: String, new_rot: int, powered: bool) -> void:
	var changed: bool = (new_id != rune_id) or (new_rot != rune_rot)
	var rotated_only: bool = (new_id == rune_id) and (new_rot != rune_rot) and not new_id.is_empty()
	rune_id = new_id
	rune_rot = new_rot
	is_powered = powered
	_refresh()
	if changed and not rune_id.is_empty():
		play_socket_pop()
		if rotated_only and _arrow_lbl != null:
			_arrow_lbl.pivot_offset = _arrow_lbl.size * 0.5
			var atw := create_tween()
			atw.tween_property(_arrow_lbl, "scale", Vector2(1.38, 1.38), 0.08).set_ease(Tween.EASE_OUT)
			atw.tween_property(_arrow_lbl, "scale", Vector2.ONE, 0.14).set_ease(Tween.EASE_OUT)

func _refresh() -> void:
	if rune_id.is_empty():
		_is_effect_rune = false
		_connect_pulse = 0.0
		_icon_rect.texture = null
		_name_lbl.text = ""
		_arrow_lbl.text = ""
		_remove_btn.visible = false
		add_theme_stylebox_override("panel", _drag_hover_style if _is_drag_hovered else _empty_style)
		if _glow_overlay != null:
			_glow_overlay.queue_redraw()
		return

	var rdata: Dictionary = RuneData.get_rune_by_id(rune_id)
	if rdata.is_empty():
		_is_effect_rune = false
		_connect_pulse = 0.0
		_icon_rect.texture = null
		_name_lbl.text = ""
		_arrow_lbl.text = ""
		_remove_btn.visible = false
		add_theme_stylebox_override("panel", _empty_style)
		if _glow_overlay != null:
			_glow_overlay.queue_redraw()
		return
	_icon_rect.texture = UITheme.get_sheet_cell(rdata["sheet"], int(rdata["cols"]), int(rdata["index"]))
	_name_lbl.text = String(rdata["short"])
	_remove_btn.visible = true

	var cat: String = String(rdata["category"])
	_is_effect_rune = (cat == RuneData.CAT_EFFECT)
	if _is_effect_rune:
		_arrow_lbl.offset_right = 28
		UITheme.set_font_size(_arrow_lbl, 18)
		_arrow_lbl.text = "✦"
		_arrow_lbl.add_theme_color_override("font_color", UITheme.COL_AMBER)
	else:
		var arrows := ["→", "↓", "←", "↑"]
		var out_dirs: Array[int] = RuneData.get_output_dirs(rune_id, rune_rot)
		if out_dirs.size() >= 2:
			_arrow_lbl.offset_right = 42
			UITheme.set_font_size(_arrow_lbl, 14)
			_arrow_lbl.text = arrows[out_dirs[0] % 4] + arrows[out_dirs[1] % 4]
		elif out_dirs.size() == 1:
			_arrow_lbl.offset_right = 28
			UITheme.set_font_size(_arrow_lbl, 18)
			_arrow_lbl.text = arrows[out_dirs[0] % 4]
		else:
			_arrow_lbl.text = ""
		_arrow_lbl.add_theme_color_override("font_color", UITheme.COL_CYAN if is_powered else UITheme.COL_GOLD)

	if _is_drag_hovered:
		add_theme_stylebox_override("panel", _drag_hover_style)
	elif is_powered:
		add_theme_stylebox_override("panel", _powered_style)
	else:
		add_theme_stylebox_override("panel", _base_style)

	if _glow_overlay != null:
		_glow_overlay.queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			pivot_offset = size * 0.5
			if _pop_tween != null and _pop_tween.is_valid():
				_pop_tween.kill()
			scale = Vector2(0.94, 0.94)
			_pop_tween = create_tween()
			_pop_tween.tween_property(self, "scale", Vector2.ONE, 0.10).set_ease(Tween.EASE_OUT)
			slot_tapped.emit(grid_pos)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if not rune_id.is_empty():
				slot_remove_requested.emit(grid_pos)
				accept_event()

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	var ok: bool = data is Dictionary and data.has("rune_id")
	if ok and not _is_drag_hovered:
		_is_drag_hovered = true
		_refresh()
	return ok

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	_is_drag_hovered = false
	if data is Dictionary and data.has("rune_id"):
		slot_dropped_rune.emit(grid_pos, String(data["rune_id"]))
