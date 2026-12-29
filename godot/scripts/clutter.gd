class_name Clutter
extends RefCounted
## What lies about in the shop: a pipe, cups, tools put down, spoilt sheets, things on shelves, nails and beams.
## Nothing here is played with. Everything that stands still is joined into a few meshes, so it costs little to draw.

const SHEETS := ["ages-of-man", "goat-ride", "dog-fight", "comet"]   # finished work, laid out by tests/day.gd "strewn"
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
var s: Shop
var clay: ShaderMaterial; var pewter: ShaderMaterial; var cloth: ShaderMaterial; var book: ShaderMaterial; var glass: ShaderMaterial
var black: ShaderMaterial; var cord: ShaderMaterial; var white: ShaderMaterial; var crushed: ShaderMaterial; var wrap: ShaderMaterial; var box_w: ShaderMaterial
var rng := RandomNumberGenerator.new()
var prints := []

func _init(shop: Shop) -> void:
	s = shop; rng.seed = 1647
	clay = Wood.mat({tone = 0.7, lo = -0.03, side = 0.75, wob = 0.05}); white = Wood.mat({tone = 1.9, lo = -0.2, side = 0.55, wob = 0.05})
	pewter = Wood.mat({tone = 0.9, lo = -0.08, side = 0.85, wob = 0.04}); glass = Wood.mat({tone = 0.4, lo = 0.3, side = 0.8, wob = 0.04})
	cloth = Wood.mat({tone = 0.8, grain = 7, turn = 0.5, lo = 0.05, side = 0.6}); book = Wood.mat({square = true, tone = 0.5, lo = 0.3, wob = 0.1})
	crushed = Wood.mat({tone = 1.3, lo = -0.06, side = 0.8, turn = 0.6, wob = 0.1}); wrap = Wood.mat({square = true, tone = 0.95, lo = 0.02, side = 0.55, wob = 0.15}); box_w = Wood.mat({tone = 1.5, lo = -0.15, side = 0.7, wob = 0.1})
	black = Wood.mat({tone = 0.0}); cord = Wood.mat({tone = 1.1, lo = 0.0, side = 0.7, wob = 0.05})
	for n in SHEETS: prints.append(print_of(n))
	on_the_stone(); on_the_floor(); on_the_walls(); overhead(); here_and_there()

static func print_of(n: String) -> ShaderMaterial:
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.2, ang = 0.9, wob = 0.1, lo = -0.2, side = 0.0, turn = 0.6})
	var im: Image = (load("res://art/strewn/%s.png" % n) as Texture2D).get_image()
	if im.is_compressed(): im.decompress()
	im.generate_mipmaps()
	m.set_shader_parameter("art", ImageTexture.create_from_image(im))
	var one := Image.create(1, 1, false, Image.FORMAT_L8); one.fill(Color(0.52, 0.52, 0.52)); var t := ImageTexture.create_from_image(one)
	m.set_shader_parameter("ink_map", t); m.set_shader_parameter("press_map", t); m.set_shader_parameter("is_printed", 1.0)
	return m

# ---------- small things ----------

## A clay pipe of the time: a small belly of a bowl leaning forward, a flat heel, a long straight stem.
func pipe(k: Joiner, at: Vector3, turn: float, long := 27.0) -> void:
	var b := Basis(Y, turn)
	k.turn(white, [Vector2(0, 0), Vector2(0.62, 0), Vector2(0.62, 0.3), Vector2(0.85, 0.7), Vector2(1.35, 1.7), Vector2(1.42, 2.5), Vector2(1.12, 3.6), Vector2(1.02, 3.9), Vector2(0.72, 3.9), Vector2(0.72, 3.4)], at, b * Basis(Z, 0.42), 14)
	k.turn(black, [Vector2(0.72, 3.5), Vector2(0, 3.5)], at, b * Basis(Z, 0.42), 14)
	k.rod(white, [at + b * Vector3(0.4, 0.95, 0), at + b * Vector3(8, 0.75, 0), at + b * Vector3(long, 0.36, 0)], [0.55, 0.42, 0.3], 8)

