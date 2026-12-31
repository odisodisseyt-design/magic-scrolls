class_name ShopCatAnimator
extends Control

# Orange tabby shop cat with full cozy lifecycle using AnimatedSprite2D, AnimationPlayer,
# and CPUParticles2D: sleeping, waking up, stretching, watching magic sparks, and hiding
# under the warm stove/hearth during thunderstorms!

signal cat_petted()
signal cat_reacted(reaction_type: String)

enum CatState {
	SLEEP,
	AWAKE,
	STRETCH,
	WATCH_SPARKS,
	HIDE_STORM,
}

var state: CatState = CatState.SLEEP
var _cat_holder: Node2D
var _anim_pivot: Node2D
var _anim_sprite: AnimatedSprite2D
var _anim_player: AnimationPlayer
var _particles: CPUParticles2D
var _alert_lbl: Label
var _state_timer: float = 6.0
var _counter_pos: Vector2 = Vector2.ZERO
var _hearth_pos: Vector2 = Vector2.ZERO
var _move_tween: Tween
var _react_tween: Tween
var _hover_tween: Tween
var _storm_active: bool = false
var _is_hovered: bool = false
var _reaction_idx: int = 0
var _tap_timestamps: Array[float] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_build_cat()
	mouse_entered.connect(_on_hover_enter)
	mouse_exited.connect(_on_hover_exit)
	call_deferred("_sync_cat_center")

func _build_cat() -> void:
	_cat_holder = Node2D.new()
	add_child(_cat_holder)

	_anim_pivot = Node2D.new()
	_cat_holder.add_child(_anim_pivot)

	_anim_sprite = AnimatedSprite2D.new()
	_anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frames := SpriteFrames.new()
	var state_names: Array[String] = ["sleep", "awake", "stretch", "watch_sparks"]
	for i in range(state_names.size()):
		var sname: String = state_names[i]
		frames.add_animation(sname)
		frames.set_animation_speed(sname, 4.0)
		frames.set_animation_loop(sname, true)
		var tex: Texture2D = UITheme.get_sheet_cell("res://assets/sprites/cat_states_4x1.png", 4, i)
		if tex != null:
			frames.add_frame(sname, tex)
	_anim_sprite.sprite_frames = frames
	_anim_sprite.animation = "sleep"
	_anim_sprite.scale = Vector2(0.42, 0.42)
	_anim_pivot.add_child(_anim_sprite)

	# Particle emitter for cozy Zzz / purr sparkles / heart bursts / magic gaze sparkles
	_particles = CPUParticles2D.new()
	_particles.position = Vector2(0, -34)
	_particles.emitting = false
	_particles.one_shot = true
	_particles.amount = 10
	_particles.lifetime = 0.85
	_particles.direction = Vector2(0, -1)
	_particles.spread = 60.0
	_particles.initial_velocity_min = 20.0
	_particles.initial_velocity_max = 48.0
	_particles.gravity = Vector2(0, -8)
	_particles.scale_amount_min = 2.5
	_particles.scale_amount_max = 4.5
	_particles.color = UITheme.COL_GOLD
	_cat_holder.add_child(_particles)

	# Small pixel cue label ("zZ" when sleeping, "!" when startled by thunder, "♪" when petted)
	_alert_lbl = Label.new()
	_alert_lbl.text = ""
	_alert_lbl.position = Vector2(-14, -68)
	_alert_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_alert_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_alert_lbl, 16)
	_alert_lbl.add_theme_color_override("font_color", UITheme.COL_GOLD)
	_alert_lbl.add_theme_constant_override("outline_size", 3)
	_alert_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_alert_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cat_holder.add_child(_alert_lbl)

	# AnimationPlayer for cozy breathing, stretching, excited bounce, and storm shiver
	_anim_player = AnimationPlayer.new()
	_anim_pivot.add_child(_anim_player)
	var lib := AnimationLibrary.new()

	var sleep_anim := Animation.new()
	sleep_anim.length = 2.6
	sleep_anim.loop_mode = Animation.LOOP_LINEAR
	var t_s: int = sleep_anim.add_track(Animation.TYPE_VALUE)
	sleep_anim.track_set_path(t_s, NodePath(".:scale"))
	sleep_anim.track_insert_key(t_s, 0.0, Vector2(1.0, 1.0))
	sleep_anim.track_insert_key(t_s, 1.3, Vector2(1.03, 0.96))
	sleep_anim.track_insert_key(t_s, 2.6, Vector2(1.0, 1.0))
	lib.add_animation("sleep_loop", sleep_anim)

	var awake_anim := Animation.new()
	awake_anim.length = 1.8
	awake_anim.loop_mode = Animation.LOOP_LINEAR
	var t_a: int = awake_anim.add_track(Animation.TYPE_VALUE)
	awake_anim.track_set_path(t_a, NodePath(".:scale"))
	awake_anim.track_insert_key(t_a, 0.0, Vector2(1.0, 1.0))
	awake_anim.track_insert_key(t_a, 0.9, Vector2(0.98, 1.03))
	awake_anim.track_insert_key(t_a, 1.8, Vector2(1.0, 1.0))
	lib.add_animation("awake_loop", awake_anim)

	var stretch_anim := Animation.new()
	stretch_anim.length = 1.6
	var t_st: int = stretch_anim.add_track(Animation.TYPE_VALUE)
	stretch_anim.track_set_path(t_st, NodePath(".:scale"))
	stretch_anim.track_insert_key(t_st, 0.0, Vector2(1.0, 1.0))
	stretch_anim.track_insert_key(t_st, 0.45, Vector2(1.15, 0.88))
	stretch_anim.track_insert_key(t_st, 1.05, Vector2(1.12, 0.92))
	stretch_anim.track_insert_key(t_st, 1.6, Vector2(1.0, 1.0))
	lib.add_animation("stretch_once", stretch_anim)

	var watch_anim := Animation.new()
	watch_anim.length = 0.7
	watch_anim.loop_mode = Animation.LOOP_LINEAR
	var t_w: int = watch_anim.add_track(Animation.TYPE_VALUE)
	watch_anim.track_set_path(t_w, NodePath(".:position:y"))
	watch_anim.track_insert_key(t_w, 0.0, 0.0)
	watch_anim.track_insert_key(t_w, 0.35, -5.0)
	watch_anim.track_insert_key(t_w, 0.7, 0.0)
	lib.add_animation("watch_loop", watch_anim)

	var shiver_anim := Animation.new()
	shiver_anim.length = 0.4
	shiver_anim.loop_mode = Animation.LOOP_LINEAR
	var t_sh: int = shiver_anim.add_track(Animation.TYPE_VALUE)
	shiver_anim.track_set_path(t_sh, NodePath(".:rotation"))
	shiver_anim.track_insert_key(t_sh, 0.0, -0.04)
	shiver_anim.track_insert_key(t_sh, 0.2, 0.04)
	shiver_anim.track_insert_key(t_sh, 0.4, -0.04)
	lib.add_animation("storm_shiver", shiver_anim)

	_anim_player.add_animation_library("", lib)
	_enter_state(CatState.SLEEP)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_sync_cat_center()

