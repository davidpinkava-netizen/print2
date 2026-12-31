class_name Clutter
extends RefCounted
## What lies about in the shop: a pipe, cups, tools put down, things on shelves, nails and beams.
## Nothing here is played with. The printed sheets are not here: traces.gd lays them out as the work is done. Everything that stands still is joined into a few meshes, so it costs little to draw.

const SHEETS := ["ages-of-man", "goat-ride", "dog-fight", "comet"]   # finished work, laid out by tests/day.gd "strewn"
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
var s: Shop
var clay: ShaderMaterial; var pewter: ShaderMaterial; var cloth: ShaderMaterial; var book: ShaderMaterial; var glass: ShaderMaterial
var black: ShaderMaterial; var cord: ShaderMaterial; var white: ShaderMaterial; static var crushed: ShaderMaterial; var wrap: ShaderMaterial; var box_w: ShaderMaterial
var iron := Cases.wrought_iron(); var type_m := Wood.mat({tone = 0.8, ang = 0.6, lo = 0.02, side = 0.75, wob = 0.05, stuff = 24.0})
var horn := Wood.mat({tone = 1.4, lo = -0.05, side = 0.5})
var rng := RandomNumberGenerator.new()

func _init(shop: Shop) -> void:
	s = shop; rng.seed = 1647
	clay = Wood.mat({tone = 0.7, lo = -0.03, side = 0.75, wob = 0.05}); white = Wood.mat({tone = 1.9, lo = -0.2, side = 0.55, wob = 0.05})
	pewter = Wood.mat({tone = 0.9, lo = -0.06, side = 0.85, wob = 0.04, stuff = 20.0}); glass = Wood.mat({tone = 0.4, lo = 0.3, side = 0.8, wob = 0.04})
	cloth = Wood.mat({tone = 0.8, grain = 7, turn = 0.5, lo = 0.05, side = 0.6}); book = Wood.mat({square = true, tone = 0.5, lo = 0.3, wob = 0.1})
	crushed = Wood.mat({tone = 1.3, lo = -0.06, side = 0.8, turn = 0.6, wob = 0.1}); wrap = Wood.mat({square = true, tone = 0.95, lo = 0.02, side = 0.55, wob = 0.15, stuff = 32.0}); box_w = Wood.mat({tone = 1.5, lo = -0.15, side = 0.7, wob = 0.1})
	black = Wood.mat({tone = 0.0}); cord = Wood.mat({tone = 1.1, lo = 0.0, side = 0.7, wob = 0.05})
	on_the_floor(); on_the_walls(); overhead(); here_and_there()

static func print_of(n: String) -> ShaderMaterial:
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.2, ang = 0.9, wob = 0.1, lo = -0.2, side = 0.0, turn = 0.6})
	var im: Image = (load("res://art/strewn/%s.png" % n) as Texture2D).get_image()
	if im.is_compressed(): im.decompress()
	im.generate_mipmaps()
	m.set_shader_parameter("art", ImageTexture.create_from_image(im))
	var one := Image.create(1, 1, false, Image.FORMAT_L8); one.fill(Color(0.52, 0.52, 0.52)); var t := ImageTexture.create_from_image(one)
	m.set_shader_parameter("ink_map", t); m.set_shader_parameter("press_map", t); m.set_shader_parameter("is_printed", 1.0); m.set_shader_parameter("lot", fposmod(hash(n) * 0.0618034, 1.0))
	return m

# ---------- small things ----------

## A clay pipe of the time: a small belly of a bowl leaning forward, a flat heel, a long straight stem.
func pipe(k: Joiner, at: Vector3, turn: float, long := 27.0) -> void:
	var b := Basis(Y, turn)
	k.turn(white, [Vector2(0, 0), Vector2(0.62, 0), Vector2(0.62, 0.3), Vector2(0.85, 0.7), Vector2(1.35, 1.7), Vector2(1.42, 2.5), Vector2(1.12, 3.6), Vector2(1.02, 3.9), Vector2(0.72, 3.9), Vector2(0.72, 3.4)], at, b * Basis(Z, 0.42), 14)
	k.turn(black, [Vector2(0.72, 3.5), Vector2(0, 3.5)], at, b * Basis(Z, 0.42), 14)
	k.rod(white, [at + b * Vector3(0.4, 0.95, 0), at + b * Vector3(8, 0.75, 0), at + b * Vector3(long, 0.36, 0)], [0.55, 0.42, 0.3], 8)

