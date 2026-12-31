class_name CandleLight
extends Control

# Warm flickering pixel-art candlelight glow overlay for sconces, hearth, vials, and counter.
# Uses additive blending for authentic cozy luminous pools that blend naturally over the
# 32-color dark-fantasy pixel-art palette without washing out contrast.

@export var glow_color := Color(1.0, 0.66, 0.22, 0.34)
@export var core_color := Color(1.0, 0.92, 0.64, 0.36)
@export var glow_radius: float = 95.0
@export var use_additive: bool = true
@export var sway_px: float = 1.6
@export var intensity_mult: float = 1.0

var _time: float = 0.0
var _phase: float = 0.0
var _flare_amount: float = 0.0
var _flare_tween: Tween

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_phase = randf() * TAU
	if use_additive:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

func trigger_flare(strength: float = 0.85, duration: float = 0.6) -> void:
	if _flare_tween != null and _flare_tween.is_valid():
		_flare_tween.kill()
	_flare_tween = create_tween()
	_flare_tween.tween_property(self, "_flare_amount", strength, 0.09).set_ease(Tween.EASE_OUT)
	_flare_tween.tween_property(self, "_flare_amount", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var flicker: float = (
		0.87
		+ 0.09 * sin(_time * 6.8 + _phase)
		+ 0.05 * sin(_time * 16.4 + _phase * 2.3)
		+ 0.03 * sin(_time * 27.1 + _phase * 0.7)
	)
	var flare_scale: float = 1.0 + _flare_amount * 0.55
	var flare_alpha: float = (1.0 + _flare_amount * 1.15) * intensity_mult
	var sway := Vector2(
		sin(_time * 4.7 + _phase) * sway_px,
		cos(_time * 6.1 + _phase * 1.7) * (sway_px * 0.65)
	)
	var c: Vector2 = size * 0.5 + sway
	var r: float = glow_radius * flicker * flare_scale

	# Broad warm outer halo
	var rings := 14
	for i in range(rings, 0, -1):
		var frac: float = float(i) / float(rings)
		var col := glow_color.lightened(_flare_amount * 0.22)
		col.a = clampf(glow_color.a * pow(1.0 - frac, 2.0) * 0.34 * flicker * flare_alpha, 0.0, 0.78)
		draw_circle(c, r * frac, col)

	# Bright hot inner flame core for rich dark-fantasy candlelight depth
	var core_r: float = r * 0.34
	var core_rings := 5
	for j in range(core_rings, 0, -1):
		var cfrac: float = float(j) / float(core_rings)
		var ccol := core_color.lightened(_flare_amount * 0.20)
		ccol.a = clampf(core_color.a * pow(1.0 - cfrac, 1.5) * 0.36 * flicker * flare_alpha, 0.0, 0.72)
		draw_circle(c, core_r * cfrac, ccol)

	# Crisp pixel-art flame sparkle glint at center
	var px_c := c.floor()
	var glint_a: float = clampf(0.28 * flicker * flare_alpha, 0.0, 0.65)
	draw_rect(Rect2(px_c.x - 2.0, px_c.y - 2.0, 4.0, 4.0), Color(1.0, 0.97, 0.82, glint_a))

