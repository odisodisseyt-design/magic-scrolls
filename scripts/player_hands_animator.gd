class_name PlayerHandsAnimator
extends Control

# First-person wizard-robed hands (AnimatedSprite2D + AnimationPlayer + CPUParticles2D)
# performing tactile rune placement with ink splashes, brass magnifying glass inspection
# with sizzling magic sparks, smoking crimson wax seal stamping, parchment rolling/twine
# tying, clinking gold coins, and parchment unrolling between customers.

var _hand_node: Node2D
var _hand_sprite: AnimatedSprite2D
var _lens_glow: Control
var _ink_particles: CPUParticles2D
var _smoke_particles: CPUParticles2D
var _spark_particles: CPUParticles2D
var _coin_particles: CPUParticles2D

var _wax_seal_stamp: TextureRect
var _rolled_scroll: TextureRect
var _coin_stack: TextureRect
var _unroll_mask_l: ColorRect
var _unroll_mask_r: ColorRect
var _active_tween: Tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_elements()

func _build_elements() -> void:
	# Unroll / roll curtain strips (parchment wooden roller wipe)
	_unroll_mask_l = ColorRect.new()
	_unroll_mask_l.color = Color("#2a1810", 0.0)
	_unroll_mask_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_unroll_mask_l.visible = false
	add_child(_unroll_mask_l)

	_unroll_mask_r = ColorRect.new()
	_unroll_mask_r.color = Color("#2a1810", 0.0)
	_unroll_mask_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_unroll_mask_r.visible = false
	add_child(_unroll_mask_r)

	# Stamped crimson wax seal emblem left on parchment
	_wax_seal_stamp = TextureRect.new()
	_wax_seal_stamp.texture = UITheme.get_sheet_cell("res://assets/sprites/scroll_vfx_props_4x1.png", 4, 1)
	_wax_seal_stamp.custom_minimum_size = Vector2(76, 76)
	_wax_seal_stamp.size = Vector2(76, 76)
	_wax_seal_stamp.pivot_offset = Vector2(38, 38)
	_wax_seal_stamp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_wax_seal_stamp.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_wax_seal_stamp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_wax_seal_stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wax_seal_stamp.visible = false
	add_child(_wax_seal_stamp)

	# Rolled-up scroll tied with hemp twine & wax seal
	_rolled_scroll = TextureRect.new()
	_rolled_scroll.texture = UITheme.get_sheet_cell("res://assets/sprites/scroll_vfx_props_4x1.png", 4, 0)
	_rolled_scroll.custom_minimum_size = Vector2(142, 142)
	_rolled_scroll.size = Vector2(142, 142)
	_rolled_scroll.pivot_offset = Vector2(71, 71)
	_rolled_scroll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rolled_scroll.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_rolled_scroll.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rolled_scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rolled_scroll.visible = false
	add_child(_rolled_scroll)

	# Clinking gold coins bouncing onto the counter
	_coin_stack = TextureRect.new()
	_coin_stack.texture = UITheme.get_sheet_cell("res://assets/sprites/scroll_vfx_props_4x1.png", 4, 2)
	_coin_stack.custom_minimum_size = Vector2(72, 72)
	_coin_stack.size = Vector2(72, 72)
	_coin_stack.pivot_offset = Vector2(36, 36)
	_coin_stack.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_coin_stack.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_coin_stack.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_coin_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coin_stack.visible = false
	add_child(_coin_stack)

	# Particle emitters
	_ink_particles = CPUParticles2D.new()
	_ink_particles.emitting = false
	_ink_particles.one_shot = true
	_ink_particles.amount = 14
	_ink_particles.lifetime = 0.48
	_ink_particles.explosiveness = 0.92
	_ink_particles.spread = 180.0
	_ink_particles.initial_velocity_min = 38.0
	_ink_particles.initial_velocity_max = 115.0
	_ink_particles.gravity = Vector2(0, 140)
	_ink_particles.scale_amount_min = 2.5
	_ink_particles.scale_amount_max = 5.5
	_ink_particles.color = Color("#241510")
	add_child(_ink_particles)

	_smoke_particles = CPUParticles2D.new()
	_smoke_particles.emitting = false
	_smoke_particles.one_shot = true
	_smoke_particles.amount = 18
	_smoke_particles.lifetime = 0.95
	_smoke_particles.explosiveness = 0.45
	_smoke_particles.direction = Vector2(0, -1)
	_smoke_particles.spread = 50.0
	_smoke_particles.initial_velocity_min = 24.0
	_smoke_particles.initial_velocity_max = 65.0
	_smoke_particles.gravity = Vector2(0, -25)
	_smoke_particles.scale_amount_min = 4.0
	_smoke_particles.scale_amount_max = 9.0
	_smoke_particles.color = Color(0.84, 0.78, 0.76, 0.72)
	add_child(_smoke_particles)

	_spark_particles = CPUParticles2D.new()
	_spark_particles.emitting = false
	_spark_particles.one_shot = false
	_spark_particles.amount = 18
	_spark_particles.lifetime = 0.42
	_spark_particles.spread = 180.0
	_spark_particles.initial_velocity_min = 25.0
	_spark_particles.initial_velocity_max = 88.0
	_spark_particles.gravity = Vector2(0, -18)
	_spark_particles.scale_amount_min = 2.5
	_spark_particles.scale_amount_max = 5.0
	_spark_particles.color = UITheme.COL_CYAN
	add_child(_spark_particles)

	_coin_particles = CPUParticles2D.new()
	_coin_particles.emitting = false
	_coin_particles.one_shot = true
	_coin_particles.amount = 16
	_coin_particles.lifetime = 0.65
	_coin_particles.explosiveness = 0.9
	_coin_particles.direction = Vector2(0, -1)
	_coin_particles.spread = 120.0
	_coin_particles.initial_velocity_min = 50.0
	_coin_particles.initial_velocity_max = 135.0
	_coin_particles.gravity = Vector2(0, 220)
	_coin_particles.scale_amount_min = 3.0
	_coin_particles.scale_amount_max = 6.0
	_coin_particles.color = UITheme.COL_GOLD
	add_child(_coin_particles)

	# Wizard-robed first-person hand (AnimatedSprite2D with 4 hand poses)
	_hand_node = Node2D.new()
	_hand_node.visible = false
	add_child(_hand_node)

	_lens_glow = CandleLight.new()
	_lens_glow.position = Vector2(-58, -110)
	_lens_glow.size = Vector2(120, 120)
	_lens_glow.glow_radius = 56.0
	_lens_glow.glow_color = Color(0.32, 0.94, 1.0, 0.48)
	_lens_glow.visible = false
	_hand_node.add_child(_lens_glow)

	_hand_sprite = AnimatedSprite2D.new()
	_hand_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sf := SpriteFrames.new()
	var anims: Array[String] = ["place_rune", "magnifying_glass", "wax_stamp", "steady_scroll"]
	for i in range(anims.size()):
		var aname: String = anims[i]
		sf.add_animation(aname)
		sf.set_animation_speed(aname, 4.0)
		var tex: Texture2D = UITheme.get_sheet_cell("res://assets/sprites/wizard_hands_4x1.png", 4, i)
		if tex != null:
			sf.add_frame(aname, tex)
	_hand_sprite.sprite_frames = sf
	_hand_sprite.animation = "place_rune"
	_hand_sprite.scale = Vector2(0.68, 0.68)
	_hand_node.add_child(_hand_sprite)