func bottle(k: Joiner, at: Vector3, m: Material, r: float, h: float) -> void:
	k.turn(m, [Vector2(0, 0), Vector2(r * 0.8, 0), Vector2(r, h * 0.12), Vector2(r, h * 0.36), Vector2(r * 0.82, h * 0.52), Vector2(r * 0.34, h * 0.68), Vector2(r * 0.28, h * 0.92), Vector2(r * 0.4, h * 0.94), Vector2(r * 0.4, h), Vector2(0, h)], at, Basis(), 18)

func ream(k: Joiner, at: Vector3, turn: float, h := 8.0) -> void:   # a ream in its wrapper, corded across
	var b := Basis(Y, turn)
	k.timber(wrap, Vector3(46, h, 35), at + Y * h / 2, {r = 0.9, rot = b, amp = 0.2, n = 3})
	k.timber(cord, Vector3(0.6, h + 0.5, 35.5), at + Y * h / 2, {r = 0.2, rot = b, n = 1, k = 1}); k.timber(cord, Vector3(46.5, h + 0.5, 0.6), at + Y * h / 2, {r = 0.2, rot = b, n = 1, k = 1})
	for q in [-1.0, 1.0]: k.cutout(wrap, [Vector2(-16.6, 0.4), Vector2(16.6, 0.4), Vector2(1.5, h * 0.72), Vector2(-1.5, h * 0.72)], 0.5, at + b * X * q * 23.0, b * Basis(-Z, Y, X), 0.12, 0)   # its ends folded in to a point
	k.rod(cord, Joiner.crom([Vector3(0, 0.4, 0), Vector3(2.6, 1.2, 1.6), Vector3(3.6, 0.5, 3.4), Vector3(1.4, 0.4, 2.2), Vector3(0, 0.6, 0), Vector3(-2.4, 1.1, 2.0), Vector3(-3.8, 0.4, 2.4), Vector3(-1.4, 0.3, 0.8), Vector3(0, 0.4, 0), Vector3(-1.6, 0.2, -4.6)].map(func(v): return at + Y * h + b * v), 2), 0.24, 4)   # the knot

func tool(k: Joiner, at: Vector3, turn: float, long: float, tip: float) -> void:   # a graver or gouge: a pear-shaped handle and a steel
	var r := Basis(Y, turn) * Joiner.facing(X)
	k.turn(box_w, [Vector2(0, 0), Vector2(1.0, 0.2), Vector2(1.35, 1.6), Vector2(1.0, 4.2), Vector2(0.65, 6.0), Vector2(0.7, 6.6), Vector2(0, 6.7)], at + Y * 1.2, r, 12)
	k.rod(s.iron, [at + Y * 1.2 + r * Vector3(0, 6.4, 0), at + Y * 0.5 + r * Vector3(0, long, 0)], [0.34, tip], 6)

## A sheet lying on something: h lifts its corners, or one side; it may carry print.
static func sheet(on: Node3D, at: Vector3, turn: float, m: Material, curl := 3.0, kind := 0, tilt := Vector3.ZERO) -> MeshInstance3D:
	var f := func(a: float, b: float) -> Vector3:
		var u := a * 2.0 - 1.0; var v := b * 2.0 - 1.0
		var h := [pow(maxf(u * v, 0.0), 1.6), pow(maxf(u, 0.0), 2.4) + 0.3 * pow(maxf(-v, 0.0), 3.0), 0.5 + 0.5 * sin(b * 5.4 + a) * (0.5 + 0.5 * a)][kind] as float
		return Vector3(u * 17.0, h * curl + 0.25, v * 22.5)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		for j in 12:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var a: float = float(i + q[0]) / 10; var b: float = float(j + q[1]) / 12; var p: Vector3 = f.call(a, b)
				st.set_normal((f.call(a, b + 0.01) - p).cross(f.call(a + 0.01, b) - p).normalized()); st.set_uv(Vector2(a, b)); st.add_vertex(p * Wood.CM)
	var o := Wood.add(on, st.commit(), m, at); o.rotation = tilt + Vector3(0, turn, 0); return o