func tankard(k: Joiner, at: Vector3, turn: float, big := 1.0) -> void:
	var b := Basis(Y, turn)
	k.turn(pewter, [Vector2(0, 0), Vector2(5.0, 0), Vector2(5.1, 0.7), Vector2(4.4, 1.3), Vector2(4.2, 6), Vector2(3.8, 11.4), Vector2(4.1, 12.0), Vector2(3.6, 12.0), Vector2(3.6, 9.6)].map(func(v): return v * big), at, b, 22)
	k.turn(black, [Vector2(3.6, 9.8) * big, Vector2(0, 9.8) * big], at, b, 22)
	k.rod(pewter, Joiner.crom([Vector3(3.8, 10.4, 0), Vector3(6.6, 10.6, 0), Vector3(7.4, 7.6, 0), Vector3(6.2, 4.0, 0), Vector3(4.1, 2.8, 0)], 4).map(func(v): return at + b * v * big), 0.5 * big, 7)

func bottle(k: Joiner, at: Vector3, m: Material, r: float, h: float) -> void:
	k.turn(m, [Vector2(0, 0), Vector2(r * 0.8, 0), Vector2(r, h * 0.12), Vector2(r, h * 0.36), Vector2(r * 0.82, h * 0.52), Vector2(r * 0.34, h * 0.68), Vector2(r * 0.28, h * 0.92), Vector2(r * 0.4, h * 0.94), Vector2(r * 0.4, h), Vector2(0, h)], at, Basis(), 18)

func volume(k: Joiner, at: Vector3, size: Vector3, turn: float) -> void:   # a book lying down: boards, and the leaves between
	var b := Basis(Y, turn)
	for q in [0.15, size.y - 0.15]: k.timber(book, Vector3(size.x, 0.3, size.z), at + Y * q, {r = 0.1, rot = b, n = 1, k = 1})
	k.timber(s.pale, Vector3(size.x - 0.8, size.y - 0.6, size.z - 0.9), at + b * Vector3(0.4, size.y / 2, 0), {r = 0.05, rot = b, n = 1, k = 1})
	k.timber(book, Vector3(0.4, size.y, size.z), at + b * Vector3(-size.x / 2, size.y / 2, 0), {r = 0.15, rot = b, n = 1, k = 1})

func ream(k: Joiner, at: Vector3, turn: float, h := 8.0) -> void:   # a ream in its wrapper, corded across
	var b := Basis(Y, turn)
	k.timber(wrap, Vector3(46, h, 35), at + Y * h / 2, {r = 0.9, rot = b, amp = 0.2, n = 3})
	k.timber(cord, Vector3(0.6, h + 0.5, 35.5), at + Y * h / 2, {r = 0.2, rot = b, n = 1, k = 1}); k.timber(cord, Vector3(46.5, h + 0.5, 0.6), at + Y * h / 2, {r = 0.2, rot = b, n = 1, k = 1})

func tool(k: Joiner, at: Vector3, turn: float, long: float, tip: float) -> void:   # a graver or gouge: a pear-shaped handle and a steel
	var r := Basis(Y, turn) * Joiner.facing(X)
	k.turn(box_w, [Vector2(0, 0), Vector2(1.0, 0.2), Vector2(1.35, 1.6), Vector2(1.0, 4.2), Vector2(0.65, 6.0), Vector2(0.7, 6.6), Vector2(0, 6.7)], at + Y * 1.2, r, 12)
	k.rod(s.iron, [at + Y * 1.2 + r * Vector3(0, 6.4, 0), at + Y * 0.5 + r * Vector3(0, long, 0)], [0.34, tip], 6)

## A sheet lying on something: h lifts its corners, or one side; it may carry print.
func sheet(at: Vector3, turn: float, m: Material, curl := 3.0, kind := 0, tilt := Vector3.ZERO) -> void:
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
	var o := Wood.add(s, st.commit(), m, at); o.rotation = tilt + Vector3(0, turn, 0)