func _kill_tween() -> void:
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()

func _to_local_pos(global_pt: Vector2) -> Vector2:
	return global_pt - global_position

func play_place_rune(target_global_pos: Vector2, rune_color: Color) -> void:
	_kill_tween()
	var local_target: Vector2 = _to_local_pos(target_global_pos)
	var rest_pos := Vector2(size.x * 0.86, size.y + 115.0)
	var hand_target := local_target + Vector2(-42.0, 36.0)

	_hand_sprite.play("place_rune")
	_lens_glow.visible = false
	_hand_node.visible = true
	_hand_node.modulate = Color(1, 1, 1, 1)
	_hand_node.position = rest_pos
	_hand_node.rotation = 0.16
	_hand_node.scale = Vector2(1.0, 1.0)

	_active_tween = create_tween()
	_active_tween.tween_property(_hand_node, "position", hand_target + Vector2(0, -14), 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_active_tween.parallel().tween_property(_hand_node, "rotation", -0.05, 0.13)
	# Press rune onto parchment + ink splash
	_active_tween.tween_property(_hand_node, "position", hand_target + Vector2(0, 5), 0.07).set_ease(Tween.EASE_IN)
	_active_tween.tween_callback(func() -> void:
		_ink_particles.position = local_target
		_ink_particles.color = Color("#241510")
		_ink_particles.restart()
		_ink_particles.emitting = true
		_spark_particles.position = local_target
		_spark_particles.color = rune_color
		_spark_particles.one_shot = true
		_spark_particles.restart()
		_spark_particles.emitting = true
	)
	# Retract smoothly off bottom-right
	_active_tween.tween_property(_hand_node, "position", rest_pos, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_active_tween.parallel().tween_property(_hand_node, "rotation", 0.22, 0.24)
	_active_tween.tween_callback(func() -> void:
		_hand_node.visible = false
	)

func play_inspect_scroll(grid_global_rect: Rect2, is_valid: bool) -> void:
	_kill_tween()
	var top_left: Vector2 = _to_local_pos(grid_global_rect.position)
	var center: Vector2 = top_left + grid_global_rect.size * 0.5
	var p_left := Vector2(top_left.x + grid_global_rect.size.x * 0.22, center.y + 38.0)
	var p_right := Vector2(top_left.x + grid_global_rect.size.x * 0.78, center.y + 18.0)
	var rest_pos := Vector2(size.x * 0.82, size.y + 135.0)

	_hand_sprite.play("magnifying_glass")
	_lens_glow.visible = true
	_lens_glow.glow_color = Color(0.32, 0.94, 1.0, 0.55) if is_valid else Color(1.0, 0.45, 0.30, 0.48)
	_hand_node.visible = true
	_hand_node.position = rest_pos
	_hand_node.rotation = 0.08
	_hand_node.scale = Vector2(1.05, 1.05)

	_spark_particles.one_shot = false
	_spark_particles.color = UITheme.COL_CYAN if is_valid else UITheme.COL_AMBER
	_spark_particles.position = p_left + Vector2(18, -56)
	_spark_particles.emitting = true

	_active_tween = create_tween()
	_active_tween.tween_property(_hand_node, "position", p_left, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_active_tween.parallel().tween_property(_spark_particles, "position", p_left + Vector2(18, -56), 0.22)
	# Sweep brass magnifying glass across scroll
	_active_tween.tween_property(_hand_node, "position", Vector2(center.x, center.y - 6.0), 0.34).set_trans(Tween.TRANS_SINE)
	_active_tween.parallel().tween_property(_spark_particles, "position", Vector2(center.x + 18, center.y - 62.0), 0.34)
	_active_tween.tween_property(_hand_node, "position", p_right, 0.34).set_trans(Tween.TRANS_SINE)
	_active_tween.parallel().tween_property(_spark_particles, "position", p_right + Vector2(18, -56), 0.34)
	_active_tween.tween_callback(func() -> void:
		_spark_particles.emitting = false
	)
	_active_tween.tween_property(_hand_node, "position", rest_pos, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_active_tween.tween_callback(func() -> void:
		_hand_node.visible = false
		_lens_glow.visible = false
	)

func play_sell_scroll(
	grid_global_rect: Rect2,
	grade: String,
	on_stamp_impact: Callable,
	on_complete: Callable
) -> void:
	_kill_tween()
	var top_left: Vector2 = _to_local_pos(grid_global_rect.position)
	var center: Vector2 = top_left + grid_global_rect.size * 0.5
	var stamp_spot := center + Vector2(0, 26.0)
	var rest_pos := Vector2(size.x * 0.85, size.y + 135.0)

	_wax_seal_stamp.visible = false
	_rolled_scroll.visible = false
	_coin_stack.visible = false
	_lens_glow.visible = false

	_hand_sprite.play("wax_stamp")
	_hand_node.visible = true
	_hand_node.position = rest_pos
	_hand_node.rotation = 0.08
	_hand_node.scale = Vector2(1.05, 1.05)

	_active_tween = create_tween()
	# 1. Poise wax stamp above parchment with crisp anticipation
	_active_tween.tween_property(_hand_node, "position", stamp_spot + Vector2(-46, -62), 0.17).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_active_tween.parallel().tween_property(_hand_node, "rotation", -0.06, 0.17)
	# 2. Press smoking red wax stamp firmly downward
	_active_tween.tween_property(_hand_node, "position", stamp_spot + Vector2(-46, -8), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_active_tween.parallel().tween_property(_hand_node, "scale", Vector2(1.12, 0.96), 0.07)
	_active_tween.tween_callback(func() -> void:
		_wax_seal_stamp.position = stamp_spot - _wax_seal_stamp.size * 0.5
		_wax_seal_stamp.scale = Vector2(1.42, 1.42)
		_wax_seal_stamp.rotation = -0.14
		_wax_seal_stamp.visible = true
		var seal_tw := create_tween()
		seal_tw.parallel().tween_property(_wax_seal_stamp, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		seal_tw.parallel().tween_property(_wax_seal_stamp, "rotation", 0.0, 0.16).set_ease(Tween.EASE_OUT)
		_smoke_particles.position = stamp_spot
		_smoke_particles.amount = 24
		_smoke_particles.restart()
		_smoke_particles.emitting = true
		_spark_particles.position = stamp_spot
		_spark_particles.color = UITheme.COL_GOLD if grade != "bad" else Color("#ff7052")
		_spark_particles.one_shot = true
		_spark_particles.restart()
		_spark_particles.emitting = true
		if on_stamp_impact.is_valid():
			on_stamp_impact.call()
	)
	_active_tween.tween_property(_hand_node, "scale", Vector2(1.05, 1.05), 0.09)
	_active_tween.tween_interval(0.10)
	# 3. Lift stamp hand away
	_active_tween.tween_property(_hand_node, "position", rest_pos, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_active_tween.tween_callback(func() -> void:
		_hand_node.visible = false
		_wax_seal_stamp.visible = false
		# 4. Roll up parchment & tie with hemp twine!
		_rolled_scroll.position = center - _rolled_scroll.size * 0.5
		_rolled_scroll.scale = Vector2(1.35, 0.45)
		_rolled_scroll.modulate = Color(1, 1, 1, 1)
		_rolled_scroll.visible = true
	)
	# Twine cinch bounce + slide scroll up toward customer
	_active_tween.tween_property(_rolled_scroll, "scale", Vector2(1.05, 1.05), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_active_tween.tween_property(_rolled_scroll, "position:y", top_left.y - 120.0, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_active_tween.parallel().tween_property(_rolled_scroll, "modulate:a", 0.0, 0.28)

	# 5. If good/partial sale, clink gold coins onto the counter!
	if grade == "great" or grade == "partial":
		_active_tween.tween_callback(func() -> void:
			_rolled_scroll.visible = false
			_coin_stack.position = Vector2(center.x - 36.0, top_left.y - 40.0)
			_coin_stack.modulate = Color(1, 1, 1, 1)
			_coin_stack.scale = Vector2(0.85, 0.85)
			_coin_stack.visible = true
		)
		_active_tween.tween_property(_coin_stack, "position:y", center.y - 20.0, 0.20).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		_active_tween.parallel().tween_property(_coin_stack, "scale", Vector2(1.1, 1.1), 0.20)
		_active_tween.tween_callback(func() -> void:
			_coin_particles.position = Vector2(center.x, center.y)
			_coin_particles.restart()
			_coin_particles.emitting = true
		)
		_active_tween.tween_interval(0.24)
		_active_tween.tween_property(_coin_stack, "modulate:a", 0.0, 0.18)

	_active_tween.tween_callback(func() -> void:
		_rolled_scroll.visible = false
		_coin_stack.visible = false
		_wax_seal_stamp.visible = false
		if on_complete.is_valid():
			on_complete.call()
	)

func play_unroll_parchment(grid_global_rect: Rect2) -> void:
	var tl: Vector2 = _to_local_pos(grid_global_rect.position)
	var sz: Vector2 = grid_global_rect.size
	if sz.x < 20.0 or sz.y < 20.0:
		return
	var half_w: float = sz.x * 0.5
	_unroll_mask_l.visible = true
	_unroll_mask_r.visible = true
	_unroll_mask_l.color = Color("#c8a878", 0.92)
	_unroll_mask_r.color = Color("#c8a878", 0.92)
	_unroll_mask_l.position = tl
	_unroll_mask_l.size = Vector2(half_w, sz.y)
	_unroll_mask_r.position = Vector2(tl.x + half_w, tl.y)
	_unroll_mask_r.size = Vector2(half_w, sz.y)

	var tw := create_tween()
	tw.parallel().tween_property(_unroll_mask_l, "size:x", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_unroll_mask_r, "position:x", tl.x + sz.x, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_unroll_mask_r, "size:x", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		_unroll_mask_l.visible = false
		_unroll_mask_r.visible = false
	)