static func ball_of(k: Joiner, at: Vector3, r: float, rng_: RandomNumberGenerator) -> void:   # paper crushed in the fist
	for i in 5:
		var e := Vector3(rng_.randf(), rng_.randf(), rng_.randf()) * TAU
		k.timber(crushed, Vector3(r * 1.7, r * 1.1, r * 1.3), at + Vector3(rng_.randf_range(-0.3, 0.3), 0.8, rng_.randf_range(-0.3, 0.3)) * r, {rot = Basis.from_euler(e), r = r * 0.3, amp = 0.3, n = 3, seed = i * 3.0})

func cloth_over(at: Vector3, wide: float, front: float, back: float, along_x: bool, m: Material) -> void:   # a cloth thrown over a rail
	var f := func(a: float, b: float) -> Vector3:
		var t := lerpf(-back, front, b); var side := 1.0 if t > 0 else -1.0; var d := absf(t)
		var x := (a - 0.5) * wide * (1.0 + 0.012 * d); var z := side * (1.8 + 0.9 * sin(a * 17.0) * minf(d / 9.0, 1.0)); var y := -maxf(d - 1.5, 0.0) - 1.6 * sin(a * 5.0) * d / 30.0
		return Vector3(x, y, z) if along_x else Vector3(z, y, x)
	s.surf(f, 26, 14, m, at.x, at.y, at.z, Vector2(wide, front + back))



# ---------- where it all is ----------

func on_the_floor() -> void:
	var k := Joiner.new(s)
	# paper by the left wall, in reams; the top one is open
	for i in 5: ream(k, Vector3(-203, i * 8.2, 168), PI / 2 + [0.02, -0.05, 0.04, -0.02, 0.09][i])
	for i in 3: ream(k, Vector3(-164, i * 8.2, 172), PI / 2 + [0.05, -0.06, 0.12][i])
	# a basket for waste paper
	basket(k, Vector3(166, 0, -6), 17, 27)
	# a leather bucket by the press (the old blocks by the wall are stone.gd's)
	bucket(k, Vector3(74, 0, 34)); 
	# a galley leaning on the case, a few letters nobody has picked up
	var ga := Basis(Y, -PI / 2) * Basis(X, -0.24)
	k.timber(s.oak, Vector3(22, 36, 1.2), Vector3(188, 17.6, -34), {rot = ga, r = 0.3})
	for q in [-1.0, 1.0]: k.timber(s.oak, Vector3(1.6, 36, 2.6), Vector3(188, 17.6, -34) + ga * Vector3(q * 10.4, 0, 1.4), {rot = ga, r = 0.3})
	k.timber(s.oak, Vector3(18, 34, 0.7), Vector3(188, 20.6, -34) + ga * Vector3(0, 2.0, 1.1), {rot = ga, r = 0.2}); k.timber(s.oak, Vector3(4.6, 9, 0.8), Vector3(188, 20.6, -34) + ga * Vector3(0, 22.0, 1.1), {rot = ga, r = 0.3, n = 1})   # its slice, by which a great page is slid off
	k.timber(s.oak, Vector3(22, 1.6, 2.6), Vector3(188, 17.6, -34) + ga * Vector3(0, -17.4, 1.4), {rot = ga, r = 0.3})
	for i in 12: k.timber(type_m, Vector3(0.9, 0.9, 2.3), Vector3(rng.randf_range(196, 268), 0.5, rng.randf_range(-14, 6)), {rot = Basis(Y, rng.randf() * TAU), r = 0.12, n = 1, k = 1})
	# the oil pot at the foot of the press
	bottle(k, Vector3(62, 0, 14), clay, 4.6, 11)
	# iron chases leaning on the wall
	for i in 3: chase(k, Vector3([222, 230, 250][i], 0, -134 + i * 5.0), [58, 52, 44][i], [66, 58, 48][i], -0.16 - i * 0.02, i != 1)
	# curls and chips under the stone, where blocks are cut
	for i in 26:
		var a := rng.randf() * TAU; var d := rng.randf_range(0, 26); var at := Vector3(196 + cos(a) * d, 0.3, 172 + sin(a) * d * 0.7); var b := Basis(Y, rng.randf() * TAU)
		k.strip(s.pale, Joiner.crom([at, at + b * Vector3(1.6, 0.5, 0.2), at + b * Vector3(2.8, 1.6, 0.4), at + b * Vector3(2.2, 2.6, 0.7), at + b * Vector3(1.2, 2.0, 0.9)], 2), b * Z, 0.8, 0.12, 0.05)
	k.done()

