class_name Refuge
extends Node
## The end of the Devil's dream, in the shop itself, by its last candle: the door is shut and barred, he beats on it, and is
## gone. Then you wake; or, if the sheet was an inflammatory one, he walks out from behind the press, and there it breaks off. Scenes 8 to 10 of docs/dream/script.md.

const WHERE := Vector3(6, 158, 152)          # where you come to stand, before the door
const DOOR := Vector3(-9.5, 124, 293)
const PRESS := Vector3(46, 118, -30); const BACKED := Vector3(6, 156, 250)   # at the last you stand with your back to the door
const SLAM := 1.55
# and from when the bar is down:
const BLOW := 1.1; const BLOW2 := 2.7; const GONE := 4.4; const ROUND := 6.4; const EASE := 10.0; const WAKE := 13.6
const STIR := 13.0; const STEP_OUT := 13.5; const CUT := 16.3   # where it breaks off

var d: Dream
var shop: Shop; var light: OmniLight3D; var flame: Node3D
var t := 0.0; var since := -1.0             # since you came in; since the bar fell
var turned := Vector2.ZERO                  # how far you look away from where your eyes are led
var bar_ := 0.0; var barring := false       # the bar: 0 stands by the door, 1 lies in its hooks
var hit := 0.0; var hit_v := 0.0            # the leaf, struck
var bump := 0.0; var bump_v := 0.0          # the bar, thrown up in its hooks
var soft := 0.3; var sharp_at := DOOR * Wood.CM; var lit := 1.0; var over := false; var seen := []
var fog: MeshInstance3D; var glow: OmniLight3D; var near: OmniLight3D; var outside_was: Transform3D

func begin(dream: Dream) -> void:
	d = dream; d.devil.visible = false; shop.outside.visible = false; d.hold_mouse(); d.told.visible = false
	# what is seen through the open door, and under it when it is shut: the lit fog of the street
	var q := QuadMesh.new(); q.size = Vector2(9, 7); fog = Wood.add(d, q, Wood.mat({tone = 1.5, lo = -0.1, side = 0.0, deep = 0.2, glow = 0.16, ang = 0.0}), Vector3.ZERO, false); fog.position = Vector3(-0.1, 1.6, 7.6); fog.rotation.y = PI
	var g := Wood.group(d); Wood.box(g, 400, 4, 460, shop.stone_m, 0, -3, 534)   # and its stones
	glow = OmniLight3D.new(); glow.light_cull_mask = 1; glow.omni_range = 3.2; glow.omni_attenuation = 1.2; glow.light_energy = 0.9; glow.position = Vector3(-0.10, 1.2, 3.6); d.add_child(glow)
	near = OmniLight3D.new(); near.light_cull_mask = 1; near.omni_range = 2.6; near.omni_attenuation = 0.8; near.light_energy = 0.0; near.position = Vector3(0.75, 1.5, 2.1); d.add_child(near)   # what shows you his face
	d.wind.volume_db = -18.0; d.breath.volume_db = -5.0; d.breath.pitch_scale = 1.55
	place(0.0, 0.0)

func leave() -> void: get_parent().remove_child(self); queue_free()
func _exit_tree() -> void:   # the shop is left as it was found
	for q in [fog, glow, near]: if is_instance_valid(q): q.queue_free()
	if not is_instance_valid(shop): return
	shop.outside.visible = true; shop.leaf_out.rotation = Vector3.ZERO; shop.bolt.transform = Transform3D(Basis.IDENTITY, LIES * Wood.CM); shop.dusting(99.0)

const LIES := Vector3(-12, 131, 284.4)
const STANDS := Vector3(56, 60, 284)
func look(rel: Vector2) -> void: turned = (turned + Vector2(-rel.x * 0.0022, -rel.y * 0.0018)).clamp(Vector2(-0.55, -0.35), Vector2(0.55, 0.35))
func at(k: float, when: float, dt: float) -> bool: return k >= when and k - dt < when

func tick(dt: float, _mouse: Vector2, _screen: Vector2, held: bool, kick: float) -> void:
	d.clock += dt; t += dt
	if at(t, SLAM, dt): d.snd.play("home", 0.7, 5); d.snd.play("thud", 0.7, 4); d.jolt.call(1.3); d.devil.visible = false; d.wind.volume_db = -26.0
	if since < 0.0:
		if t > SLAM + 0.30 and not barring: bar_it()   # the hands do it by themselves (the designer's wish)
		if barring:
			bar_ = minf(bar_ + dt / 0.55, 1.0)
			if bar_ >= 1.0: since = 0.0; d.snd.play("wood", 0.7, 2); d.snd.play("knock", 1.1, 0); d.jolt.call(0.5)
	else: since += dt; besieged(dt)
	# a struck leaf and a thrown bar come back to rest as heavy things do
	hit_v += (-hit * 900.0 - hit_v * 17.0) * dt; hit = clampf(hit + hit_v * dt, -0.2, 1.0)
	if hit < 0.0: hit = 0.0; hit_v *= -0.25
	bump_v -= 9.0 * dt; bump += bump_v * dt
	if bump < 0.0:
		if bump_v < -0.8: d.snd.play("wood", 0.9, -4)
		bump = 0.0; bump_v = -bump_v * 0.3 if bump_v < -0.8 else 0.0
	place(dt, kick)

