class_name CircuitOverlay
extends Control

# Draws animated pulsing mana streams (glowing circuit lines flowing from Source through
# Modifiers to Effect), directional chevrons, sizzling test-pulse energy waves, warm
# connection glow pulses, and crisp integer-aligned pixel particles on top of the
# 4x4 / 5x5 / 6x6 rune grid.

const MAX_PARTICLES := 140
const LINK_PULSE_DURATION := 0.72
const COL_SPARK_CREAM := Color("#fff5d6")

var grid_size: int = 4
var slot_nodes: Array = []
var links: Array[Dictionary] = []
var pulse_paths: Array = []
var pulse_timer: float = 0.0
var pulse_duration: float = 0.0
var sizzle_timer: float = 0.0
var time_acc: float = 0.0
var particles: Array[Dictionary] = []
var link_pulses: Dictionary = {}
var slot_pulses: Array[Dictionary] = []
var active_effect_cells: Array[Vector2i] = []
var _ambient_mote_timer: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func set_links(new_links: Array[Dictionary]) -> void:
	links = new_links
	queue_redraw()

func set_active_effects(effect_cells: Array[Vector2i]) -> void:
	active_effect_cells = effect_cells

func clear_effects() -> void:
	link_pulses.clear()
	slot_pulses.clear()
	particles.clear()
	active_effect_cells.clear()
	pulse_paths = []
	pulse_timer = 0.0
	sizzle_timer = 0.0
	queue_redraw()

func _add_particle(pt: Dictionary) -> void:
	if particles.size() >= MAX_PARTICLES:
		particles.pop_front()
	particles.append(pt)

func _pick_magic_spark_color(accent: Color = Color(0, 0, 0, 0)) -> Color:
	var r: float = randf()
	if accent.a > 0.01 and r < 0.28:
		return accent
	if r < 0.42:
		return UITheme.COL_GOLD
	if r < 0.72:
		return UITheme.COL_CYAN
	if r < 0.92:
		return UITheme.COL_AMBER
	return COL_SPARK_CREAM

