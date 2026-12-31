class_name Dream
extends Node3D
## The first of the printer's dreams. A lane at night, hung with the sheet you printed today, and the Devil out of its
## picture, as tall as a steeple. Which words you printed decides what he does: plain, he only watches;
## sensational, he follows; inflammatory, he runs. All sizes here are in metres; `s` is the way along the lane.

signal over(caught: bool)

const WIDE := 3.3          # from the middle of the lane to the house fronts
const TALL := 23.0
const PACE := {   # yours, how much faster he is, how far behind he starts, how far apart things stand in your way
	plain = {you = 2.7, gain = 0.0, gap = 60.0, every = 24.0, long = 95.0},
	sensational = {you = 5.0, gain = 0.16, gap = 30.0, every = 14.0, long = 225.0},
	inflammatory = {you = 5.6, gain = 0.36, gap = 29.0, every = 11.5, long = 250.0}}
const CAUGHT := 5.0
const FAR := Vector3(1000, 0, 0)   # the lane lies far from the shop, or the shop's own fire and candles would light it: the shaders know where they stand

var plate: Plate
var snd: Sounds
var jolt: Callable
var tier := "inflammatory"
var worn := 0.0
var pace := {}
var ways := []             # the middle of the lane, a point every half metre
var turns := PackedFloat32Array()
var moon := Vector3(0.24, 0.52, 1.0).normalized()
var s := 2.0
var x := 0.0
var speed := 0.0
var look := 0.0            # 0: ahead, 1: behind you
var devil_s := 0.0
var devil: Node3D
var him: Devil
var body: Node3D
var stride := 0.0; var stoop := 0.0
var state := "asleep"      # wait (nothing stirs until you have looked behind you), run, caught, home
var gazed := 0.0; var waited := 0.0   # how long you have looked at him; how long you have not
var stumbles := 0
var hurt := 0.0
var clock := 0.0
var walked := 0.0
var beat := 0.0
var behind := false        # the look over your shoulder
var steer := 0.0           # where you mean to be across the lane, -1 to 1
var things := []           # in your way: {s, x, half, node, imp, hit}
var watchers := []
var fliers := []
var houses := []
var sky: Node3D
var ui: CanvasLayer
var dark: ColorRect
var word: Label
var told: PanelContainer
var wind: AudioStreamPlayer
var rng := RandomNumberGenerator.new()
var moved := false         # he has got round behind you, in the quiet dream
var mats := {}

func setup(p: Plate, sn: Sounds, hud: Hud, t: String, sheet_mat: ShaderMaterial, how_worn: float, seed_: int) -> void:
	plate = p; snd = sn; tier = t; worn = how_worn; pace = PACE[t]; rng.seed = seed_
	mats = {wall = Wood.mat({tone = 0.9, cracks = 0.2, wob = 0.22, lo = -0.02, side = 0.16, deep = 0.46, open_at = 0.62, loose = 1.7, turn = 1.57, smoke = 0.26}),
		beam = Wood.mat({tone = 0.55, wob = 0.3, lo = 0.44, side = 0.22, deep = 0.88}),
		roof = Wood.mat({tone = 0.7, wob = 0.3, lo = 0.30, side = 0.25, deep = 0.90, loose = 1.5}),
		hole = Wood.mat({tone = 0.25, lo = 0.80, side = 0.1, deep = 0.95}),
		road = Wood.mat({tone = 0.9, ang = 1.2, wob = 0.9, lo = 0.0, side = 0.10, deep = 0.60, loose = 2.0, turn = 0.9, smoke = 0.34}),
		bare = Wood.mat({tone = 3.0, lo = -0.6, side = 0.0, deep = -0.6, glow = 1.0}), stone = Wood.mat({tone = 0.85, wob = 0.2, lo = 0.12, side = 0.30, deep = 0.62, loose = 1.5, turn = 1.57})}
	for k in 3: mats["beam%d" % k] = Wood.grained(mats.beam, k); mats["roof%d" % k] = Wood.grained(mats.roof, k)
	lay_road(); lights(); build_town(); hang_sheets(sheet_mat); put_things(); make_devil()
	make_ui(hud)