func ball_of(k: Joiner, at: Vector3, r: float) -> void:   # paper crushed in the fist
	for i in 5:
		var e := Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU
		k.timber(crushed, Vector3(r * 1.7, r * 1.1, r * 1.3), at + Vector3(rng.randf_range(-0.3, 0.3), 0.8, rng.randf_range(-0.3, 0.3)) * r, {rot = Basis.from_euler(e), r = r * 0.3, amp = 0.3, n = 3, seed = i * 3.0})

func cloth_over(at: Vector3, wide: float, front: float, back: float, along_x: bool, m: Material) -> void:   # a cloth thrown over a rail
	var f := func(a: float, b: float) -> Vector3:
		var t := lerpf(-back, front, b); var side := 1.0 if t > 0 else -1.0; var d := absf(t)
		var x := (a - 0.5) * wide * (1.0 + 0.012 * d); var z := side * (1.8 + 0.9 * sin(a * 17.0) * minf(d / 9.0, 1.0)); var y := -maxf(d - 1.5, 0.0) - 1.6 * sin(a * 5.0) * d / 30.0
		return Vector3(x, y, z) if along_x else Vector3(z, y, x)
	s.surf(f, 26, 14, m, at.x, at.y, at.z, Vector2(wide, front + back))



# ---------- where it all is ----------

func on_the_stone() -> void:
	var k := Joiner.new(s.stone_g); var t := 80.0
	pipe(k, Vector3(-40, t, 23), -0.3)
	k.turn(black, [Vector2(1.3, 0.05), Vector2(0.9, 0.35), Vector2(0, 0.5)], Vector3(-37, t, 32), Basis(), 9)   # the dottle knocked out of it
	tankard(k, Vector3(43, t, -31), 0.9)
	tool(k, Vector3(-36, t, 2), 2.6, 12.5, 0.12); tool(k, Vector3(-33, t, 8), 2.9, 11.0, 0.3)
	# the shooting-stick, and a handful of spare quoins
	k.timber(s.oak, Vector3(19, 2.2, 2.6), Vector3(37, t + 1.1, -4), {rot = Basis(Y, 0.5), r = 0.4})
	for i in 7: k.timber(s.oak, Vector3(rng.randf_range(4, 7), 1.8, 2.0), Vector3(34 + rng.randf_range(-6, 7), t + 0.9, -18 + rng.randf_range(-5, 5)), {rot = Basis(Y, rng.randf() * TAU), r = 0.25, n = 1})
	# a bodkin, and a second composing-stick with a line begun
	k.turn(s.oak, [Vector2(0, 0), Vector2(1.2, 0.4), Vector2(1.4, 2.0), Vector2(0.8, 4.2), Vector2(0, 4.4)], Vector3(-41, t + 1.2, 12), Joiner.facing(Vector3(1, 0, 0.4)), 12); k.rod(s.iron, [Vector3(-37, t + 1.0, 13.6), Vector3(-30, t + 0.4, 16.4)], [0.25, 0.08], 6)
	var sb := Basis(Y, 1.45)
	var sa := Vector3(-46, t, 30)
	k.timber(s.iron, Vector3(16, 0.4, 5), sa + Y * 0.3, {rot = sb, r = 0.1, n = 1, k = 1}); k.timber(s.iron, Vector3(16, 2.2, 0.4), sa + sb * Vector3(0, 1.2, 2.4), {rot = sb, r = 0.1, n = 1, k = 1}); k.timber(s.iron, Vector3(0.6, 2.2, 5), sa + sb * Vector3(-7.8, 1.2, 0), {rot = sb, r = 0.1, n = 1, k = 1}); k.timber(s.iron, Vector3(1.4, 2.0, 4.4), sa + sb * Vector3(4.6, 1.2, 0), {rot = sb, r = 0.2, n = 1})
	for i in 9: k.timber(s.lead, Vector3(0.9, 2.3, 2.4), sa + sb * Vector3(-7.0 + i * 1.05, 1.5, 1.0), {rot = sb, r = 0.1, n = 1, k = 1})
	# a ball of page-cord with its end run out
	k.turn(cord, [Vector2(0, 0), Vector2(2.2, 0.3), Vector2(3.5, 2.0), Vector2(3.6, 3.6), Vector2(2.4, 5.6), Vector2(0, 6.2)], Vector3(-45, t, -12), Basis(Z, 0.3), 16, true)
	k.rod(cord, Joiner.crom([Vector3(-42, t + 0.3, -10), Vector3(-37, t + 0.2, -13), Vector3(-34, t + 0.2, -20), Vector3(-39, t + 0.2, -23), Vector3(-36, t + 0.2, -30)], 4), 0.18, 5)
	k.done()

