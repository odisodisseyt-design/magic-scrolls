class_name AudioManager
extends Node

var _music_player: AudioStreamPlayer
var _sfx_players: Dictionary = {}
var muted: bool = false
var _music_started: bool = false
var music_volume: float = 0.75
var sfx_volume: float = 0.85

func _ready() -> void:
	SaveManager.load_settings()
	music_volume = SaveManager.music_volume
	sfx_volume = SaveManager.sfx_volume

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Master"
	if ResourceLoader.exists("res://assets/audio/shop_theme.mp3"):
		var stream: AudioStream = load("res://assets/audio/shop_theme.mp3")
		if stream is AudioStreamMP3:
			(stream as AudioStreamMP3).loop = true
		_music_player.stream = stream
	add_child(_music_player)

	var sfx_map := {
		"place": "res://assets/audio/sfx_place.wav",
		"remove": "res://assets/audio/sfx_remove.wav",
		"connect": "res://assets/audio/sfx_connect.wav",
		"test": "res://assets/audio/sfx_test.wav",
		"coin": "res://assets/audio/sfx_coin.wav",
		"fail": "res://assets/audio/sfx_fail.wav",
		"bell": "res://assets/audio/sfx_bell.wav",
		"paper": "res://assets/audio/sfx_paper.wav",
		"stamp": "res://assets/audio/sfx_stamp.wav",
		"cat_meow": "res://assets/audio/sfx_cat_meow.wav",
		"cat_purr": "res://assets/audio/sfx_cat_purr.wav",
		"cat_funny": "res://assets/audio/sfx_cat_funny.wav",
		"glass_clink": "res://assets/audio/sfx_glass_clink.wav",
		"flame_flare": "res://assets/audio/sfx_flame_flare.wav",
		"herb_rustle": "res://assets/audio/sfx_herb_rustle.wav",
		"breeze_window": "res://assets/audio/sfx_breeze_window.wav",
		"hourglass_sand": "res://assets/audio/sfx_hourglass_sand.wav",
		"thunder": "res://assets/audio/sfx_thunder.wav",
	}
	for k in sfx_map.keys():
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		var path: String = sfx_map[k]
		if ResourceLoader.exists(path):
			p.stream = load(path)
		add_child(p)
		_sfx_players[k] = p

	apply_volumes()
	call_deferred("_start_music_deferred")

func _start_music_deferred() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	ensure_music_playing()

func apply_volumes() -> void:
	if _music_player != null:
		if music_volume <= 0.01:
			_music_player.volume_db = -80.0
		else:
			_music_player.volume_db = linear_to_db(music_volume) - 6.0
	for k in _sfx_players.keys():
		var p: AudioStreamPlayer = _sfx_players[k]
		if sfx_volume <= 0.01:
			p.volume_db = -80.0
		else:
			var trim_db: float = -6.0 if String(k) == "thunder" else -2.0
			p.volume_db = linear_to_db(sfx_volume) + trim_db

func set_music_volume(val: float) -> void:
	music_volume = clampf(val, 0.0, 1.0)
	SaveManager.music_volume = music_volume
	apply_volumes()

func set_sfx_volume(val: float) -> void:
	sfx_volume = clampf(val, 0.0, 1.0)
	SaveManager.sfx_volume = sfx_volume
	apply_volumes()

func ensure_music_playing() -> void:
	if muted:
		return
	if _music_player.stream != null and not _music_player.playing:
		_music_player.play()
		_music_started = true

func play_sfx(name: String) -> void:
	if muted or sfx_volume <= 0.01:
		return
	if _sfx_players.has(name):
		var p: AudioStreamPlayer = _sfx_players[name]
		if p.stream != null:
			if name == "thunder":
				p.pitch_scale = randf_range(0.86, 1.04)
			else:
				p.pitch_scale = randf_range(0.95, 1.05)
			p.play()

func toggle_mute() -> bool:
	muted = not muted
	if muted:
		_music_player.stop()
	else:
		ensure_music_playing()
	return muted