# ---------- the lane ----------

func lay_road() -> void:
	var p := FAR; var bend := rng.randf() * TAU
	for i in int((pace.long + 110.0) * 2.0):
		var at_ := i * 0.5 - 50.0
		var a := (0.42 * sin(at_ * 0.045 + bend) + 0.16 * sin(at_ * 0.11 + 2.0 * bend)) * smoothstep(0.0, 18.0, at_) * (1.0 - smoothstep(pace.long - 26.0, pace.long - 6.0, at_))
		turns.append(a); ways.append(p)
		p += Vector3(sin(a), 0, -cos(a)) * 0.5
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gut := SurfaceTool.new(); gut.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, ways.size() - 2, 2):
		var a := frame(i * 0.5 - 50.0); var b := frame(i * 0.5 - 49.0)
		for q in [[st, WIDE + 1.2, 0.0], [gut, 0.16, 0.012]]:
			var c := [a * Vector3(-q[1], q[2], 0), a * Vector3(q[1], q[2], 0), b * Vector3(q[1], q[2], 0), b * Vector3(-q[1], q[2], 0)]
			for k in [0, 2, 1, 0, 3, 2]: q[0].set_normal(Vector3.UP); q[0].set_uv(Vector2.ZERO); q[0].add_vertex(c[k])
	Wood.add(self, st.commit(), mats.road)
	Wood.add(self, gut.commit(), mats.hole, Vector3.ZERO, false)

## Where the lane is at a distance along it: -z is onward, x across.
func frame(at_: float) -> Transform3D:
	var f := clampf((at_ + 50.0) * 2.0, 0.0, ways.size() - 1.001); var i := int(f)
	return Transform3D(Basis(Vector3.UP, -lerpf(turns[i], turns[i + 1], f - i)), (ways[i] as Vector3).lerp(ways[i + 1], f - i))

func lights() -> void:
	var m := DirectionalLight3D.new(); m.light_energy = 1.05; m.light_cull_mask = 1
	m.shadow_enabled = true; m.shadow_bias = 0.06; m.shadow_normal_bias = 1.5; m.directional_shadow_max_distance = 70.0
	m.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; m.directional_shadow_pancake_size = 60.0
	add_child(m); m.look_at_from_position(moon, Vector3.ZERO)
	var ball := SphereMesh.new(); ball.radius = 170.0; ball.height = 340.0; ball.radial_segments = 48; ball.rings = 24
	var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/night.gdshader")
	sm.set_shader_parameter("moon", moon); sm.set_shader_parameter("lit_tex", Wood.lit); sm.set_shader_parameter("paper_tex", preload("res://art/paper.png")); sm.set_shader_parameter("gap", Wood.fine)
	var a := MeshInstance3D.new(); a.mesh = ball; a.material_override = sm; a.layers = 2; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.extra_cull_margin = 1000
	add_child(a); sky = a

# ---------- the houses ----------

## Many timbers made into one thing for each way the graver cuts them, so that a whole street can be drawn.
class Pile:
	var by := {}; var all := SurfaceTool.new(); var some := false
	func put(m: String, mesh: Mesh, t: Transform3D) -> void:
		if not by.has(m): by[m] = SurfaceTool.new(); by[m].begin(Mesh.PRIMITIVE_TRIANGLES)
		if not some: all.begin(Mesh.PRIMITIVE_TRIANGLES); some = true
		by[m].append_from(mesh, 0, t); all.append_from(mesh, 0, t)
	func box(m: String, size: Vector3, at_: Vector3, turn := Vector3.ZERO) -> void:
		var b := BoxMesh.new(); b.size = size
		if m in ["beam", "roof"]: m += "0" if size.x >= size.y and size.x >= size.z else ("1" if size.y >= size.z else "2")
		put(m, b, Transform3D(Basis.from_euler(turn), at_))
	func done(mats: Dictionary) -> Array:
		var out := []
		for m in by: out.append([by[m].commit(), mats[m]])
		out.append([all.commit(), null]); return out

