class_name Refuge
extends Node
## The end of the Devil's dream, in the shop itself, by its last candle. It plays by itself, in one movement: you come in and turn, the door
## falls to and is barred, you back away from it into the room; he beats on it; he wails, and his steps go off. Then you wake; or, if the
## sheet was an inflammatory one, something stirs on your right, you turn, and he comes wailing out from behind the press.
## Nothing here may jump: every movement and every sound begins and ends softly. Scenes 8 to 10 of docs/dream/script.md.

const IN := 0.15; const SLAM := 1.9; const BAR := 2.15; const DOWN := 3.1      # you turn; the door is to; the bar goes up; it lies
const BACK := 2.7; const BACKED := 8.4                                         # from when, and until when, you back away
const BLOWS := [[6.9, 0.55], [8.3, 0.75], [9.5, 1.0]]
const WAIL := 11.3; const OFF := 12.4; const WAIL2 := 14.4; const QUIET := 18.0  # he wails, goes, wails farther off, and is not heard any more
const WAKE := 21.5
const STIR := 18.6; const TURN := 19.0; const TURNED := 21.6; const STEP_OUT := 19.9; const WAIL3 := 21.0; const CUT := 24.6   # inflammatory: a noise, you turn, he comes
const DOOR := Vector3(-9.5, 128, 293); const TALL_EYE := 157.0
const AWAY := [Vector2(-9, 262), Vector2(-8, 222), Vector2(3, 184), Vector2(50, 160), Vector2(112, 120)]   # where you go (x, z): in, and backwards between the trough and the press
const HIS := [Vector2(-14, -34), Vector2(40, -52), Vector2(80, -52), Vector2(103, 0)]                      # where he comes from, and where to

var d: Dream
var shop: Shop; var light: OmniLight3D; var flame: Node3D
var t := 0.0
var turned := Vector2.ZERO                  # the designer may look about in the suite; the dreamer may not
var bar_ := 0.0; var barring := false       # the bar: 0 stands by the door, 1 lies in its hooks
var hit := 0.0; var hit_v := 0.0            # the leaf, struck
var bump := 0.0; var bump_v := 0.0          # the bar, thrown up in its hooks
var soft := 0.3; var sharp_at := Vector3.ZERO; var lit := 1.0; var over := false
var fog: MeshInstance3D; var glow: OmniLight3D; var near: OmniLight3D; var bench: Node3D
var mine := Curve2D.new(); var his := Curve2D.new(); var eye := Vector3.ZERO; var yaw := 0.0; var pitch := 0.0

func begin(dream: Dream) -> void:
	d = dream; d.devil.visible = false; shop.outside.visible = false; d.hold_mouse(); d.told.visible = false
	bench = shop.white.get_parent(); bench.visible = false   # it would stand in your way, and in a dream nobody misses it
	for q in [[AWAY, mine], [HIS, his]]:
		for i in q[0].size():
			var a: Vector2 = q[0][maxi(i - 1, 0)]; var b: Vector2 = q[0][mini(i + 1, q[0].size() - 1)]; var c := (b - a) / 6.0; q[1].add_point(q[0][i], -c, c)
	# what is seen through the open door, and under it when it is shut: the lit fog of the street
	var q := QuadMesh.new(); q.size = Vector2(9, 7); fog = Wood.add(d, q, Wood.mat({tone = 1.5, lo = -0.1, side = 0.0, deep = 0.2, glow = 0.16, ang = 0.0}), Vector3.ZERO, false); fog.position = Vector3(-0.1, 1.6, 7.6); fog.rotation.y = PI
	stones = Wood.group(d); Wood.box(stones, 400, 4, 460, shop.stone_m, 0, -3, 534)   # and its stones
	glow = lamp(3.2, 1.2, 0.9); glow.position = Vector3(-0.10, 1.2, 3.6)
	near = lamp(3.0, 0.8, 0.0)   # what shows you him
	swell(d.wind, -18.0, 0.8); swell(d.breath, -7.0, 0.5); d.breath.pitch_scale = 1.45
	sharp_at = Vector3(0.3, 1.1, -0.3); place(0.0)
