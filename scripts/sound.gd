extends Node
## Original waveforms rendered offline by generate_audio.py.
## The two soundtrack layers crossfade independently. One-shots get independent
## stereo buses so two simultaneous threats keep distinct positions and tails.

const SCORES: Array[String] = ["theme", "warden", "sugar", "march", "ribbon", "frost", "storm"]
const ROOMS: Array[String] = ["hush", "cells", "machinery", "machinery", "wrap", "windbed", "windbed"]
const VOICES: Array[String] = ["laugh", "warm", "voice", "hurt"]
const GAIN: Dictionary = {
	"step": 0.24, "wood": 0.43, "pickup": 0.27, "unlock": 0.41, "wrong": 0.36,
	"door": 0.42, "throw": 0.42, "glue": 0.50, "light": 0.50, "shot": 0.42,
	"cannon": 0.72, "hurt": 0.57, "cold": 0.53, "laugh": 0.19, "lift": 0.46,
	"growl": 0.65, "eat": 0.48, "crackle": 0.55, "clink": 0.45, "paper": 0.61,
	"music": 0.47, "snow": 0.57, "sleigh": 0.49, "dive": 0.53, "crash": 0.68,
	"impact": 0.59, "chain": 0.25, "bang": 0.25, "toy": 0.34, "wind": 0.33,
	"hum": 0.36, "bell": 0.27, "chime": 0.42, "flame": 0.38, "heavy": 0.50,
	"melt": 0.60, "voice": 0.30, "warm": 0.33
}
const CHANNEL_COUNT := 10
var _pool: Array[AudioStreamPlayer] = []
var _panners: Array[AudioEffectPanner] = []
var _buses: Array[String] = []
var _tracks: Array[AudioStreamPlayer] = []
var _cache: Dictionary
var _scales: Dictionary = {"music":0.65, "effects":0.88, "voice":0.90}
var _slot := 0
var _floor_id := -2
var _last_score := ""
var _last_room := ""
var _laugh_delay := 0.0
var _random := RandomNumberGenerator.new()

func setup() -> void:
	if not _pool.is_empty():
		return
	for i in CHANNEL_COUNT:
		var p := AudioStreamPlayer.new()
		add_child(p)
		var bus := "Vale_%d_%d" % [get_instance_id(),i]
		AudioServer.add_bus()
		var n := AudioServer.bus_count - 1
		AudioServer.set_bus_name(n, bus)
		_buses.append(bus)
		p.bus = bus
		var pan := AudioEffectPanner.new()
		AudioServer.add_bus_effect(n, pan)
		_panners.append(pan)
		_pool.append(p)
	for i in 4:
		var layer := AudioStreamPlayer.new()
		add_child(layer)
		layer.set_meta("gain", 0.0)
		layer.set_meta("aim", 0.0)
		layer.set_meta("group", "music" if i < 2 else "effects")
		_tracks.append(layer)
	for sound: String in GAIN:
		_stream(sound)

func _exit_tree() -> void:
	for bus in _buses:
		var i := AudioServer.get_bus_index(bus)
		if i > 0:
			AudioServer.remove_bus(i)

func _stream(id: String, repeat: bool = false) -> AudioStreamWAV:
	if not _cache.has(id):
		var res := load("res://assets/audio/" + id + ".wav") as AudioStreamWAV
		if repeat:
			res.loop_begin = 0
			res.loop_end = roundi(res.get_length() * res.mix_rate)
			res.loop_mode = AudioStreamWAV.LOOP_FORWARD
		_cache[id] = res
	return _cache[id]

func volumes(settings: Dictionary) -> void:
	for group: String in _scales:
		if settings.has(group):
			_scales[group] = clampf(float(settings[group]), 0.0, 1.0)
	for p in _tracks + _pool:
		if p.has_meta("group"):
			_volume(p)

func _volume(p: AudioStreamPlayer) -> void:
	var value := float(p.get_meta("gain")) * float(_scales[p.get_meta("group")])
	p.volume_db = linear_to_db(value) if value > 0.0 else -100.0

func play(id: String, pan: float = 0.0) -> void:
	if not GAIN.has(id):
		return
	if _pool.is_empty():
		setup()
	for i in CHANNEL_COUNT:
		if not _pool[(_slot + i) % CHANNEL_COUNT].playing:
			_slot = (_slot + i) % CHANNEL_COUNT
			break
	var p := _pool[_slot]
	p.stop()
	_panners[_slot].pan = clampf(pan, -1, 1)
	_slot = (_slot + 1) % CHANNEL_COUNT
	p.stream = _stream(id)
	p.set_meta("gain", GAIN[id])
	p.set_meta("group", "voice" if id in VOICES else "effects")
	_volume(p)
	p.pitch_scale = _random.randf_range(0.93, 1.07) if id in ["step", "wood", "toy", "growl", "paper", "snow", "throw", "chain", "eat", "impact"] else 1.0
	if DisplayServer.get_name()!="headless":
		p.play()

func _crossfade(layer: int, id: String, gain: float) -> void:
	var p := _tracks[layer]
	var out := _tracks[layer + 1]
	if float(p.get_meta("aim")) > 0.0:
		p = _tracks[layer + 1]
		out = _tracks[layer]
	out.set_meta("aim", 0.0)
	p.stream = _stream(id, true)
	p.set_meta("aim", gain)
	p.set_meta("gain", 0.0)
	_volume(p)
	if DisplayServer.get_name()!="headless":
		p.play()

func ambience(index: int, music_distraction: bool, calm: bool) -> void:
	if _tracks.is_empty():
		setup()
	var at := clampi(index + 1, 0, 6)
	var score := SCORES[at]
	var room := ROOMS[at]
	if music_distraction:
		score = "carol"
	elif calm and index == 5:
		score = "peace"
		room = "hush"
	elif calm and index == 4:
		room = "embers"
	if _floor_id != index:
		_laugh_delay = 9.0
		_floor_id = index
	if score != _last_score:
		_last_score = score
		_crossfade(0, score, 0.56 if score == "carol" else 0.39)
	if room != _last_room:
		_last_room = room
		_crossfade(2, room, 0.19)

func _process(dt: float) -> void:
	for p in _tracks:
		var from := float(p.get_meta("gain"))
		var to := float(p.get_meta("aim"))
		if from == to:
			continue
		var value := move_toward(from, to, dt * (1.8 if _last_score == "carol" else 0.55))
		p.set_meta("gain", value)
		_volume(p)
		if value == 0.0:
			p.stop()
	if _floor_id == 0:
		_laugh_delay -= dt
		if _laugh_delay <= 0.0:
			play("laugh", _random.randf_range(-0.8, 0.8))
			_laugh_delay = _random.randf_range(28.0, 45.0)

