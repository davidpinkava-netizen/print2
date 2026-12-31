class_name Dream
extends Node3D
## The first of the printer's dreams, after docs/dream/script.md. A street at night in a perspective gone wrong, hung with the sheet you printed
## today. Something cries out behind you; the eye turns by itself, rushes in on the Devil out of the picture and back; and then you run.
## All sizes here are in metres; `s` is the way along the street, `x` across it.

signal over(caught: bool)

const TALL := 3.5                  # his horns are at the upper windows
const LONG := 200.0
const AHEAD := 14.0                # how far off he stands when he is first seen
const RUN := 5.6; const ASIDE := 4.2; const BACK := 3.4
const CAUGHT := 1.7
const SIDE := 78.0                 # how far he is turned from you when he stands as in the print
const EYE := 82.0                  # a very wide eye: everything near is huge and everything far is tiny
const FAR := Vector3(1000, 0, 0)   # the street lies far from the shop, or the shop's own fire and candles would light it: the shaders know where they stand

var plate: Plate
var snd: Sounds
var jolt: Callable
var tier := "inflammatory"
var worn := 0.0
var ways := []             # the middle of the street, a point every half metre
var turns := PackedFloat32Array()
var moon := Vector3(0.05, 0.60, 1.0).normalized(); var moonlight: DirectionalLight3D; var moon_way := 0.0
var s := 2.0
var x := 0.0
var speed := Vector2.ZERO  # across and onward, as you mean it
var yaw := 0.0; var pitch := 0.0   # where you look
var devil_s := 0.0; var devil_x := 0.0; var devil_v := 0.0
var devil: Node3D
var him: Devil
var stride := 0.0
var state := "asleep"      # film (the eye is led), run, caught, home
var film := 0.0            # how far the film has come, in seconds
var tip := 0.0; var rouse := 0.0; var gape := 0.0
var clock := 0.0
var walked := 0.0
var beat := 0.0
var things := []           # in your way: {s, x, half, node, gone}
var houses := []
var sky: Node3D
var ui: CanvasLayer
var dark: ColorRect
var word: Label
var told: PanelContainer
var wind: AudioStreamPlayer; var breath: AudioStreamPlayer; var cry: AudioStreamPlayer
var rng := RandomNumberGenerator.new()
var mats := {}

func setup(p: Plate, sn: Sounds, hud: Hud, t: String, sheet_mat: ShaderMaterial, how_worn: float, seed_: int) -> void:
	plate = p; snd = sn; tier = t; worn = how_worn; rng.seed = seed_
	# the same stuffs the shop is made of: its lime plaster, its oak, and its light
	mats = {wall = Shop.plaster(), beam = Wood.mat({wood = true, tone = 0.8, wob = 0.5}), roof = Wood.mat({tone = 0.6, wob = 0.3, lo = 0.30, side = 0.25, deep = 0.90, loose = 1.5}),
		hole = Wood.mat({tone = 0.25, lo = 0.80, side = 0.1, deep = 0.95}), road = Wood.mat({tone = 0.9, lo = 0.0, stuff = 40.0}), iron = Wood.mat({square = true, tone = 0.5, lo = 0.3}),
		horn_ = Wood.mat({tone = 3.0, glow = 1.0, stuff = 41.0, pieces = 0.165}),
		bare = Wood.mat({tone = 3.0, lo = -0.6, side = 0.0, deep = -0.6, glow = 1.0}), lead = Wood.mat({tone = 0.7, lo = 0.25}), stone = Wood.mat({tone = 0.85, wob = 0.2, lo = 0.12, side = 0.30, deep = 0.62, loose = 1.5, turn = 1.57})}
	for k in 3: mats["roof%d" % k] = Wood.grained(mats.roof, k); mats["beam%d" % k] = Wood.grained(mats.beam, k)
	lay_road(); lights(); build_town(); hang_sheets(sheet_mat); put_things(); hang_lanterns(); take_light(); make_devil()
	make_ui(hud)

# ---------- the street ----------

## The street is a stage drawn in false perspective: broad and towering where you stand, and shrinking towards your own door, so that
## onward it looks a mile long, and backward everything leans over you.
static func wide(at_: float) -> float: return lerpf(6.2, 2.4, clampf((at_ + 20.0) / (LONG + 20.0), 0.0, 1.0))
static func big(at_: float) -> float: return lerpf(1.75, 0.92, clampf((at_ + 20.0) / (LONG + 20.0), 0.0, 1.0))

func lay_road() -> void:
	var p := FAR; var bend := rng.randf() * TAU
	for i in int((LONG + 190.0) * 2.0):
		var at_ := i * 0.5 - 90.0
		var a := (0.46 * sin(at_ * 0.048 + bend) + 0.18 * sin(at_ * 0.12 + 2.0 * bend)) * smoothstep(8.0, 34.0, at_) * (1.0 - smoothstep(LONG - 34.0, LONG - 14.0, at_)) + 1.25 * (1.0 - smoothstep(-50.0, -15.0, at_))   # behind him it turns away too, and only the lit fog is seen there
		turns.append(a); ways.append(p)
		p += Vector3(sin(a), 0, -cos(a)) * 0.5
	for part in range(0, ways.size() - 41, 40):   # in lengths of twenty metres, for no more than a few lanterns may shine on one thing
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(part, part + 40, 2):
			var a := frame(i * 0.5 - 90.0); var b := frame(i * 0.5 - 89.0); var w := wide(i * 0.5 - 90.0) + 1.6
			var c := [a * Vector3(-w, 0, 0), a * Vector3(w, 0, 0), b * Vector3(w, 0, 0), b * Vector3(-w, 0, 0)]
			for k in [0, 2, 1, 0, 3, 2]: st.set_normal(Vector3.UP); st.set_uv(Vector2.ZERO); st.add_vertex(c[k])
		Wood.add(self, st.commit(), mats.road)