func basket(k: Joiner, at: Vector3, r: float, h: float) -> void:
	k.turn(cord, [Vector2(0, 0), Vector2(r * 0.8, 0)] + range(1, 10).map(func(i): return Vector2(r * (0.8 + 0.2 * i / 9.0) + (0.35 if i % 2 else -0.35), h * i / 9.0)) + [Vector2(r + 1.1, h + 0.8), Vector2(r - 0.4, h + 1.4), Vector2(r - 1.5, h - 3), Vector2(r - 3, h * 0.4)], at, Basis(), 30, true)
	for i in 22: var t := TAU * i / 22; k.rod(cord, [at + Vector3(cos(t) * r * 0.82, 0.5, sin(t) * r * 0.82), at + Vector3(cos(t) * (r + 0.4), h, sin(t) * (r + 0.4))], 0.42, 5)

func bucket(k: Joiner, at: Vector3) -> void:
	k.turn(s.leather, [Vector2(0, 0), Vector2(9, 0), Vector2(9.6, 0.6), Vector2(11, 13), Vector2(12.2, 24), Vector2(12.6, 24.6), Vector2(11.6, 24.6), Vector2(10.6, 15)], at, Basis(), 26)
	k.turn(Troughs.water_of(0.0), [Vector2(11.0, 19), Vector2(0, 19)], at, Basis(), 26)
	k.turn(s.leather, [Vector2(12.0, 23.0), Vector2(13.0, 23.4), Vector2(13.1, 24.8), Vector2(12.0, 25.2), Vector2(11.4, 24.6)], at, Basis(), 26, true)   # the rim, rolled over a cord
	k.strip(s.leather, [at + Vector3(6.5, 1, 6.5), at + Vector3(8.8, 23, 8.8)], Vector3(1, 0, -1).normalized(), 2.4, 0.5, 0.2)   # the seam and its stitches
	for i in 9: for q in [-0.7, 0.7]: k.nail(cord, at + Vector3(6.5, 1, 6.5).lerp(Vector3(8.8, 23, 8.8), (i + 0.7) / 9.6) + Vector3(q, 0, -q) * 0.7 + Vector3(0.25, 0, 0.25), Vector3(1, 0, 1), 0.28)
	for q in [-1.0, 1.0]: k.rod(s.iron, Joiner.crom(range(0, 9).map(func(i): return at + Vector3(q * 12.6, 22.6 + cos(i * PI / 4) * 1.6, sin(i * PI / 4) * 1.6)), 2), 0.35, 6)
	k.rod(cord, Joiner.crom([Vector3(-12, 23, 0), Vector3(-13.4, 23, 5), Vector3(-9, 23.6, 11), Vector3(0, 24.6, 14.4), Vector3(9, 23.6, 11), Vector3(13.4, 23, 5), Vector3(12, 23, 0)], 4).map(func(v): return at + v), 0.7, 7)

func chase(k: Joiner, at: Vector3, w: float, h: float, lean: float, cross := false) -> void:   # a frame of flat bar, welded at the corners, some with a cross-bar let in
	var b := Basis(X, lean); var bar := 3.4; var th := 2.0
	for q in [-1.0, 1.0]:
		k.timber(iron, Vector3(bar, h, th), at + b * Vector3(q * (w - bar) / 2, h / 2, 0), {rot = b, r = 0.35, amp = 0.08}); k.timber(iron, Vector3(w - bar * 1.6, bar, th), at + b * Vector3(0, h / 2 + q * (h - bar) / 2, 0), {rot = b, r = 0.35, amp = 0.08})
	if cross: k.timber(iron, Vector3(w - bar * 1.4, 2.4, th * 0.8), at + b * Vector3(0, h * 0.5, 0), {rot = b, r = 0.3, along = 0})