func bar_it() -> void: barring = true; d.told.visible = false; d.snd.play("wood", 1.0, -8)

func strike(hard: float) -> void:
	hit_v = 17.0 * hard; bump_v = 1.5 * hard; d.jolt.call(1.6 * hard); d.snd.play("home", 0.45, 6); d.snd.play("thud", 0.4, 5); d.snd.play("crack", 0.7, -2); dust = 0.0
var dust := 99.0

func besieged(dt: float) -> void:
	var k := since; var bad := d.tier == "inflammatory"
	if at(k, BLOW, dt): strike(0.72)
	if at(k, BLOW2, dt): strike(1.15); d.cry.pitch_scale = 0.8; d.cry.volume_db = -9.0; d.cry.play()
	if at(k, BLOW2 + 0.7, dt): d.breath.volume_db = -60.0   # you hold it
	if at(k, GONE, dt): create_tween().tween_property(d.wind, "volume_db", -40.0, 2.0)
	if at(k, ROUND + 0.3, dt): d.breath.pitch_scale = 0.95; d.breath.volume_db = -15.0
	if at(k, ROUND + 2.6, dt): d.breath.pitch_scale = 0.72; d.breath.volume_db = -17.0; create_tween().tween_property(glow, "light_energy", 0.0, 2.0)
	# the same calm for all. Only the inflammatory one is not over
	if k > ROUND: d.beat_heart(dt, lerpf(1.3, 0.75, smoothstep(ROUND, EASE, k))) if k < EASE else null
	else: d.beat_heart(dt, 2.1)
	if not bad:
		if k > WAKE - 1.8: d.dark.modulate.a = smoothstep(WAKE - 1.8, WAKE, k)
		if k >= WAKE: end("He is gone.", false)
		return
	if k > WAKE - 1.8 and k < STIR + 0.3: d.dark.modulate.a = 0.45 * smoothstep(WAKE - 1.8, STIR - 0.1, k) * (1.0 - smoothstep(STIR - 0.05, STIR + 0.05, k))   # your eyes are closing already
	if at(k, STIR, dt): d.dark.modulate.a = 0.0; var g_: AudioStreamPlayer = d.snd.groan(true); if g_: g_.pitch_scale = 0.5; g_.volume_db = -4.0; get_tree().create_timer(1.6, false).timeout.connect(g_.stop)
	if at(k, STIR, dt): d.breath.volume_db = -60.0; turned *= 0.3
	if k > STIR: from_behind(k, dt)
	if k > CUT: d.cry.stop(); d.wind.stop(); end("", true)   # in the middle of a step

func end(said: String, shouting: bool) -> void:
	if over: return
	over = true; d.state = "woken"; d.devil.visible = false; d.finish(shouting, said)

# ---------- he ----------

## He, standing at `p` (cm) and facing along `way`; the same place as he measures it.
func seat(p: Vector3, way: float) -> void: d.devil.position = p * Wood.CM; d.devil.rotation = Vector3(0, way, 0); d.devil.visible = true
func to_him(p: Vector3) -> Vector3: return d.devil.transform.affine_inverse() * (p * Wood.CM) / d.him.scale.x

## Out from behind the press, upright, a man's height, in no haste; clear of its corner his head comes round to you.
func from_behind(k: float, dt: float) -> void:
	var out := smoothstep(STEP_OUT - 0.6, CUT + 0.9, k); var a := Vector3(4, 0, -92); var b := Vector3(108, 0, -78); var c := Vector3(112, 0, 20)
	var p0 := a.lerp(b, out).lerp(b.lerp(c, out), out); var going := (b - a).lerp(c - b, out); var far := p0.distance_to(last) if last != Vector3.ZERO else 0.0; last = p0
	var was := strode; strode += far * Wood.CM / Devil.stride(Dream.TALL, 0.0, d.him.shape); if int(was * 2.0) != int(strode * 2.0): d.snd.play("knock", 0.6, -2); d.jolt.call(0.2)
	var to := BACKED - p0; var way := atan2(going.x, going.z); seat(p0, way); var g: Dictionary = d.him.shape.duplicate(); g.swipe = 0.0
	var p: Dictionary = Devil.step(strode, 0.0, g); var looks := smoothstep(CUT - 1.3, CUT - 0.5, k); var round_ := clampf(rad_to_deg(angle_difference(way, atan2(to.x, to.z))), -95.0, 95.0) * looks
	p.chest += Vector3(0, round_ * 0.15, 0); p.neck += Vector3(0, round_ * 0.35, 0); p.head += Vector3(0, round_ * 0.5, 14.0 * looks); p.jaw = Vector3(-18.0 * smoothstep(CUT - 0.5, CUT, k), 0, 0)
	d.him.pose(p); d.him.smear(dt, 1.2); top = maxf(top, d.face().y); d.beat_heart(dt, 2.6)
	if at(k, CUT - 0.42, dt): d.cry.pitch_scale = 1.15; d.cry.volume_db = 3.0; d.cry.play(); d.jolt.call(1.5)
