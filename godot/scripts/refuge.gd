class_name Refuge
extends Node
## The end of the Devil's dream, in the shop itself, by its last candle. It plays by itself, in one movement: you come in and turn, the door
## falls to and is barred, you back away from it into the room; he beats on it; he wails, and his steps go off. Then you wake; or, if the
## sheet was an inflammatory one, something stirs on your right, you turn, and he comes wailing out from behind the press.
## Nothing here may jump: every movement and every sound begins and ends softly. Scenes 8 to 10 of docs/dream/script.md.

const IN := 0.15; const SLAM := 2.75; const BAR := 2.95; const DOWN := 3.47      # you turn; the door is to; the bar goes up; it lies
const BACK := 3.5; const BACKED := 8.4                                         # from when, and until when, you back away
const BLOWS := [[6.9, 0.55], [8.3, 0.75], [9.5, 1.0]]
const WAIL := 11.3; const OFF := 12.4; const WAIL2 := 14.4; const QUIET := 18.0  # he wails, goes, wails farther off, and is not heard any more
const WAKE := 21.5
const STIR := 18.6; const TURN := 19.0; const TURNED := 21.6; const STEP_OUT := 19.5; const WAIL3 := 24.3   # inflammatory: a noise, you turn, he comes
const DOOR := Vector3(-9.5, 128, 293); const TALL_EYE := 157.0
const AWAY := [Vector2(-9, 262), Vector2(-8, 222), Vector2(3, 184), Vector2(50, 160), Vector2(112, 120)]   # where you go (x, z): in, and backwards between the trough and the press

var d: Dream
var shop: Shop; var light: OmniLight3D; var flame: Node3D
var t := 0.0
var turned := Vector2.ZERO                  # the designer may look about in the suite; the dreamer may not
var bar_ := 0.0; var barring := false       # the bar: 0 stands by the door, 1 lies in its hooks
var hit := 0.0; var hit_v := 0.0            # the leaf, struck
var bump := 0.0; var bump_v := 0.0          # the bar, thrown up in its hooks
var soft := 0.3; var sharp_at := Vector3.ZERO; var lit := 1.0; var over := false
var fog: MeshInstance3D; var glow: OmniLight3D; var near: OmniLight3D; var bench: Node3D
var mine := Curve2D.new(); var eye := Vector3.ZERO; var yaw := 0.0; var pitch := 0.0

func begin(dream: Dream) -> void:
	d = dream; d.devil.visible = false; shop.outside.visible = false; d.hold_mouse(); d.told.visible = false
	bench = shop.white.get_parent(); bench.visible = false   # it would stand in your way, and in a dream nobody misses it
	for q in [[AWAY, mine]]:
		for i in q[0].size():
			var a: Vector2 = q[0][maxi(i - 1, 0)]; var b: Vector2 = q[0][mini(i + 1, q[0].size() - 1)]; var c := (b - a) / 6.0; q[1].add_point(q[0][i], -c, c)
	# what is seen through the open door, and under it when it is shut: the lit fog of the street
	var q := QuadMesh.new(); q.size = Vector2(9, 7); fog = Wood.add(d, q, Wood.mat({tone = 1.5, lo = -0.1, side = 0.0, deep = 0.2, glow = 0.16, ang = 0.0}), Vector3.ZERO, false); fog.position = Vector3(-0.1, 1.6, 7.6); fog.rotation.y = PI
	stones = Wood.group(d); Wood.box(stones, 400, 4, 460, shop.stone_m, 0, -3, 534)   # and its stones
	glow = lamp(3.2, 1.2, 0.9); glow.position = Vector3(-0.10, 1.2, 3.6)
	near = lamp(3.0, 0.8, 0.0)   # what shows you him
	swell(d.wind, -18.0, 0.8); swell(d.breath, -7.0, 0.5); d.breath.pitch_scale = 1.45
	d.him.smear(0.1, 0.0)   # nothing of him is left hanging in the air from where he was before
	d.street_at_door(Vector3(-0.095, -0.03, 3.0)); fog.visible = false; stones.visible = false   # until the door is to, the street itself is seen
	for c in [d.plate.cam, d.plate.lit_cam]: c.far = 260.0
	sharp_at = Vector3(0.3, 1.1, -0.3); place(0.0)
