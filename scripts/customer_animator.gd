class_name CustomerAnimator
extends Control

# Drives living customer animations inside the upper shop:
# - Entrance walk-in from the shop doorway with stepped pixel-art walk bob
# - Rich idle animations (breathing, subtle swaying, blinking cue, cloak/hand fidgets)
# - Distinct character habits (Ignat's swaying brass lantern, Vasilisa's herbalist satchel,
#   Boris's anxious left/right glances, Timofey's crow-watching peeks, etc.)
# - Emotional reaction animations (happy nods/claps/sparkles + walk-out, or shock/anger recoil + smoke puff)

var _body_holder: Control
var _portrait: TextureRect
var _habit_prop: TextureRect
var _habit_glow: CandleLight
var _reaction_fx: TextureRect
var _particles: CPUParticles2D
var _anim_player: AnimationPlayer

var _customer_id: String = ""
var _home_pos: Vector2 = Vector2(12, 0)
var _time: float = 0.0
var _blink_timer: float = 2.8
var _habit_timer: float = 3.2
var _is_busy: bool = false
var _move_tween: Tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_nodes()

func _build_nodes() -> void:
	_body_holder = Control.new()
	_body_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_body_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_body_holder)

	_portrait = TextureRect.new()
	_portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body_holder.add_child(_portrait)

	# Optional lantern glow behind Ignat's brass lantern
	_habit_glow = CandleLight.new()
	_habit_glow.position = Vector2(150, 128)
	_habit_glow.size = Vector2(96, 96)
	_habit_glow.glow_radius = 44.0
	_habit_glow.glow_color = Color(1.0, 0.78, 0.30, 0.42)
	_habit_glow.visible = false
	_body_holder.add_child(_habit_glow)

	# Distinct character habit prop (lantern for Ignat, satchel for Vasilisa)
	_habit_prop = TextureRect.new()
	_habit_prop.position = Vector2(168, 146)
	_habit_prop.size = Vector2(64, 64)
	_habit_prop.pivot_offset = Vector2(32, 8)
	_habit_prop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_habit_prop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_habit_prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_habit_prop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_habit_prop.visible = false
	_body_holder.add_child(_habit_prop)

	# Reaction overlay (golden sparkles or misfire pixel smoke puff)
	_reaction_fx = TextureRect.new()
	_reaction_fx.position = Vector2(64, 16)
	_reaction_fx.size = Vector2(116, 116)
	_reaction_fx.pivot_offset = Vector2(58, 58)
	_reaction_fx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_reaction_fx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_reaction_fx.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_reaction_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reaction_fx.visible = false
	add_child(_reaction_fx)

	_particles = CPUParticles2D.new()
	_particles.position = Vector2(124, 92)
	_particles.emitting = false
	_particles.one_shot = true
	_particles.amount = 18
	_particles.lifetime = 0.75
	_particles.explosiveness = 0.85
	_particles.spread = 160.0
	_particles.initial_velocity_min = 35.0
	_particles.initial_velocity_max = 115.0
	_particles.gravity = Vector2(0, 60)
	_particles.scale_amount_min = 3.0
	_particles.scale_amount_max = 6.0
	_particles.color = UITheme.COL_GOLD
	add_child(_particles)

	# AnimationPlayer for happy cheer, angry recoil, and idle fidgets
	_anim_player = AnimationPlayer.new()
	_body_holder.add_child(_anim_player)
	var lib := AnimationLibrary.new()

	var happy := Animation.new()
	happy.length = 0.75
	var t_hy: int = happy.add_track(Animation.TYPE_VALUE)
	happy.track_set_path(t_hy, NodePath(".:position:y"))
	happy.track_insert_key(t_hy, 0.0, 0.0)
	happy.track_insert_key(t_hy, 0.14, -18.0)
	happy.track_insert_key(t_hy, 0.28, 0.0)
	happy.track_insert_key(t_hy, 0.44, -12.0)
	happy.track_insert_key(t_hy, 0.60, 0.0)
	happy.track_insert_key(t_hy, 0.75, 0.0)
	var t_hr: int = happy.add_track(Animation.TYPE_VALUE)
	happy.track_set_path(t_hr, NodePath(".:rotation"))
	happy.track_insert_key(t_hr, 0.0, 0.0)
	happy.track_insert_key(t_hr, 0.18, -0.06)
	happy.track_insert_key(t_hr, 0.42, 0.06)
	happy.track_insert_key(t_hr, 0.75, 0.0)
	lib.add_animation("react_happy", happy)

	var angry := Animation.new()
	angry.length = 0.75
	var t_ax: int = angry.add_track(Animation.TYPE_VALUE)
	angry.track_set_path(t_ax, NodePath(".:position:x"))
	angry.track_insert_key(t_ax, 0.0, 0.0)
	angry.track_insert_key(t_ax, 0.10, -18.0)
	angry.track_insert_key(t_ax, 0.22, 10.0)
	angry.track_insert_key(t_ax, 0.34, -12.0)
	angry.track_insert_key(t_ax, 0.48, 6.0)
	angry.track_insert_key(t_ax, 0.75, 0.0)
	var t_ar: int = angry.add_track(Animation.TYPE_VALUE)
	angry.track_set_path(t_ar, NodePath(".:rotation"))
	angry.track_insert_key(t_ar, 0.0, 0.0)
	angry.track_insert_key(t_ar, 0.12, -0.10)
	angry.track_insert_key(t_ar, 0.36, 0.07)
	angry.track_insert_key(t_ar, 0.75, 0.0)
	lib.add_animation("react_bad", angry)

	var fidget := Animation.new()
	fidget.length = 0.52
	var t_fy: int = fidget.add_track(Animation.TYPE_VALUE)
	fidget.track_set_path(t_fy, NodePath(".:position:y"))
	fidget.track_insert_key(t_fy, 0.0, 0.0)
	fidget.track_insert_key(t_fy, 0.16, -6.0)
	fidget.track_insert_key(t_fy, 0.34, 2.0)
	fidget.track_insert_key(t_fy, 0.52, 0.0)
	lib.add_animation("idle_fidget", fidget)

	_anim_player.add_animation_library("", lib)

