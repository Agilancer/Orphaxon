## All of the game's sound, made by arithmetic when it starts: there are no audio files. Effects are short swept
## tones and noise; the music is a slow loop of low pads with a plucked line over it, worked out a little each frame
## so that starting the game does not stall.
class_name Sfx
extends Node

const RATE := 22050
const MUSIC_RATE := 11025
const MUSIC_LEN := 12.0

static var inst: Sfx
static var muted := false

var _streams := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _music_buf := PackedByteArray()
var _music_i := 0


static func play(what: String, db := 0.0, pitch := 1.0) -> void:
	if inst == null or muted or not inst._streams.has(what):
		return
	var p := inst._players[inst._next]
	inst._next = (inst._next + 1) % inst._players.size()
	p.stream = inst._streams[what]
	p.volume_db = db
	p.pitch_scale = pitch
	p.play()


func _ready() -> void:
	inst = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	muted = OS.get_cmdline_user_args().has("--mute")
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_streams["shot"] = _wav(_sweep(0.1, 1700.0, 500.0, "sq", 0.3, 0.0, 6.0))
	_streams["blast"] = _wav(_sweep(0.34, 700.0, 90.0, "saw", 0.55, 0.25, 4.0))
	_streams["charged"] = _wav(_sweep(0.12, 600.0, 1400.0, "sin", 0.35))
	_streams["jump"] = _wav(_sweep(0.13, 300.0, 620.0, "sin", 0.4))
	_streams["jets"] = _wav(_sweep(0.22, 260.0, 900.0, "saw", 0.28, 0.3))
	_streams["land"] = _wav(_sweep(0.08, 140.0, 60.0, "sin", 0.6, 0.4, 7.0))
	_streams["dash"] = _wav(_sweep(0.2, 1200.0, 200.0, "saw", 0.4, 0.8))
	_streams["hit"] = _wav(_sweep(0.07, 900.0, 300.0, "sq", 0.32, 0.5))
	_streams["boom"] = _wav(_sweep(0.4, 260.0, 40.0, "saw", 0.6, 0.75))
	_streams["hurt"] = _wav(_sweep(0.3, 520.0, 110.0, "saw", 0.5, 0.15))
	_streams["death"] = _wav(_sweep(0.9, 400.0, 30.0, "saw", 0.6, 0.6, 3.0))
	_streams["spit"] = _wav(_sweep(0.16, 240.0, 520.0, "tri", 0.4, 0.2))
	_streams["door"] = _wav(_sweep(0.22, 180.0, 90.0, "sq", 0.22, 0.6))
	_streams["crumble"] = _wav(_sweep(0.45, 180.0, 50.0, "saw", 0.6, 0.9))
	_streams["orb"] = _wav(_notes([880.0, 1320.0], 0.06, "sin", 0.35))
	_streams["pickup"] = _wav(_notes([523.0, 659.0, 784.0, 1047.0], 0.09, "tri", 0.4))
	_streams["power"] = _wav(_notes([392.0, 523.0, 659.0, 784.0, 1047.0, 1319.0, 1568.0], 0.13, "tri", 0.42))
	_streams["save"] = _wav(_notes([523.0, 784.0, 1047.0], 0.16, "sin", 0.4))
	_streams["alarm"] = _wav(_notes([220.0, 185.0, 220.0, 185.0], 0.16, "sq", 0.25))
	_streams["ui"] = _wav(_notes([660.0], 0.05, "sin", 0.3))
	_music = AudioStreamPlayer.new()
	_music.volume_db = -15.0
	add_child(_music)
	if not muted:
		_music_buf.resize(int(MUSIC_LEN * MUSIC_RATE) * 2)
	else:
		set_process(false)


static func _wave(kind: String, x: float) -> float:
	match kind:
		"sq":
			return 1.0 if x < 0.5 else -1.0
		"saw":
			return 2.0 * x - 1.0
		"tri":
			return 4.0 * absf(x - 0.5) - 1.0
	return sin(TAU * x)


## A tone sliding from f0 to f1 with a sharp start and a dying tail, with some share of noise in it.
func _sweep(dur: float, f0: float, f1: float, kind: String, vol: float, noise := 0.0, decay := 5.0) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var ph := 0.0
	for i in n:
		var u := float(i) / n
		ph += f0 * pow(f1 / f0, u) / RATE
		var s := _wave(kind, ph - floorf(ph))
		if noise > 0.0:
			s = lerpf(s, randf_range(-1.0, 1.0), noise)
		out[i] = s * vol * minf(1.0, i / (0.004 * RATE)) * exp(-decay * u)
	return out


func _notes(freqs: Array, each: float, kind: String, vol: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for k in freqs.size():
		var last := k == freqs.size() - 1
		out.append_array(_sweep(each * (3.0 if last else 1.0), freqs[k], freqs[k], kind, vol, 0.0, 6.0 if last else 2.5))
	return out


func _wav(samples: PackedFloat32Array, rate := RATE) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = bytes
	return w


## The music, a slice a frame until it is all there, then played round and round.
func _process(_delta: float) -> void:
	var total := _music_buf.size() / 2
	if _music_i >= total:
		var w := AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate = MUSIC_RATE
		w.stereo = false
		w.data = _music_buf
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = total
		_music.stream = w
		_music.play()
		set_process(false)
		return
	var roots := [73.42, 87.31, 65.41, 55.0]
	var scale := [1.0, 1.189, 1.335, 1.498, 1.782, 2.0]
	var line := [0, 3, 1, 4, 2, 5, 3, 1]
	var stop := mini(total, _music_i + 4500)
	for i in range(_music_i, stop):
		var t := float(i) / MUSIC_RATE
		var bar := int(t / 3.0) % 4
		var root: float = roots[bar]
		var tb := fmod(t, 3.0)
		var env := smoothstep(0.0, 0.5, tb) * smoothstep(3.0, 2.4, tb)
		var s := 0.3 * sin(TAU * root * t) + 0.12 * sin(TAU * root * 2.006 * t) \
				+ 0.09 * sin(TAU * root * 3.0 * t + 0.6 * sin(TAU * 0.21 * t)) + 0.07 * sin(TAU * root * 4.757 * t)
		s *= env * (0.8 + 0.2 * sin(TAU * 0.33 * t))
		var step := int(t / 0.375)
		var ts := fmod(t, 0.375)
		var r: float = scale[line[(step + bar * 3) % 8]]
		if step % 8 != 7:
			s += 0.085 * sin(TAU * root * 4.0 * r * ts) * exp(-ts * 8.0) * minf(1.0, ts / 0.004)
		_music_buf.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 30000.0))
	_music_i = stop