func on_the_floor() -> void:
	# spoilt sheets, where they were let fall
	var lie := [[124, 66, 0.4, 0, 5.0, 0], [82, 120, 2.0, 1, 7.0, 1], [166, 96, 1.2, 2, 4.0, 2], [-122, 34, 2.6, 3, 5.0, 0], [16, 196, 0.2, 2, 6.0, 1], [186, 40, 3.9, 0, 5.0, 2], [-62, 214, 1.7, 1, 4.0, 0], [120, 24, 5.0, 3, 6.0, 1], [146, 128, 2.4, -1, 5.0, 0], [58, 150, 0.9, -1, 4.0, 2]]
	for i in lie.size():
		var l: Array = lie[i]; sheet(Vector3(l[0], 0.1 + i * 0.12, l[1]), l[2], prints[l[3]] if l[3] >= 0 else Wood.grained(s.pale, 7), l[4], l[5])
	var k := Joiner.new(s)
	for p in [[104, 92, 4.2], [172, 134, 3.6], [150, -40, 4.0], [-6, 178, 3.8]]: ball_of(k, Vector3(p[0], 0, p[1]), p[2])
	# paper by the left wall, in reams; the top one is open
	for i in 5: ream(k, Vector3(-203, i * 8.2, 66), PI / 2 + [0.02, -0.05, 0.04, -0.02, 0.09][i])
	for i in 3: ream(k, Vector3(-200, i * 8.2, 112), PI / 2 + [0.05, -0.06, 0.12][i])
	# under the case: more cases on their runners, and a basket for waste paper
	for i in 3:
		k.timber(s.oak, Vector3(80, 1.4, 40), Vector3(240, 14 + i * 14, -57), {r = 0.3}); k.timber(s.oak, Vector3(80, 6.5, 1.6), Vector3(240, 17.5 + i * 14, -37 + (i % 2) * 5), {r = 0.4}); k.timber(s.iron, Vector3(6, 0.9, 1.0), Vector3(240, 18 + i * 14, -35.4 + (i % 2) * 5), {r = 0.3, n = 1})
	basket(k, Vector3(166, 0, -6), 17, 27)
	for i in 6: ball_of(k, Vector3(166 + cos(i * 1.05) * 8, 22 + (i % 3) * 3, -6 + sin(i * 1.05) * 8), 4.6)
	# a leather bucket by the press, a trestle's worth of old blocks by the wall
	bucket(k, Vector3(74, 0, 34)); 
	for i in 9: k.timber(s.oak, Vector3(rng.randf_range(13, 24), 2.3, rng.randf_range(10, 17)), Vector3(94 + (i % 2) * 3, 1.2 + i * 2.4, -122 + (i % 3)), {rot = Basis(Y, rng.randf_range(-0.4, 0.4)), r = 0.2, n = 1})
	# a galley leaning on the case, furniture under the stone, a few letters nobody has picked up
	var ga := Basis(Y, -PI / 2) * Basis(X, -0.24)
	k.timber(s.oak, Vector3(22, 36, 1.2), Vector3(188, 17.6, -34), {rot = ga, r = 0.3})
	for q in [-1.0, 1.0]: k.timber(s.oak, Vector3(1.6, 36, 2.6), Vector3(188, 17.6, -34) + ga * Vector3(q * 10.4, 0, 1.4), {rot = ga, r = 0.3})
	k.timber(s.oak, Vector3(22, 1.6, 2.6), Vector3(188, 17.6, -34) + ga * Vector3(0, -17.4, 1.4), {rot = ga, r = 0.3})
	for i in 16: k.timber(s.oak, Vector3(2.2, 2.2, rng.randf_range(24, 58)), Vector3(222 + (i % 6) * 4.4 + rng.randf(), 1.2 + floori(i / 6.0) * 2.4, 118 + rng.randf_range(-6, 6)), {rot = Basis(Y, rng.randf_range(-0.12, 0.12)), r = 0.25, n = 1})
	for i in 12: k.timber(s.lead, Vector3(1.0, 1.0, 2.4), Vector3(rng.randf_range(196, 268), 0.5, rng.randf_range(-22, 6)), {rot = Basis(Y, rng.randf() * TAU), r = 0.12, n = 1, k = 1})
	# the oil pot at the foot of the press, and shoes under the coat
	bottle(k, Vector3(62, 0, 14), clay, 4.6, 11)
	for q in 2: shoe(k, Vector3(-206 + q * 3, 0, -66 + q * 13), -0.3 + q * 0.5)
	# iron chases leaning on the wall
	for i in 3: chase(k, Vector3(214 + i * 5, 0, -139 + i * 4.5), 50, 62, -0.16)
	# curls and chips under the stone, where blocks are cut
	for i in 26:
		var a := rng.randf() * TAU; var d := rng.randf_range(0, 26); var at := Vector3(196 + cos(a) * d, 0.3, 172 + sin(a) * d * 0.7); var b := Basis(Y, rng.randf() * TAU)
		k.strip(s.pale, Joiner.crom([at, at + b * Vector3(1.6, 0.5, 0.2), at + b * Vector3(2.8, 1.6, 0.4), at + b * Vector3(2.2, 2.6, 0.7), at + b * Vector3(1.2, 2.0, 0.9)], 2), b * Z, 0.8, 0.12, 0.05)
	k.done()