var stones: Node3D
func lamp(far: float, falls: float, much: float) -> OmniLight3D: var l := OmniLight3D.new(); l.light_cull_mask = 1; l.omni_range = far; l.omni_attenuation = falls; l.light_energy = much; d.add_child(l); return l

func leave() -> void: get_parent().remove_child(self); queue_free()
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
	if at(SLAM + 0.05, dt): d.devil.visible = false
	if at(BAR, dt): barring = true; d.snd.play("wood", 1.0, -10)
	bar_ = ease_(BAR, DOWN, t)
	if at(DOWN - 0.05, dt): d.snd.play("wood", 0.7, 0); d.snd.play("knock", 1.1, -4)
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
var dust := 99.0

func end(said: String, shouting: bool) -> void:
	if over: return
	over = true; d.state = "woken"; d.devil.visible = false; d.finish(shouting, said)

# ---------- he ----------

## He, standing at `p` (cm) and facing along `way`.
func seat(p: Vector3, way: float) -> void: d.devil.position = p * Wood.CM; d.devil.rotation = Vector3(0, way, 0); d.devil.visible = true

## The noise on your right, and then he: upright, a man's height, without haste, his head coming round to you as he clears the press.
func within(dt: float) -> void:
	if at(STIR, dt):
		d.snd.play("wood", 0.5, -30)
		for q in [["creak", 0.55, 2.0], ["wood", 0.6, -3.0]]: d.on_right(q[0], q[1], q[2])
		swell(d.breath, -50.0, 0.5)
	if at(STIR + 0.75, dt): d.on_right("creak", 0.42, 3.0)
	if at(WAIL3, dt): wail(d.cry_right, 1.0, -2.0); swell(d.cry, 3.0, 1.6)
	if t < STEP_OUT: return
	var u := smoothstep(STEP_OUT - 0.4, CUT + 1.0, t); var long := his.get_baked_length(); var p := his.sample_baked(u * long, true); var q := his.sample_baked(minf(u * long + 6.0, long), true) - his.sample_baked(maxf(u * long - 6.0, 0.0), true)
	var was := strode; strode += (u - went) * long * Wood.CM / Devil.stride(Dream.TALL, 0.0, d.him.shape) if went > 0.0 else 0.0; went = u
	if int(was * 2.0) != int(strode * 2.0): d.snd.play("knock", 0.6, -6)
	var way := atan2(q.x, q.y); seat(Vector3(p.x, 0, p.y), way); var g: Dictionary = d.him.shape.duplicate(); g.swipe = 0.0
	var s: Dictionary = Devil.step(strode, 0.0, g); var to := eye - Vector3(p.x, 0, p.y); var round_ := clampf(rad_to_deg(angle_difference(way, atan2(to.x, to.z))), -95.0, 95.0) * ease_(STEP_OUT + 0.5, STEP_OUT + 2.6, t)
	s.chest += Vector3(0, round_ * 0.15, 0); s.neck += Vector3(0, round_ * 0.35, 0); s.head += Vector3(0, round_ * 0.5, 14.0 * ease_(WAIL3 + 0.8, CUT - 0.4, t)); s.jaw = Vector3(-20.0 * ease_(WAIL3 - 0.1, WAIL3 + 0.9, t), 0, 0)
	d.him.pose(s); d.him.smear(dt, 1.2); top = maxf(top, d.face().y)
	d.dark.modulate.a = ease_(CUT - 0.7, CUT, t)   # it closes over him, and his voice goes last
	if at(CUT - 0.5, dt): swell(d.cry, -45.0, 1.8)
	if t >= CUT: d.wind.stop(); end("", true)
var top := 0.0; var strode := 0.0; var went := 0.0

# ---------- the door, the light and the eye ----------