var stones: Node3D
func lamp(far: float, falls: float, much: float) -> OmniLight3D: var l := OmniLight3D.new(); l.light_cull_mask = 1; l.omni_range = far; l.omni_attenuation = falls; l.light_energy = much; d.add_child(l); return l

func leave() -> void: d.street_from_door(); get_parent().remove_child(self); queue_free()
func _exit_tree() -> void:   # the shop is left as it was found
	for q in [fog, glow, near, stones]: if is_instance_valid(q): q.queue_free()
	if not is_instance_valid(shop): return
	shop.outside.visible = true; shop.leaf_out.rotation = Vector3.ZERO; shop.leaf_out.position.z = 2.96; shop.bolt.transform = Transform3D(Basis.IDENTITY, LIES * Wood.CM); shop.dusting(99.0)
	if is_instance_valid(bench): bench.visible = true

const LIES := Vector3(-12, 131, 284.4)
const STANDS := Vector3(56, 60, 284)
func look(rel: Vector2) -> void: if d.free_mouse: turned = (turned + Vector2(-rel.x * 0.0022, -rel.y * 0.0018)).clamp(Vector2(-0.55, -0.35), Vector2(0.55, 0.35))
func at(when: float, dt: float) -> bool: return t >= when and t - dt < when
## From 0 to 1 with no jerk at either end.
static func ease_(a: float, b: float, x: float) -> float: var u := clampf((x - a) / (b - a), 0.0, 1.0); return u * u * u * (u * (u * 6.0 - 15.0) + 10.0)
func swell(p: AudioStreamPlayer, db: float, long: float) -> void: create_tween().tween_property(p, "volume_db", db, long)

func tick(dt: float, _mouse: Vector2, _screen: Vector2, _held: bool, kick: float) -> void:
	d.clock += dt; t += dt; var bad := d.tier == "inflammatory"
	if at(SLAM, dt): d.snd.play("home", 0.7, 3); d.snd.play("thud", 0.6, 2); d.jolt.call(0.35); swell(d.wind, -27.0, 0.7)
	if t >= SLAM + 0.05 and d.town:   # shut out
		d.street_from_door(); fog.visible = true; stones.visible = true
		for c in [d.plate.cam, d.plate.lit_cam]: c.far = 12.0
	if at(BAR, dt): barring = true; d.snd.play("wood", 1.0, -10)
	bar_ = pow(clampf((t - BAR) / (DOWN - BAR), 0.0, 1.0), 1.9)   # snatched up and flung across: it is fastest where it strikes the hooks
	if at(DOWN, dt): barred()
	for b in BLOWS: if at(b[0], dt): strike(b[1])
	# his going off: one wail at the door, steps that grow faint, another from far down the street
	if at(WAIL, dt): wail(d.cry_door, 0.86, -1.0)
	if at(WAIL2, dt): wail(d.cry_door, 0.74, -12.0)
	if t > OFF and t < QUIET and int((t - OFF) / 0.66) != int((t - dt - OFF) / 0.66): var u := (t - OFF) / (QUIET - OFF); d.snd.play("knock", 0.62 - 0.10 * u, -9.0 - 24.0 * u)
	if at(OFF, dt): swell(d.breath, -15.0, 5.0); swell(d.wind, -36.0, 5.0)
	d.breath.pitch_scale = lerpf(1.45, 0.85, ease_(OFF, QUIET, t))
	if t < QUIET or bad and t > TURN: d.beat_heart(dt, lerpf(1.9, 1.0, ease_(OFF, QUIET, t)) if t < TURN else 1.9)
	if bad: within(dt)
	elif t > QUIET:
		d.dark.modulate.a = ease_(QUIET + 0.5, WAKE, t)
		if t >= WAKE: end("He is gone.", false)
	# a struck leaf and a thrown bar come back to rest as heavy things do
	var left := dt
	while left > 0.0:
		var h := minf(left, 0.008); left -= h
		hit_v += (-hit * 420.0 - hit_v * 16.0) * h; hit = clampf(hit + hit_v * h, 0.0, 1.0); if hit == 0.0: hit_v = maxf(hit_v, 0.0)
		bump_v -= 9.0 * h; bump += bump_v * h
		if bump < 0.0:
			if bump_v < -0.8: d.snd.play("wood", 0.9, -8)
			bump = 0.0; bump_v = -bump_v * 0.3 if bump_v < -0.8 else 0.0
	if not over: place(dt, kick)

