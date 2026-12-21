extends Node
## Procedural SFX. Every sound is synthesised at startup into an AudioStreamWAV (16-bit mono).
##
## Why not AudioStreamGenerator: non-threaded Web exports (the itch.io-friendly build) play
## audio as Web Audio samples, and pushing frames into a generator every frame is unreliable
## there. Pre-rendered WAV buffers are made by the same maths and work everywhere.

const RATE := 22050
const POOL := 6

var muted := false
var _bank: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _drone: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()

signal mute_changed(muted: bool)


func _ready() -> void:
	_rng.seed = 7
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	_bank = {
		"click": _tone([[1400.0, 0.018]], 0.25, "square", 0.002, 0.016),
		"tab_open": _tone([[520.0, 0.04], [780.0, 0.05]], 0.18, "square", 0.003, 0.04),
		"tab_close": _tone([[660.0, 0.035], [440.0, 0.05]], 0.2, "triangle", 0.002, 0.05),
		"sticky": _tone([[110.0, 0.09]], 0.45, "square", 0.001, 0.08, 0.35),
		"notify": _tone([[880.0, 0.06], [1175.0, 0.09]], 0.22, "sine", 0.004, 0.08),
		"send": _sweep(300.0, 900.0, 0.12, 0.22),
		"conflict": _tone([[92.0, 0.22], [87.0, 0.22]], 0.4, "saw", 0.005, 0.2, 0.15),
		"pickup": _tone([[990.0, 0.03], [1320.0, 0.05]], 0.2, "square", 0.002, 0.05),
		"bin": _noise_burst(0.14, 0.35, 2600.0),
		"type": _noise_burst(0.018, 0.18, 5200.0),
		"erase": _tone([[300.0, 0.03], [200.0, 0.04]], 0.18, "square", 0.002, 0.03),
		"transition": _glitch(0.32, 0.3),
		"collapse": _sweep(220.0, 38.0, 2.6, 0.45, "saw"),
		"win": _tone([[784.0, 0.045], [988.0, 0.045], [1175.0, 0.045], [1568.0, 0.11]], 0.22, "square", 0.002, 0.09),
		"let_go": _tone([[262.0, 0.3], [220.0, 0.45]], 0.16, "sine", 0.03, 0.4),
		"day_end": _tone([[523.0, 0.15], [392.0, 0.15], [330.0, 0.35]], 0.2, "triangle", 0.01, 0.3),
	}
	_drone = AudioStreamPlayer.new()
	_drone.stream = _drone_loop()
	_drone.volume_db = -20.0
	add_child(_drone)


func play(id: String, pitch: float = 1.0) -> void:
	if muted or not _bank.has(id):
		return
	var p := _players[_next]
	_next = (_next + 1) % POOL
	p.stream = _bank[id]
	p.pitch_scale = pitch
	p.play()


func set_muted(m: bool) -> void:
	muted = m
	AudioServer.set_bus_mute(0, m)
	mute_changed.emit(m)


func toggle_mute() -> void:
	set_muted(not muted)


## Ambient hum; lower mood = lower, louder, more unstable.
func update_drone(mood01: float) -> void:
	if not _drone.playing and not muted:
		_drone.play()
	_drone.pitch_scale = lerpf(0.55, 1.0, mood01)
	_drone.volume_db = lerpf(-14.0, -26.0, mood01)


func stop_drone() -> void:
	_drone.stop()


# ------------------------------------------------------------------ synthesis
func _osc(shape: String, phase: float) -> float:
	match shape:
		"square":
			return 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
		"triangle":
			return 4.0 * absf(fmod(phase, 1.0) - 0.5) - 1.0
		"saw":
			return 2.0 * fmod(phase, 1.0) - 1.0
		_:
			return sin(phase * TAU)


func _wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w


## notes: [[freq, seconds], ...] played back to back.
func _tone(notes: Array, vol: float, shape: String, attack: float, release: float, wobble: float = 0.0) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	for n in notes:
		var f: float = n[0]
		var len := int(RATE * float(n[1]))
		var phase := 0.0
		for i in len:
			var t := float(i) / RATE
			var env := minf(1.0, t / maxf(attack, 0.0001)) * minf(1.0, (float(len - i) / RATE) / maxf(release, 0.0001))
			phase += f * (1.0 + wobble * sin(t * 40.0)) / RATE
			out.append(_osc(shape, phase) * env * vol)
	return _wav(out)


func _sweep(f0: float, f1: float, seconds: float, vol: float, shape: String = "sine") -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var len := int(RATE * seconds)
	var phase := 0.0
	for i in len:
		var k := float(i) / len
		phase += lerpf(f0, f1, k) / RATE
		var env := minf(1.0, k * 30.0) * (1.0 - k)
		out.append(_osc(shape, phase) * env * vol)
	return _wav(out)


func _noise_burst(seconds: float, vol: float, cutoff: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var len := int(RATE * seconds)
	var a := clampf(cutoff / RATE * TAU, 0.0, 1.0)
	var y := 0.0
	for i in len:
		y += a * (_rng.randf_range(-1.0, 1.0) - y)
		out.append(y * vol * 2.0 * (1.0 - float(i) / len))
	return _wav(out)


func _glitch(seconds: float, vol: float) -> AudioStreamWAV:
	var out := PackedFloat32Array()
	var len := int(RATE * seconds)
	var hold := 0.0
	for i in len:
		if i % 300 == 0:
			hold = _rng.randf_range(-1.0, 1.0)
		var k := float(i) / len
		out.append((hold * 0.6 + _osc("square", i * 180.0 / RATE) * 0.4) * vol * (1.0 - k))
	return _wav(out)


func _drone_loop() -> AudioStreamWAV:
	# 2 s loop; partials are whole cycles per loop so it is seamless.
	var out := PackedFloat32Array()
	var len := RATE * 2
	for i in len:
		var t := float(i) / RATE
		var s := sin(TAU * 55.0 * t) * 0.5 + sin(TAU * 82.5 * t) * 0.25 + sin(TAU * 110.5 * t) * 0.12
		s *= 0.8 + 0.2 * sin(TAU * 0.5 * t)
		out.append(s * 0.5)
	return _wav(out, true)