## Where the street is at a distance along it: -z is onward, x across.
func frame(at_: float) -> Transform3D:
	var f := clampf((at_ + 90.0) * 2.0, 0.0, ways.size() - 1.001); var i := int(f)
	return Transform3D(Basis(Vector3.UP, -lerpf(turns[i], turns[i + 1], f - i)), (ways[i] as Vector3).lerp(ways[i + 1], f - i))
func onward(at_: float) -> float: return frame(at_).basis.get_euler().y
## The same place in the world, and back again near where one was.
func spot(at_: float, across: float) -> Vector3: return frame(at_) * Vector3(across, 0, 0)

func lights() -> void:
	var m := DirectionalLight3D.new(); m.light_energy = 0.40; m.light_cull_mask = 1
	m.shadow_enabled = true; m.shadow_bias = 0.06; m.shadow_normal_bias = 1.2; m.directional_shadow_max_distance = 48.0
	m.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; m.directional_shadow_pancake_size = 60.0
	add_child(m); m.look_at_from_position(moon, Vector3.ZERO); moonlight = m
	var ball := SphereMesh.new(); ball.radius = 170.0; ball.height = 340.0; ball.radial_segments = 48; ball.rings = 24
	var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/night.gdshader")
	sm.set_shader_parameter("lit_tex", Wood.lit); sm.set_shader_parameter("paper_tex", preload("res://art/paper.png")); sm.set_shader_parameter("gap", Wood.fine)
	var a := MeshInstance3D.new(); a.mesh = ball; a.material_override = sm; a.layers = 2; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.extra_cull_margin = 1000
	add_child(a); sky = a

## The moon keeps behind him, however the street turns, so that his shadow always runs before him to your feet.
func turn_moon(dt: float) -> void:
	moon_way = lerp_angle(moon_way, onward(s), 1.0 - exp(-dt * 0.7)); var to := Basis(Vector3.UP, moon_way) * moon
	moonlight.look_at_from_position(to, Vector3.ZERO); him.mat.set_shader_parameter("moon", to); Inks.give("lamp", plate.cam.global_position + to * 900.0)

# ---------- the houses ----------

## Many timbers made into one thing for each way the graver cuts them, so that a whole street can be drawn.
class Pile:
	var by := {}; var all := SurfaceTool.new(); var j := Joiner.new(null); var oak: Material; var plain := false   # plain: to be seen only from afar, so mere boxes
	func _init(m: Dictionary) -> void: oak = m.beam; all.begin(Mesh.PRIMITIVE_TRIANGLES)
	func put(m: String, mesh: Mesh, t: Transform3D) -> void:
		if not by.has(m): by[m] = SurfaceTool.new(); by[m].begin(Mesh.PRIMITIVE_TRIANGLES)
		by[m].append_from(mesh, 0, t); all.append_from(mesh, 0, t)
	func box(m: String, size: Vector3, at_: Vector3, turn := Vector3.ZERO) -> void:
		if m == "beam" and not plain:   # squared by hand, split and knocked, as in the shop
			var o := {seed = at_.x * 3.1 + at_.y * 1.7 + at_.z * 2.3 + size.length()}
			if size[size.max_axis_index()] < 1.9 or minf(size.x, minf(size.y, size.z)) < 0.095: o.whole = true; o.k = 1; o.n = 1   # only the great posts and beams are worth splitting
			if turn != Vector3.ZERO: o.rot = Basis.from_euler(turn)
			j.timber(oak, size * 100.0, at_ * 100.0, o); return
		var b := BoxMesh.new(); b.size = size
		if m in ["roof", "beam"]: m += "0" if size.x >= size.y and size.x >= size.z else ("1" if size.y >= size.z else "2")
		put(m, b, Transform3D(Basis.from_euler(turn), at_))
	func done(mats: Dictionary) -> Array:
		var out := []
		for m in by: out.append([by[m].commit(), mats[m]])
		for k in j.parts: var e: Array = j.parts[k]; e[0].index(); var mesh: ArrayMesh = e[0].commit(); out.append([mesh, Wood.grained(e[1], e[2])]); all.append_from(mesh, 0, Transform3D.IDENTITY)
		out.append([all.commit(), null]); return out

func stand(what: Array, parent: Node3D) -> Node3D:
	var g := Node3D.new(); parent.add_child(g)
	for w in what:
		var a := MeshInstance3D.new(); a.mesh = w[0]; g.add_child(a)
		if w[1]: a.material_override = w[1]; a.layers = 2; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else: a.material_override = Wood.grey_mat(); a.layers = 1; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	return g

