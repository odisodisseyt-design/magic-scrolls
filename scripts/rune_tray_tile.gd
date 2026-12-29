class_name RuneTrayTile
extends PanelContainer

signal tile_selected(rune_id: String)

var rune_data: Dictionary = {}
var is_selected: bool = false
var is_storm_boosted: bool = false
var _is_touch: bool = false

var _normal_style: StyleBoxFlat
var _selected_style: StyleBoxFlat
var _storm_style: StyleBoxFlat
var _icon: TextureRect
var _storm_badge: Label
var _bob_time: float = 0.0
var _hover_tween: Tween
var _tray_scroll_ref: KineticRuneTrayScroll = null


class KineticRuneTrayScroll extends ScrollContainer:
	# One-finger touch/mouse horizontal swipe scrolling with kinetic inertia
	# so players can effortlessly flick through all 29 runes without accidentally
	# placing or dragging a rune while scrolling.
	var _pointer_down: bool = false
	var _swiping: bool = false
	var _start_pos: Vector2 = Vector2.ZERO
	var _last_x: float = 0.0
	var _velocity: float = 0.0
	var _swipe_block_timer: float = 0.0
	var input_blocked_cb: Callable = Callable()

	func is_swiping_or_blocked() -> bool:
		return _swiping or _swipe_block_timer > 0.0

	func _process(delta: float) -> void:
		if _swipe_block_timer > 0.0:
			_swipe_block_timer = maxf(0.0, _swipe_block_timer - delta)
		if not _pointer_down and absf(_velocity) > 8.0:
			var next_s: float = float(scroll_horizontal) + _velocity * delta
			var max_s: int = _get_max_scroll()
			scroll_horizontal = clampi(int(round(next_s)), 0, max_s)
			if scroll_horizontal <= 0 or scroll_horizontal >= max_s:
				_velocity = 0.0
			else:
				_velocity = lerpf(_velocity, 0.0, clampf(delta * 8.5, 0.0, 1.0))

	func _get_max_scroll() -> int:
		var hbar := get_h_scroll_bar()
		if hbar != null:
			return maxi(0, int(hbar.max_value - hbar.page))
		return 3000

	func _input(event: InputEvent) -> void:
		if not is_visible_in_tree():
			_pointer_down = false
			_swiping = false
			return
		if input_blocked_cb.is_valid() and bool(input_blocked_cb.call()):
			_pointer_down = false
			_swiping = false
			return
		if get_viewport().gui_is_dragging():
			_pointer_down = false
			_swiping = false
			return
		# Avoid double-handling touch events that Godot emulates as mouse events
		if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
			return

		var rect: Rect2 = get_global_rect()

		# Desktop mouse wheel scrolls the rune tray horizontally
		if event is InputEventMouseButton and event.pressed and rect.has_point(event.position):
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				scroll_horizontal = maxi(0, scroll_horizontal - 110)
				get_viewport().set_input_as_handled()
				return
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				scroll_horizontal = mini(_get_max_scroll(), scroll_horizontal + 110)
				get_viewport().set_input_as_handled()
				return

		if event is InputEventScreenTouch:
			if event.pressed:
				if rect.has_point(event.position):
					_pointer_down = true
					_swiping = false
					_start_pos = event.position
					_last_x = event.position.x
					_velocity = 0.0
			else:
				if _pointer_down:
					if _swiping:
						_swipe_block_timer = 0.14
						get_viewport().set_input_as_handled()
					_pointer_down = false
					_swiping = false
		elif event is InputEventScreenDrag and _pointer_down:
			_handle_drag_motion(event.position)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if rect.has_point(event.position):
					_pointer_down = true
					_swiping = false
					_start_pos = event.position
					_last_x = event.position.x
					_velocity = 0.0
			else:
				if _pointer_down:
					if _swiping:
						_swipe_block_timer = 0.12
						get_viewport().set_input_as_handled()
					_pointer_down = false
					_swiping = false
		elif event is InputEventMouseMotion and _pointer_down:
			if (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
				_handle_drag_motion(event.position)
			else:
				_pointer_down = false
				_swiping = false

	func _handle_drag_motion(pos: Vector2) -> void:
		var total_dx: float = absf(pos.x - _start_pos.x)
		var total_dy: float = absf(pos.y - _start_pos.y)
		if not _swiping:
			# Only enter horizontal swipe mode if moving clearly sideways (not dragging a rune up onto the grid)
			if total_dx > 12.0 and total_dx >= total_dy * 1.15:
				_swiping = true
				_last_x = pos.x
				get_viewport().set_input_as_handled()
			return

		var dx: float = pos.x - _last_x
		_last_x = pos.x
		var max_s: int = _get_max_scroll()
		scroll_horizontal = clampi(scroll_horizontal - int(round(dx)), 0, max_s)
		var instant_vel: float = clampf(-dx * 60.0, -1800.0, 1800.0)
		_velocity = lerpf(_velocity, instant_vel, 0.45)
		get_viewport().set_input_as_handled()


func set_tray_scroll(scroll_ref: KineticRuneTrayScroll) -> void:
	_tray_scroll_ref = scroll_ref

func setup(data: Dictionary, is_touch: bool) -> void:
	rune_data = data
	_is_touch = is_touch
	var tile_w: int = 104 if is_touch else 94
	var tile_h: int = 106 if is_touch else 96
	custom_minimum_size = Vector2(tile_w, tile_h)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_bob_time = randf() * TAU

	var accent: Color = data["color"]
	var cat: String = String(data.get("category", ""))
	var stone_bg := Color("#3d2f28")
	if cat == RuneData.CAT_SOURCE:
		stone_bg = Color("#28393e")
	elif cat == RuneData.CAT_MODIFIER:
		stone_bg = Color("#4a3620")
	elif cat == RuneData.CAT_EFFECT:
		stone_bg = Color("#4a2920")

	_normal_style = UITheme.make_stone_tile_style(stone_bg, accent.darkened(0.2), 2, 5, 4)
	_selected_style = UITheme.make_stone_tile_style(stone_bg.lightened(0.18), UITheme.COL_GOLD, 3, 5, 4)
	_storm_style = UITheme.make_stone_tile_style(Color("#1f3b4a"), Color("#5ae8ff"), 3, 5, 4)
	add_theme_stylebox_override("panel", _normal_style)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vb)

	var bar := ColorRect.new()
	bar.custom_minimum_size = Vector2(0, 4)
	bar.color = accent
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(bar)

	var icon_wrap := Control.new()
	icon_wrap.custom_minimum_size = Vector2(56 if is_touch else 54, 56 if is_touch else 54)
	icon_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(icon_wrap)

	_icon = TextureRect.new()
	_icon.texture = UITheme.get_sheet_cell(data["sheet"], int(data["cols"]), int(data["index"]))
	_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_wrap.add_child(_icon)

	_storm_badge = Label.new()
	_storm_badge.text = "⚡"
	_storm_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_storm_badge.offset_left = -18
	_storm_badge.offset_bottom = 18
	UITheme.set_font_size(_storm_badge, 14)
	_storm_badge.add_theme_color_override("font_color", Color("#78f0ff"))
	_storm_badge.visible = false
	_storm_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_wrap.add_child(_storm_badge)

	var lbl := Label.new()
	lbl.text = String(data["short"])
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(lbl, 15 if is_touch else 14)
	lbl.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.88))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(lbl)

	mouse_entered.connect(_on_hover_enter)
	mouse_exited.connect(_on_hover_exit)