func wail(w: AudioStream, pitch_: float, db: float) -> void: d.cry.stream = w; d.cry.pitch_scale = pitch_; d.cry.volume_db = db; d.cry.play()
func strike(hard: float) -> void:
	hit_v = 11.0 * hard; bump_v = 1.45 * hard; d.jolt.call(0.45 * hard); d.snd.play("home", 0.45, 5.0 * hard); d.snd.play("thud", 0.4, 4.0 * hard); d.snd.play("crack", 0.7, -8); dust = 0.0
## The bar crashes into its hooks: the leaf shakes, the bar leaps once and falls again, dust comes down, and you feel it in your arms.
func barred() -> void:
	hit_v = 6.0; bump_v = 1.15; dust = 0.0; d.jolt.call(0.75)
	for q in [["thud", 0.55, 6.0], ["home", 0.55, 4.0], ["wood", 0.6, 3.0], ["crack", 0.55, -4.0]]: d.snd.play(q[0], q[1], q[2])
var dust := 99.0

func end(said: String, shouting: bool) -> void:
	if over: return
	over = true; d.state = "woken"; d.devil.visible = false; d.finish(shouting, said)

# ---------- he ----------

## He, standing at `p` (cm) and facing along `way`.
func seat(p: Vector3, way: float) -> void: d.devil.position = p * Wood.CM; d.devil.rotation = Vector3(0, way, 0); d.devil.visible = true