## One house: its front on z = 0 facing +z, w wide. Each floor leans out over the one below.
func house(w: float, floors: int, kind: int, plain := false) -> Array:
	var p := Pile.new(mats); p.plain = plain; var y := 0.0; var out := 0.0; var deep := 5.0
	for f in floors:
		var h: float = 2.5 if f == 0 else 2.2
		p.box("wall", Vector3(w, h, deep), Vector3(0, y + h / 2, out - deep / 2))
		var z := out + 0.03
		var n := 3 + (kind + f) % 2
		for i in n + 1: p.box("beam", Vector3(0.17, h, 0.10), Vector3(-w / 2 + 0.09 + i * (w - 0.18) / n, y + h / 2, z))
		p.box("beam", Vector3(w + 0.06, 0.22, 0.16), Vector3(0, y + h - 0.11, z)); p.box("beam", Vector3(w, 0.14, 0.10), Vector3(0, y + 0.07, z))
		var step := (w - 0.18) / n
		for i in n:
			var cx := -w / 2 + 0.09 + (i + 0.5) * step
			var what := (kind * 3 + f * 5 + i * 7) % 4
			if f == 0 and i == kind % n:   # the door, shut
				p.box("hole", Vector3(step - 0.34, 1.95, 0.05), Vector3(cx, y + 0.98, z)); p.box("beam", Vector3(step - 0.30, 0.14, 0.14), Vector3(cx, y + 2.02, z))
				for k in 3: p.box("beam", Vector3((step - 0.42) / 3 - 0.03, 1.8, 0.04), Vector3(cx + (k - 1) * (step - 0.42) / 3, y + 0.94, z + 0.03))
			elif what < 2:                 # a leaded window
				p.box("hole", Vector3(step - 0.36, 0.95, 0.05), Vector3(cx, y + 1.35, z))
				p.box("beam", Vector3(step - 0.24, 0.09, 0.14), Vector3(cx, y + 0.85, z)); p.box("beam", Vector3(step - 0.24, 0.09, 0.12), Vector3(cx, y + 1.86, z))
				for k in 3: p.box("lead", Vector3(0.012, 0.92, 0.02), Vector3(cx + (k - 1) * (step - 0.36) / 4, y + 1.35, z + 0.03))
				for k in 3: p.box("lead", Vector3(step - 0.38, 0.010, 0.02), Vector3(cx, y + 1.12 + k * 0.23, z + 0.03))
			elif what == 2:                # a brace
				p.box("beam", Vector3(0.14, h * 0.98, 0.07), Vector3(cx, y + h / 2, z), Vector3(0, 0, atan2(step - 0.2, h) * (1 if kind % 2 else -1)))
		if f < floors - 1:                 # the joists that carry the next floor out
			for i in 7: p.box("beam", Vector3(0.13, 0.16, 0.5), Vector3(-w / 2 + 0.2 + i * (w - 0.4) / 6, y + h + 0.0, out + 0.18))
			out += 0.38
		y += h
	var rise := w * 0.62
	var tri := PrismMesh.new(); tri.size = Vector3(w, rise, deep)
	p.put("wall", tri, Transform3D(Basis.IDENTITY, Vector3(0, y + rise / 2, out - deep / 2)))
	var slope := atan2(rise, w / 2); var long := Vector2(rise, w / 2).length() + 0.35
	for e in [-1.0, 1.0]:
		p.box("roof", Vector3(long, 0.13, deep + 0.7), Vector3(e * (w / 4 + 0.08), y + rise / 2 - 0.05, out - deep / 2 + 0.1), Vector3(0, 0, -e * slope))
		p.box("beam", Vector3(long, 0.22, 0.09), Vector3(e * (w / 4 + 0.06), y + rise / 2 - 0.10, out + 0.42), Vector3(0, 0, -e * slope))
	if floors > 2:   # someone sleeps up there
		p.box("hole", Vector3(0.80, 0.85, 0.05), Vector3(0, y + 0.95, out + 0.03)); p.box("beam", Vector3(0.12, 1.1, 0.10), Vector3(-0.46, y + 0.95, out + 0.03)); p.box("beam", Vector3(0.12, 1.1, 0.10), Vector3(0.46, y + 0.95, out + 0.03)); p.box("beam", Vector3(1.15, 0.12, 0.14), Vector3(0, y + 0.48, out + 0.03)); p.box("beam", Vector3(1.15, 0.12, 0.14), Vector3(0, y + 1.43, out + 0.03))
		p.box("lead", Vector3(0.012, 0.82, 0.02), Vector3(0, y + 0.95, out + 0.06)); p.box("lead", Vector3(0.78, 0.010, 0.02), Vector3(0, y + 0.95, out + 0.06)); p.box("beam", Vector3(0.15, rise * 0.9 - 1.45, 0.08), Vector3(0, y + 1.45 + (rise * 0.9 - 1.45) / 2, out + 0.03))
	else: p.box("beam", Vector3(0.15, rise * 0.9, 0.08), Vector3(0, y + rise * 0.45, out + 0.03))
	if kind % 3 == 0: p.box("stone", Vector3(0.7, 2.6, 0.7), Vector3(w * 0.22, y + rise * 0.9, out - 3.0))
	return p.done(mats)

