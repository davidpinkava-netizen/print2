class_name Household
extends RefCounted
## What the people of the shop eat, drink, wear and keep: stool and supper, casks, clothes on pegs, shoes, broom, and the shelves. Sizes in centimetres.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
var s: Shop
var pewter: ShaderMaterial; var clay: ShaderMaterial; var glass: ShaderMaterial; var iron: ShaderMaterial; var black: ShaderMaterial; var cord: ShaderMaterial; var linen: ShaderMaterial
var wool: ShaderMaterial; var felt: ShaderMaterial; var calf: ShaderMaterial; var vellum: ShaderMaterial; var crust: ShaderMaterial; var crumb: ShaderMaterial; var wax: ShaderMaterial; var birch: ShaderMaterial
var rng := RandomNumberGenerator.new()

func _init(shop: Shop) -> void:
	s = shop; rng.seed = 47
	pewter = Wood.mat({tone = 0.9, lo = -0.06, side = 0.85, wob = 0.04, stuff = 20.0}); clay = Wood.mat({tone = 0.7, lo = -0.03, side = 0.75, wob = 0.05}); glass = Wood.mat({tone = 0.5, lo = 0.12, side = 0.85, wob = 0.04, stuff = 23.0})
	iron = Cases.wrought_iron(); black = Wood.mat({tone = 0.0}); cord = Wood.mat({tone = 1.1, lo = 0.0, side = 0.7, wob = 0.05})
	linen = Wood.mat({tone = 1.5, grain = 7, turn = 0.5, lo = 0.0, side = 0.65}); wool = Wood.mat({tone = 0.5, grain = 7, turn = 0.45, lo = 0.16, side = 0.65}); felt = Wood.mat({tone = 0.5, lo = 0.14, side = 0.7, turn = 0.5, wob = 0.05, stuff = 23.0})
	calf = Wood.mat({tone = 0.62, lo = 0.04, side = 0.8, turn = 0.6, wob = 0.05}); vellum = Wood.mat({tone = 1.4, lo = 0.02, side = 0.6, wob = 0.1})
	crust = Wood.mat({tone = 0.9, lo = 0.0, side = 0.75, wob = 0.3, smoke = 0.4}); crumb = Wood.mat({tone = 1.5, lo = 0.02, side = 0.4, wob = 0.6, smoke = 0.4, stuff = 21.0}); wax = Wood.mat({tone = 1.9, lo = -0.2, side = 0.55, wob = 0.05}); birch = Wood.mat({tone = 0.8, lo = 0.05, side = 0.7, wob = 0.1})
	supper(); casks(); pegs(); left_wall(); front_shelf(); back_shelf(); broom()

# ---------- helpers ----------

## A skin over rows of points; soft everywhere. round: each row closes on itself.
static func skin(k: Joiner, m: Material, rows: Array, round_ := false) -> void:
	var st := k.put(m, 7); var n: int = rows[0].size(); var r := rows.size(); var pts := []; var down := []
	for i in r: down.append(0.0 if i == 0 else down[i - 1] + (rows[i][n / 2] as Vector3).distance_to(rows[i - 1][n / 2]))
	var girth := 0.0
	for j in n: girth = maxf(girth, (rows[r / 2][j] as Vector3).distance_to(rows[r / 2][(j + 1) % n]) * n)
	for i in r:
		var row := []
		for j in (n + 1 if round_ else n):
			var a: int = posmod(j - 1, n) if round_ else maxi(j - 1, 0); var b: int = (j + 1) % n if round_ else mini(j + 1, n - 1)
			var across: Vector3 = rows[i][b] - rows[i][a]; var along: Vector3 = rows[mini(i + 1, r - 1)][j % n] - rows[maxi(i - 1, 0)][j % n]
			row.append([rows[i][j % n], across.cross(along).normalized(), Vector2(down[i], girth * j / n)])
		pts.append(row)
	for i in r - 1:
		for j in pts[0].size() - 1: Joiner.quad(st, pts[i][j], pts[i + 1][j], pts[i + 1][j + 1], pts[i][j + 1])

## A soft tube through the points, each ring an ellipse (half width, half height) with folds of depth `fold`.
static func sleeve(k: Joiner, m: Material, pts: Array, sizes: Array, fold := 0.0, side := X) -> void:
	var rows := []; var n := 18
	for i in pts.size():
		var d: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized(); var u := (side - d * side.dot(d)).normalized(); var w := d.cross(u); var row := []
		for j in n: var t := TAU * j / n; var f := 1.0 + fold * sin(t * 3.0 + i * 1.3) + fold * 0.7 * sin(t * 5.0 - i * 2.1); row.append(pts[i] + (u * cos(t) * sizes[i].x + w * sin(t) * sizes[i].y) * f)
		rows.append(row)
	skin(k, m, rows, true)

func pot(k: Joiner, m: Material, prof: Array, at: Vector3, turn := 0.0, handle := []) -> void:
	k.turn(m, prof.map(func(v): return Vector2(v[0], v[1])), at, Basis(Y, turn), 24)
	if handle.size(): k.rod(m, Joiner.crom(handle.map(func(v): return at + Basis(Y, turn) * Vector3(v[0], v[1], 0)), 4), 0.75, 8)