func spawn_burst(grid_pos: Vector2i, color: Color, count: int = 12) -> void:
	var center: Vector2 = _get_slot_center(grid_pos)
	if center == Vector2.ZERO:
		return
	for i in range(count):
		var ang: float = randf() * TAU
		var spd: float = randf_range(34.0, 118.0)
		var ml: float = randf_range(0.32, 0.66)
		var sz: int = 2 + (randi() % 3)
		var p_col: Color = color if randf() < 0.65 else _pick_magic_spark_color()
		_add_particle({
			"pos": center + Vector2(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"gravity": Vector2(0.0, -14.0),
			"drag": 2.8,
			"life": ml,
			"max_life": ml,
			"size": sz,
			"color": p_col,
			"kind": "star" if (i % 4 == 0) else "pixel",
			"phase": randf() * TAU,
		})
	queue_redraw()

func trigger_slot_pulse(grid_pos: Vector2i, is_effect: bool = false, accent: Color = UITheme.COL_GOLD) -> void:
	var dur: float = 0.85 if is_effect else 0.56
	slot_pulses.append({
		"pos": grid_pos,
		"life": dur,
		"max_life": dur,
		"is_effect": is_effect,
		"color": accent,
	})
	queue_redraw()

func spawn_connection_effects(from_pos: Vector2i, to_pos: Vector2i) -> void:
	var edge_key := "%d,%d>%d,%d" % [from_pos.x, from_pos.y, to_pos.x, to_pos.y]
	link_pulses[edge_key] = LINK_PULSE_DURATION
	trigger_slot_pulse(from_pos, false, UITheme.COL_GOLD)
	trigger_slot_pulse(to_pos, false, UITheme.COL_AMBER)

	var a: Vector2 = _get_slot_center(from_pos)
	var b: Vector2 = _get_slot_center(to_pos)
	if a.distance_to(b) < 2.0:
		return

	var dir_vec: Vector2 = (b - a).normalized()
	var perp := Vector2(-dir_vec.y, dir_vec.x)
	var mid: Vector2 = a.lerp(b, 0.5)

	# Crisp pixel-art spark burst along the connection bridge
	for i in range(14):
		var t: float = randf_range(0.20, 0.80)
		var base_p: Vector2 = a.lerp(b, t) + perp * randf_range(-6.0, 6.0)
		var side_sign: float = -1.0 if (i % 2 == 0) else 1.0
		var v_perp: float = side_sign * randf_range(38.0, 108.0)
		var v_along: float = randf_range(-24.0, 64.0)
		var ml: float = randf_range(0.36, 0.70)
		var sz: int = 3 + (randi() % 3)
		_add_particle({
			"pos": base_p,
			"vel": perp * v_perp + dir_vec * v_along,
			"gravity": Vector2(0.0, -18.0),
			"drag": 2.7,
			"life": ml,
			"max_life": ml,
			"size": sz,
			"color": _pick_magic_spark_color(),
			"kind": "star" if (i % 3 == 0) else "pixel",
			"phase": randf() * TAU,
		})

	# Bright focal bridge ignition sparks right at the midpoint
	for i in range(5):
		var ang: float = randf() * TAU
		var ml: float = randf_range(0.30, 0.52)
		_add_particle({
			"pos": mid,
			"vel": Vector2(cos(ang), sin(ang)) * randf_range(30.0, 82.0),
			"gravity": Vector2(0.0, -12.0),
			"drag": 3.0,
			"life": ml,
			"max_life": ml,
			"size": 4,
			"color": COL_SPARK_CREAM if i == 0 else UITheme.COL_AMBER,
			"kind": "star",
			"phase": randf() * TAU,
		})

	# Rim sparks popping around the newly connected target slot
	var to_rect: Rect2 = _get_slot_rect(to_pos)
	var half_w: float = maxf(16.0, to_rect.size.x * 0.45)
	var half_h: float = maxf(14.0, to_rect.size.y * 0.45)
	for i in range(10):
		var ang: float = (float(i) / 10.0) * TAU + randf_range(-0.22, 0.22)
		var edge_p: Vector2 = b + Vector2(cos(ang) * half_w, sin(ang) * half_h)
		var ml: float = randf_range(0.34, 0.64)
		_add_particle({
			"pos": edge_p,
			"vel": Vector2(cos(ang), sin(ang)) * randf_range(32.0, 92.0),
			"gravity": Vector2(0.0, -18.0),
			"drag": 2.7,
			"life": ml,
			"max_life": ml,
			"size": 3 + (randi() % 3),
			"color": _pick_magic_spark_color(),
			"kind": "star" if (i % 3 == 0) else "pixel",
			"phase": randf() * TAU,
		})
	queue_redraw()

func spawn_effect_activation(grid_pos: Vector2i, accent_color: Color = UITheme.COL_GOLD) -> void:
	var center: Vector2 = _get_slot_center(grid_pos)
	if center == Vector2.ZERO:
		return
	trigger_slot_pulse(grid_pos, true, accent_color)

	var r: Rect2 = _get_slot_rect(grid_pos)
	var half_w: float = maxf(18.0, r.size.x * 0.50)
	var half_h: float = maxf(16.0, r.size.y * 0.50)

	# 1. Radiant 4-point pixel stars bursting from the activated Effect rune
	for i in range(10):
		var ang: float = (float(i) / 10.0) * TAU + randf_range(-0.16, 0.16)
		var spd: float = randf_range(54.0, 134.0)
		var ml: float = randf_range(0.50, 0.90)
		var col: Color = COL_SPARK_CREAM if (i % 4 == 0) else _pick_magic_spark_color(accent_color)
		_add_particle({
			"pos": center + Vector2(cos(ang) * half_w * 0.40, sin(ang) * half_h * 0.40),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"gravity": Vector2(0.0, -24.0),
			"drag": 2.3,
			"life": ml,
			"max_life": ml,
			"size": 4 if (i % 2 == 0) else 5,
			"color": col,
			"kind": "star",
			"phase": randf() * TAU,
		})

	# 2. Crisp pixel sparks fanning out around the Effect tile
	for i in range(12):
		var ang: float = randf() * TAU
		var spd: float = randf_range(44.0, 145.0)
		var ml: float = randf_range(0.38, 0.76)
		_add_particle({
			"pos": center + Vector2(randf_range(-half_w * 0.70, half_w * 0.70), randf_range(-half_h * 0.70, half_h * 0.70)),
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"gravity": Vector2(0.0, -14.0),
			"drag": 2.6,
			"life": ml,
			"max_life": ml,
			"size": 3 + (randi() % 3),
			"color": _pick_magic_spark_color(accent_color),
			"kind": "pixel",
			"phase": randf() * TAU,
		})

	# 3. Rising magical shimmer motes lingering briefly above the Effect tile
	for i in range(7):
		var ml: float = randf_range(0.65, 1.05)
		_add_particle({
			"pos": center + Vector2(randf_range(-half_w * 0.90, half_w * 0.90), randf_range(-half_h * 0.65, half_h * 0.5)),
			"vel": Vector2(randf_range(-16.0, 16.0), randf_range(-38.0, -18.0)),
			"gravity": Vector2(0.0, -12.0),
			"drag": 1.1,
			"life": ml,
			"max_life": ml,
			"size": 3 + (i % 2),
			"color": UITheme.COL_GOLD if (i % 2 == 0) else UITheme.COL_CYAN,
			"kind": "shimmer",
			"phase": randf() * TAU,
		})
	queue_redraw()

func play_test_pulse(paths: Array) -> void:
	pulse_paths = paths
	pulse_duration = 1.15
	pulse_timer = pulse_duration
	sizzle_timer = 1.25
	for p in paths:
		for cell_pos in p:
			spawn_burst(cell_pos, UITheme.COL_CYAN, 8)
		if not p.is_empty():
			spawn_effect_activation(p[p.size() - 1], UITheme.COL_GOLD)

func _process(delta: float) -> void:
	time_acc += delta
	var need_redraw := not links.is_empty()

	if pulse_timer > 0.0:
		pulse_timer = maxf(0.0, pulse_timer - delta)
		need_redraw = true

	if sizzle_timer > 0.0:
		sizzle_timer = maxf(0.0, sizzle_timer - delta)
		need_redraw = true
		# Emit continuous sizzling sparks across active cells during "Проверить"
		if randf() < delta * 26.0 and not pulse_paths.is_empty():
			var p: Array = pulse_paths[randi() % pulse_paths.size()]
			if not p.is_empty():
				var cell_pos: Vector2i = p[randi() % p.size()]
				spawn_burst(cell_pos, UITheme.COL_GOLD if randf() < 0.45 else UITheme.COL_CYAN, 2)

	if not link_pulses.is_empty():
		need_redraw = true
		var expired_keys: Array[String] = []
		for k in link_pulses.keys():
			var rem: float = float(link_pulses[k]) - delta
			if rem <= 0.0:
				expired_keys.append(String(k))
			else:
				link_pulses[k] = rem
		for ek in expired_keys:
			link_pulses.erase(ek)

	if not slot_pulses.is_empty():
		need_redraw = true
		var alive_sp: Array[Dictionary] = []
		for sp in slot_pulses:
			sp["life"] = float(sp["life"]) - delta
			if float(sp["life"]) > 0.0:
				alive_sp.append(sp)
		slot_pulses = alive_sp

	# Subtle ambient shimmer motes on active Effect runes so completed circuits feel alive
	if not active_effect_cells.is_empty():
		_ambient_mote_timer += delta
		if _ambient_mote_timer >= 0.42:
			_ambient_mote_timer = 0.0
			if particles.size() < 48:
				var eff_pos: Vector2i = active_effect_cells[randi() % active_effect_cells.size()]
				var r: Rect2 = _get_slot_rect(eff_pos)
				if r.size.x > 4.0:
					var ml: float = randf_range(0.55, 0.90)
					_add_particle({
						"pos": Vector2(
							randf_range(r.position.x + 6.0, r.end.x - 6.0),
							randf_range(r.position.y + 6.0, r.end.y - 10.0)
						),
						"vel": Vector2(randf_range(-8.0, 8.0), randf_range(-24.0, -12.0)),
						"gravity": Vector2(0.0, -6.0),
						"drag": 1.0,
						"life": ml,
						"max_life": ml,
						"size": 2,
						"color": UITheme.COL_GOLD if randf() < 0.55 else UITheme.COL_CYAN,
						"kind": "shimmer",
						"phase": randf() * TAU,
					})
					need_redraw = true

	if not particles.is_empty():
		need_redraw = true
		var alive: Array[Dictionary] = []
		for pt in particles:
			pt["life"] = float(pt["life"]) - delta
			if float(pt["life"]) > 0.0:
				var vel: Vector2 = Vector2(pt["vel"])
				var grav: Vector2 = Vector2(pt.get("gravity", Vector2.ZERO))
				var drag: float = float(pt.get("drag", 2.5))
				vel += grav * delta
				vel *= maxf(0.0, 1.0 - delta * drag)
				pt["vel"] = vel
				pt["pos"] = Vector2(pt["pos"]) + vel * delta
				alive.append(pt)
		particles = alive

	if need_redraw:
		queue_redraw()

func _get_slot_rect(grid_pos: Vector2i) -> Rect2:
	var idx: int = grid_pos.y * grid_size + grid_pos.x
	if idx < 0 or idx >= slot_nodes.size():
		return Rect2()
	var slot: Control = slot_nodes[idx]
	if not is_instance_valid(slot):
		return Rect2()
	var gr: Rect2 = slot.get_global_rect()
	return Rect2(gr.position - global_position, gr.size)

func _get_slot_center(grid_pos: Vector2i) -> Vector2:
	var r: Rect2 = _get_slot_rect(grid_pos)
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return Vector2.ZERO
	return r.get_center()

func _draw_pixel_beam(p1: Vector2, p2: Vector2, thickness: int, col: Color) -> void:
	var x1: float = floor(p1.x)
	var y1: float = floor(p1.y)
	var x2: float = floor(p2.x)
	var y2: float = floor(p2.y)
	var half: float = floor(float(thickness) * 0.5)
	if absf(x2 - x1) >= absf(y2 - y1):
		var lx: float = minf(x1, x2)
		var w: float = maxf(1.0, absf(x2 - x1))
		draw_rect(Rect2(lx, y1 - half, w, float(thickness)), col)
	else:
		var ty: float = minf(y1, y2)
		var h: float = maxf(1.0, absf(y2 - y1))
		draw_rect(Rect2(x1 - half, ty, float(thickness), h), col)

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
	var outline := Color(0.22, 0.11, 0.05, col.a * 0.52)
	draw_rect(Rect2(cx - half_c - a - 1.0, cy - half_c - 1.0, c + a * 2.0 + 2.0, c + 2.0), outline)
	draw_rect(Rect2(cx - half_c - 1.0, cy - half_c - a - 1.0, c + 2.0, c + a * 2.0 + 2.0), outline)
	draw_rect(Rect2(cx - half_c - a, cy - half_c, c + a * 2.0, c), col)
	draw_rect(Rect2(cx - half_c, cy - half_c - a, c, c + a * 2.0), col)
	draw_rect(Rect2(cx - half_c, cy - half_c, c, c), Color(1.0, 0.98, 0.88, minf(1.0, col.a * 1.15)))

func _draw() -> void:
	# 1. Draw crisp pixel-art pulsing mana streams between connected runes
	for lnk in links:
		var from_pos: Vector2i = lnk["from"]
		var to_pos: Vector2i = lnk["to"]
		var a: Vector2 = _get_slot_center(from_pos)
		var b: Vector2 = _get_slot_center(to_pos)
		var dist: float = a.distance_to(b)
		if dist < 2.0:
			continue
		var powered: bool = bool(lnk["powered"])
		var dir_vec: Vector2 = (b - a) / dist
		var inset: float = minf(dist * 0.30, 28.0)
		var p1: Vector2 = a + dir_vec * inset
		var p2: Vector2 = b - dir_vec * inset
		if p1.distance_to(p2) < 4.0:
			p1 = a.lerp(b, 0.32)
			p2 = a.lerp(b, 0.68)

		if powered:
			var edge_key := "%d,%d>%d,%d" % [from_pos.x, from_pos.y, to_pos.x, to_pos.y]
			var surge_t: float = clampf(float(link_pulses.get(edge_key, 0.0)) / LINK_PULSE_DURATION, 0.0, 1.0)
			var boost: float = (1.38 if sizzle_timer > 0.0 else 1.0) + surge_t * 0.48
			var phase: float = float(from_pos.x + from_pos.y * 2) * 0.7
			var wave: float = 0.5 + 0.5 * sin(time_acc * 6.0 + phase)
			var link_tint: Color = lnk.get("color", UITheme.COL_CYAN)

			# Outer elemental + arcane stepped pixel aura
			var outer_col: Color = link_tint.lerp(UITheme.COL_AMBER, 0.25 + surge_t * 0.45)
			outer_col.a = minf((0.26 + 0.16 * wave + surge_t * 0.34) * boost, 0.82)
			var outer_w: int = 12 if surge_t < 0.25 else 16
			_draw_pixel_beam(p1, p2, outer_w, outer_col)

			# Mid luminous elemental-gold glow band
			var mid_col: Color = link_tint.lerp(UITheme.COL_GOLD, 0.48 + 0.32 * wave)
			mid_col.a = minf(0.72 + 0.20 * wave + surge_t * 0.24, 0.98)
			_draw_pixel_beam(p1, p2, 6, mid_col)

			# Crisp inner mana core
			var core_col: Color = UITheme.COL_GOLD.lerp(COL_SPARK_CREAM, 0.42 + surge_t * 0.58)
			core_col.a = 0.96
			_draw_pixel_beam(p1, p2, 2, core_col)

			# Crisp glowing pixel anchor nodes at stream endpoints
			var n1 := p1.floor()
			var n2 := p2.floor()
			var node_col := Color(link_tint.r, link_tint.g, link_tint.b, 0.75 + 0.20 * wave)
			draw_rect(Rect2(n1.x - 3.0, n1.y - 3.0, 6.0, 6.0), node_col)
			draw_rect(Rect2(n2.x - 3.0, n2.y - 3.0, 6.0, 6.0), node_col)
			draw_rect(Rect2(n1.x - 1.0, n1.y - 1.0, 2.0, 2.0), COL_SPARK_CREAM)
			draw_rect(Rect2(n2.x - 1.0, n2.y - 1.0, 2.0, 2.0), COL_SPARK_CREAM)

			# Three animated traveling pixel mana beads flowing along the stream
			for b_idx in range(3):
				var frac: float = fmod(time_acc * 1.75 + float(b_idx) * 0.333, 1.0)
				var bead: Vector2 = p1.lerp(p2, frac)
				var bx: float = floor(bead.x)
				var by: float = floor(bead.y)
				var bead_halo: Color = link_tint if b_idx != 1 else UITheme.COL_AMBER
				bead_halo.a = 0.78
				draw_rect(Rect2(bx - 3.0, by - 3.0, 6.0, 6.0), bead_halo)
				draw_rect(Rect2(bx - 1.0, by - 1.0, 2.0, 2.0), COL_SPARK_CREAM)

			# Fast golden ignition spark traveling across the bridge when newly linked
			if surge_t > 0.0:
				var rush_frac: float = clampf(1.0 - surge_t, 0.0, 1.0)
				var rush_pos: Vector2 = p1.lerp(p2, rush_frac)
				var rush_col := Color(COL_SPARK_CREAM.r, COL_SPARK_CREAM.g, COL_SPARK_CREAM.b, minf(1.0, surge_t * 1.6))
				_draw_pixel_star(rush_pos, 5, 2, rush_col)
		else:
			_draw_pixel_beam(p1, p2, 2, Color("#6b4b32", 0.72))

		# Directional chevron arrowhead (snapped to pixel coordinates)
		var mid_pt: Vector2 = p1.lerp(p2, 0.55).floor()
		var perp := Vector2(-dir_vec.y, dir_vec.x)
		var head_col: Color = UITheme.COL_GOLD if powered else Color("#8a6648")
		var pts := PackedVector2Array([
			(mid_pt + dir_vec * 7.0).floor(),
			(mid_pt - dir_vec * 5.0 + perp * 6.0).floor(),
			(mid_pt - dir_vec * 5.0 - perp * 6.0).floor(),
		])
		draw_colored_polygon(pts, head_col)

	# 2. Draw crisp warm glowing pulses around newly connected rune tiles
	for sp in slot_pulses:
		var r: Rect2 = _get_slot_rect(sp["pos"])
		if r.size.x <= 0.0:
			continue
		var life: float = float(sp["life"])
		var max_life: float = maxf(0.01, float(sp["max_life"]))
		var u: float = 1.0 - (life / max_life)
		var fade: float = pow(clampf(1.0 - u, 0.0, 1.0), 1.25)
		var is_eff: bool = bool(sp["is_effect"])
		var accent: Color = sp["color"]

		var expand: float = floor(u * (7.0 if is_eff else 4.0))
		var outer_r := Rect2(
			floor(r.position.x - expand),
			floor(r.position.y - expand),
			floor(r.size.x + expand * 2.0),
			floor(r.size.y + expand * 2.0)
		)
		var warm_col: Color = UITheme.COL_AMBER.lerp(UITheme.COL_GOLD, 0.55)
		warm_col.a = (0.72 if is_eff else 0.58) * fade
		_draw_pixel_frame(outer_r, 2, warm_col)

		var inner_r := Rect2(
			floor(r.position.x - 1.0),
			floor(r.position.y - 1.0),
			floor(r.size.x + 2.0),
			floor(r.size.y + 2.0)
		)
		var inner_col: Color = accent.lerp(COL_SPARK_CREAM, 0.45) if is_eff else UITheme.COL_GOLD
		inner_col.a = (0.82 if is_eff else 0.52) * fade
		_draw_pixel_frame(inner_r, 2, inner_col)

		if is_eff:
			# Second crisp cyan shimmer ring + 4 corner pixel stars on Effect activation
			var expand2: float = floor(clampf(u - 0.12, 0.0, 1.0) * 10.0)
			if expand2 > 0.0:
				var ring2 := Rect2(
					floor(r.position.x - expand2),
					floor(r.position.y - expand2),
					floor(r.size.x + expand2 * 2.0),
					floor(r.size.y + expand2 * 2.0)
				)
				var c2 := Color(UITheme.COL_CYAN.r, UITheme.COL_CYAN.g, UITheme.COL_CYAN.b, 0.52 * fade)
				_draw_pixel_frame(ring2, 2, c2)
			var star_arm: int = 3 if fade > 0.45 else 2
			var star_col := Color(UITheme.COL_GOLD.r, UITheme.COL_GOLD.g, UITheme.COL_GOLD.b, 0.90 * fade)
			_draw_pixel_star(outer_r.position, star_arm, 2, star_col)
			_draw_pixel_star(Vector2(outer_r.end.x, outer_r.position.y), star_arm, 2, star_col)
			_draw_pixel_star(Vector2(outer_r.position.x, outer_r.end.y), star_arm, 2, star_col)
			_draw_pixel_star(outer_r.end, star_arm, 2, star_col)

	# 3. Draw active test pulse wave + sizzling aura along paths (crisp pixel squares)
	if pulse_timer > 0.0 and pulse_duration > 0.0:
		var progress: float = 1.0 - (pulse_timer / pulse_duration)
		for p in pulse_paths:
			if p.size() < 2:
				continue
			var seg_total: float = float(p.size() - 1)
			var pos_f: float = progress * seg_total
			var seg_i: int = clampi(int(floor(pos_f)), 0, p.size() - 2)
			var seg_t: float = clampf(pos_f - float(seg_i), 0.0, 1.0)
			var pa: Vector2 = _get_slot_center(p[seg_i])
			var pb: Vector2 = _get_slot_center(p[seg_i + 1])
			var orb: Vector2 = pa.lerp(pb, seg_t).floor()
			draw_rect(Rect2(orb.x - 14.0, orb.y - 14.0, 28.0, 28.0), Color(UITheme.COL_CYAN.r, UITheme.COL_CYAN.g, UITheme.COL_CYAN.b, 0.34))
			draw_rect(Rect2(orb.x - 9.0, orb.y - 9.0, 18.0, 18.0), Color(UITheme.COL_AMBER.r, UITheme.COL_AMBER.g, UITheme.COL_AMBER.b, 0.78))
			draw_rect(Rect2(orb.x - 5.0, orb.y - 5.0, 10.0, 10.0), UITheme.COL_GOLD)
			_draw_pixel_star(orb, 6, 2, COL_SPARK_CREAM)

	# 4. Draw crisp integer-aligned pixel particles
	for pt in particles:
		var ml: float = maxf(0.01, float(pt["max_life"]))
		var alpha: float = clampf(float(pt["life"]) / ml, 0.0, 1.0)
		var kind: String = String(pt.get("kind", "pixel"))
		var col: Color = pt["color"]
		var sz: int = maxi(1, int(pt["size"]))
		var ppos: Vector2 = pt["pos"]

		if kind == "star":
			var twinkle: float = 0.72 + 0.28 * sin(time_acc * 18.0 + float(pt.get("phase", 0.0)))
			col.a = clampf(alpha * twinkle, 0.0, 1.0)
			var arm: int = sz if alpha > 0.35 else maxi(1, sz - 1)
			_draw_pixel_star(ppos, arm, 2 if sz >= 3 else 1, col)
		elif kind == "shimmer":
			var twinkle: float = 0.55 + 0.45 * sin(time_acc * 14.0 + float(pt.get("phase", 0.0)))
			col.a = clampf(alpha * twinkle, 0.0, 1.0)
			var sx: float = floor(ppos.x)
			var sy: float = floor(ppos.y)
			draw_rect(Rect2(sx - 1.0, sy - 1.0, float(sz), float(sz)), col)
			if twinkle > 0.78:
				_draw_pixel_star(ppos, 2, 1, Color(COL_SPARK_CREAM.r, COL_SPARK_CREAM.g, COL_SPARK_CREAM.b, col.a * 0.9))
		else:
			col.a = alpha
			var half_sz: float = floor(float(sz) * 0.5)
			var px: float = floor(ppos.x - half_sz)
			var py: float = floor(ppos.y - half_sz)
			if sz >= 3:
				draw_rect(Rect2(px - 1.0, py - 1.0, float(sz) + 2.0, float(sz) + 2.0), Color(0.22, 0.11, 0.05, alpha * 0.45))
			draw_rect(Rect2(px, py, float(sz), float(sz)), col)