## Crowded London: narrow fronts, low storeys, and among the houses of two and three floors some of four, with a garret in the gable.
const BROAD := [4.6, 5.2, 4.2, 5.6, 4.8, 5.0, 4.4, 4.8, 5.3]; const FLOORS := [2, 3, 2, 3, 3, 2, 4, 4, 3]
func build_town() -> void:
	var made := []
	for k in BROAD.size(): made.append([house(BROAD[k], FLOORS[k], k), house(BROAD[k], FLOORS[k], k, true)])
	for side in [-1.0, 1.0]:
		var at_ := -84.0; var last := -1   # it runs on behind you as well, till the night has it
		while at_ < LONG + 1.5:
			var some := BROAD.size() if at_ > 6.0 else 6   # none of the tall ones behind you: they would stand before the moon
			var k := rng.randi() % some
			if k == last: k = (k + 1) % some
			last = k
			var b := big(at_); var w: float = BROAD[k] * b
			var g := stand(made[k][0], self); var g2 := stand(made[k][1], self); var tall := b * rng.randf_range(1.0, 1.32)
			# each bows over the street, and is wrung a little to one side as well
			var bow := rng.randf_range(0.07, 0.17) * (0.6 if FLOORS[k] > 3 else 1.0) * smoothstep(LONG + 2.0, LONG - 12.0, at_); var wring := rng.randf_range(-0.10, 0.10)
			var crooked := Basis(Vector3(b, 0, 0), Vector3(wring * tall, tall, bow * tall), Vector3(0, 0, b))
			g.transform = frame(at_ + w / 2) * Transform3D(Basis(Vector3.UP, -side * PI / 2) * crooked, Vector3(side * (wide(at_ + w / 2) + rng.randf_range(0.0, 0.3)), 0, 0))
			g2.transform = g.transform; houses.append([g, at_ + w / 2, g2]); for q in [g, g2]: (q.get_child(-1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # the road lies in the moon from end to end, and only he, and what stands in your way, throw a shadow on it
			at_ += w * 0.95
	# your own shop shuts off the end of the lane, its door open and the candles lit
	var e := frame(LONG + 2.0); var p := Pile.new(mats)
	for q in [[-2.3, 3.4], [2.3, 3.4]]: p.box("wall", Vector3(q[1], 2.6, 4), Vector3(q[0], 1.3, -2))
	p.box("wall", Vector3(8, 3.2, 4), Vector3(0, 4.1, -1.7)); p.box("bare", Vector3(1.4, 2.6, 0.1), Vector3(0, 1.3, -1.6)); p.box("bare", Vector3(1.4, 0.03, 3.2), Vector3(0, 0.02, 0.2))
	for q in [-0.66, 0.66]: p.box("beam", Vector3(0.18, 2.5, 0.2), Vector3(q, 1.25, 0.05))
	p.box("beam", Vector3(1.7, 0.2, 0.22), Vector3(0, 2.5, 0.05)); p.box("beam", Vector3(8, 0.24, 0.6), Vector3(0, 2.75, 0.2))
	for i in 7: p.box("beam", Vector3(0.18, 3.0, 0.1), Vector3(-3.6 + i * 1.2, 4.2, 0.33))
	for q in [-2.4, 0.0, 2.4]: p.box("bare", Vector3(0.9, 1.1, 0.05), Vector3(q, 4.3, 0.31))
	var tri := PrismMesh.new(); tri.size = Vector3(8, 4.6, 4); p.put("wall", tri, Transform3D(Basis.IDENTITY, Vector3(0, 8.0, -1.7)))
	var slope := atan2(4.6, 4.0)
	for d in [-1.0, 1.0]: p.box("roof", Vector3(6.4, 0.16, 4.8), Vector3(d * 2.1, 7.95, -1.6), Vector3(0, 0, -d * slope))
	stand(p.done(mats), self).transform = e
	# the church behind it, which is what he is measured by
	var c := Pile.new(mats)
	c.box("stone", Vector3(6, 15, 6), Vector3(0, 7.5, 0)); c.box("stone", Vector3(6.6, 0.6, 6.6), Vector3(0, 15, 0))
	for q in [-1.2, 1.2]: c.box("hole", Vector3(0.9, 2.8, 0.1), Vector3(q, 12, 3.02))
	var sp := CylinderMesh.new(); sp.top_radius = 0.05; sp.bottom_radius = 3.6; sp.height = 14; sp.radial_segments = 8; sp.rings = 1
	c.put("roof0", sp, Transform3D(Basis.IDENTITY, Vector3(0, 22.3, 0)))
	stand(c.done(mats), self).transform = e * Transform3D(Basis.IDENTITY, Vector3(-6, 0, -14))

## Your sheet is on every wall, and it grows.
func hang_sheets(m: ShaderMaterial) -> void:
	m.set_shader_parameter("glow", 0.30); var at_ := 5.0; var side := 1.0
	while at_ < LONG - 3.0:
		var h := lerpf(0.8, 2.2, at_ / LONG)
		var q := QuadMesh.new(); q.size = Vector2(h * 34.0 / 45.0, h)
		var n := Wood.add(self, q, m, Vector3.ZERO, false)
		n.transform = frame(at_) * Transform3D(Basis(Vector3.UP, -side * PI / 2 + side * 0.10) * Basis(Vector3.RIGHT, 0.20) * Basis(Vector3.BACK, rng.randf_range(-0.07, 0.07)), Vector3(side * (wide(at_) - 0.42), 1.55, 0))
		side = -side; at_ += rng.randf_range(4.0, 6.5)

# ---------- what stands in your way ----------

func put_things() -> void:
	var at_ := 26.0; var side := 1.0 if rng.randf() < 0.5 else -1.0; var n := 0
	while at_ < LONG - 14.0:
		var g := Node3D.new(); add_child(g)
		var t := {s = at_, x = side * wide(at_) * rng.randf_range(0.18, 0.46), half = 1.05, node = g, gone = false}
		if n % 2 == 0:
			for k in 2: Shop.cask(g, (k - 0.5) * 84.0, 0, k * 14.0, 38, 92)
			Shop.cask(g, 0, 92, 7, 34, 84); t.half = 0.95
		else:   # a hand-cart left where it stood
			var p := Pile.new(mats)
			p.box("beam", Vector3(1.5, 0.08, 1.9), Vector3(0, 0.72, 0)); p.box("beam", Vector3(0.07, 0.4, 1.9), Vector3(-0.74, 0.95, 0)); p.box("beam", Vector3(0.07, 0.4, 1.9), Vector3(0.74, 0.95, 0))
			p.box("beam", Vector3(1.5, 0.4, 0.07), Vector3(0, 0.95, 0.94)); p.box("beam", Vector3(0.09, 0.09, 1.6), Vector3(-0.55, 0.5, -1.5), Vector3(-0.35, 0, 0)); p.box("beam", Vector3(0.09, 0.09, 1.6), Vector3(0.55, 0.5, -1.5), Vector3(-0.35, 0, 0))
			for e in [-0.84, 0.84]:
				for k in 6: p.box("beam", Vector3(0.05, 1.2, 0.08), Vector3(e, 0.62, 0.1), Vector3(k * PI / 6, 0, 0))
				var w := TorusMesh.new(); w.inner_radius = 0.54; w.outer_radius = 0.64; w.rings = 28; w.ring_segments = 6
				p.put("beam1", w, Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(e, 0.62, 0.1)))
			stand(p.done(mats), g)
		g.transform = frame(t.s) * Transform3D(Basis(Vector3.UP, t.x * 0.4), Vector3(t.x, 0, 0)); things.append(t)
		n += 1; at_ += rng.randf_range(12.0, 17.0); side = -side if rng.randf() < 0.72 else side

# ---------- the lanterns ----------

## Every householder was bound to hang one out on a winter's night. They are the only warm light, and each goes out as he comes to it.
var lanterns := []         # {s, at, light, node, burns, out}
func hang_lanterns() -> void:
	var side := -1.0
	for k in 9:
		var at_ := 30.0 + k * 33.0 + rng.randf_range(-2.0, 2.0); side = -side; if at_ > LONG - 8.0: break
		var p := Pile.new(mats); p.box("iron", Vector3(1.10, 0.05, 0.05), Vector3(0.55, 0.34, 0)); p.box("iron", Vector3(0.03, 0.14, 0.03), Vector3(0.02, 0.26, 0)); p.box("iron", Vector3(0.62, 0.04, 0.04), Vector3(0.80, 0.12, 0), Vector3(0, 0, -0.7))
		for q in [0.19, -0.19]: p.box("iron", Vector3(0.27, 0.035, 0.27), Vector3(0, q, 0))
		for x_ in [-0.115, 0.115]: for z_ in [-0.115, 0.115]: p.box("iron", Vector3(0.022, 0.36, 0.022), Vector3(x_, 0, z_))
		var box_ := Pile.new(mats); box_.box("horn_", Vector3(0.20, 0.33, 0.20), Vector3.ZERO)
		var t := frame(at_) * Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI), Vector3(side * (wide(at_) - 0.95), 2.35, 0))
		stand(p.done(mats), self).transform = t; var horn := stand(box_.done(mats), self); horn.transform = t
		for q in horn.get_children(): if q.layers == 1: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var l := OmniLight3D.new(); l.omni_range = 9.5; l.omni_attenuation = 1.25; l.light_energy = 0.0; l.light_cull_mask = 1; l.shadow_enabled = false; add_child(l); l.position = t.origin
		lanterns.append({s = at_, at = t.origin, light = l, node = horn, burns = 1.0, out = false})