## A pewter pot with a hinged lid and its thumb-piece.
static func tankard(k: Joiner, m: Material, dark: Material, at: Vector3, turn: float, big := 1.0, open := false) -> void:
	var b := Basis(Y, turn); var v := func(p: Array) -> Array: return p.map(func(q): return Vector2(q[0], q[1]) * big)
	k.turn(m, v.call([[0, 0], [5.0, 0], [5.3, 0.5], [5.2, 1.0], [4.5, 1.5], [4.4, 5.0], [4.7, 5.3], [4.7, 5.9], [4.35, 6.2], [4.0, 11.2], [4.35, 11.6], [4.3, 12.2], [3.7, 12.2], [3.7, 9.6]]), at, b, 26)
	var rise := Basis() if not open else Basis(Z, -1.9); var hinge := Vector3(4.3, 12.3, 0) * big
	if open: k.turn(dark, v.call([[3.8, 9.8], [0, 9.8]]), at, b, 22)
	var lid := b * rise; k.turn(m, v.call([[4.4, 0], [4.5, 0.5], [3.6, 1.1], [3.2, 1.7], [1.2, 2.2], [0.5, 2.3], [0.8, 2.9], [0.4, 3.5], [0, 3.6]]), at + b * (hinge + rise * (Vector3(-4.3, 0, 0) * big)), lid, 22)
	k.rod(m, Joiner.crom([Vector3(3.9, 11.4, 0), Vector3(6.8, 11.8, 0), Vector3(8.2, 8.6, 0), Vector3(6.8, 4.4, 0), Vector3(4.6, 2.8, 0), Vector3(5.2, 1.9, 0)], 4).map(func(q): return at + b * q * big), 0.55 * big, 8)
	k.rod(m, [at + b * hinge, at + b * (hinge + Vector3(1.4, 1.6, 0) * big)], [0.5 * big, 0.8 * big], 7)

## A book. up: standing on its tail; else lying. Its spine looks along +z of `b`. size: thickness, height, depth.
func book(k: Joiner, at: Vector3, b: Basis, size: Vector3, skin_: Material, clasps := false) -> void:
	var t := size.x; var h := size.y; var d := size.z
	for q in [-1.0, 1.0]: k.timber(skin_, Vector3(0.62, h, d), at + b * Vector3(q * (t / 2 - 0.3), h / 2, 0), {rot = b, r = 0.2, n = 1, k = 1, along = 1})
	k.timber(s.pale, Vector3(t - 1.1, h - 1.4, d - 1.7), at + b * Vector3(0, h / 2, 0.5), {rot = b, r = 0.05, n = 1, k = 1, along = 1})
	var arc := []; for i in 9: var a := PI * i / 8.0; arc.append(Vector2(-cos(a) * t / 2, d / 2 - 0.1 + sin(a) * t * 0.22))
	skin(k, skin_, [0.0, 0.5, 1.0].map(func(u): return arc.map(func(p): return at + b * Vector3(p.x, h * u, p.y))))
	for u in [0.16, 0.38, 0.62, 0.84]: skin(k, skin_, [-0.35, 0.0, 0.35].map(func(e): return arc.map(func(p): return at + b * Vector3(p.x * 1.05, h * u + e, d / 2 + (p.y - d / 2) * 1.2 + (0.42 if e == 0.0 else 0.0)))))
	if clasps:
		for u in [0.25, 0.75]: k.timber(iron, Vector3(t + 0.5, 0.9, 0.4), at + b * Vector3(0, h * u, -d / 2 - 0.05), {rot = b, r = 0.1, n = 1, k = 1, along = 0})

## A bracket with a curved foot, set well out from the wall. out: away from the wall.
func bracket(k: Joiner, at: Vector3, out: Vector3, long: float, drop: float) -> void:
	var o := [Vector2(0, 0), Vector2(long, 0), Vector2(long, -2.4)]
	for i in 9: var a := PI / 2 * i / 8.0; o.append(Vector2(3.2 + (long - 4.4) * (1.0 - sin(a)), -2.4 - (drop - 4.0) * (1.0 - cos(a))))
	o.append(Vector2(3.2, -drop)); o.append(Vector2(0, -drop))
	k.cutout(s.oak_v, o, 4.0, at, Basis(out, Y, out.cross(Y)), 0.5, 1); k.pin(s.oak, at + out * 3.3 - Y * (drop - 2.4), out, 0.8, 0.5)

# ---------- the stool and what stands on it ----------

func supper() -> void:
	var k := Joiner.new(s); var c := Vector3(92, 0, 176)
	k.turn(s.oak, [Vector2(0, 42.6), Vector2(14, 42.6), Vector2(17.2, 44.4), Vector2(17.6, 46.4), Vector2(16.8, 47.8), Vector2(14, 48.0), Vector2(0, 47.8)], c, Basis(), 30)
	for i in 3:
		var t := TAU * i / 3 + 0.4; var d := Vector3(cos(t), 0, sin(t))
		k.rod(s.oak_v, Joiner.crom([c + d * 19.5, c + d * 17.6 + Y * 12, c + d * 14.6 + Y * 30, c + d * 11.6 + Y * 47.9], 2), [1.7, 1.8, 1.9, 2.2, 2.3, 2.2, 1.7].slice(0, 7), 9)
		k.timber(s.oak_d, Vector3(3.0, 0.3, 0.5), c + d * 11.6 + Y * 47.95, {rot = Basis(Y, -t + 0.3), r = 0.1, n = 1, k = 1})   # the wedge in its tenon
	tankard(k, pewter, black, Vector3(83, 48, 171), 2.6, 0.92, true)
	loaf(k, Vector3(99, 48, 181), 0.7)
	# a wedge of cheese in its rind, and the knife
	var ch := Vector3(92.5, 48, 166.5); k.cutout(crumb, [Vector2(0, 0), Vector2(7.5, -2.2), Vector2(7.9, 0), Vector2(7.5, 2.2)], 3.6, ch + Y * 1.8, Basis(Vector3(0.8, 0, 0.6), Vector3(-0.6, 0, 0.8), -Y), 0.15, 3)
	k.strip(calf, [ch + Basis(Y, -0.6435) * Vector3(7.7, 1.8, -2.3), ch + Basis(Y, -0.6435) * Vector3(8.1, 1.8, 0), ch + Basis(Y, -0.6435) * Vector3(7.7, 1.8, 2.3)], Y, 3.8, 0.3, 0.1)
	var kb := Basis(Y, 0.45); var kn := Vector3(90, 48.5, 185)
	k.cutout(iron, [Vector2(0, -0.9), Vector2(10, -0.8), Vector2(13, 0.4), Vector2(9.5, 0.9), Vector2(0, 0.9)], 0.22, kn, kb * Basis(X, -PI / 2), 0.05, 3); k.rod(s.oak, [kn + kb * Vector3(0.4, 0.1, 0), kn + kb * Vector3(-4, 0.4, 0), kn + kb * Vector3(-9, 0.3, 0)], [0.8, 0.95, 1.15], 8)
	for i in 14: k.timber(crumb, Vector3.ONE * rng.randf_range(0.25, 0.6), Vector3(99 + rng.randf_range(-9, 5), 48.2, 181 + rng.randf_range(-10, 4)), {rot = Basis(Y, rng.randf() * TAU), r = 0.08, n = 1, k = 1})
	k.done()