func _process(delta: float) -> void:
	if _icon == null:
		return
	if is_selected or is_storm_boosted:
		_bob_time += delta * (4.2 if is_selected else 2.8)
		_icon.position.y = sin(_bob_time) * (2.8 if is_selected else 1.8)
	else:
		_icon.position.y = 0.0

func _on_hover_enter() -> void:
	pivot_offset = size * 0.5
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.tween_property(self, "scale", Vector2(1.06, 1.06), 0.10).set_ease(Tween.EASE_OUT)

func _on_hover_exit() -> void:
	pivot_offset = size * 0.5
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.tween_property(self, "scale", Vector2.ONE, 0.10).set_ease(Tween.EASE_OUT)

func set_selected(sel: bool) -> void:
	is_selected = sel
	_refresh_style()
	if is_selected:
		pivot_offset = size * 0.5
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2(1.08, 1.08), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "scale", Vector2.ONE, 0.12)

func set_storm_boost(active: bool) -> void:
	var rid: String = String(rune_data.get("id", ""))
	is_storm_boosted = active and (rid == "water" or rid == "lightning" or rid == "storm_charge")
	if _storm_badge != null:
		_storm_badge.visible = is_storm_boosted
	_refresh_style()

func _refresh_style() -> void:
	if is_selected:
		add_theme_stylebox_override("panel", _selected_style)
	elif is_storm_boosted:
		add_theme_stylebox_override("panel", _storm_style)
	else:
		add_theme_stylebox_override("panel", _normal_style)

func _gui_input(event: InputEvent) -> void:
	if _tray_scroll_ref != null and _tray_scroll_ref.is_swiping_or_blocked():
		return
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		SaveManager.trigger_haptic(14)
		tile_selected.emit(String(rune_data["id"]))

func _get_drag_data(_at_position: Vector2) -> Variant:
	if _tray_scroll_ref != null and _tray_scroll_ref.is_swiping_or_blocked():
		return null
	tile_selected.emit(String(rune_data["id"]))
	# Glowing pixel-art drag preview lifted slightly above thumb on touchscreens
	var holder := Control.new()
	var wrap := PanelContainer.new()
	var accent: Color = rune_data["color"]
	wrap.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(accent.r * 0.25, accent.g * 0.25, accent.b * 0.25, 0.78), accent.lightened(0.25), 3, 12, 6, 6))
	var preview := TextureRect.new()
	preview.texture = UITheme.get_sheet_cell(rune_data["sheet"], int(rune_data["cols"]), int(rune_data["index"]))
	var p_sz: float = 76.0 if _is_touch else 68.0
	preview.custom_minimum_size = Vector2(p_sz, p_sz)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.modulate = Color(1.18, 1.18, 1.22, 0.96)
	wrap.add_child(preview)
	wrap.position = Vector2(-p_sz * 0.5, -p_sz * (0.95 if _is_touch else 0.55))
	holder.add_child(wrap)
	set_drag_preview(holder)
	return {"rune_id": String(rune_data["id"])}