func tend_lanterns(dt: float) -> void:
	var near := []
	for l in lanterns:
		if not l.out and devil_s > l.s - 5.0: l.out = true; if l.s > 0.0 and state == "run": snd.play("puff", 0.6, -8)
		if l.out: l.burns = maxf(l.burns - dt * 2.2, 0.0); l.node.visible = l.burns > 0.05
		var now: float = l.burns * (0.90 + 0.06 * sin(clock * 9.0 + l.s) + 0.04 * sin(clock * 23.0 + l.s * 2.0)); l.light.light_energy = now * 0.85; l.light.visible = now > 0.01 and absf(l.s - s) < 60.0; near.append([absf(l.s - s), l.at, now])
	near = near.filter(func(q): return q[2] > 0.01); near.sort_custom(func(a, b): return a[0] < b[0])
	near.insert(0, [0.0, own_light.position, 0.62])   # your own is always the first
	for k in 3:
		var v := Vector4.ZERO
		if k < near.size(): v = Vector4(near[k][1].x, near[k][1].y, near[k][1].z, near[k][2] * (1.0 - smoothstep(40.0, 58.0, near[k][0])))
		Inks.give(["way_a", "way_b", "way_c"][k], v)

## A little light goes with you, and nothing is seen to give it. Beyond it there is not much to be made out: what stands in the way comes up out of the gloom.
var own_light: OmniLight3D
func take_light() -> void:
	var l := OmniLight3D.new(); l.omni_range = 10.0; l.omni_attenuation = 1.15; l.light_cull_mask = 1; l.shadow_enabled = true; l.shadow_bias = 0.06; l.shadow_normal_bias = 1.5; add_child(l); own_light = l
func carry_light(from: Vector3, b: Basis, bob: float, going: float) -> void:
	own_light.position = from + b * Vector3(0.36 + sin(bob) * 0.05 * going, -0.26 + absf(cos(bob)) * 0.05 * going, -0.50); own_light.light_energy = 1.05 * (0.93 + 0.04 * sin(clock * 11.0) + 0.03 * sin(clock * 27.0 + 1.0))

# ---------- the Devil ----------

func make_devil() -> void:
	devil = Node3D.new(); add_child(devil)
	him = Devil.new(); him.tall = TALL; him.mat.set_shader_parameter("worn", worn); him.mat.set_shader_parameter("moon", moon); him.mat.set_shader_parameter("least", 0.30); devil.add_child(him)
	devil_s = s - AHEAD; seat_devil(0.0)

func seat_devil(dt: float) -> void:
	var was := stride; stride += dt * devil_v / Devil.stride(TALL, 1.0, him.shape)   # as fast as his feet carry him over the ground, so they never slide
	if devil_v > 0.5 and int(was * 2.0) != int(stride * 2.0):
		var near := clampf(1.0 - gap() / 22.0, 0.0, 1.0); snd.play("knock", 0.75 + near * 0.2, -17 + near * 17.0); jolt.call(0.06 + near * 0.35)
	var gait := him.shape.duplicate(); gait.swipe *= smoothstep(6.5, 3.5, gap()) * float(state != "film")   # he holds his arms out before him as in the print, and strikes only when you are within reach
	# at first he stands sideways, just as he is cut on the block; then only his head comes round to you, and tips
	var p: Dictionary = Devil.POSES.cut.duplicate(true); var round_ := SIDE * tip * 0.17
	p.chest += Vector3(0, round_ * 0.5, 0); p.neck += Vector3(0, round_, 0); p.head += Vector3(0, round_ * 1.2, 20.0 * smoothstep(0.55, 1.0, tip))
	if rouse > 0.0: p = Devil.between(p, Devil.step(stride, 1.0, gait), rouse)
	p.jaw = Vector3(-18.0 * gape, 0, 0); him.pose(p); him.smear(dt, devil_v * rouse)
	devil.position = spot(devil_s, devil_x); var to := plate.cam.global_position - devil.position; devil.rotation = Vector3(0, atan2(to.x, to.z) - deg_to_rad(SIDE) * (1.0 - rouse), 0)