## Half a round loaf, its cut side pale, and a slice off it.
func loaf(k: Joiner, at: Vector3, turn: float) -> void:
	var b := Basis(Y, turn); var rows := []; var edge := []
	var p := func(a: float, h: float) -> Vector3: var r := 8.6 * (1.0 + 0.04 * sin(a * 5.0) + 0.03 * sin(a * 9.0 + h * 4.0)); return Vector3(cos(a) * r * cos(h) * (1.0 if h > 0.25 else 0.93 + h * 0.28), maxf(6.6 * sin(h) + 0.6, 0.0), sin(a) * r * cos(h) * (1.0 if h > 0.25 else 0.93 + h * 0.28))
	for i in 9: var h := PI / 2 * i / 8.0; rows.append(range(0, 17).map(func(j): return at + b * p.call(PI * j / 16.0, h)))
	skin(k, crust, rows)
	for i in 17: var a := PI * i / 16.0; edge.append(Vector2(8.45 * cos(a), maxf(7.0 * sin(a), 0.1)))
	k.cutout(crumb, edge, 0.3, at + b * Vector3(0, 0.1, -0.1), b, 0.1, 3)
	k.cutout(crumb, edge.map(func(v): return v * 0.93), 1.5, at + b * Vector3(-2.5, 0.9, -8.4), b * Basis(X, -PI / 2 + 0.05), 0.3, 3)
	for i in 3:   # where it was slashed before it was baked
		var a0 := PI * (0.24 + 0.26 * i); k.rod(crumb, range(0, 6).map(func(j): return at + b * (p.call(a0 + 0.05 * j, 0.5 + j * 0.14) + Y * 0.12)), 0.42, 5)

# ---------- casks ----------

func casks() -> void:
	cask(Transform3D(Basis(), Vector3(-150, 0, -95)), 24, 66)
	# one on its side in a cradle, with a tap and a pan under it
	cask(Transform3D(Basis(Y, 0.35) * Basis(X, PI / 2), Vector3(-100, 25, -126) + Basis(Y, 0.35) * Vector3(0, 0, -6)), 18, 46, true)
	cask(Transform3D(Basis(Y, 1.0), Vector3(304, 0, 30)), 22, 60); cask(Transform3D(Basis(Y, 2.2), Vector3(226, 0, 268)), 23, 64)
	var k := Joiner.new(s); var b := Basis(Y, 0.35); var o := Vector3(-100, 0, -126)
	for z in [4.0, 30.0]: k.cutout(s.oak, [Vector2(-20, 0), Vector2(20, 0), Vector2(20, 13), Vector2(13, 11.2), Vector2(6, 8), Vector2(0, 7.2), Vector2(-6, 8), Vector2(-13, 11.2), Vector2(-20, 13)], 5, o + b * Vector3(0, 0, z), b, 0.5, 0)
	k.turn(clay, [Vector2(0, 0), Vector2(6, 0), Vector2(8.6, 3.6), Vector2(9.2, 4.2), Vector2(8.4, 4.2), Vector2(6, 1), Vector2(0, 0.8)], o + b * Vector3(0, 0, 49), Basis(), 20)
	greybeard(k, Vector3(-154, 63.2, -92), 0.9, 1.0)   # on the varnish cask
	k.done()