func stand(what: Array, parent: Node3D) -> Node3D:
	var g := Node3D.new(); parent.add_child(g)
	for w in what:
		var a := MeshInstance3D.new(); a.mesh = w[0]; g.add_child(a)
		if w[1]: a.material_override = w[1]; a.layers = 2; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else: a.material_override = Wood.grey_mat(); a.layers = 1; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	return g

## One house: its front on z = 0 facing +z, w wide. Each floor leans out over the one below.
func house(w: float, floors: int, kind: int) -> Array:
	var p := Pile.new(); var y := 0.0; var out := 0.0; var deep := 5.0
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
				for k in 3: p.box("bare", Vector3(0.012, 0.92, 0.02), Vector3(cx + (k - 1) * (step - 0.36) / 4, y + 1.35, z + 0.03))
				for k in 3: p.box("bare", Vector3(step - 0.38, 0.010, 0.02), Vector3(cx, y + 1.12 + k * 0.23, z + 0.03))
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
	p.box("beam", Vector3(0.15, rise * 0.9, 0.08), Vector3(0, y + rise * 0.45, out + 0.03))
	if kind % 3 == 0: p.box("stone", Vector3(0.7, 2.6, 0.7), Vector3(w * 0.22, y + rise * 0.9, out - 3.0))
	return p.done(mats)

func build_town() -> void:
	var made := []
	for k in 6: made.append(house([4.6, 5.2, 4.2, 5.6, 4.8, 5.0][k], [2, 3, 2, 3, 3, 2][k], k))
	for side in [-1.0, 1.0]:
		var at_ := -46.0; var last := -1
		while at_ < pace.long + 1.5:
			var k := rng.randi() % 6
			if k == last: k = (k + 1) % 6
			last = k
			var w: float = [4.6, 5.2, 4.2, 5.6, 4.8, 5.0][k]
			var g := stand(made[k], self)
			g.transform = frame(at_ + w / 2) * Transform3D(Basis(Vector3.UP, -side * PI / 2), Vector3(side * (WIDE + rng.randf_range(0.0, 0.25)), 0, 0))
			houses.append([g, at_ + w / 2])
			at_ += w * 0.97
	# your own shop shuts off the end of the lane, its door open and the candles lit
	var e := frame(pace.long + 2.0); var p := Pile.new()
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
	var c := Pile.new()
	c.box("stone", Vector3(6, 15, 6), Vector3(0, 7.5, 0)); c.box("stone", Vector3(6.6, 0.6, 6.6), Vector3(0, 15, 0))
	for q in [-1.2, 1.2]: c.box("hole", Vector3(0.9, 2.8, 0.1), Vector3(q, 12, 3.02))
	var sp := CylinderMesh.new(); sp.top_radius = 0.05; sp.bottom_radius = 3.6; sp.height = 14; sp.radial_segments = 8; sp.rings = 1
	c.put("roof0", sp, Transform3D(Basis.IDENTITY, Vector3(0, 22.3, 0)))
	stand(c.done(mats), self).transform = e * Transform3D(Basis.IDENTITY, Vector3(-6, 0, -14))

## Your sheet is on every wall, and it grows.
func hang_sheets(m: ShaderMaterial) -> void:
	var at_ := 5.0; var side := 1.0
	while at_ < pace.long - 3.0:
		var h := lerpf(0.55, 2.3, at_ / pace.long)
		var q := QuadMesh.new(); q.size = Vector2(h * 34.0 / 45.0, h)
		var n := Wood.add(self, q, m, Vector3.ZERO, false)
		n.transform = frame(at_) * Transform3D(Basis(Vector3.UP, -side * PI / 2 + side * 0.10) * Basis(Vector3.BACK, rng.randf_range(-0.07, 0.07)), Vector3(side * (WIDE - 0.24), 1.55, 0))
		side = -side; at_ += rng.randf_range(4.0, 6.5) * (2.2 if tier == "plain" else 1.0)

# ---------- what stands in your way, and what watches ----------