func _sync_cat_center() -> void:
	if _cat_holder != null:
		_cat_holder.position = Vector2(size.x * 0.5, size.y * 0.62)

func set_positions(counter_pos: Vector2, hearth_pos: Vector2) -> void:
	_counter_pos = counter_pos
	_hearth_pos = hearth_pos

func _on_hover_enter() -> void:
	_is_hovered = true
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.parallel().tween_property(_cat_holder, "scale", Vector2(1.06, 1.06), 0.10).set_ease(Tween.EASE_OUT)
	if not _storm_active:
		_hover_tween.parallel().tween_property(_anim_sprite, "modulate", Color(1.12, 1.09, 1.02, 1.0), 0.10)

func _on_hover_exit() -> void:
	_is_hovered = false
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	_hover_tween = create_tween()
	_hover_tween.parallel().tween_property(_cat_holder, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT)
	var base_mod := Color(0.84, 0.78, 0.74, 0.96) if _storm_active else Color(1, 1, 1, 1)
	_hover_tween.parallel().tween_property(_anim_sprite, "modulate", base_mod, 0.12)

func _spawn_floating_cue(symbol: String, col: Color, offset_x: float = 0.0) -> void:
	var lbl := Label.new()
	lbl.text = symbol
	lbl.position = Vector2(-10.0 + offset_x, -56.0)
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(lbl, 17)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cat_holder.add_child(lbl)
	var tw := create_tween()
	tw.parallel().tween_property(lbl, "position:y", lbl.position.y - 34.0, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "position:x", lbl.position.x + randf_range(-10.0, 10.0), 0.95)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.95).set_delay(0.25)
	tw.tween_callback(lbl.queue_free)