## Staves bowed over a fire, hoops, and a head of boards set in below the rim. Stands along the y of t.
func cask(t: Transform3D, r: float, h: float, tap := false) -> void:
	var g := Node3D.new(); g.transform = Transform3D(t.basis, t.origin * Wood.CM); s.add_child(g); var k := Joiner.new(g)
	var bow := func(u: float) -> float: return r * (0.82 + 0.18 * sin(u * PI))
	var pr := range(0, 13).map(func(i): return Vector2(bow.call(i / 12.0), h * i / 12.0)); pr.append(Vector2(r * 0.76, h)); pr.append(Vector2(r * 0.75, h - 3.4))
	Wood.lathe(g, pr, Wood.mat({tone = 0.85, wob = 0.15, grain = 5, axial = true, pieces = 16.0, lo = 0.06, side = 0.56, cross_from = 0.66}), 0, 0, 0, 56)
	for u in [0.045, 0.13, 0.27, 0.73, 0.87, 0.955]: var a: float = bow.call(u - 0.018) + 0.15; var c: float = bow.call(u + 0.018) + 0.15; k.turn(iron, [Vector2(a, h * u - 1.4), Vector2(a + 0.5, h * u - 1.3), Vector2(c + 0.5, h * u + 1.3), Vector2(c, h * u + 1.4)], Vector3.ZERO, Basis(), 44, true)
	var rr := r * 0.75; var w := rr * 2 / 5   # five boards, dowelled edge to edge, the middle one with a batten across
	for i in 5:
		var x := (i - 2) * w; var o := []
		for q in 7: var xx := x - w / 2 + 0.07 + (w - 0.14) * q / 6.0; o.append(Vector2(xx, sqrt(maxf(rr * rr - xx * xx, 0.2))))
		for q in 7: var v: Vector2 = o[6 - q]; o.append(Vector2(v.x, -v.y))
		k.cutout(s.oak if i % 2 else s.oak_v, o, 1.6, Vector3(0, h - 3.6 + 0.12 * (i % 2), 0), Basis(X, Z, -Y), 0.14, 2)
	k.cutout(black, range(0, 24).map(func(i): return Vector2.from_angle(TAU * i / 24) * rr), 0.2, Vector3(0, h - 4.4, 0), Basis(X, Z, -Y), 0.05, 2)
	if tap:
		var at := Vector3(0, h - 3, rr * 0.72); k.turn(s.oak, [Vector2(1.9, 0), Vector2(1.7, 7), Vector2(1.3, 11), Vector2(0, 11)], at, Basis(), 12); k.turn(s.oak, [Vector2(1.0, -3.4), Vector2(1.1, 3.4), Vector2(2.0, 4.0), Vector2(2.0, 5.4), Vector2(0, 5.8)], at + Y * 6.5, Joiner.facing(-Z), 10)
	else: k.turn(s.oak_d, [Vector2(2.2, 0), Vector2(1.9, 1.6), Vector2(0, 1.7)], Vector3(w, h - 2.8, -rr * 0.35), Basis(), 12)   # the bung
	k.done()

## A stoneware bottle from the Rhine with a bearded face on its neck, as every alehouse had them.
func greybeard(k: Joiner, at: Vector3, turn: float, big := 1.0) -> void:
	var b := Basis(Y, turn) * Basis.from_scale(Vector3.ONE * big); var o := Basis(Y, turn)
	k.turn(clay, [[0, 0], [5.4, 0], [5.8, 0.8], [7.6, 5], [8.8, 9.5], [8.6, 13], [6.2, 17.4], [3.6, 20.4], [2.8, 23], [3.1, 23.4], [3.1, 24.2], [2.7, 24.6], [2.9, 25.6], [2.3, 25.8], [2.2, 23]].map(func(v): return Vector2(v[0], v[1]) * big), at, o, 26)
	k.rod(clay, Joiner.crom([Vector3(-2.8, 23.4, 0), Vector3(-6.6, 23.6, 0), Vector3(-9.2, 19.6, 0), Vector3(-7.4, 15.4, 0)], 4).map(func(v): return at + b * v), 0.85 * big, 8)
	var on := func(a: float, y: float, out := 0.0) -> Vector3: var r := lerpf(6.2, 2.9, clampf((y - 17.4) / 5.0, 0, 1)) + out; return at + b * Vector3(cos(a) * r, y, sin(a) * r)
	for q in [-1.0, 1.0]: k.nail(black, on.call(q * 0.24, 20.7, 0.35), o * X, 0.42 * big); k.rod(clay, [on.call(q * 0.08, 21.4, 0.4), on.call(q * 0.25, 21.8, 0.4), on.call(q * 0.46, 21.3, 0.3)], 0.28 * big, 5); k.rod(clay, [on.call(q * 0.04, 19.2, 0.4), on.call(q * 0.25, 18.9, 0.4), on.call(q * 0.42, 18.0, 0.3)], 0.32 * big, 5)
	k.rod(clay, [on.call(0, 21.4, 0.3), on.call(0, 19.8, 0.9)], [0.3 * big, 0.55 * big], 6)
	for i in 9: var a := (i - 4) * 0.105; k.rod(clay, [on.call(a, 18.6, 0.3), on.call(a * 0.9, 16.8, 0.9 - absf(a)), on.call(a * 0.6, 15.2 + absf(a) * 2.6, 1.4)], [0.35 * big, 0.4 * big, 0.16 * big], 5)
	k.turn(clay, [Vector2(2.6, 0), Vector2(2.4, 0.5), Vector2(1.6, 0.5), Vector2(1.4, 0.9), Vector2(0, 1.1)].map(func(v): return v * big), at + b * Vector3(8.4, 9.6, 0), o * Joiner.facing(X), 14)   # a seal upon its belly

# ---------- clothes ----------

func pegs() -> void:   # by the far wall: a rail with turned pegs, the apron and a sugar-loaf hat
	var k := Joiner.new(s)
	k.timber(s.oak, Vector3(40, 7, 2.2), Vector3(206, 168, 290), {r = 0.5}); k.timber(s.oak, Vector3(30, 7, 2.2), Vector3(-88, 168, 290), {r = 0.5})   # the apron hangs by the wash trough
	for x in [-88.0, 198.0, 214.0]: k.turn(s.oak_v, [Vector2(1.5, 0), Vector2(1.0, 1.2), Vector2(0.9, 5), Vector2(1.7, 7), Vector2(1.6, 8.2), Vector2(0, 8.8)], Vector3(x, 168, 289), Joiner.facing(Vector3(0, 0.25, -1)), 10)
	apron(k, Vector3(-88, 171, 282)); hat(k, Vector3(198, 163, 288))
	k.done()