func set_customer(customer: Dictionary) -> void:
	_customer_id = String(customer.get("id", ""))
	var sp_path: String = String(customer.get("sprite", ""))
	if ResourceLoader.exists(sp_path):
		_portrait.texture = load(sp_path)
	_portrait.flip_h = false
	_portrait.modulate = Color(1, 1, 1, 1)
	_reaction_fx.visible = false

	# Configure distinct character habit prop
	_habit_prop.visible = false
	_habit_glow.visible = false
	if _customer_id == "ignat":
		_habit_prop.texture = UITheme.get_sheet_cell("res://assets/sprites/customer_fx_4x1.png", 4, 2)
		_habit_prop.position = Vector2(170, 146)
		_habit_prop.visible = true
		_habit_glow.visible = true
	elif _customer_id == "vasilisa":
		_habit_prop.texture = UITheme.get_sheet_cell("res://assets/sprites/customer_fx_4x1.png", 4, 3)
		_habit_prop.position = Vector2(162, 168)
		_habit_prop.visible = true

func _process(delta: float) -> void:
	_time += delta
	if size.y > 10.0:
		_body_holder.pivot_offset = Vector2(size.x * 0.5, size.y)

	# Sway habit prop gently (lantern / satchel)
	if _habit_prop.visible:
		if _customer_id == "ignat":
			_habit_prop.rotation = sin(_time * 2.6) * 0.14
		elif _customer_id == "vasilisa":
			_habit_prop.rotation = sin(_time * 1.9) * 0.06
			_habit_prop.position.y = 168.0 + sin(_time * 2.2) * 3.0

	if _is_busy:
		return

	# Subtle continuous breathing & gentle sway
	var breath: float = 1.0 + 0.017 * sin(_time * 2.35)
	_body_holder.scale = Vector2(1.0 + (1.0 - breath) * 0.35, breath)
	if not _anim_player.is_playing():
		_body_holder.rotation = sin(_time * 1.15) * 0.018

	# Periodic blink cue (crisp micro-squash on portrait)
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = randf_range(3.0, 5.5)
		var btw := create_tween()
		btw.tween_property(_portrait, "modulate", Color(0.95, 0.92, 0.88, 1.0), 0.05)
		btw.tween_property(_portrait, "modulate", Color(1, 1, 1, 1), 0.07)

	# Distinct character idle habit every few seconds
	_habit_timer -= delta
	if _habit_timer <= 0.0:
		_habit_timer = randf_range(3.6, 6.2)
		_play_character_habit()