func _process(delta: float) -> void:
	if _storm_active:
		return

	_state_timer -= delta
	if _state_timer <= 0.0:
		match state:
			CatState.SLEEP:
				_enter_state(CatState.AWAKE)
			CatState.AWAKE:
				if randf() < 0.65:
					_enter_state(CatState.STRETCH)
				else:
					_enter_state(CatState.SLEEP)
			CatState.STRETCH:
				_enter_state(CatState.AWAKE)
				_state_timer = randf_range(3.0, 5.0)
			CatState.WATCH_SPARKS:
				_enter_state(CatState.AWAKE)
				_state_timer = randf_range(3.5, 5.5)

func _enter_state(new_state: CatState) -> void:
	state = new_state
	_anim_pivot.position = Vector2.ZERO
	_anim_pivot.rotation = 0.0
	_anim_pivot.scale = Vector2.ONE
	if not _is_hovered:
		_anim_sprite.modulate = Color(1, 1, 1, 1)

	match state:
		CatState.SLEEP:
			_anim_sprite.play("sleep")
			_anim_player.play("sleep_loop")
			_alert_lbl.text = "zZ"
			_alert_lbl.add_theme_color_override("font_color", Color("#d6c4a0"))
			_state_timer = randf_range(6.0, 10.0)
		CatState.AWAKE:
			_anim_sprite.play("awake")
			_anim_player.play("awake_loop")
			_alert_lbl.text = ""
			_state_timer = randf_range(4.0, 6.5)
		CatState.STRETCH:
			_anim_sprite.play("stretch")
			_anim_player.play("stretch_once")
			_alert_lbl.text = ""
			_state_timer = 1.7
		CatState.WATCH_SPARKS:
			_anim_sprite.play("watch_sparks")
			_anim_player.play("watch_loop")
			_alert_lbl.text = "✦"
			_alert_lbl.add_theme_color_override("font_color", UITheme.COL_CYAN)
			_particles.color = UITheme.COL_CYAN
			_particles.restart()
			_particles.emitting = true
			_state_timer = 3.2
		CatState.HIDE_STORM:
			_anim_sprite.play("sleep")
			_anim_player.play("storm_shiver")
			_anim_sprite.modulate = Color(0.84, 0.78, 0.74, 0.96)
			_alert_lbl.text = "!"
			_alert_lbl.add_theme_color_override("font_color", UITheme.COL_AMBER)