## A flat figure out of the woodcut, with a grey copy that throws its shadow. Its feet are at y = 0 unless told otherwise.
func puppet(p: Node3D, name_: String, h: float, shadow := true) -> Node3D:
	var t: Texture2D = load("res://art/dream/%s.png" % name_)
	var q := QuadMesh.new(); q.size = Vector2(h * t.get_width() / t.get_height(), h); q.center_offset = Vector3(0, h / 2, 0)
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/puppet.gdshader")
	m.set_shader_parameter("art", t); m.set_shader_parameter("worn", worn); m.set_shader_parameter("lit_tex", Wood.lit); m.set_shader_parameter("paper_tex", preload("res://art/paper.png"))
	var a := MeshInstance3D.new(); a.mesh = q; a.material_override = m; a.layers = 2; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.add_child(a)
	var g := StandardMaterial3D.new(); g.albedo_texture = t; g.albedo_color = Color(0.8, 0, 0); g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; g.cull_mode = BaseMaterial3D.CULL_DISABLED
	var b := MeshInstance3D.new(); b.mesh = q; b.material_override = g; b.layers = 1
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.add_child(b)
	return a

func put_things() -> void:
	var at_ := 20.0; var side := 1.0 if rng.randf() < 0.5 else -1.0; var n := 0
	while at_ < pace.long - 12.0:
		var g := Node3D.new(); add_child(g)
		var imp := tier != "plain" and n % 3 == 2
		var t := {s = at_, x = side * rng.randf_range(0.85, 1.6), half = 1.0, node = g, imp = imp, hit = false, out = 0.0, side = side}
		if imp: puppet(g, "imp", 2.3); t.half = 0.95
		elif n % 3 == 0:
			for k in 2: Shop.cask(g, (k - 0.5) * 84.0, 0, k * 14.0, 38, 92)
			Shop.cask(g, 0, 92, 7, 34, 84)
		else:   # a hand-cart left where it stood
			var p := Pile.new()
			p.box("beam", Vector3(1.5, 0.08, 1.9), Vector3(0, 0.72, 0)); p.box("beam", Vector3(0.07, 0.4, 1.9), Vector3(-0.74, 0.95, 0)); p.box("beam", Vector3(0.07, 0.4, 1.9), Vector3(0.74, 0.95, 0))
			p.box("beam", Vector3(1.5, 0.4, 0.07), Vector3(0, 0.95, 0.94)); p.box("beam", Vector3(0.09, 0.09, 1.6), Vector3(-0.55, 0.5, -1.5), Vector3(-0.35, 0, 0)); p.box("beam", Vector3(0.09, 0.09, 1.6), Vector3(0.55, 0.5, -1.5), Vector3(-0.35, 0, 0))
			for e in [-0.84, 0.84]:
				for k in 6: p.box("beam", Vector3(0.05, 1.2, 0.08), Vector3(e, 0.62, 0.1), Vector3(k * PI / 6, 0, 0))
				var w := TorusMesh.new(); w.inner_radius = 0.54; w.outer_radius = 0.64; w.rings = 28; w.ring_segments = 6
				p.put("beam1", w, Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(e, 0.62, 0.1)))
			stand(p.done(mats), g)
		place(t); things.append(t)
		n += 1; at_ += pace.every * rng.randf_range(0.85, 1.15); side = -side if rng.randf() < 0.72 else side
	at_ = 28.0
	while at_ < pace.long - 8.0:   # the horned one, with a man's face under his own, leans out of the houses
		var g := Node3D.new(); add_child(g); puppet(g, "horned", 2.5, false)
		watchers.append({s = at_, side = -1.0 if watchers.size() % 2 else 1.0, node = g, out = 0.0, seen = false})
		at_ += rng.randf_range(30.0, 42.0)
	if tier != "plain":
		for k in 5:
			var g := Node3D.new(); add_child(g); puppet(g, "flyer", 1.7)
			fliers.append([g, rng.randf() * 40.0, rng.randf_range(9, 14), rng.randf_range(0.7, 1.2)])

## An imp waits against the wall and springs into the lane as you come; the rest only stand there.
func place(t: Dictionary) -> void:
	var across: float = t.x if not t.imp else lerpf(t.side * (WIDE + 1.6), t.x, t.out)
	var hop: float = sin(t.out * PI) * 0.8 if t.imp else 0.0
	t.node.transform = frame(t.s) * Transform3D(Basis(Vector3.UP, 0.0 if t.imp else t.x * 0.5), Vector3(across, hop, 0))
	if t.imp and t.side < 0: t.node.scale.x = 1.0
	elif t.imp: t.node.scale.x = -1.0

