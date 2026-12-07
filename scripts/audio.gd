extends Node

const SFX_DIR := "res://assets/audio/sfx/"
const MUSIC_DIR := "res://assets/audio/music/"
const EXT := [".mp3", ".ogg", ".wav"]
const MAX_VOICES := 24
const SHOT := ["air_shot", "water_shot", "rock_shot", "fire_shot", "deflect"]
const HIT := ["air_hit", "water_hit", "rock_hit", "fire_hit", "deflect"]
const HIT_STRONG := ["air_hit", "water_hit", "rock_crash", "fire_explosion", "round_gong"]

var cache := {}
var missing := {}
var last_play := {}
var voices := 0
var music_player: AudioStreamPlayer
var music_name := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("SFX")
	_ensure_bus("Music")
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	apply_volumes()


func _ensure_bus(n: String) -> void:
	if AudioServer.get_bus_index(n) == -1:
		AudioServer.add_bus()
		var i := AudioServer.get_bus_count() - 1
		AudioServer.set_bus_name(i, n)
		AudioServer.set_bus_send(i, "Master")


func apply_volumes() -> void:
	_set_bus("SFX", GameState.sfx_volume)
	_set_bus("Music", GameState.music_volume)


func _set_bus(n: String, v: float) -> void:
	var i := AudioServer.get_bus_index(n)
	if i >= 0:
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))


func _find_stream(dir: String, n: String) -> AudioStream:
	var key := dir + n
	if cache.has(key):
		return cache[key]
	for e in EXT:
		var p: String = dir + n + e
		if ResourceLoader.exists(p):
			cache[key] = load(p)
			return cache[key]
	if not missing.has(key):
		missing[key] = true
		print("AUDIO: no file named '", n, "' in ", dir)
	cache[key] = null
	return null


# One sound effect. With a position it is 3D (louder when the camera is close).
func sfx(n: String, pos := Vector3.INF, vol_db := 0.0, pitch_var := 0.08) -> void:
	var now := Time.get_ticks_msec()
	if now - int(last_play.get(n, -1000)) < 60:
		return                       # no machine-gun repeats of the same sound
	var s := _find_stream(SFX_DIR, n)
	if s == null or voices >= MAX_VOICES:
		return
	last_play[n] = now
	var p
	if pos == Vector3.INF or get_viewport().get_camera_3d() == null:
		p = AudioStreamPlayer.new()
	else:
		p = AudioStreamPlayer3D.new()
		p.max_distance = 70.0
		p.unit_size = 14.0
	p.stream = s
	p.bus = "SFX"
	p.volume_db = vol_db
	p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var)
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	if p is AudioStreamPlayer3D:
		p.global_position = pos
	voices += 1
	p.finished.connect(func():
		voices -= 1
		p.queue_free())
	p.play()


func shot(element: int, pos: Vector3) -> void:
	if element >= 0 and element < SHOT.size():
		sfx(SHOT[element], pos, -4.0)


func hit(element: int, pos: Vector3, strong := false) -> void:
	if element < 0 or element >= HIT.size():
		return
	var n: String = HIT_STRONG[element] if strong else HIT[element]
	if _find_stream(SFX_DIR, n) == null:
		n = HIT[element]
	sfx(n, pos, 0.0)


func music(n: String) -> void:
	if n == music_name and music_player.playing:
		return
	music_name = n
	var s := _find_stream(MUSIC_DIR, n)
	if s == null:
		music_player.stop()
		return
	_make_loop(s)
	var tw := create_tween()
	if music_player.playing:
		tw.tween_property(music_player, "volume_db", -40.0, 0.4)
	tw.tween_callback(func():
		music_player.stream = s
		music_player.volume_db = -40.0
		music_player.play())
	tw.tween_property(music_player, "volume_db", 0.0, 0.8)


func _make_loop(s: AudioStream) -> void:
	if s is AudioStreamOggVorbis:
		s.loop = true
	elif s is AudioStreamMP3:
		s.loop = true
	elif s is AudioStreamWAV:
		var wav := s as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var bytes_per_sample := 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
		var channels := 2 if wav.stereo else 1
		if wav.data.size() > 0:
			wav.loop_end = wav.data.size() / (bytes_per_sample * channels)