func celebrate_great_sale() -> void:
	if _storm_active:
		_spawn_floating_cue("♥", Color("#ff9eb5"), 0.0)
		return
	if _react_tween != null and _react_tween.is_valid():
		_react_tween.kill()
	_enter_state(CatState.WATCH_SPARKS)
	_particles.color = UITheme.COL_GOLD
	_particles.amount = 14
	_particles.restart()
	_particles.emitting = true
	_spawn_floating_cue("♥", Color("#ff9eb5"), -8.0)
	_spawn_floating_cue("♪", UITheme.COL_GOLD, 12.0)
	_react_tween = create_tween()
	_react_tween.tween_property(_anim_pivot, "scale", Vector2(1.12, 0.88), 0.08).set_ease(Tween.EASE_OUT)
	_react_tween.tween_property(_anim_pivot, "position:y", -10.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_react_tween.parallel().tween_property(_anim_pivot, "scale", Vector2(0.95, 1.10), 0.12)
	_react_tween.tween_property(_anim_pivot, "position:y", 0.0, 0.14).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_react_tween.parallel().tween_property(_anim_pivot, "scale", Vector2.ONE, 0.14)

func react_to_magic_sparks() -> void:
	if _storm_active:
		# Even under the stove, cat peeks out briefly then tucks back in
		_anim_sprite.play("awake")
		if _react_tween != null and _react_tween.is_valid():
			_react_tween.kill()
		_react_tween = create_tween()
		_react_tween.tween_interval(1.0)
		_react_tween.tween_callback(func() -> void:
			if _storm_active:
				_anim_sprite.play("sleep")
		)
		return
	_enter_state(CatState.WATCH_SPARKS)

func sync_storm_position(shop_size: Vector2) -> void:
	if not _storm_active or shop_size.x < 100.0 or shop_size.y < 100.0:
		return
	if _move_tween != null and _move_tween.is_running():
		return
	position = Vector2(10.0, maxf(10.0, shop_size.y - 108.0))

func set_storm_mode(is_stormy: bool, shop_size: Vector2) -> void:
	if _storm_active == is_stormy:
		return
	_storm_active = is_stormy
	if _move_tween != null and _move_tween.is_valid():
		_move_tween.kill()

	if is_stormy:
		# Startled hop, then scurry to hide under the warm stove/hearth on the left!
		_anim_sprite.play("awake")
		_alert_lbl.text = "!"
		_alert_lbl.add_theme_color_override("font_color", UITheme.COL_BAD)
		var target_x: float = 10.0
		var target_y: float = maxf(10.0, shop_size.y - 108.0)
		_move_tween = create_tween()
		_move_tween.tween_property(self, "position:y", position.y - 16.0, 0.14).set_ease(Tween.EASE_OUT)
		_move_tween.tween_property(self, "position:y", position.y, 0.12).set_ease(Tween.EASE_IN)
		_move_tween.tween_property(self, "position", Vector2(target_x, target_y), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		_move_tween.parallel().tween_property(_anim_sprite, "scale", Vector2(0.32, 0.32), 0.55)
		_move_tween.tween_callback(func() -> void:
			_enter_state(CatState.HIDE_STORM)
			_alert_lbl.text = ""
		)
	else:
		# Storm passed — trot back out onto the sunny wooden counter corner / cat bed!
		var home_x: float = maxf(10.0, shop_size.x - 148.0)
		var home_y: float = maxf(10.0, shop_size.y - 132.0)
		_anim_sprite.play("awake")
		_move_tween = create_tween()
		_move_tween.tween_property(self, "position", Vector2(home_x, home_y), 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_move_tween.parallel().tween_property(_anim_sprite, "scale", Vector2(0.42, 0.42), 0.65)
		_move_tween.tween_callback(func() -> void:
			_enter_state(CatState.STRETCH)
		)

func _play_funny_reaction() -> void:
	if _react_tween != null and _react_tween.is_valid():
		_react_tween.kill()
	_anim_player.stop()
	_anim_sprite.play("watch_sparks")
	state = CatState.WATCH_SPARKS
	_state_timer = 2.6
	_alert_lbl.text = ""

	_particles.color = Color("#ff8ab5")
	_particles.amount = 14
	_particles.restart()
	_particles.emitting = true
	_spawn_floating_cue("♥", Color("#ff8ab5"), -12.0)
	_spawn_floating_cue("♫", UITheme.COL_GOLD, 14.0)

	# Playful rapid head-shake / ear-wiggle & bouncy extra purr!
	_react_tween = create_tween()
	_react_tween.tween_property(_anim_pivot, "scale", Vector2(1.14, 0.88), 0.08).set_ease(Tween.EASE_OUT)
	_react_tween.tween_property(_anim_pivot, "rotation", -0.18, 0.07)
	_react_tween.parallel().tween_property(_anim_pivot, "scale", Vector2(0.94, 1.12), 0.07)
	_react_tween.tween_property(_anim_pivot, "rotation", 0.18, 0.08)
	_react_tween.tween_property(_anim_pivot, "rotation", -0.13, 0.08)
	_react_tween.tween_property(_anim_pivot, "rotation", 0.10, 0.08)
	_react_tween.tween_property(_anim_pivot, "rotation", 0.0, 0.09)
	_react_tween.parallel().tween_property(_anim_pivot, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_react_tween.tween_callback(func() -> void:
		if not _storm_active:
			_anim_player.play("watch_loop")
	)

func _play_normal_tap_reaction() -> void:
	if _react_tween != null and _react_tween.is_valid():
		_react_tween.kill()
	_particles.amount = 10

	if _storm_active:
		# Cozy comforted peek under the warm hearth without interrupting storm shelter
		_anim_sprite.play("awake")
		_particles.color = Color("#ff9eb5")
		_particles.restart()
		_particles.emitting = true
		_spawn_floating_cue("♥", Color("#ff9eb5"), 2.0)
		_react_tween = create_tween()
		_react_tween.tween_property(_anim_pivot, "scale", Vector2(1.10, 0.92), 0.10)
		_react_tween.tween_property(_anim_pivot, "scale", Vector2.ONE, 0.18)
		_react_tween.tween_interval(0.9)
		_react_tween.tween_callback(func() -> void:
			if _storm_active:
				_anim_sprite.play("sleep")
		)
		SaveManager.trigger_haptic(16)
		cat_reacted.emit("purr")
		cat_petted.emit()
		return

	var mode: int = _reaction_idx % 3
	_reaction_idx += 1

	if mode == 0:
		# 1) Arching back & stretching with happy purr and gold/heart pixels
		_enter_state(CatState.STRETCH)
		_particles.color = UITheme.COL_GOLD
		_particles.restart()
		_particles.emitting = true
		_spawn_floating_cue("♥" if randf() < 0.6 else "♪", Color("#ff9eb5") if randf() < 0.5 else UITheme.COL_GOLD)
		SaveManager.trigger_haptic(18)
		cat_reacted.emit("purr")
	elif mode == 1:
		# 2) Blinking & cute ear twitch with sleepy 'zZ' or sparkle
		_anim_player.stop()
		state = CatState.AWAKE
		_state_timer = 3.8
		_alert_lbl.text = ""
		_anim_sprite.play("sleep")
		_particles.color = UITheme.COL_GOLD
		_particles.restart()
		_particles.emitting = true
		_spawn_floating_cue("zZ" if randf() < 0.5 else "✦", Color("#f2dfb8") if randf() < 0.5 else UITheme.COL_GOLD)
		_react_tween = create_tween()
		_react_tween.tween_property(_anim_pivot, "scale", Vector2(1.08, 0.91), 0.08)
		_react_tween.parallel().tween_property(_anim_pivot, "rotation", -0.10, 0.08)
		_react_tween.tween_callback(func() -> void: _anim_sprite.play("awake"))
		_react_tween.tween_property(_anim_pivot, "rotation", 0.08, 0.09)
		_react_tween.parallel().tween_property(_anim_pivot, "scale", Vector2(0.97, 1.06), 0.09)
		_react_tween.tween_property(_anim_pivot, "rotation", 0.0, 0.10)
		_react_tween.parallel().tween_property(_anim_pivot, "scale", Vector2.ONE, 0.12)
		_react_tween.tween_callback(func() -> void:
			if not _storm_active and state == CatState.AWAKE:
				_anim_player.play("awake_loop")
		)
		SaveManager.trigger_haptic(18)
		cat_reacted.emit("meow")
	else:
		# 3) Tail swish & playful paw raise with cyan/gold sparkles
		_anim_player.stop()
		state = CatState.WATCH_SPARKS
		_state_timer = 3.2
		_alert_lbl.text = ""
		_anim_sprite.play("watch_sparks")
		_particles.color = UITheme.COL_CYAN
		_particles.restart()
		_particles.emitting = true
		_spawn_floating_cue("✦", UITheme.COL_CYAN, -6.0)
		_spawn_floating_cue("♪", UITheme.COL_GOLD, 10.0)
		_react_tween = create_tween()
		_react_tween.tween_property(_anim_pivot, "position:y", -8.0, 0.10).set_ease(Tween.EASE_OUT)
		_react_tween.parallel().tween_property(_anim_pivot, "rotation", 0.09, 0.10)
		_react_tween.tween_property(_anim_pivot, "position:y", 0.0, 0.12).set_ease(Tween.EASE_IN)
		_react_tween.parallel().tween_property(_anim_pivot, "rotation", -0.07, 0.12)
		_react_tween.tween_property(_anim_pivot, "rotation", 0.0, 0.10)
		_react_tween.tween_callback(func() -> void:
			if not _storm_active and state == CatState.WATCH_SPARKS:
				_anim_player.play("watch_loop")
		)
		SaveManager.trigger_haptic(18)
		cat_reacted.emit("meow")

	cat_petted.emit()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if get_viewport().gui_is_dragging():
			return
		if event.pressed:
			var now_s: float = float(Time.get_ticks_msec()) * 0.001
			var fresh: Array[float] = []
			for ts in _tap_timestamps:
				if now_s - ts <= 2.2:
					fresh.append(ts)
			fresh.append(now_s)
			_tap_timestamps = fresh

			if _tap_timestamps.size() >= 3 and not _storm_active:
				_tap_timestamps.clear()
				_play_funny_reaction()
				SaveManager.trigger_haptic(24)
				cat_reacted.emit("funny")
				cat_petted.emit()
			else:
				_play_normal_tap_reaction()
			accept_event()