func gap() -> float: return Vector2(s - devil_s, x - devil_x).length()

# ---------- dreaming ----------

func make_ui(hud: Hud) -> void:
	ui = CanvasLayer.new(); ui.layer = 5; add_child(ui)
	dark = ColorRect.new(); dark.color = Hud.INK; dark.set_anchors_preset(Control.PRESET_FULL_RECT); dark.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(dark)
	word = hud.label("You dream.", 44, hud.ital); word.set_anchors_preset(Control.PRESET_FULL_RECT); word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; dark.add_child(word); dark.modulate.a = 0.0; word.visible = false
	told = hud.panel(Hud.BAR); told.mouse_filter = Control.MOUSE_FILTER_IGNORE
	told.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); told.grow_horizontal = Control.GROW_DIRECTION_BOTH; told.grow_vertical = Control.GROW_DIRECTION_BEGIN; told.offset_bottom = -26; told.offset_top = -26
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); told.add_child(v)
	for l in [[27, hud.roman], [19, hud.ital]]:
		var a := hud.label("", l[0], l[1]); lines.append(a); var ink_ := Looks.filmed(Hud.BARWORD); a.add_theme_color_override("font_color", Color(ink_.x, ink_.y, ink_.z)); a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(a)
	ui.add_child(told); told.visible = false

func begin() -> void:
	wind = AudioStreamPlayer.new(); wind.stream = howl(); wind.volume_db = -40; add_child(wind); wind.play()
	breath = AudioStreamPlayer.new(); breath.stream = panting(); breath.volume_db = -40; add_child(breath)
	cry = AudioStreamPlayer.new(); cry.stream = ghastly(); cry.volume_db = 2; add_child(cry); yaw = onward(s); moon_way = yaw; seat_eye(0.0); turn_moon(0.0); tend_lanterns(0.0); Inks.give("street", 1.0)

## The sheet is torn, and you stand in the street.
func open() -> void:
	state = "film"; film = -2.6; breath.play(); create_tween().tween_property(wind, "volume_db", -13.0, 3.0); create_tween().tween_property(breath, "volume_db", -14.0, 2.5)

var lines := []; var telling: Tween
func tell(a: String, b: String, long := 0.0) -> void:
	lines[0].text = a; lines[1].text = b; told.visible = true; told.offset_left = 0; told.offset_right = 0; told.offset_top = -26; told.offset_bottom = -26; told.modulate.a = 0.0
	if telling: telling.kill()
	telling = create_tween(); telling.tween_property(told, "modulate:a", 1.0, 0.3)
	if long > 0.0: telling.tween_interval(long); telling.tween_property(told, "modulate:a", 0.0, 0.8)

func wait(t: float) -> Signal: return get_tree().create_timer(t, false).timeout