var top := 0.0; var strode := 0.0; var last := Vector3.ZERO

# ---------- the door, the light and the eye ----------

func place(dt: float, kick: float) -> void:
	# you run in, and the door is thrown to behind you
	var shut := clampf((t - SLAM + 0.42) / 0.42, 0.0, 1.0); shut *= shut
	shop.leaf_out.rotation.y = lerpf(1.75, 0.0, shut) + hit * 0.030
	shop.leaf_out.position.z = 2.96 - hit * 0.030
	var u := Motion.smooth(bar_); var mid := Vector3(20, 150, 262); var p := STANDS.lerp(mid, u).lerp(mid.lerp(LIES, u), u)
	shop.bolt.transform = Transform3D(Basis(Vector3.BACK, lerpf(PI / 2 - 0.10, 0.0, smoothstep(0.1, 0.8, u))) * Basis(Vector3.RIGHT, -0.08 * (1.0 - u)), p * Wood.CM)
	if bar_ >= 1.0: shop.bolt.position += Vector3(0, bump, -hit * 0.02); shop.bolt.rotation.z += bump * 1.1
	if t < SLAM:   # and he comes after you
		var q := smoothstep(0.5, SLAM, t); seat(Vector3(-10, 0, lerpf(760.0, 400.0, q)), PI); var g: Dictionary = d.him.shape.duplicate(); d.him.pose(Devil.step(t * 1.9, 1.0, g))
	if dust < 9.0: dust += dt; shake_dust()
	light.light_energy = 1.15 * 1.9 * lit * DreamLook.now.get("candle", 1.0) * (1.0 + 0.45 * d.plate.gutter(4.2)) * (1.0 - 0.45 * clampf(hit, 0.0, 1.0)); flame.visible = lit > 0.1
	var in_ := Motion.smooth(t / 0.95); var eye := Vector3(-8, 158, 262).lerp(WHERE, in_); var aim_ := PRESS
	eye = eye.lerp(BACKED, Motion.smooth((since - ROUND) / 2.2) if since > 0.0 else 0.0)
	eye.y += absf(sin(t * 9.0)) * 5.0 * (1.0 - in_)
	if since > STIR: aim_ = aim_.lerp(d.face() / Wood.CM, 0.75 * smoothstep(STIR + 0.4, STEP_OUT + 0.8, since)); near.light_energy = 0.55 * lit * smoothstep(STEP_OUT, STEP_OUT + 1.5, since)
	var to_door := Motion.smooth((t - 0.55) / 0.65); var back := Motion.smooth((since - ROUND) / 2.2) if since > 0.0 else 0.0
	var b := Basis.looking_at(aim_ - eye, Vector3.UP).get_rotation_quaternion(); var door_ := DOOR
	var c := Basis.looking_at(door_ - eye, Vector3.UP).get_rotation_quaternion(); b = b.slerp(c, to_door * (1.0 - back))
	if since > EASE and since < STIR: eye.y += 1.2 * sin((since - EASE) * 1.6)
	var away := turned; var cam := d.plate.cam
	cam.fov = lerpf(74.0, 62.0, to_door * (1.0 - back * 0.6)); cam.basis = Basis(Vector3.UP, away.x) * Basis(b) * Basis(Vector3.RIGHT, away.y - deg_to_rad(kick) * 1.2); cam.position = eye * Wood.CM - Vector3(0, kick * 0.02, 0)
	if since > STIR: var rush := smoothstep(CUT - 0.5, CUT + 0.2, since); cam.fov = lerpf(cam.fov, 34.0, rush * 0.55)   # the eye starts towards him, and there it is cut off
	d.plate.follow(); var him_ := since > STEP_OUT and d.devil.visible; soft = lerpf(soft, 0.62 if him_ else 0.34, 0.08); sharp_at = sharp_at.lerp(d.face() if him_ else (DOOR if back < 0.5 else PRESS) * Wood.CM, 0.10); d.plate.air(soft * DreamLook.now.get("focus", 1.0), sharp_at, false); d.plate.sweep(dt, 0.8 * DreamLook.now.get("blur", 1.0))
	d.shade.fall(d.devil.global_position + Vector3(0, 1.0, 0), light.global_position, false, DreamLook.now.get("shade", 0.8) if d.devil.visible and t > SLAM else 0.0)

## The dust of the press is made to fall from over the door.
func shake_dust() -> void:
	shop.dusting(dust); shop.shaken.global_position = Vector3(-0.10, 0.70, 2.72) if dust < 3.4 else shop.press.global_position