func place(dt: float, kick := 0.0) -> void:
	var shut := clampf((t - SLAM + 0.95) / 0.95, 0.0, 1.0); shut *= shut   # thrown to, as a heavy door falls
	shop.leaf_out.rotation.y = lerpf(1.75, 0.0, shut) + hit * 0.030
	shop.leaf_out.position.z = 2.96 - hit * 0.030
	var mid := Vector3(20, 150, 262); var p := STANDS.lerp(mid, bar_).lerp(mid.lerp(LIES, bar_), bar_)
	shop.bolt.transform = Transform3D(Basis(Vector3.BACK, lerpf(PI / 2 - 0.10, 0.0, smoothstep(0.1, 0.9, bar_))) * Basis(Vector3.RIGHT, -0.08 * (1.0 - bar_)), p * Wood.CM)
	if bar_ >= 1.0: shop.bolt.position += Vector3(0, bump, -hit * 0.02); shop.bolt.rotation.z += bump * 1.1
	if t < SLAM:   # and he comes after you
		seat(Vector3(-10, 0, lerpf(820.0, 420.0, t / SLAM)), PI); d.him.pose(Devil.step(t * 1.9, 1.0, d.him.shape.duplicate()))
	if dust < 9.0: dust += dt; shop.dusting(dust); shop.shaken.global_position = Vector3(-0.10, 0.70, 2.72) if dust < 3.4 else shop.press.global_position
	light.light_energy = 1.15 * 1.9 * lit * DreamLook.now.get("candle", 1.0) * (1.0 + 0.25 * d.plate.gutter(4.2)); flame.visible = true; glow.light_energy = 0.9 * (1.0 - ease_(OFF, QUIET, t))
	# in by the first of the way, and then backwards along the rest of it
	var first := mine.get_closest_offset(AWAY[1]); var e := mine.sample_baked(first * ease_(-0.9, 1.5, t) + (mine.get_baked_length() - first) * ease_(BACK, BACKED, t), true)
	var back := ease_(BACK, BACK + 0.8, t) * (1.0 - ease_(BACKED - 1.0, BACKED, t)); eye = Vector3(e.x, TALL_EYE + sin(t * 1.25) * 0.7 + sin(t * 5.2) * 0.9 * back, e.y)
	# you turn to the right, both times
	var door := to(DOOR); door.x = fposmod(door.x, TAU) - TAU; var k := ease_(IN, 2.05, t); yaw = door.x * k; pitch = lerpf(-0.12, door.y, k); var fov := lerpf(78.0, 62.0, ease_(0.2, 3.2, t))
	if d.tier == "inflammatory" and t > TURN:
		var face := his.sample_baked(his.get_baked_length() * lerpf(0.42, 1.0, smoothstep(STEP_OUT + 0.6, CUT + 1.0, t)), true); var there := to(Vector3(face.x, 148, face.y)); there.x = fposmod(there.x, TAU) - TAU * 1.0
		if there.x > yaw: there.x -= TAU
		var r := ease_(TURN, TURNED, t); yaw = lerpf(yaw, there.x, r); pitch = lerpf(pitch, there.y, r); fov = lerpf(fov, 54.0, ease_(TURN + 1.0, CUT + 0.6, t))
		near.position = (eye + Vector3(20, 12, -20)) * Wood.CM; near.light_energy = 0.55 * ease_(TURN + 0.4, TURNED + 0.8, t) * DreamLook.now.get("candle", 1.0)
	var cam := d.plate.cam; cam.fov = fov; cam.position = eye * Wood.CM
	cam.basis = Basis(Vector3.UP, yaw + turned.x) * Basis(Vector3.RIGHT, pitch + turned.y - deg_to_rad(kick) * 0.6) * Basis(Vector3.BACK, sin(t * 0.8) * 0.004)
	# what the eye rests on is sharp
	var on := d.face() if t > TURN + 0.8 and d.devil.visible else DOOR * Wood.CM if t > 0.9 else Vector3(0.3, 1.1, -0.3); var q := 1.0 - exp(-dt * 3.0)
	d.plate.follow(); soft = lerpf(soft, 0.62 if t > TURN and d.devil.visible else 0.34, q); sharp_at = sharp_at.lerp(on, q); d.plate.air(soft * DreamLook.now.get("focus", 1.0), sharp_at, false); d.plate.sweep(dt, 0.7 * DreamLook.now.get("blur", 1.0))
	d.shade.fall(d.devil.global_position + Vector3(0, 1.0, 0), light.global_position, false, DreamLook.now.get("shade", 0.8) if d.devil.visible and t > SLAM else 0.0)
## How one must turn and bow the head to look at a place: 0 is towards the far end of the shop.
func to(p: Vector3) -> Vector2: var v := p - eye; return Vector2(atan2(-v.x, -v.z), atan2(v.y, Vector2(v.x, v.z).length()))