# ---------- the Devil ----------

func make_devil() -> void:
	devil = Node3D.new(); add_child(devil); body = Node3D.new(); devil.add_child(body)
	him = Devil.new(); him.tall = TALL; him.mat.set_shader_parameter("worn", worn); him.mat.set_shader_parameter("moon", moon); him.mat.set_shader_parameter("least", 0.30); body.add_child(him)
	devil_s = s - pace.gap
	if tier == "plain": devil_s = pace.long + 9.0; devil.visible = false   # there is nobody behind you; but when you turn round again
	seat_devil(0.0)

func seat_devil(dt: float) -> void:
	# he strides over the roofs, always in the gap of sky that the lane leaves behind you
	var at_ := frame(devil_s).origin
	if devil_s < s:
		var here := frame(s).origin; var g := gap()
		at_ = here + (frame(s - minf(g, 13.0)).origin - here).normalized() * g
	var walks: bool = state == "run" and tier != "plain"; var haste := 1.0 if tier == "inflammatory" else 0.0   # sensational, he walks; inflammatory, he runs
	if walks:
		var was := stride; stride += dt * (pace.you + pace.gain) / Devil.stride(TALL, haste, him.shape)   # as fast as his feet carry him over the ground, so they never slide
		if int(was * 2.0) != int(stride * 2.0):
			var near := clampf(1.0 - gap() / 45.0, 0.0, 1.0)
			snd.play("knock", 0.6 + near * 0.2, -16 + near * 18.0); jolt.call(0.10 + near * 0.55)
	var arms: Dictionary = him.shape.duplicate(); arms.swipe = him.shape.get("swipe", 1.0) * (smoothstep(0.4, 2.0, walked) if state != "wait" else 0.0)   # at first he only reaches out for you
	var p := Devil.step(stride, haste, arms) if walks or state == "caught" else Devil.still(clock)
	if state == "wait" and gazed > 0.0: p = Devil.between(p, Devil.step(stride, haste, arms), smoothstep(0.5, 1.7, gazed))   # seen, he stirs
	him.pose(Devil.between(p, Devil.POSES.fours, stoop) if stoop > 0.0 else p)
	var to := plate.cam.global_position - at_
	devil.position = at_; devil.rotation = Vector3(0, atan2(to.x, to.z), 0)

func gap() -> float: return s - devil_s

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
	wind = AudioStreamPlayer.new(); wind.stream = howl(); wind.volume_db = -40; add_child(wind); wind.play(); seat_eye(0.0)

## The sheet is torn, and you stand in the lane. It is empty, and nothing happens until you do as you were told.
func open() -> void:
	state = "wait"; create_tween().tween_property(wind, "volume_db", -9.0, 3.0)

var lines := []; var telling: Tween
func tell(a: String, b: String, long := 0.0) -> void:
	lines[0].text = a; lines[1].text = b; told.visible = true; told.offset_left = 0; told.offset_right = 0; told.offset_top = -26; told.offset_bottom = -26; told.modulate.a = 0.0
	if telling: telling.kill()
	telling = create_tween(); telling.tween_property(told, "modulate:a", 1.0, 0.4)
	if long > 0.0: telling.tween_interval(long); telling.tween_property(told, "modulate:a", 0.0, 0.8)

func look_first(dt: float) -> void:
	var was := waited; waited += dt
	if look > 0.9:
		if gazed == 0.0:
			if tier != "plain": snd.play("bell", 0.3, -2); jolt.call(0.5)
			if telling: telling.kill(); create_tween().tween_property(told, "modulate:a", 0.0, 0.3)
		if gazed < 1.1 and gazed + dt >= 1.1 and tier != "plain": snd.play("knock", 0.6, -6); jolt.call(0.4)
		gazed += dt
	if gazed > 0.5 and look < 0.5 and not behind or gazed > 2.6 and tier != "plain": set_off(); return
	if gazed > 0.0: return
	if was < 4.5 and waited >= 4.5: tell("Look behind thee.", "Hold the button, or the down arrow.")
	if tier != "plain" and waited > 7.0 and int(was / 2.2) != int(waited / 2.2): snd.play("knock", 0.5, -20.0 + minf(waited, 16.0)); jolt.call(0.12)   # something shifts its weight, behind you