func _play_character_habit() -> void:
	if _is_busy:
		return
	match _customer_id:
		"boris":
			# Anxious glance left-right
			var tw := create_tween()
			tw.tween_callback(func() -> void: _portrait.flip_h = true)
			tw.tween_interval(0.45)
			tw.tween_callback(func() -> void: _portrait.flip_h = false)
		"ignat":
			# Night watchman adjusts lantern / fiddles with pommel
			_anim_player.play("idle_fidget")
		"vasilisa":
			# Herbalist adjusts satchel + tiny green herb sparkle
			_anim_player.play("idle_fidget")
			_particles.position = Vector2(184, 174)
			_particles.color = Color("#7ae88a")
			_particles.amount = 6
			_particles.restart()
			_particles.emitting = true
		"timofey":
			# Gardener glances suspiciously left/up for crows
			var tw2 := create_tween()
			tw2.tween_property(_body_holder, "rotation", -0.05, 0.22)
			tw2.tween_interval(0.32)
			tw2.tween_property(_body_holder, "rotation", 0.0, 0.22)
		"evstafiy":
			# Stargazer dreamy sway with tiny golden star sparkles
			_anim_player.play("idle_fidget")
			_particles.position = Vector2(132, 76)
			_particles.color = Color("#ffe078")
			_particles.amount = 6
			_particles.restart()
			_particles.emitting = true
		"foma":
			# Nervous apprentice quick glance + green alchemy puff
			_anim_player.play("idle_fidget")
			_particles.position = Vector2(128, 178)
			_particles.color = Color("#7ae88a")
			_particles.amount = 5
			_particles.restart()
			_particles.emitting = true
		"zoya":
			# Rogue sly glance left-right
			var tw3 := create_tween()
			tw3.tween_callback(func() -> void: _portrait.flip_h = true)
			tw3.tween_interval(0.36)
			tw3.tween_callback(func() -> void: _portrait.flip_h = false)
		"luka":
			# Bard cheerful musical sway
			var tw4 := create_tween()
			tw4.tween_property(_body_holder, "rotation", 0.045, 0.22)
			tw4.tween_property(_body_holder, "rotation", -0.045, 0.28)
			tw4.tween_property(_body_holder, "rotation", 0.0, 0.20)
		_:
			# Gentle counter tap / cloak adjust bob
			_anim_player.play("idle_fidget")

func play_curious_nod() -> void:
	if _is_busy:
		return
	var tw := create_tween()
	tw.tween_property(_body_holder, "scale", Vector2(1.04, 0.96), 0.09).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_body_holder, "rotation", 0.04, 0.09)
	tw.tween_property(_body_holder, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_body_holder, "rotation", 0.0, 0.14)