func shoe(k: Joiner, at: Vector3, turn: float) -> void:
	var b := Basis(Y, turn)
	k.timber(s.leather, Vector3(27, 1.4, 8.6), at + b * Vector3(0, 1.6, 0), {rot = b, r = 0.6}); k.timber(s.leather, Vector3(6, 2.6, 7), at + b * Vector3(-10, 1.2, 0), {rot = b, r = 0.5})
	k.timber(s.leather, Vector3(15, 4.6, 8.2), at + b * Vector3(5.4, 4.0, 0), {rot = b, r = 2.0}); k.timber(s.leather, Vector3(11.5, 8.0, 7.6), at + b * Vector3(-7.4, 5.8, 0), {rot = b, r = 1.8})
	k.timber(black, Vector3(8, 0.3, 4.6), at + b * Vector3(-7.4, 9.7, 0), {rot = b, r = 0.1, n = 1, k = 1})

func basket(k: Joiner, at: Vector3, r: float, h: float) -> void:
	k.turn(cord, [Vector2(0, 0), Vector2(r * 0.8, 0)] + range(1, 10).map(func(i): return Vector2(r * (0.8 + 0.2 * i / 9.0) + (0.35 if i % 2 else -0.35), h * i / 9.0)) + [Vector2(r + 1.1, h + 0.8), Vector2(r - 0.4, h + 1.4), Vector2(r - 1.5, h - 3), Vector2(r - 3, h * 0.4)], at, Basis(), 30, true)
	for i in 22: var t := TAU * i / 22; k.rod(cord, [at + Vector3(cos(t) * r * 0.82, 0.5, sin(t) * r * 0.82), at + Vector3(cos(t) * (r + 0.4), h, sin(t) * (r + 0.4))], 0.42, 5)