func set_off() -> void:
	state = "run"; walked = 0.0; devil.visible = true
	if tier == "plain": snd.play("bell", 0.3, -8)
	tell({plain = "Walk home.", sensational = "Away, before he catcheth thee!", inflammatory = "Run, before he catcheth thee!"}[tier], "The mouse, or the arrow keys, takes you left and right. The door at the end of the lane is yours.", 5.0)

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

func tick(dt: float, mouse: Vector2, screen: Vector2, held: bool, kick: float) -> void:
	dt = minf(dt, 0.05); clock += dt   # on a slow machine the dream runs slow; nobody is caught by a stutter
	if state == "wait": behind = held or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S); look_first(dt)
	elif state == "run":
		var keys := (1.0 if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D) else 0.0) - (1.0 if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A) else 0.0)
		if keys != 0.0: steer = clampf(steer + keys * dt * 3.2, -1, 1)
		behind = held or Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S)
		go_on(dt)
	seat_eye(dt, kick); seat_devil(dt); stir(dt)

func moved_mouse(mouse: Vector2, screen: Vector2) -> void: steer = clampf((mouse.x / screen.x - 0.5) * 2.6, -1, 1)

func go_on(dt: float) -> void:
	hurt = maxf(0.0, hurt - dt)
	var want: float = pace.you * (0.32 if hurt > 0.0 else 1.0) * smoothstep(-0.6, 1.2, walked)
	speed = lerpf(speed, want, 1.0 - exp(-dt * (9.0 if hurt > 0.0 else 3.0)))
	var was := walked; walked += dt; s += speed * dt
	x = move_toward(x, steer * (WIDE - 0.55), dt * (3.9 if tier != "plain" else 1.8))
	var per: float = 2.9 if tier != "plain" else 1.9
	if int(was * per) != int(walked * per): snd.play("dab", 0.8 + rng.randf() * 0.25, -9)
	for t in things:
		if t.imp and t.s - s < 13.0 and t.out < 1.0:
			if t.out == 0.0: snd.play("cut", 0.35, 0)
			t.out = minf(1.0, t.out + dt * 1.7); place(t)
		if not t.hit and absf(t.s - s) < 0.7 and absf(x - t.x) < t.half + 0.22 and (not t.imp or t.out > 0.5): t.hit = true; stumble(t)
	if tier == "plain":
		if not moved and s > pace.long * 0.55: slip_round()
		beat_heart(dt, 1.0)
	else:
		devil_s += (pace.you + pace.gain) * dt * smoothstep(0.0, 2.0, walked)
		beat_heart(dt, 0.9 + 1.9 * clampf(1.0 - gap() / 30.0, 0, 1))
		if gap() < CAUGHT: caught(); return
	if s > pace.long + 0.6: home()

func beat_heart(dt: float, rate: float) -> void:
	beat += dt * rate
	if beat > 1.0: beat = 0.0; snd.play("thud", 0.55, -13); wait(0.17).connect(func(): if is_instance_valid(snd): snd.play("thud", 0.48, -17))