## A printer's linen apron: bib, neck-loop over the peg, waist gathered on its strings, and the marks of inky hands.
func apron(k: Joiner, at: Vector3) -> void:
	var f := func(a: float, b: float) -> Vector3:
		var u := a - 0.5; var y := b * 92.0; var bib := y < 26.0
		var w := lerpf(16.0, 21.0, y / 26.0) if bib else lerpf(21.0, 43.0, pow((y - 26.0) / 66.0, 0.55))
		var full := clampf((y - 24.0) / 30.0, 0.0, 1.0); var fold := sin(a * 27.0 + sin(b * 4.0)) * 1.9 + sin(a * 11.0 + 1.0) * 1.4
		var droop := 4.0 * (1.0 - 4.0 * u * u) * clampf(1.0 - y / 12.0, 0.0, 1.0)
		return at + Vector3(u * w + 3.0 * b * sin(b * 2.2), -9.0 - y - droop * 0.6 + 2.0 * absf(u) * b, -1.0 - fold * full - 3.0 * full * (1.0 - 3.0 * u * u))
	skin(k, linen, range(0, 27).map(func(i): return range(0, 45).map(func(j): return f.call(j / 44.0, i / 26.0))))
	k.rod(linen, Joiner.crom([f.call(0.03, 0.0), at + Vector3(-5, -3, 0), at + Vector3(0, 0.6, 0), at + Vector3(5, -3, 0), f.call(0.97, 0.0)], 4), 0.55, 6)
	k.strip(linen, range(0, 13).map(func(i): return f.call(i / 12.0, 0.285) - Z * 0.5), Y, 2.6, 0.5, 0.2)
	for q in [-1.0, 1.0]: var e: Vector3 = f.call(0.5 + q * 0.5, 0.285); k.rod(linen, Joiner.crom([e, e + Vector3(q * 3, -8, -2), e + Vector3(q * 2, -22, -1), e + Vector3(q * (4 + q), -38 - 6 * q, -2)], 4), 0.42, 5)
	var ink := Wood.mat({tone = 0.16, lo = 0.5})
	for m in [[0.40, 0.42, 0.050, 0.035], [0.62, 0.46, 0.060, 0.030], [0.66, 0.53, 0.035, 0.050], [0.35, 0.60, 0.030, 0.045], [0.50, 0.16, 0.12, 0.022]]:   # wiped down with both hands
		for q in 4:
			var st := k.put(ink, 3); var c := Vector2(m[0] + (q - 1.5) * m[2] * 0.55, m[1] + 0.012 * (q % 2)); var ring := []
			for i in 11: var t := TAU * i / 10; ring.append(f.call(c.x + cos(t) * m[2] * 0.24 * (1.0 + 0.3 * sin(t * 3 + q)), c.y + sin(t) * m[3]) - Z * 0.35)
			var mid: Vector3 = f.call(c.x, c.y) - Z * 0.35
			for i in 10: Joiner.tri(st, [mid, -Z, Vector2.ZERO], [ring[i], -Z, Vector2.ZERO], [ring[i + 1], -Z, Vector2.ZERO])

func hat(k: Joiner, at: Vector3) -> void:   # hung on its peg by the crown, so that it looks into the room
	var b := Basis(X, -PI / 2 - 0.30) * Basis(Y, 0.4); var rows := []
	for v in [[17.0, 0.0], [16.6, 0.7], [9.7, 1.0], [9.2, 2.0], [8.8, 6.0], [7.6, 13.0], [6.6, 18.0], [6.0, 19.4], [4.0, 20.0], [0.05, 19.6]]:
		rows.append(range(0, 32).map(func(j): var t: float = TAU * j / 32; var out: float = clampf((v[0] - 9.7) / 7.0, 0, 1); return at + b * Vector3(cos(t) * v[0], v[1] + out * (1.9 * sin(t * 2.0 + 0.6) + 0.8 * sin(t * 3.0)), sin(t) * v[0] * 0.95)))
	skin(k, felt, rows, true)
	k.turn(calf, [Vector2(9.5, 1.4), Vector2(9.7, 1.6), Vector2(9.2, 4.2), Vector2(9.0, 4.3)], at, b * Basis.from_scale(Vector3(1, 1, 0.95)), 26, true)
	k.rod(calf, Joiner.crom([Vector3(6.6, 3, 6.4), Vector3(9.4, 2.4, 8.6), Vector3(12.5, 2.6, 8.2)], 3).map(func(v): return at + b * v), 0.4, 5)