func bucket(k: Joiner, at: Vector3) -> void:
	k.turn(s.leather, [Vector2(0, 0), Vector2(9, 0), Vector2(9.6, 0.6), Vector2(11, 13), Vector2(12.2, 24), Vector2(12.6, 24.6), Vector2(11.6, 24.6), Vector2(10.6, 15)], at, Basis(), 26)
	k.turn(black, [Vector2(11.0, 19), Vector2(0, 19)], at, Basis(), 26)
	k.rod(cord, Joiner.crom([Vector3(-12, 23, 0), Vector3(-13.4, 23, 5), Vector3(-9, 23.6, 11), Vector3(0, 24.6, 14.4), Vector3(9, 23.6, 11), Vector3(13.4, 23, 5), Vector3(12, 23, 0)], 4).map(func(v): return at + v), 0.7, 7)

func chase(k: Joiner, at: Vector3, w: float, h: float, lean: float) -> void:
	var b := Basis(X, lean)
	for q in [-1.0, 1.0]:
		k.timber(s.iron, Vector3(2.2, h, 1.8), at + b * Vector3(q * w / 2, h / 2, 0), {rot = b, r = 0.3}); k.timber(s.iron, Vector3(w, 2.2, 1.8), at + b * Vector3(0, h / 2 + q * (h / 2 - 1.1), 0), {rot = b, r = 0.3})

