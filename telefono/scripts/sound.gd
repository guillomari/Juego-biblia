class_name Sound
extends Node

const MUSIC_DB := -9.0
const DUCK_DB := -19.0

var muted := false
var voices := true
var _pool: Array[AudioStreamPlayer] = []
var _music := AudioStreamPlayer.new()
var _voice := AudioStreamPlayer.new()
var _queue: Array[String] = []
var _now := ""
var _last := {}
var _cache := {}


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	add_child(_music)
	_music.volume_db = MUSIC_DB
	add_child(_voice)
	_voice.volume_db = 2.0
	_voice.finished.connect(_next_voice)


func _process(dt: float) -> void:
	_music.volume_db = move_toward(_music.volume_db, DUCK_DB if _voice.playing else MUSIC_DB, dt * 30.0)


func play(id: String, db := 0.0, gap := 0.05, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if muted or now - _last.get(id, -9.0) < gap:
		return
	_last[id] = now
	for p in _pool:
		if not p.playing:
			p.stream = _stream(id)
			p.volume_db = db - (4.0 if _voice.playing else 0.0)
			p.pitch_scale = pitch * randf_range(0.97, 1.03)
			p.play()
			return


## Voz grabada de audio/voz. Corta la anterior, salvo con after: entonces espera su turno.
func say(id: String, after := false) -> void:
	if id == "" or muted or not voices:
		return
	if after and _voice.playing:
		_queue.append(id)
		return
	_queue.clear()
	_speak(id)


## Aviso corto que no interrumpe un versículo de la batalla.
func say_soft(id: String, after := false) -> void:
	if not (_voice.playing and _now.begins_with("p_")):
		say(id, after)


func hush() -> void:
	_queue.clear()
	_voice.stop()


func hold_voice(on: bool) -> void:
	_voice.stream_paused = on


func set_voices(on: bool) -> void:
	voices = on
	if not on:
		hush()


func _speak(id: String) -> void:
	if not _cache.has(id):
		_cache[id] = load("res://audio/voz/%s.mp3" % id)
	_voice.stream_paused = false
	_voice.stream = _cache[id]
	_now = id
	_voice.play()


func _next_voice() -> void:
	if not _queue.is_empty():
		_speak(_queue.pop_front())


func music(id: String) -> void:
	var s: AudioStreamWAV = _stream(id)
	if _music.stream == s and _music.playing:
		return
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = int(s.get_length() * s.mix_rate)
	_music.stream = s
	if not muted:
		_music.play()


func set_muted(m: bool) -> void:
	muted = m
	if m:
		hush()
		_music.stop()
	elif _music.stream:
		_music.play()


func _stream(id: String) -> AudioStream:
	if not _cache.has(id):
		_cache[id] = load("res://audio/%s.wav" % id)
	return _cache[id]