func on_the_walls() -> void:
	var k := Joiner.new(s)
	# shears on a nail
	k.nail(s.iron, Vector3(183, 170, -146.4), Z, 0.8)
	for q in [-1.0, 1.0]:
		k.rod(s.iron, Joiner.crom([Vector3(183, 170, -145), Vector3(183 + q * 2.8, 168, -145), Vector3(183 + q * 2.6, 163, -145), Vector3(183 + q * 0.6, 159.6, -145)], 4), 0.4, 6); k.cutout(s.iron, [Vector2(-0.8, 145), Vector2(0.8, 147), Vector2(1.1, 160), Vector2(-1.1, 160)], 0.4, Vector3(183 + q * 1.2, 0, -145 + q * 0.3), Basis(), 0.1, 1)
	for i in 3: ream(k, Vector3(-164, 151.5 + i * 7, -134), [0.0, 0.05, -0.06][i], 6.8)
	ream(k, Vector3(-118, 151.5, -134), 0.06, 6.8)
	k.rod(cord, Joiner.crom(range(0, 26).map(func(i): var t: float = i * TAU / 8.0; return Vector3(-219 + sin(i * 1.7) * 0.9, 158 + cos(t) * (11 + sin(i) * 0.8), -134 + sin(t) * (6 + cos(i * 2.0) * 0.6))), 3), 0.55, 6)
	k.done()

func horn_lantern(k: Joiner, at: Vector3, b := 1.0, hung := true) -> void:
	var sized := func(p: Array) -> Array: return p.map(func(v): return v * b)
	if hung: k.rod(s.iron, [at + Y * 24, at + Y * 40], 0.5, 6)
	k.turn(s.iron, sized.call([Vector2(0, 24.6), Vector2(1.2, 24), Vector2(2.6, 21), Vector2(7.6, 17), Vector2(7.6, 16), Vector2(6.6, 16)]), at, Basis(), 20); k.turn(s.iron, sized.call([Vector2(0, 0), Vector2(7.4, 0), Vector2(7.4, 1.6), Vector2(6.4, 1.8)]), at, Basis(), 20)
	k.turn(horn, sized.call([Vector2(6.4, 1.6), Vector2(6.4, 16)]), at, Basis(), 20)
	for i in 6: var t := TAU * i / 6; k.rod(s.iron, [at + Vector3(cos(t) * 6.8, 1, sin(t) * 6.8) * b, at + Vector3(cos(t) * 6.8, 16.4, sin(t) * 6.8) * b], 0.45, 6)
	if hung: k.rod(s.iron, Joiner.crom(range(0, 9).map(func(i): return at + Vector3(sin(i * PI / 4) * 2.2, 26.4 - cos(i * PI / 4) * 2.2, 0)), 3), 0.35, 6)
	else: k.rod(s.iron, Joiner.crom(range(0, 7).map(func(i): return at + Vector3(cos(i * PI / 6) * 5.4, 16.4 + sin(i * PI / 6) * 9.0, 0.8) * b), 2), 0.35, 6)   # its handle, let down to one side

func overhead() -> void:
	var k := Joiner.new(s)
	horn_lantern(k, Vector3(96, 188, -34), 1.0); horn_lantern(k, Vector3(-16, 218.4, 2), 0.86, false)   # one on a hook in the beam, one stood on the cap of the press
	# the peel for hanging sheets, laid up across two hooks under the beams
	k.rod(s.oak, [Vector3(116, 224, 40), Vector3(262, 223, 74)], 1.3, 8); k.timber(s.oak, Vector3(3, 2, 46), Vector3(116, 224, 40), {r = 0.5, rot = Basis(Y, -0.23)})
	for q in [0.18, 0.86]: var p := Vector3(116, 224, 40).lerp(Vector3(262, 223, 74), q); k.rod(s.iron, Joiner.crom([p + Vector3(2, 6, 0), p + Vector3(2.4, 0, 0), p + Vector3(0, -2.2, 0), p + Vector3(-2.2, 0, 0)], 3), 0.45, 6)
	k.done()

func here_and_there() -> void:
	cloth_over(Vector3(-14, 108.6, -50), 22, 24, 12, true, cloth)   # an inky rag over the rail behind the press