## (Put by, 2027-01-02: its folds read as boards.) A coat on a peg by the left wall: it hangs from its collar, the shoulders fallen, one sleeve turned in.
func coat(k: Joiner, at: Vector3) -> void:
	var f := func(a: float, b: float) -> Vector3:
		var u := (a - 0.5) * 2.0; var y := b * 86.0; var w := lerpf(6.0, 19.0, clampf(y / 13.0, 0, 1)) if y < 13.0 else lerpf(19.0, 29.0, pow((y - 13.0) / 73.0, 1.3))
		var fold := (sin(a * 24.0 + 0.4) * 1.5 + sin(a * 9.0) * 1.3) * clampf((y - 18.0) / 40.0, 0.0, 1.0)
		return at + Vector3(3.0 + 8.5 * sqrt(maxf(1.0 - u * u, 0.0)) * clampf(y / 16.0, 0.35, 1.0) + fold, -4.0 - y - 5.0 * u * u * (1.0 - b), -u * w)
	skin(k, wool, range(0, 25).map(func(i): return range(0, 41).map(func(j): return f.call(j / 40.0, i / 24.0))))
	for q in [-1.0, 1.0]:
		var sh := at + Vector3(4, -6, q * 9.0)
		sleeve(k, wool, Joiner.crom([sh, sh + Vector3(1.5, -4, q * 6), sh + Vector3(3, -20, q * 12), sh + Vector3(4, -36, q * 14), sh + Vector3(7, -50, q * 13), sh + Vector3(9, -62, q * (10 if q > 0 else 13))], 3), range(0, 16).map(func(i): return Vector2([2.5, 4.4, 5.6][i] if i < 3 else lerpf(6.0, 7.2, i / 15.0), [3.5, 5.6, 6.6][i] if i < 3 else lerpf(6.6, 5.2, i / 15.0))), 0.07)
		var wr := sh + Vector3(8.6, -58, q * (10.6 if q > 0 else 13)); sleeve(k, linen, [wr, wr + Vector3(0.6, -4, 0), wr + Vector3(0.9, -7.5, 0)], [Vector2(7.6, 5.6), Vector2(7.9, 5.9), Vector2(8.2, 6.2)], 0.03)   # a turned-back cuff
	for q in [-1.0, 1.0]:   # a falling band, open at the throat, lying on the shoulders
		skin(k, linen, [0.0, 0.35, 0.7, 1.0].map(func(e): return range(0, 9).map(func(j): var u: float = 0.06 + 0.94 * j / 8.0; return at + Vector3(4.6 + 5.6 * sqrt(1.0 - u * u * 0.96) + e * 1.4 * (1.0 - u * 0.5) + 0.8 * sin(e * PI), -2.0 - 2.6 * u - e * (6.5 - 2.5 * u * u), -q * (u * (6.0 + e * 5.5) + e * 0.8)))))
	for i in 11: k.nail(pewter, f.call(0.515, 0.13 + i * 0.056) + X * 0.3, X, 0.75)
	k.rod(black, range(0, 15).map(func(i): return f.call(0.485, 0.1 + i * 0.064) + X * 0.15), 0.2, 4)

## A latchet shoe of calf, square in the toe, with a stacked heel and a tie of ribbon.
func shoe(k: Joiner, at: Vector3, turn: float, left: bool) -> void:
	var b := Basis(Y, turn); var q := -1.0 if left else 1.0
	var outline := func(u: float) -> Vector2: return Vector2(3.0 + 1.6 * sin(clampf(u, 0, 1) * PI * 0.9) + 1.0 * smoothstep(0.35, 0.72, u) - 1.3 * smoothstep(0.90, 1.0, u), q * 0.9 * sin(u * PI))   # half width, and how the foot curves
	var rows := []; var tops := [6.6, 7.2, 7.4, 7.2, 6.9, 7.0, 6.6, 5.6, 4.7, 4.1, 3.7, 3.3, 2.8, 1.2]
	for i in 14:
		var u := i / 13.0; var o: Vector2 = outline.call(u); var x := lerpf(-13.0, 13.6, u); var base := 2.6 * (1.0 - smoothstep(0.22, 0.5, u)) + 0.9; var h: float = tops[i]; var open := 1.0 - smoothstep(0.36, 0.44, u); var row := []
		if i == 0: x += 0.6
		for j in 13:
			var a := PI * j / 12.0; var up := pow(sin(a), 0.6); var side := cos(a)
			if open > 0.0: up = minf(up, lerpf(1.0, 0.97, open)); side = signf(side) * maxf(absf(side), 0.62 * open) if j != 6 else 0.62 * open * (1.0 if j < 6 else -1.0)
			row.append(at + b * Vector3(x, base + h * up, side * o.x * (1.0 - 0.12 * up) + o.y))
		rows.append(row)
	skin(k, calf, rows)
	var sole := []; for i in 15: var u := i / 14.0; var o: Vector2 = outline.call(u); sole.append(Vector2(lerpf(-13.3, 14.2, u), o.y + o.x + 0.35))
	for i in 15: var u := 1.0 - i / 14.0; var o: Vector2 = outline.call(u); sole.append(Vector2(lerpf(-13.3, 14.2, u), o.y - o.x - 0.35))
	k.cutout(s.leather, sole, 0.9, at + Y * 0.9, b * Basis(X, -Z, Y), 0.2, 0)
	k.timber(s.leather, Vector3(6.4, 2.6, 6.4), at + b * Vector3(-9.6, 1.6, 0), {rot = b, r = 0.5})
	k.turn(black, [Vector2(3.0, 0.4), Vector2(0, 0.4)], at + b * Vector3(-7.4, 9.6, 0), b * Basis.from_scale(Vector3(1.75, 1, 0.86)), 16)   # the dark of the inside
	for e in [-1.0, 1.0]: k.strip(calf, Joiner.crom([Vector3(-3, 7.6, e * 4.0), Vector3(0.2, 9.0, e * 2.9), Vector3(1.4, 9.7, e * 0.4)], 3).map(func(v): return at + b * v), b * X, 2.4, 0.35, 0.1); k.rod(linen, Joiner.crom([Vector3(1.4, 9.9, 0), Vector3(2.4, 10.8, e * 2.2), Vector3(1.8, 9.9, e * 3.8), Vector3(1.2, 9.9, e * 0.4)], 3).map(func(v): return at + b * v), 0.3, 5)