func stumble(t: Dictionary) -> void:
	stumbles += 1; hurt = 0.95 if tier != "plain" else 0.4
	snd.play("wood" if not t.imp else "crack", 0.6, 2); snd.play("thud", 1.1, 0); jolt.call(1.6)
	var tw := create_tween(); tw.tween_property(t.node, "position", t.node.position + frame(s).basis * Vector3(signf(t.x) * 1.0, 0, -1.4), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(t.node, "rotation:z", t.node.rotation.z - signf(t.x) * 0.5, 0.35)

## In the quiet dream he only stands at the end of the lane. You blink, and he stands behind you.
func slip_round() -> void:
	moved = true; snd.play("bell", 0.3, -4)
	dark.modulate.a = 1.0; devil_s = s - 26.0
	create_tween().tween_property(dark, "modulate:a", 0.0, 0.5).set_delay(0.25)

func seat_eye(dt: float, kick := 0.0) -> void:
	look = move_toward(look, 1.0 if behind else 0.0, dt * 4.5)
	var t := look * look * (3.0 - 2.0 * look)
	var f := frame(s); var on := frame(s + 5.0)
	var yaw := lerp_angle(f.basis.get_euler().y, on.basis.get_euler().y, 0.7)
	var back := (frame(s - 13.0).origin - f.origin) * Vector3(1, 0, 1)
	var yaw_back := atan2(-back.x, -back.z)
	var bob := walked * (2.9 if tier != "plain" else 1.9) * PI
	var c := plate.cam
	c.position = f * Vector3(x, 1.58 + absf(sin(bob)) * 0.055 * minf(speed / 3.0, 1.0), 0)
	var tilt := 0.11 * t if state != "caught" else 0.0
	c.basis = Basis(Vector3.UP, yaw + (PI + wrapf(yaw_back - yaw - PI, -PI, PI)) * t) * Basis(Vector3.RIGHT, 0.045 + tilt + (0.16 * t if gap() < 40.0 else 0.0) - deg_to_rad(kick) * 1.4) * Basis(Vector3.BACK, sin(bob) * 0.008 + (sin(clock * 16.0) * 0.05 * hurt))
	c.position.y -= kick * 0.03
	c.fov = 66.0
	sky.position = c.position
	plate.follow()
	for h in houses: h[0].visible = h[1] > s - 62.0 and h[1] < s + 95.0

func stir(dt: float) -> void:
	for w in watchers:
		if w.s - s < 17.0 and s - w.s < 4.0:
			if not w.seen: w.seen = true; snd.play("paper", 0.5, -4)
			w.out = minf(1.0, w.out + dt * 1.3)
		else: w.out = maxf(0.0, w.out - dt)
		w.node.visible = w.out > 0.0
		w.node.transform = frame(w.s) * Transform3D(Basis(Vector3.UP, 0.0).scaled(Vector3(-w.side, 1, 1)) * Basis(Vector3.BACK, 0.12 + sin(clock * 2.0 + w.s) * 0.04), Vector3(w.side * lerpf(WIDE + 1.6, WIDE - 1.25, w.out), 2.6, 0))
	for f in fliers:
		var far: float = fmod(f[1] + clock * 5.0 * f[3], 46.0)
		var fr := frame(s + 38.0 - far + 6.0)
		f[0].transform = fr * Transform3D(Basis(Vector3.BACK, sin(clock * 5.0 * f[3] + f[1]) * 0.25), Vector3(sin(clock * 0.7 * f[3] + f[1]) * 5.0, f[2] + sin(clock * 1.9 + f[1]) * 1.2, 0))

func caught() -> void:
	state = "caught"; behind = true; speed = 0.0
	snd.play("knock", 0.35, 6); snd.play("crack", 0.3, 2); jolt.call(2.2)
	var from := devil_s
	# he stoops, until there is nothing but his face
	var tw := create_tween().set_parallel()
	tw.tween_method(func(v: float): devil_s = lerpf(from, s - 15.0, v); stoop = v; body.position = Vector3(0, -8.0, 0) * v, 0.0, 1.0, 1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await wait(1.35)
	snd.play("home", 0.4, 6)
	await wait(0.55)
	finish(true, "He has you.")

func home() -> void:
	state = "home"; speed = 0.0
	create_tween().tween_property(self, "s", pace.long + 2.6, 0.35)
	await wait(0.3)
	snd.play("home", 0.7, 4); snd.play("thud", 0.8, 3); jolt.call(1.2)
	finish(false, "The door shuts." if tier != "plain" else "The door shuts, very quietly.")

func finish(was_caught: bool, said: String) -> void:
	told.visible = false; dark.modulate.a = 1.0; word.text = said; word.visible = true
	create_tween().tween_property(wind, "volume_db", -50.0, 1.2)
	await wait(2.2)
	over.emit(was_caught)