func on_the_walls() -> void:
	var k := Joiner.new(s)
	# the back wall, under the rail: sheets nailed up; one more on the shaded wall
	var up := Vector3(PI / 2, 0, 0)
	for p in [[70, 88, 0, 0.03, 0], [109, 92, 3, -0.06, 1]]:
		sheet(Vector3(p[0], p[1], -147), 0.0, prints[p[2]], 4.0, p[4], up + Vector3(0, 0, p[3]))
		for q in [-1.0, 1.0]: k.nail(s.iron, Vector3(p[0] + q * 15, p[1] + 20.5, -146.4), Z, 0.6)
	# a shelf by the paper window: bottles, a jar with quills in it, books lying and leaning, a candle-box
	k.timber(s.oak, Vector3(106, 3, 21), Vector3(112, 160, -137), {r = 0.5, sag = 0.7})
	for x in [72, 152]: k.cutout(s.oak, [Vector2(0, 0), Vector2(16, 14), Vector2(16, 16), Vector2(0, 16)], 3, Vector3(x, 142.4, -147), Basis(-Z, Y, X), 0.4, 2)
	var y := 161.5
	bottle(k, Vector3(68, y, -138), glass, 6.2, 22); bottle(k, Vector3(81, y, -140), glass, 4.6, 17); bottle(k, Vector3(90, y, -134), clay, 5.4, 19)
	k.turn(clay, [Vector2(0, 0), Vector2(4, 0), Vector2(4.6, 4), Vector2(4.2, 9), Vector2(4.6, 10), Vector2(3.8, 10), Vector2(3.6, 6)], Vector3(102, y, -136), Basis(), 18)
	for i in 4:
		var a := Vector3(102, y + 5, -136); var d := Vector3([-6, 3, 7, -1][i], 20 + i, [2, -3, 3, 5][i])
		k.rod(white, [a, a + d], 0.28, 5); k.strip(white, [a + d * 0.45, a + d * 0.7, a + d * 1.05], Vector3(0.7, 0, 0.7), [2.4, 2.0, 2.6, 2.2][i], 0.12, 0.05)
	volume(k, Vector3(124, y, -137), Vector3(19, 5, 14), 0.1); volume(k, Vector3(125, y + 5, -137), Vector3(16, 3.6, 12), -0.2); volume(k, Vector3(123, y + 8.6, -137), Vector3(13, 2.6, 10), 0.35)
	k.timber(s.oak, Vector3(17, 9, 12), Vector3(150, y + 4.5, -138), {r = 0.4, n = 1}); k.timber(s.oak, Vector3(18, 1.4, 13), Vector3(150, y + 9.6, -138), {r = 0.4, n = 1, rot = Basis(Y, 0.03)})
	sheet(Vector3(-229.4, 176, 176), 0.0, prints[1], 4.0, 1, Vector3.ZERO)
	(s.get_child(-1) as Node3D).basis = Basis(Y, PI / 2) * Basis(X, PI / 2) * Basis(Y, 0.04)
	# shears on a nail
	k.nail(s.iron, Vector3(183, 170, -146.4), Z, 0.8)
	for q in [-1.0, 1.0]:
		k.rod(s.iron, Joiner.crom([Vector3(183, 170, -145), Vector3(183 + q * 2.8, 168, -145), Vector3(183 + q * 2.6, 163, -145), Vector3(183 + q * 0.6, 159.6, -145)], 4), 0.4, 6); k.cutout(s.iron, [Vector2(-0.8, 145), Vector2(0.8, 147), Vector2(1.1, 160), Vector2(-1.1, 160)], 0.4, Vector3(183 + q * 1.2, 0, -145 + q * 0.3), Basis(), 0.1, 1)
	# on the rail, forgotten: a cup, a stub of candle, an inkhorn
	tankard(k, Vector3(62, 128, -143), 0.4, 0.75); k.turn(white, [Vector2(3.4, 0), Vector2(2.2, 0.7), Vector2(1.6, 1.0), Vector2(1.5, 4.4), Vector2(0.3, 4.6), Vector2(0.2, 5.6), Vector2(0, 5.6)], Vector3(162, 128, -143), Basis(), 12)
	bottle(k, Vector3(152, 128, -143), s.leather, 2.6, 7)
	# the left wall: a shelf of paper, and a line of pegs with a coat and a strap
	k.timber(s.oak, Vector3(24, 3, 98), Vector3(-219, 150, 68), {r = 0.5, sag = 0.8})
	for z in [30, 106]: k.cutout(s.oak, [Vector2(0, 0), Vector2(16, 14), Vector2(16, 16), Vector2(0, 16)], 3, Vector3(-229, 132.4, z), Basis(), 0.4, 0)
	for i in 3: ream(k, Vector3(-216, 151.5 + i * 7, 50), PI / 2 + [0.0, 0.05, -0.06][i], 6.8)
	ream(k, Vector3(-216, 151.5, 92), PI / 2 + 0.06, 6.8); volume(k, Vector3(-217, 158.4, 92), Vector3(22, 6, 16), 1.2)
	for z in [-60, -30]: k.rod(s.oak, [Vector3(-230, 168, z), Vector3(-219, 170, z)], [1.4, 1.1], 8)
	k.rod(cord, Joiner.crom(range(0, 26).map(func(i): var t: float = i * TAU / 8.0; return Vector3(-221 + sin(i * 1.7) * 0.9, 158 + cos(t) * (11 + sin(i) * 0.8), -30 + sin(t) * (6 + cos(i * 2.0) * 0.6))), 3), 0.55, 6)
	k.done()
	hang_coat(Vector3(-220, 170, -60))

func hang_coat(at: Vector3) -> void:   # a coat on a peg, seen from the side of the room
	var f := func(a: float, b: float) -> Vector3:
		var w := lerpf(3.0, 26.0, pow(b, 0.42))
		return Vector3(3.0 + 9.0 * sin(a * PI) * (0.35 + 0.65 * b) + 2.2 * b * sin(a * 21.0), -b * 92.0 + 5.0 * absf(a - 0.5), (0.5 - a) * w * 2.0)
	s.surf(f, 44, 14, Wood.mat({tone = 0.45, grain = 7, turn = 0.4, lo = 0.22, side = 0.6}), at.x, at.y, at.z, Vector2(54, 92))