func play_entrance(customer: Dictionary, shop_width: float, on_arrived: Callable = Callable()) -> void:
	set_customer(customer)
	if _move_tween != null and _move_tween.is_valid():
		_move_tween.kill()
	_is_busy = true

	var start_dx: float = maxf(shop_width - 210.0, 400.0)
	_body_holder.position = Vector2(start_dx, 0.0)
	_body_holder.scale = Vector2(0.82, 0.86)
	_body_holder.rotation = -0.04
	modulate = Color(0.82, 0.84, 0.92, 0.0)

	_move_tween = create_tween()
	_move_tween.parallel().tween_property(self, "modulate", Color(1, 1, 1, 1), 0.24)
	_move_tween.parallel().tween_property(_body_holder, "position:x", -6.0, 0.56).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_move_tween.parallel().tween_property(_body_holder, "scale", Vector2(1.03, 0.97), 0.56).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_move_tween.parallel().tween_property(_body_holder, "rotation", 0.02, 0.56)
	# Snappy settle onto counter spot
	_move_tween.tween_property(_body_holder, "position:x", 0.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_move_tween.parallel().tween_property(_body_holder, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_move_tween.parallel().tween_property(_body_holder, "rotation", 0.0, 0.14)

	# Crisp stepped pixel walk bob during walk-in
	var bob_tw := create_tween()
	for i in range(4):
		bob_tw.tween_property(_body_holder, "position:y", -11.0, 0.07).set_ease(Tween.EASE_OUT)
		bob_tw.tween_property(_body_holder, "position:y", 1.0, 0.07).set_ease(Tween.EASE_IN)
	bob_tw.tween_property(_body_holder, "position:y", 0.0, 0.08).set_ease(Tween.EASE_OUT)

	_move_tween.tween_callback(func() -> void:
		_body_holder.position = Vector2.ZERO
		_body_holder.scale = Vector2.ONE
		_body_holder.rotation = 0.0
		_is_busy = false
		if on_arrived.is_valid():
			on_arrived.call()
	)

func play_reaction_and_exit(grade: String, shop_width: float, on_exit_started: Callable = Callable(), on_done: Callable = Callable()) -> void:
	if _move_tween != null and _move_tween.is_valid():
		_move_tween.kill()
	_is_busy = true

	var is_good: bool = (grade == "great" or grade == "partial")
	if is_good:
		_anim_player.play("react_happy")
		_reaction_fx.texture = UITheme.get_sheet_cell("res://assets/sprites/customer_fx_4x1.png", 4, 0)
		_reaction_fx.position = Vector2(68, 4)
		_reaction_fx.scale = Vector2(0.5, 0.5)
		_reaction_fx.modulate = Color(1, 1, 1, 1)
		_reaction_fx.visible = true
		_particles.position = Vector2(124, 86)
		_particles.color = UITheme.COL_GOLD
		_particles.amount = 18
		_particles.restart()
		_particles.emitting = true
	else:
		_anim_player.play("react_bad")
		_portrait.modulate = Color(1.0, 0.78, 0.74, 1.0)
		_reaction_fx.texture = UITheme.get_sheet_cell("res://assets/sprites/customer_fx_4x1.png", 4, 1)
		_reaction_fx.position = Vector2(64, 34)
		_reaction_fx.scale = Vector2(0.4, 0.4)
		_reaction_fx.modulate = Color(1, 1, 1, 0.95)
		_reaction_fx.visible = true
		_particles.position = Vector2(124, 110)
		_particles.color = Color("#8f8699")
		_particles.amount = 20
		_particles.restart()
		_particles.emitting = true

	var fx_tw := create_tween()
	fx_tw.tween_property(_reaction_fx, "scale", Vector2(1.15, 1.15), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	fx_tw.tween_property(_reaction_fx, "position:y", _reaction_fx.position.y - 24.0, 0.45)
	fx_tw.parallel().tween_property(_reaction_fx, "modulate:a", 0.0, 0.45)

	_move_tween = create_tween()
	_move_tween.tween_interval(0.70)
	_move_tween.tween_callback(func() -> void:
		_reaction_fx.visible = false
		_portrait.modulate = Color(1, 1, 1, 1)
		_portrait.flip_h = true
		if on_exit_started.is_valid():
			on_exit_started.call()
	)
	var exit_dx: float = maxf(shop_width - 180.0, 420.0)
	_move_tween.parallel().tween_property(_body_holder, "position:x", exit_dx, 0.58).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_move_tween.parallel().tween_property(_body_holder, "scale", Vector2(0.80, 0.80), 0.58)
	_move_tween.parallel().tween_property(self, "modulate:a", 0.0, 0.55)
	_move_tween.tween_callback(func() -> void:
		_portrait.flip_h = false
		_body_holder.position = Vector2.ZERO
		_body_holder.scale = Vector2.ONE
		_is_busy = false
		if on_done.is_valid():
			on_done.call()
	)