func left_wall() -> void:
	var k := Joiner.new(s)
	k.timber(s.oak, Vector3(2.2, 7, 58), Vector3(-228.6, 178, 181), {r = 0.5, along = 2})
	for z in [160.0, 181.0, 202.0]: k.turn(s.oak_v, [Vector2(1.5, 0), Vector2(1.0, 1.2), Vector2(0.9, 6), Vector2(1.7, 8), Vector2(1.6, 9.2), Vector2(0, 9.8)], Vector3(-227.6, 178, z), Joiner.facing(Vector3(1, 0.25, 0)), 10)
	shoe(k, Vector3(-414, 6.8, 20), 2.9, true); shoe(k, Vector3(-412, 6.8, 5), 3.3, false)   # the shoes dry by the fire
	# a shelf of paper
	k.timber(s.oak, Vector3(98, 3, 26), Vector3(-142, 150, -135), {r = 0.5, sag = 0.8})
	for x in [-184.0, -100.0]: bracket(k, Vector3(x, 148.4, -147), Z, 21, 19)
	book(k, Vector3(-118, 158.6, -130), Basis(Y, 0.2) * Basis(Z, PI / 2) * Basis(Y, 0.0), Vector3(6, 24, 17), vellum)
	k.done()

# ---------- shelves ----------

func front_shelf() -> void:   # by the paper window: bottles, quills, books, a box of candles
	var g := Wood.group(s, 126, 0, 0); var k := Joiner.new(g); var y := 161.5   # over the type cases, beside the paper window
	k.timber(s.oak, Vector3(106, 3.2, 22), Vector3(112, 160, -136.5), {r = 0.5, sag = 0.7}); k.timber(s.oak, Vector3(106, 1.6, 1.2), Vector3(112, 162, -126), {r = 0.3, sag = 0.7})
	var dags := [Vector2(52, 0), Vector2(-52, 0), Vector2(-52, -2.0)]   # a cut frieze under the front edge
	for i in 13:
		for a in 7: var t := PI * a / 6.0; dags.append(Vector2(-52 + (i + 0.5) * 8.0 - cos(t) * 3.5, -2.0 - sin(t) * 2.4))
	dags.append(Vector2(52, -2.0)); k.cutout(s.oak, dags, 1.3, Vector3(112, 158.2, -126.6), Basis(), 0.2, 0)
	for x in [70.0, 154.0]: bracket(k, Vector3(x, 158.4, -147), Z, 18, 21)
	greybeard(k, Vector3(67, y, -137), -1.3, 0.92)
	# square case-bottles and a round-bellied one, corked
	for q in [[81.0, 6.8, 17.0, 0.2], [90.5, 5.8, 14.0, -0.15]]:
		var b := Basis(Y, q[3]); k.timber(glass, Vector3(q[1], q[2] * 0.72, q[1]), Vector3(q[0], y + q[2] * 0.36, -138), {rot = b, r = 0.9, along = 1})
		k.turn(glass, [Vector2(q[1] * 0.42, 0), Vector2(q[1] * 0.20, q[2] * 0.09), Vector2(q[1] * 0.17, q[2] * 0.25), Vector2(q[1] * 0.25, q[2] * 0.26), Vector2(q[1] * 0.25, q[2] * 0.30), Vector2(0, q[2] * 0.30)], Vector3(q[0], y + q[2] * 0.71, -138), Basis(), 14); k.turn(s.oak, [Vector2(0.9, 0), Vector2(1.0, 1.4), Vector2(0, 1.5)], Vector3(q[0], y + q[2] * 1.0, -138), Basis(), 9)
	# the jar of quills
	pot(k, clay, [[0, 0], [4, 0], [4.8, 3], [4.6, 8], [4.0, 9.4], [4.6, 10.4], [3.9, 10.4], [3.5, 8]], Vector3(102, y, -136)); k.turn(black, [Vector2(3.7, 9.0), Vector2(0, 9.0)], Vector3(102, y, -136), Basis(), 14)
	for i in 6:
		var t := TAU * i / 6 + 0.4; var d := Vector3(cos(t) * 6.5, 20 + (i * 7) % 5, sin(t) * 4.0); var a := Vector3(102, y + 6, -136); var side := Vector3(cos(t * 2.0 + 1.0), 0, 0.5).normalized()
		k.rod(wax, [a, a + d * 0.6, a + d], [0.30, 0.24, 0.1], 5)
		for e in [-1.0, 1.0]: skin(k, linen, [0.32, 0.5, 0.72, 0.92, 1.03].map(func(u): var w: float = (1.25 if e > 0 else 0.7) * [0.35, 1.0, 1.15, 0.8, 0.1][[0.32, 0.5, 0.72, 0.92, 1.03].find(u)]; return [a + d * u, a + d * u + side * e * w * 0.6 + Y * 0.3, a + d * u + side * e * w + Y * 1.0]))
	# books: three lying, their fore-edges to the room, two standing and one leaning on them
	book(k, Vector3(113, y + 2.4, -127.5), flat(0.08), Vector3(4.8, 15, 20), calf, true); book(k, Vector3(114, y + 6.6, -128.5), flat(-0.14), Vector3(3.6, 13, 17), vellum); book(k, Vector3(113, y + 9.6, -129.5), flat(0.25), Vector3(2.4, 11, 14), calf)
	for i in 3: book(k, Vector3([127.5, 132.5, 137.6][i], y, -138), Basis(Z, [0.0, 0.0, 0.21][i]), Vector3([4.6, 3.8, 3.4][i], [20, 17.5, 16][i], [14, 12, 11][i]), [calf, vellum, calf][i])
	candle_box(k, Vector3(153, y, -137))
	# on the rail, forgotten: a cup, a stub of candle, an inkhorn
	tankard(k, pewter, black, Vector3(62, 128, -142), 0.4, 0.75); k.turn(wax, [Vector2(3.6, 0), Vector2(3.0, 0.5), Vector2(1.7, 0.9), Vector2(1.5, 4.4), Vector2(1.7, 4.7), Vector2(0.3, 4.4), Vector2(0.2, 5.8), Vector2(0, 5.8)], Vector3(162, 128, -142), Basis(), 12)
	k.rod(calf, Joiner.crom([Vector3(152, 128, -142), Vector3(152.4, 131.5, -142), Vector3(153.8, 135, -141.6)], 3), [2.2, 2.2, 2.1, 1.9, 1.7, 1.5, 1.4], 10)
	k.done()