## How he comes out, moment by moment. He is not walking till the last: a claw feels round the post of the press and takes hold; he leans his
## head out past it, sideways, and looks; he draws himself round the post by it, rises to his height, and takes three steps towards you.
## when, where he stands (x, z in cm), which way he is turned (degrees, 0 is towards the door), how far he leans out to his left, bows, and
## sinks; the head on one side; how hard the left claw and the right hold the post; how far both reach for you; the mouth; how his face follows you
const HOW := ["when", "x", "z", "way", "out", "bow", "low", "tilt", "left", "right", "grasp", "mouth", "look", "lx", "ly", "lz", "lh", "lw", "lr", "le", "rx", "ry", "rz", "rh", "rw", "rr", "re"]   # and for either hand where the wrist is held (cm), how far the fingers point down, to which side they point and the palm is turned (degrees), and how far the elbow is drawn back
const KEYS := [   # the free floor behind the press is a passage, z -108 to -64; it is open from x 54 on
	[19.4, -20, -93, 80, 0, 6, 6, 0, 0.0, 0.0, 0.0, 0.0, 0.0, 30, 118, -96, 0, 80, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[20.8, -14, -93, 80, 0, 8, 6, 0, 0.9, 0.0, 0.0, 0.0, 0.2, 50, 126, -95, -10, 75, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],   # the left claw comes out first, and feels the air
	[21.9, -6, -93, 80, 0, 10, 6, 0, 1.0, 0.3, 0.0, 0.0, 0.6, 70, 142, -92, -25, 75, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[22.8, 4, -93, 79, 0, 14, 8, 8, 1.0, 1.0, 0.0, 0.1, 1.0, 84, 148, -87, -32, 70, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],   # the right comes to rest on the ball of the hind-post
	[24.1, 12, -93, 76, 0, 17, 10, 22, 1.0, 1.0, 0.0, 0.2, 1.0, 91, 150, -83, -34, 66, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[25.0, 38, -93, 70, 0, 12, 7, 14, 0.6, 1.0, 0.0, 0.6, 1.0, 102, 140, -72, -25, 50, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],   # he draws himself out by it
	[25.6, 64, -90, 56, 1, 10, 4, 6, 0.0, 0.3, 0.0, 0.9, 1.0, 110, 128, -60, -35, 65, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[26.5, 88, -68, 28, 0, 6, 0, -4, 0.0, 0.0, 0.1, 1.0, 1.0, 110, 128, -60, -35, 65, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[27.6, 96, -30, 12, 0, 6, 0, -8, 0.0, 0.0, 0.6, 0.9, 1.0, 110, 128, -60, -35, 65, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[28.7, 102, 4, 8, 0, 9, 1, -12, 0.0, 0.0, 1.0, 0.8, 1.0, 110, 128, -60, -35, 65, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[30.4, 108, 21, 6, 0, 12, 2, -16, 0.0, 0.0, 1.0, 1.0, 1.0, 110, 128, -60, -35, 65, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],   # from here on he never stops: LAST_ is when it is black, whatever the suite says
	[32.2, 110, 37, 4, 0, 14, 4, -10, 0.0, 0.0, 1.0, 0.9, 1.0, 110, 128, -60, -35, 65, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[LAST_, 111, 50, 3, 0, 16, 5, -4, 0.0, 0.0, 1.0, 1.0, 1.0, 110, 128, -60, -35, 65, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0],
	[36.0, 112, 70, 2, 0, 18, 6, 0, 0.0, 0.0, 1.0, 1.0, 1.0, 110, 128, -60, -35, 65, 0, 0.0, 39, 131, -59, 25, 20, 0, 1.0]]
const ON_KNOB := {x = 39.0, y = 131.0, z = -59.0, h = 25.0, w = 20.0, r = 0.0, e = 1.0}   # his right hand, when the palm lies on the ball of the hind-post (41.9, 124.3, -50)
const LAST_ := 33.7; const CLOSE := 28.7
## The moments of his last approach are stretched or pressed together, so that he is still coming on when it is black.
static func beat(when: float) -> float: return when if when <= CLOSE else CLOSE + (when - CLOSE) * clampf((LAST_ + 0.2 - CLOSE) / maxf(ends() + SOONER - CLOSE, 0.5), 0.3, 2.0)
const STEPS := [["r", 22.1, 22.8], ["l", 22.8, 23.5], ["r", 24.3, 24.85], ["l", 24.85, 25.4], ["r", 25.45, 25.95], ["l", 26.0, 26.5], ["r", 26.6, 27.15], ["l", 27.25, 27.8], ["r", 27.9, 28.45], ["l", 28.7, 29.3], ["r", 29.5, 30.1], ["l", 30.3, 30.9], ["r", 31.1, 31.7], ["l", 31.9, 32.5], ["r", 32.7, 33.3]]   # which foot is lifted, and set down
## One of those numbers at a moment: it goes from each to the next without stopping, and never beyond either.
static func told(what: String, when: float) -> float:
	Moves.start(); var K := Moves.keys; var c := HOW.find(what); var n := K.size(); if when <= K[0][0]: return K[0][c]
	if when >= K[-1][0]: return K[-1][c]
	var i := 0; while when > K[i + 1][0]: i += 1
	var slope := func(k: int) -> float: return (K[k + 1][c] - K[k][c]) / (K[k + 1][0] - K[k][0])
	var at_ := func(k: int) -> float:
		if k == 0 or k == n - 1: return 0.0
		var a: float = slope.call(k - 1); var b: float = slope.call(k); return 0.0 if a * b <= 0.0 else 2.0 * a * b / (a + b)
	var h: float = K[i + 1][0] - K[i][0]; var u: float = (when - K[i][0]) / h; var u2 := u * u; var u3 := u2 * u
	return (2.0 * u3 - 3.0 * u2 + 1.0) * K[i][c] + (u3 - 2.0 * u2 + u) * h * at_.call(i) + (3.0 * u2 - 2.0 * u3) * K[i + 1][c] + (u3 - u2) * h * at_.call(i + 1)
static func stood(when: float) -> Transform3D: return Transform3D(Basis(Vector3.UP, deg_to_rad(told("way", when))), Vector3(told("x", when), 0, told("z", when)))
## Where a foot is on the floor: [place, how far through its step or -1].
static func foot(which: String, when: float) -> Array:
	var own := Vector3(7 if which == "l" else -12, 0, -8 if which == "l" else -16) * 0.9; var p := stood(21.4) * own   # one before the other: it is narrow there
	for q in STEPS:
		if q[0] != which or when <= q[1]: continue
		if which == "l" and q[1] > 25.0: own.x = 13.5
		var n := stood(q[2] + 0.30) * (own + Vector3(0, 0, 9)); if when >= q[2]: p = n; continue
		var u: float = (when - q[1]) / (q[2] - q[1]); return [p.lerp(n, u * u * (3.0 - 2.0 * u)), u]
	return [p, -1.0]
func to_him(p: Vector3) -> Vector3: return d.devil.transform.affine_inverse() * (p * Wood.CM) / d.him.scale.x

func within(dt: float) -> void:
	if at(STIR, dt):
		for q in [["creak", 0.55, 2.0], ["wood", 0.6, -3.0]]: d.on_right(q[0], q[1], q[2])
		swell(d.breath, -50.0, 0.5)
	if at(STIR + 0.75, dt): d.on_right("creak", 0.42, 3.0)
	if at(21.1, dt): d.on_right("wood", 1.5, -6.0)   # claws on the post
	if at(24.2, dt): d.on_right("creak", 0.50, 1.0)   # it gives under him
	if at(WAIL3, dt): wail(d.cry_right, 1.0, -6.0); swell(d.cry, 2.0, 1.4)
	for q in STEPS: if beat(t) >= q[2] and beat(t - dt) < q[2]: d.snd.play("knock", 0.6, -7)
	if t < STEP_OUT: return
	emerge(t); d.him.smear(dt, 0.75); top = maxf(top, d.face().y)
	ending(dt)
var top := 0.0

func emerge(when: float) -> void:
	when = beat(when)
	var s := stood(when); seat(s.origin, s.basis.get_euler().y); var v := func(k: String) -> float: return told(k, when)
	var breath_ := sin(when * 2.1); var out: float = v.call("out"); var held: float = v.call("grasp"); var look: float = v.call("look")
	var p := {hips = Vector3(out * 0.45, 92.0 - v.call("low"), -14.0), lean = v.call("bow"), roll = -out * 0.55, waist = Vector3(4, 0, -out * 0.30), chest = Vector3(5.0 + breath_ * 0.8, 0, -out * 0.35), plume = [Vector3(breath_ * 2.0, 0, 0), Vector3(breath_ * 2.0, 0, 0)]}
	for q in ["l", "r"]:
		var f := foot(q, when); var u: float = f[1]; var l := to_him(f[0]); var up := 0.0
		if u >= 0.0: l.y = 13.0 * sin(u * PI) * (1.0 - 0.3 * u); up = 0.5 * sin(minf(u * 1.7, 1.0) * PI) - 0.25 * smoothstep(0.55, 0.85, u) * (1.0 - smoothstep(0.85, 1.0, u))
		p["foot_" + q] = [l + Vector3(0, 6, 0), up]
	# the arms: drawn up before him, on the post, or out towards your face
	var sway := Vector3(sin(when * 1.3) * 2.0, sin(when * 1.7) * 2.5, 0); var aim_ := to_him(eye)
	for q in [["l", 1.0, "left"], ["r", -1.0, "right"]]:
		var x: float = q[1]; var rest_ := Vector3(x * 20.0, 116.0 + x * 5.0, 30.0) + sway * x; var grip: float = v.call(q[2])
		var far := Vector3(aim_.x + x * 21.0, 146.0 - x * 9.0, minf(74.0, aim_.z - 24.0)) + sway * x
		var h := rest_.lerp(far, held).lerp(to_him(Vector3(v.call(q[0] + "x"), v.call(q[0] + "y"), v.call(q[0] + "z"))), smoothstep(0.0, 1.0, grip)); h.y += 48.0 * grip * (1.0 - grip)   # lifted on, and lifted off
		p["hand_" + q[0]] = h; p["elbow_" + q[0]] = Vector3(x * 0.5, -1.0, -0.35).lerp(Vector3(-x * 1.5, -0.6, -1.0), smoothstep(0.0, 0.5, grip) * v.call(q[0] + "e")); p["hang_" + q[0]] = Vector3(lerpf(30.0, -14.0, held), 0, 0); p["lie_" + q[0]] = [s.basis.inverse() * Devil.bend(Vector3(v.call(q[0] + "h"), v.call(q[0] + "w"), v.call(q[0] + "r"))), smoothstep(0.0, 1.0, grip)]
	p.hang = Vector3.ZERO
	var to := eye - s * Vector3(0, 0, 34.0 * smoothstep(6.0, 16.0, v.call("bow"))); var round_ := clampf(rad_to_deg(angle_difference(s.basis.get_euler().y, atan2(to.x, to.z))), -80.0, 80.0) * look
	var up_: float = -(v.call("bow") - 7.0) * look   # bowed as he is, his eyes stay on yours
	p.neck = Vector3(-4 + up_ * 0.4, round_ * 0.4, -out * 0.25); p.head = Vector3(up_ * 0.6, round_ * 0.6, v.call("tilt")); p.jaw = Vector3(-20.0 * v.call("mouth"), 0, 0); d.him.pose(p)

## The colours, the picture turned inside out, and the dark. How long and how strong each is, is told in the suite (pages "Trip" and "Dark").
static func look_() -> Dictionary: return DreamLook.of("devil", "press")
static func trip_at() -> float: return 27.4 + look_().end_at
## It is dark a little before he has quite reached you (the designer, 2027-01-04): the dark comes this much sooner, and he comes on at the same pace.
const SOONER := 0.8
static func inside_out() -> float: return maxf(look_().inv_long - SOONER, 0.0)
static func ends() -> float: var q := look_(); return trip_at() + q.end_long + inside_out() + q.blk_long
func ending(dt: float) -> void:
	var q := look_(); var a := trip_at(); var b: float = a + q.end_long; var c: float = b + inside_out(); var e := ends()
	if at(a, dt): wail(d.cry_right, 0.9, -7.0); swell(d.cry, 0.0, 1.0); create_tween().tween_property(d.cry, "pitch_scale", 0.34, maxf(e - a, 0.5))   # his voice is drawn out with the picture
	if at(c, dt): swell(d.cry, -50.0, q.blk_long + 0.3); swell(d.wind, -60.0, q.blk_long)
	DreamLook.trip(ease_(a, lerpf(a, b, 0.75) + 0.01, t), ease_(b - q.inv_soft * 0.5, b + q.inv_soft * 0.5, t), ease_(c, e, t), dt)
	if t >= e: d.dark.color = Color.BLACK; end("", true)

# ---------- the door, the light and the eye ----------

func place(dt: float, kick := 0.0) -> void:
	var shut := clampf((t - SLAM + 0.95) / 0.95, 0.0, 1.0); shut *= shut   # thrown to, as a heavy door falls
	shop.leaf_out.rotation.y = lerpf(1.75, 0.0, shut) + hit * 0.030
	shop.leaf_out.position.z = 2.96 - hit * 0.030
	var mid := Vector3(20, 150, 262); var p := STANDS.lerp(mid, bar_).lerp(mid.lerp(LIES, bar_), bar_)
	shop.bolt.transform = Transform3D(Basis(Vector3.BACK, lerpf(PI / 2 - 0.10, 0.0, smoothstep(0.1, 0.9, bar_))) * Basis(Vector3.RIGHT, -0.08 * (1.0 - bar_)), p * Wood.CM)
	if bar_ >= 1.0: shop.bolt.position += Vector3(0, bump, -hit * 0.02); shop.bolt.rotation.z += bump * 1.1
	# he is not seen in the doorway (D): there is only the fog, and his breath
	if dust < 9.0: dust += dt; shop.dusting(dust); shop.shaken.global_position = Vector3(-0.10, 0.70, 2.72) if dust < 3.4 else shop.press.global_position
	light.light_energy = 1.15 * 1.9 * lit * DreamLook.now.get("candle", 1.0) * (1.0 + 0.25 * d.plate.gutter(4.2)); flame.visible = true; glow.light_energy = 0.9 * (1.0 - ease_(OFF, QUIET, t))
	# in by the first of the way, and then backwards along the rest of it
	var first := mine.get_closest_offset(AWAY[1]); var e := mine.sample_baked(first * ease_(-0.9, 1.5, t) + (mine.get_baked_length() - first) * ease_(BACK, BACKED, t), true)
	var back := ease_(BACK, BACK + 0.8, t) * (1.0 - ease_(BACKED - 1.0, BACKED, t)); eye = Vector3(e.x, TALL_EYE + sin(t * 1.25) * 0.7 + sin(t * 5.2) * 0.9 * back, e.y)
	# you turn to the right, both times
	var door := to(DOOR); door.x = fposmod(door.x, TAU) - TAU; var k := ease_(IN, 2.05, t); yaw = door.x * k; pitch = lerpf(-0.12, door.y, k); var fov := lerpf(78.0, 62.0, ease_(0.2, 3.2, t))
	if d.tier == "inflammatory" and t > TURN:
		var on_ := ease_(24.0, 27.5, t); var there := to(Vector3(lerpf(52.0, told("x", beat(t)), on_), 150, lerpf(-80.0, told("z", beat(t)), on_))); there.x = fposmod(there.x, TAU) - TAU
		if there.x > yaw: there.x -= TAU
		var r := ease_(TURN, TURNED, t); yaw = lerpf(yaw, there.x, r); pitch = lerpf(pitch, there.y, r); fov = lerpf(fov, 54.0, ease_(TURN + 1.0, 28.0, t))
		near.position = (eye + Vector3(20, 12, -20)) * Wood.CM; near.light_energy = 0.55 * ease_(TURN + 0.4, TURNED + 0.8, t) * DreamLook.now.get("candle", 1.0)
	var cam := d.plate.cam; cam.fov = fov; cam.position = eye * Wood.CM
	if d.town: d.seen_through_door(cam.position)
	cam.basis = Basis(Vector3.UP, yaw + turned.x) * Basis(Vector3.RIGHT, pitch + turned.y - deg_to_rad(kick) * 0.6) * Basis(Vector3.BACK, sin(t * 0.8) * 0.004)
	# what the eye rests on is sharp
	var on := d.face() if t > TURN + 0.8 and d.devil.visible else DOOR * Wood.CM if t > 0.9 else Vector3(0.3, 1.1, -0.3); var q := 1.0 - exp(-dt * 3.0)
	d.plate.follow(); soft = lerpf(soft, 0.62 if t > TURN and d.devil.visible else 0.34, q); sharp_at = sharp_at.lerp(on, q); d.plate.air(soft * DreamLook.now.get("focus", 1.0), sharp_at, false); d.plate.sweep(dt, 0.7 * DreamLook.now.get("blur", 1.0))
	d.shade.fall(d.devil.global_position + Vector3(0, 1.0, 0), light.global_position, false, DreamLook.now.get("shade", 0.8) if d.devil.visible and t > SLAM else 0.0)
## How one must turn and bow the head to look at a place: 0 is towards the far end of the shop.
func to(p: Vector3) -> Vector2: var v := p - eye; return Vector2(atan2(-v.x, -v.z), atan2(v.y, Vector2(v.x, v.z).length()))