func overhead() -> void:
	var k := Joiner.new(s)
	# a horn lantern on a hook in the beam
	var at := Vector3(96, 188, -34)
	k.rod(s.iron, [at + Y * 24, at + Y * 40], 0.5, 6)
	k.turn(s.iron, [Vector2(0, 24.6), Vector2(1.2, 24), Vector2(2.6, 21), Vector2(7.6, 17), Vector2(7.6, 16), Vector2(6.6, 16)], at, Basis(), 16); k.turn(s.iron, [Vector2(0, 0), Vector2(7.4, 0), Vector2(7.4, 1.6), Vector2(6.4, 1.8)], at, Basis(), 16)
	k.turn(Wood.mat({tone = 1.4, lo = -0.05, side = 0.5}), [Vector2(6.4, 1.6), Vector2(6.4, 16)], at, Basis(), 16)
	for i in 6: var t := TAU * i / 6; k.rod(s.iron, [at + Vector3(cos(t) * 6.8, 1, sin(t) * 6.8), at + Vector3(cos(t) * 6.8, 16.4, sin(t) * 6.8)], 0.45, 6)
	k.rod(s.iron, Joiner.crom(range(0, 9).map(func(i): return at + Vector3(sin(i * PI / 4) * 2.2, 26.4 - cos(i * PI / 4) * 2.2, 0)), 3), 0.35, 6)
	# the peel for hanging sheets, laid up across two hooks under the beams
	k.rod(s.oak, [Vector3(116, 224, 40), Vector3(262, 223, 74)], 1.3, 8); k.timber(s.oak, Vector3(3, 2, 46), Vector3(116, 224, 40), {r = 0.5, rot = Basis(Y, -0.23)})
	for q in [0.18, 0.86]: var p := Vector3(116, 224, 40).lerp(Vector3(262, 223, 74), q); k.rod(s.iron, Joiner.crom([p + Vector3(2, 6, 0), p + Vector3(2.4, 0, 0), p + Vector3(0, -2.2, 0), p + Vector3(-2.2, 0, 0)], 3), 0.45, 6)
	k.done()

func here_and_there() -> void:
	var k := Joiner.new(s)
	# the stool: somebody's cup, half a loaf and a knife
	tankard(k, Vector3(84, 48, 172), 2.2, 0.9)
	k.turn(Wood.mat({tone = 0.9, lo = -0.02, side = 0.7, wob = 0.3}), [Vector2(0, 0), Vector2(5.6, 0), Vector2(7.0, 1.6), Vector2(6.8, 4.0), Vector2(4.8, 6.2), Vector2(0, 7.2)], Vector3(98, 48, 181), Basis(), 18, true)
	k.timber(s.oak, Vector3(9, 1.4, 1.8), Vector3(97, 48.7, 168), {rot = Basis(Y, 0.5), r = 0.4, n = 1}); k.timber(s.iron, Vector3(11, 0.25, 1.7), Vector3(88.6, 48.3, 172.6), {rot = Basis(Y, 0.5), r = 0.08, n = 1, k = 1})
	# a jug on the cask of varnish, and a ladle beside it
	k.turn(clay, [Vector2(0, 0), Vector2(6, 0), Vector2(8.6, 5), Vector2(9, 11), Vector2(6, 18), Vector2(4.6, 21), Vector2(5.4, 24), Vector2(4.6, 24), Vector2(4, 21)], Vector3(-154, 63, -92), Basis(), 22)
	k.rod(clay, Joiner.crom([Vector3(4.6, 22, 0), Vector3(9.5, 22, 0), Vector3(11.5, 16, 0), Vector3(8.6, 10, 0)], 4).map(func(v): return Vector3(-154, 63, -92) + Basis(Y, -0.8) * v), 0.9, 7)
	# in the trough: a sponge, and a cloth over its side
	k.timber(Wood.mat({tone = 1.0, lo = 0.1, wob = 0.8, side = 0.5}), Vector3(12, 6, 9), Vector3(124, 68, 246), {rot = Basis(Y, 0.6), r = 2.6, amp = 0.6, n = 4})
	k.done()
	cloth_over(Vector3(110, 80.6, 205), 26, 15, 9, true, cloth)
	cloth_over(Vector3(-14, 108.6, -50), 22, 24, 12, true, cloth)   # an inky rag over the rail behind the press
