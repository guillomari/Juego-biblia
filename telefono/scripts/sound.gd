class_name Sound
extends Node

var muted := false
var _pool: Array[AudioStreamPlayer] = []
var _music := AudioStreamPlayer.new()
var _last := {}
var _cache := {}


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	add_child(_music)
	_music.volume_db = -9.0


func play(id: String, db := 0.0, gap := 0.05, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if muted or now - _last.get(id, -9.0) < gap:
		return
	_last[id] = now
	for p in _pool:
		if not p.playing:
			p.stream = _stream(id)
			p.volume_db = db
			p.pitch_scale = pitch * randf_range(0.97, 1.03)
			p.play()
			return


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
		_music.stop()
	elif _music.stream:
		_music.play()


func _stream(id: String) -> AudioStream:
	if not _cache.has(id):
		_cache[id] = load("res://audio/%s.wav" % id)
	return _cache[id]