## A book lying flat, spine to the wall, its upper board at the top.
static func flat(turn: float) -> Basis: return Basis(Y, turn) * Basis(Y, -Z, -X)

func candle_box(k: Joiner, at: Vector3) -> void:   # its lid half drawn, tallow dips inside
	for q in [-1.0, 1.0]: k.timber(s.oak, Vector3(18, 8.4, 0.9), at + Vector3(0, 4.2, q * 5.6), {r = 0.2, n = 1}); k.timber(s.oak_v, Vector3(0.9, 8.4 - (q + 1.0), 10.4), at + Vector3(q * 8.6, 4.2 - (q + 1.0) / 2, 0), {r = 0.2, n = 1, along = 2})
	k.timber(s.oak, Vector3(17, 0.8, 11), at + Y * 0.4, {r = 0.2, n = 1}); k.timber(s.oak_v, Vector3(18, 0.8, 10.4), at + Vector3(9.5, 7.8, 0), {r = 0.2, n = 1}); k.timber(s.oak, Vector3(1.2, 1.0, 5), at + Vector3(17, 8.6, 0), {r = 0.3, n = 1, along = 2})
	for i in 5: k.rod(wax, [at + Vector3(-8, 6.0 + 1.3 * (i % 2), -4 + i * 2.0), at + Vector3(4, 6.2 + 1.2 * (i % 2), -4 + i * 2.0)], 1.0, 8); k.rod(cord, Joiner.crom([at + Vector3(-7.8, 6.2 + 1.3 * (i % 2), -4 + i * 2.0), at + Vector3(-9.4, 7.8 + (i % 2), -4 + i * 2.0), at + Vector3(-9.8, 6.6, -4.2 + i * 2.0)], 2), 0.16, 4)

func back_shelf() -> void:   # above the wash trough: jugs and the old books
	var k := Joiner.new(s); var y := 151.6
	k.timber(s.oak, Vector3(92, 3.2, 21), Vector3(266, 150, 283.5), {r = 0.5, sag = 0.5})
	for x in [230.0, 302.0]: bracket(k, Vector3(x, 148.4, 294), -Z, 18, 20)
	greybeard(k, Vector3(235, y, 283), 2.0, 1.05)
	pot(k, clay, [[0, 0], [6, 0], [7.4, 3], [7.2, 9], [5.4, 12.6], [6.2, 14.4], [5.4, 14.4], [4.8, 11]], Vector3(253, y, 282), 2.4, [[5.4, 12.6], [9.2, 12.8], [10.0, 8.6], [7.0, 5.0]])
	var x := 266.0
	for i in 7:
		var t: float = [4.2, 5.6, 3.2, 4.6, 6.4, 3.0, 3.8][i]; var h: float = [21, 24, 18, 22.5, 26, 17, 19][i]; var lean := -0.24 if i == 6 else 0.0
		book(k, Vector3(x + t / 2 + (4.6 if i == 6 else 0.0), y + (0.5 if i == 6 else 0.0), 283.5), Basis(Y, PI) * Basis(Z, lean), Vector3(t, h, 14 + (i * 3) % 4), vellum if i in [2, 5] else calf); x += t + 0.25
	k.done()

# ---------- the broom ----------

func broom() -> void:   # birch twigs bound to an ash stick, leaning on the front of the rail, on the bare wall between the windows and clear of both sills
	var g := Wood.group(s, 31, 0, -118); g.rotation = Vector3(-0.158, 0, 0.03); var k := Joiner.new(g)
	k.rod(s.oak, Joiner.crom([Vector3(0, 24, 0), Vector3(0.5, 70, 0.3), Vector3(-0.4, 112, 0), Vector3(0, 150, 0.2)], 3), 1.35, 9)
	for i in 64:
		var t: float = i * 2.399; var r := sqrt((i + 0.5) / 64.0); var d := Vector3(cos(t), 0, sin(t) * 0.7)
		k.rod(birch, [d * r * 3.0 + Y * 45, d * r * 3.6 + Y * 33, d * r * 7.0 + Vector3(rng.randf_range(-0.6, 0.6), 16, 0), d * r * 11.5 + Vector3(rng.randf_range(-1.4, 1.4), rng.randf_range(0.2, 4.0), rng.randf_range(-1.0, 1.0))], [0.5, 0.45, 0.32, 0.12], 4)
	for y in [35.0, 41.0]: k.turn(cord, [Vector2(3.7, y - 0.9), Vector2(4.4, y - 0.4), Vector2(4.4, y + 0.4), Vector2(3.7, y + 0.9)], Vector3.ZERO, Basis.from_scale(Vector3(1, 1, 0.8)), 16, true)
	k.done()
