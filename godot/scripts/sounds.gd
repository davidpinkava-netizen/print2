class_name Sounds
extends Node
## The sounds of the shop, made from noise and a few struck tones. No recordings.

const RATE := 22050
var bank := {}
var players: Array[AudioStreamPlayer] = []
var creak: AudioStreamPlayer

func _ready() -> void:
	bank["tick"] = make(0.06, 2600, 90, 0.35, 0.5)
	bank["wood"] = make(0.16, 210, 38, 0.35, 0.8)
	bank["thud"] = make(0.34, 74, 15, 0.25, 1.0)
	bank["dab"] = make(0.11, 120, 42, 0.8, 0.45)
	bank["paper"] = make(0.30, 0, 11, 1.0, 0.28)
	bank["water"] = make(0.5, 0, 7, 0.55, 0.25)
	bank["ring"] = make(0.5, 520, 9, 0.06, 0.55)
	bank["creak"] = make(0.5, 95, 5, 0.4, 0.4)
	bank["knock"] = make(0.5, 56, 9, 0.12, 1.0)
	bank["tack"] = make(0.09, 900, 60, 0.95, 0.3)
	bank["crack"] = make(0.2, 330, 30, 0.7, 0.9)
	bank["bell"] = make(1.6, 660, 2.6, 0.0, 0.5)
	bank["rip"] = torn()
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)

func make(sec: float, freq: float, decay: float, noise: float, vol: float) -> AudioStreamWAV:
	var n := int(sec * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var low := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(freq * 7 + decay * 13 + 1)
	for i in n:
		var t := float(i) / RATE
		low = lerpf(low, rng.randf_range(-1, 1), 0.35)
		var v := low * noise * 1.8
		if freq > 0.0:
			v += (sin(TAU * freq * t) + 0.4 * sin(TAU * freq * 2.76 * t) * exp(-decay * t)) * (1.0 - noise) * 0.7
		v *= exp(-decay * t) * minf(1.0, i / 40.0) * vol
		data.encode_s16(i * 2, int(clampf(v, -1, 1) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.data = data
	return w

## Paper torn slowly from end to end: a run of small cracks that comes thicker, over a dry hiss.
func torn() -> AudioStreamWAV:
	var n := int(2.6 * RATE); var d := PackedByteArray(); d.resize(n * 2); var r := RandomNumberGenerator.new(); r.seed = 5; var low := 0.0; var snap := 0.0; var was := 0.0
	for i in n:
		var t := float(i) / n; var w := r.randf_range(-1, 1); low = lerpf(low, w, 0.5); var high := w - was; was = w
		if r.randf() < (90.0 + 420.0 * t) / RATE: snap = r.randf_range(0.35, 1.0)
		snap *= 0.985; var much := smoothstep(0.0, 0.08, t) * (1.0 - smoothstep(0.86, 1.0, t)) * (0.45 + 0.55 * t)
		d.encode_s16(i * 2, int(clampf((low * 0.16 + high * 0.10 + low * snap * 0.75) * much, -1, 1) * 30000))
	var s := AudioStreamWAV.new(); s.format = AudioStreamWAV.FORMAT_16_BITS; s.mix_rate = RATE; s.data = d; return s

func play(what: String, pitch := 1.0, db := 0.0) -> void:
	for p in players:
		if not p.playing:
			p.stream = bank[what].pick_random() if bank[what] is Array else bank[what]
			p.pitch_scale = clampf(pitch, 0.2, 4.0)
			p.volume_db = db
			p.play()
			return

## The better sounds the designer chose: several of each, so that no two blows are the same.
const MORE := {pat = "ball_pat_", lift = "ball_lift_even_", bite = "press_bite_", home = "press_knock_", peel = "sheet_peel_", wedge = "wedge_", down = "block_down_", up = "block_up_", tick = "tap_", type = "type_"}
const TAKES := {pat = ["1", "2", "3", "4"], lift = ["1", "2", "3", "4"], bite = ["1", "2", "3"], home = ["1", "2", "3"], peel = ["1", "2", "3"], wedge = ["3_a", "3_b", "4_a", "4_b"], down = ["1", "2", "3", "4", "5"], up = ["1", "2", "3", "4"], tick = ["1", "2", "3", "4", "5"], type = ["1", "2", "3", "4", "5", "6"]}
func recordings() -> void:
	for k in MORE: bank[k] = TAKES[k].map(func(t): return load("res://art/sound/%s%s.wav" % [MORE[k], t]))
	bank["plane"] = range(1, 5).map(func(i): return load("res://art/sound/plane_%d.wav" % i)); bank["rest"] = range(1, 4).map(func(i): return load("res://art/sound/bar_rest_%d.wav" % i))
	bank["puff"] = load("res://art/sound/puff.wav")
	bank["cut"] = make(0.12, 0, 26, 1.0, 0.5)

func groan(_on: bool) -> AudioStreamPlayer:
	for p in players:
		if not p.playing: p.stream = load("res://art/sound/press_groan_loop.wav"); p.pitch_scale = 1.0; p.volume_db = -6; p.play(); return p
	return null
