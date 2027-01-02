class_name Street
extends Node
## What is heard of the world outside, through the window: the street by day, a cart now and then, rain, the bell at dusk,
## and at night the house settling. It falls quiet when the work asks for quiet.

var day := 1.0            # 1 by day, 0 at night
var wet := false          # does it rain
var fire := 0.0          # how high the fire in the hearth burns
var hush := 0.0           # 1: nothing from outside is heard
var bed: AudioStreamPlayer; var rain: AudioStreamPlayer; var one: AudioStreamPlayer; var bell: AudioStreamPlayer; var embers: AudioStreamPlayer
var level := {}           # how loud each is now, 0 to 1
var next_cart := 9.0; var next_timber := 6.0; var strokes := 0; var next_stroke := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	bed = player("street_loop", true); rain = player("rain_loop", true); one = player("cart_1", false); bell = player("church_bell", false); embers = player("fire_loop", true)

func player(nm: String, round_: bool) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new(); var s: AudioStreamWAV = load("res://art/sound/%s.wav" % nm).duplicate()
	if round_: s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate) - 1
	p.stream = s; p.volume_db = -60.0; add_child(p); level[p] = 0.0; return p

func fade(p: AudioStreamPlayer, to: float, top: float, dt: float, quick := 1.6) -> void:
	level[p] = move_toward(level[p], to, dt * quick)
	p.volume_db = top + linear_to_db(maxf(level[p], 0.001))
	if p.stream.loop_mode != AudioStreamWAV.LOOP_DISABLED:
		if level[p] > 0.002 and not p.playing: p.play()
		elif level[p] <= 0.002 and p.playing: p.stop()

func _process(dt: float) -> void:
	dt = minf(dt, 0.1) / maxf(Engine.time_scale, 0.01)
	var open_ := 1.0 - hush; var pace := 5.0 if hush > 0.5 else 0.8     # it stops at once, and comes back slowly
	fade(bed, day * open_ * (0.35 if wet else 1.0), -19.0, dt, pace); fade(rain, open_ if wet else 0.0, -20.0, dt, pace)
	fade(one, open_, -17.0, dt, pace); fade(bell, 1.0 - 0.8 * hush, -13.0, dt, pace)
	fade(embers, fire * open_, -23.0, dt, pace)
	if day > 0.5:
		next_cart -= dt
		if next_cart < 0.0 and hush < 0.1: next_cart = rng.randf_range(38, 85); say(one, "cart_%d" % rng.randi_range(1, 2), rng.randf_range(0.92, 1.06))
	else:
		next_timber -= dt
		if next_timber < 0.0 and strokes == 0: next_timber = rng.randf_range(9, 24); say(one, "timber_%d" % rng.randi_range(1, 3), rng.randf_range(0.85, 1.05))
	if strokes > 0:
		next_stroke -= dt
		if next_stroke < 0.0: strokes -= 1; next_stroke = 2.9; say(bell, "church_bell", 1.0)

func say(p: AudioStreamPlayer, nm: String, pitch: float) -> void:
	p.stream = load("res://art/sound/%s.wav" % nm); p.pitch_scale = pitch; p.play()

func toll() -> void: strokes = 4; next_stroke = 0.9; next_timber = 15.0

## About one day in four is wet; never the first, and always the same days.
static func rains(day_: int, seed_: int) -> bool: return day_ > 0 and hash([day_, seed_, "rain"]) % 4 == 0