## Four seconds of wind that joins on to itself.
func howl() -> AudioStreamWAV:
	var n := Sounds.RATE * 4; var d := PackedByteArray(); d.resize(n * 2); var r := RandomNumberGenerator.new(); r.seed = 7
	var a := 0.0; var b := 0.0
	for turn in 2:   # the second time round it starts from where it left off, so there is no click
		r.seed = 7
		for i in n:
			var t := float(i) / n
			a += (r.randf_range(-1, 1) - a) * (0.030 + 0.020 * sin(TAU * t)); b += (a - b) * 0.12
			if turn == 1: d.encode_s16(i * 2, int(clampf(b * 3.2 * (0.65 + 0.35 * sin(TAU * t * 2.0 + 1.0)) + 0.05 * sin(TAU * 41.0 * t * 4.0), -1, 1) * 30000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = Sounds.RATE; w.data = d; w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = n
	return w

## Your own breath, in and out, a little faster than it should be.
func panting() -> AudioStreamWAV:
	var n := int(Sounds.RATE * 1.3); var d := PackedByteArray(); d.resize(n * 2); var r := RandomNumberGenerator.new(); r.seed = 3; var a := 0.0; var b := 0.0
	for i in n:
		var t := float(i) / n; var in_ := pow(maxf(0.0, sin(clampf(t / 0.40, 0.0, 1.0) * PI)), 1.5); var out_ := pow(maxf(0.0, sin(clampf((t - 0.48) / 0.46, 0.0, 1.0) * PI)), 1.2)
		var w := r.randf_range(-1, 1); a = lerpf(a, w, 0.55); b = lerpf(b, w, 0.16)
		d.encode_s16(i * 2, int(clampf((a - b) * 0.30 * in_ + b * 0.95 * out_, -1, 1) * 30000))
	var w_ := AudioStreamWAV.new(); w_.format = AudioStreamWAV.FORMAT_16_BITS; w_.mix_rate = Sounds.RATE; w_.data = d; w_.loop_mode = AudioStreamWAV.LOOP_FORWARD; w_.loop_end = n; return w_

## What cries out behind you: a goat's bleat, far too slow and far too deep, with a second voice under it that is not in tune.
func ghastly() -> AudioStreamWAV:
	var n := int(Sounds.RATE * 3.0); var d := PackedByteArray(); d.resize(n * 2); var r := RandomNumberGenerator.new(); r.seed = 11
	var ph := [0.0, 0.0]; var y1 := [0.0, 0.0, 0.0]; var y2 := [0.0, 0.0, 0.0]
	for i in n:
		var t := float(i) / Sounds.RATE; var u := t / 3.0; var shake := 0.5 + 0.5 * sin(TAU * (7.6 * t - 0.7 * t * t))   # the bleat, slowing down
		var src := 0.0
		for v in 2:
			ph[v] = fmod(ph[v] + (lerpf(178.0, 92.0, u) * [1.0, 0.707][v] * (1.0 + 0.035 * sin(TAU * 7.0 * t))) / Sounds.RATE, 1.0); src += (pow(1.0 - ph[v], 3.0) - 0.25) * [0.8, 0.6][v]
		src = src * (0.35 + 0.65 * shake) + r.randf_range(-1, 1) * (0.10 + 0.16 * u)
		var o := 0.0   # a throat: three hollows, opening and closing again
		for k in 3:
			var f: float = [lerpf(520.0, 390.0, u) + 240.0 * sin(PI * u), 1180.0 - 260.0 * u, 2450.0][k]; var c := exp(-PI * [90.0, 130.0, 260.0][k] / Sounds.RATE)
			var y: float = src * (1.0 - c) + 2.0 * c * cos(TAU * f / Sounds.RATE) * y1[k] - c * c * y2[k]; y2[k] = y1[k]; y1[k] = y; o += y * [1.0, 0.75, 0.5][k]
		d.encode_s16(i * 2, int(clampf(tanh(o * 3.2) * smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(2.1, 3.0, t)), -1, 1) * 30000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = Sounds.RATE; w.data = d; return w

func tick(dt: float, _mouse: Vector2, screen: Vector2, _held: bool, kick: float) -> void:
	dt = minf(dt, 0.05); clock += dt   # on a slow machine the dream runs slow; nobody is caught by a stutter
	if state == "film": show_film(dt)
	elif state == "run":
		var k := func(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_key_pressed(b) else 0.0
		go_on(dt, Vector2(k.call(KEY_D, KEY_RIGHT) - k.call(KEY_A, KEY_LEFT), k.call(KEY_W, KEY_UP) - k.call(KEY_S, KEY_DOWN)))
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:   # where the mouse may not be caught, it turns you as long as it is at the edge of the window
			var e := (_mouse.x / screen.x - 0.5) * 2.0; yaw -= signf(e) * smoothstep(0.55, 1.0, absf(e)) * 2.6 * dt
			if _held: hold_mouse()
	seat_eye(dt, kick); seat_devil(dt); turn_moon(dt); tend_lanterns(dt)

func moved_mouse(rel: Vector2, _screen: Vector2) -> void:
	if state == "run": yaw = wrapf(yaw - rel.x * 0.0026, -PI, PI); pitch = clampf(pitch - rel.y * 0.0022, -0.9, 0.9)
func hold_mouse() -> void: if DisplayServer.get_name() != "headless": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE: Inks.give("street", 0.0); for k in ["way_a", "way_b", "way_c"]: Inks.give(k, Vector4.ZERO)
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_EXIT_TREE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif what == NOTIFICATION_UNPAUSED and state == "run": hold_mouse()

## The eye is led: the street, empty; the cry; it turns, rushes in upon him and back, turns again; and it is yours.
const CRY := 3.0; const TURN := 3.45; const RUSH := 4.75; const TIP := 5.45; const BACK_ := 6.85; const AGAIN := 7.25; const YOURS := 8.0
var eye_in := 0.0          # how far the eye has rushed in upon his face
func show_film(dt: float) -> void:
	var was := film; film += dt; var on := onward(s); var at := func(t: float) -> bool: return was < t and film >= t
	if at.call(CRY): cry.play(); jolt.call(0.9); breath.volume_db = -60.0
	if at.call(CRY + 0.35): var g_: AudioStreamPlayer = snd.groan(true); if g_: g_.pitch_scale = 0.45; g_.volume_db = -3.0; create_tween().tween_property(g_, "volume_db", -50.0, 2.4); wait(2.5).connect(g_.stop)
	yaw = on + PI * (Motion.smooth((film - TURN) / 1.0) + Motion.smooth((film - AGAIN) / 0.75)); pitch = 0.0
	if at.call(RUSH): snd.play("bell", 0.25, 2); snd.play("thud", 0.4, 2)
	var in_ := clampf((film - RUSH) / 0.62, 0.0, 1.0); eye_in = in_ * in_ * (3.0 - 2.0 * in_) * (1.0 - Motion.smooth((film - BACK_) / 0.42))
	tip = smoothstep(TIP, TIP + 0.8, film) ; gape = smoothstep(TIP + 0.5, TIP + 1.1, film)
	if at.call(BACK_): snd.play("knock", 0.5, 4); jolt.call(1.0)
	rouse = smoothstep(BACK_ - 0.1, BACK_ + 0.5, film); devil_v = 3.0 * smoothstep(BACK_ + 0.1, YOURS, film); devil_s += devil_v * dt
	if film >= YOURS: set_off()

func set_off() -> void:
	state = "run"; walked = 0.0; yaw = wrapf(onward(s), -PI, PI); pitch = 0.0; eye_in = 0.0; rouse = 1.0; breath.volume_db = -9.0; breath.pitch_scale = 1.35; hold_mouse()
	tell("Run, before he catcheth thee!", "W, A, S and D to run, the mouse to look about you. The lit door at the end of the street is yours.", 5.0)

## `want`: how far you mean to go aside and onward, as you look.
func go_on(dt: float, want: Vector2) -> void:
	walked += dt; want = want.limit_length(1.0); speed = speed.lerp(Vector2(want.x * ASIDE, want.y * (RUN if want.y > 0.0 else BACK)), 1.0 - exp(-dt * 6.0))
	var v := Basis(Vector3.UP, yaw - onward(s)) * Vector3(speed.x, 0, -speed.y); var from := s
	s = maxf(s - v.z * dt, -30.0); x += v.x * dt
	for t in things:   # they stand fast; you go round them
		var d := Vector2(x - t.x, s - t.s)
		if not t.gone and d.length() < t.half + 0.35:
			d = (d.normalized() if d.length() > 0.01 else Vector2(1, 0)) * (t.half + 0.35); x = t.x + d.x; s = t.s + d.y
			if speed.length() > 3.0: snd.play("wood", 0.7, -4); jolt.call(0.7); speed *= 0.45
		if not t.gone and devil_s > t.s - 1.2: smash(t)   # he does not go round them
	var room := wide(s) - 0.62; x = clampf(x, -room, room)
	if s > LONG - 0.2 and absf(x) > 0.55: s = minf(s, maxf(from, LONG - 0.2))   # only the door lets you through
	if int((walked - dt) * 2.9) != int(walked * 2.9) and speed.length() > 1.5: snd.play("dab", 0.8 + rng.randf() * 0.25, -9)
	# he is a little faster than you when he is far, and never so near by speed alone that a clean run is lost
	var g := gap(); devil_v = move_toward(devil_v, 7.4 if g > 15.0 else lerpf(RUN - 0.22, RUN + 0.75, smoothstep(4.5, 12.0, g)), dt * 3.0)
	devil_s += devil_v * dt * signf(s - devil_s); devil_x = move_toward(devil_x, x, dt * 2.6); gape = 0.4 + 0.6 * smoothstep(8.0, 3.0, g)
	beat_heart(dt, 1.2 + 1.8 * clampf(1.0 - g / 16.0, 0, 1))
	if g < CAUGHT: caught()
	elif s > LONG + 0.6: home()

func smash(t: Dictionary) -> void:
	t.gone = true; snd.play("crack", 0.6, 3); snd.play("wood", 0.5, 2); jolt.call(0.8); var n: Node3D = t.node; var away := signf(t.x) if t.x != 0.0 else 1.0; var a := n.transform; var f := frame(t.s)
	create_tween().tween_method(func(v: float): n.transform = Transform3D(Basis(f.basis.z, -away * 2.4 * v) * a.basis, a.origin + f.basis * Vector3(away * 2.6 * v, 2.2 * v * (1.0 - v) * 2.0, -2.4 * v)), 0.0, 1.0, 0.7)

func beat_heart(dt: float, rate: float) -> void:
	beat += dt * rate
	if beat > 1.0: beat = 0.0; snd.play("thud", 0.55, -13); wait(0.17).connect(func(): if is_instance_valid(snd): snd.play("thud", 0.48, -17))

func face() -> Vector3: return him.skel.global_transform * him.skel.get_bone_global_pose(him.bone["snout"]).origin
func seat_eye(_dt: float, kick := 0.0) -> void:
	var c := plate.cam; var going := minf(speed.length() / 4.0, 1.0) if state == "run" else 0.0; var bob := walked * 2.9 * PI
	var from := spot(s, x) + Vector3(0, 1.60 + absf(sin(bob)) * 0.06 * going - kick * 0.03, 0); var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch + 0.03 - deg_to_rad(kick) * 1.4) * Basis(Vector3.BACK, sin(bob) * 0.010 * going)
	c.fov = EYE; carry_light(from, b, bob, going)
	if eye_in > 0.0:   # in upon his face, and the walls go by
		var to := face(); var near := to + (from - to).normalized() * 2.7 - Vector3(0, 0.75, 0); from = from.lerp(near, eye_in); c.fov = lerpf(EYE, 40.0, eye_in)
		b = b.slerp(Basis.looking_at(to - from, Vector3.UP), smoothstep(0.0, 0.5, eye_in))
	c.position = from; c.basis = b.orthonormalized(); sky.position = c.position
	plate.follow()
	for h in houses: var d: float = h[1] - s; h[0].visible = absf(d) < 18.0; h[2].visible = not h[0].visible and d > -82.0 and d < 60.0

func caught() -> void:
	state = "caught"; speed = Vector2.ZERO; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; told.visible = false
	cry.pitch_scale = 1.25; cry.play(); jolt.call(2.0); devil_v = 0.0; var from := yaw; var way := face() - plate.cam.global_position
	var tw := create_tween().set_parallel(); tw.tween_method(func(v: float): yaw = lerp_angle(from, atan2(-way.x, -way.z), v); pitch = 0.34 * v; gape = 0.4 + 0.6 * v, 0.0, 1.0, 0.28)
	tw.tween_method(func(v: float): eye_in = v * 0.92, 0.0, 1.0, 0.5).set_delay(0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); await wait(0.72)
	snd.play("rip", 1.5, 2); snd.play("home", 0.4, 6)
	finish(true, "He has you.")

func home() -> void:
	state = "home"; speed = Vector2.ZERO; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; create_tween().tween_property(self, "s", LONG + 2.2, 0.3)
	await wait(0.25)
	snd.play("home", 0.7, 4); snd.play("thud", 0.8, 3); jolt.call(1.2)
	finish(false, "The door shuts.")

func finish(was_caught: bool, said: String) -> void:
	told.visible = false; dark.modulate.a = 1.0; word.text = said; word.visible = true
	create_tween().tween_property(wind, "volume_db", -50.0, 1.2); breath.stop()
	await wait(2.2)
	over.emit(was_caught)
