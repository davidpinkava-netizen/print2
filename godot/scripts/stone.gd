class_name Stone
extends RefCounted
## The correcting-stone and all that belongs to it, after Moxon (1683): a slab of Purbeck marble on an oak frame "made like the frame
## of a common table", a row of drawers under the rail; mallet, dressing-block, shooting-stick, quoins, bodkin; the block-cutter's
## tools in their roll; furniture and old blocks. Sizes in centimetres.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const AT := Vector3(240, 0, 120); const TOP := 80.0   # nothing that is played with stands on anything else: the tools and the forme know this height
const MALLET := Vector3(284, 84.3, 142)
const OLD := [["comet", 21.0], ["whale", 25.0], ["sun", 13.0]]   # old blocks that stand with their faces out, and how wide they are
var s: Shop
var wrought := Cases.wrought_iron(); var steel := Wood.mat({square = true, tone = 0.8, lo = -0.02, side = 0.8, turn = 1.57, wob = 0.04, stuff = 20.0})
var box := Wood.mat({tone = 1.5, lo = -0.10, side = 0.75, wob = 0.1, stuff = 21.0}); var hide := Wood.mat({tone = 0.62, ang = 0.8, lo = 0.02, side = 0.8, turn = 0.5, wob = 0.1})
var beech := Wood.mat({wood = true, tone = 1.15, lo = -0.02, side = 0.6, wob = 0.5}); var pear := Wood.mat({wood = true, tone = 0.95, lo = 0.02, side = 0.6, wob = 0.3, seed = 2.0})
var cord := Wood.mat({tone = 1.1, lo = 0.0, side = 0.7, wob = 0.05}); var black := Wood.mat({tone = 0.0}); var white := Wood.mat({tone = 1.9, lo = -0.2, side = 0.55, wob = 0.05})
var type_m := Wood.mat({tone = 0.8, ang = 0.6, lo = 0.02, side = 0.75, wob = 0.05, stuff = 24.0})
var rng := RandomNumberGenerator.new()

func _init(shop: Shop) -> void:
	s = shop; rng.seed = 43
	s.stone_g = Wood.group(s, AT.x, AT.y, AT.z)
	table(); forme(); mallet(); laid_down(); under(); old_blocks()

# ---------- the table ----------

func table() -> void:
	var k := Joiner.new(s.stone_g)
	var slab := Wood.mat({tone = 0.42, ang = 0.0, lo = 0.40, wob = 0.05, stuff = 31.0, marbled = 1.0})
	k.timber(slab, Vector3(103, 8.6, 79), Vector3(0, 75.7, 0), {r = 1.1, amp = 0.35, n = 26, seed = 4.0})
	for a in [-1.0, 1.0]:
		for b in [-1.0, 1.0]:   # legs: square where the rails are let in, turned between
			var at := Vector3(a * 43, 0, b * 31)
			k.timber(s.oak_v, Vector3(9, 15, 9), at + Y * 54 + Y * 9.9, {r = 0.7, along = 1, seed = a + b * 2}); k.timber(s.oak_v, Vector3(9, 15, 9), at + Y * 9.5, {r = 0.7, along = 1, seed = a * 3 + b})
			k.turn(s.oak_v, [Vector2(3.4, 16.5), Vector2(4.3, 17.6), Vector2(4.3, 19.0), Vector2(3.0, 20.4), Vector2(3.3, 22.0), Vector2(4.2, 26), Vector2(4.3, 30), Vector2(3.7, 38), Vector2(3.0, 47), Vector2(2.9, 50.5), Vector2(4.0, 52), Vector2(4.0, 53.6), Vector2(3.2, 54.8), Vector2(3.4, 57)], at, Basis(), 18)
			k.turn(s.oak_v, [Vector2(3.6, 0), Vector2(4.2, 1.0), Vector2(3.9, 2.2), Vector2(3.0, 2.6)], at, Basis(), 14)
			for y in [62.0, 68.0]: k.pin(s.oak_d, at + Vector3(a * 1.4, y, b * 4.6), Z * b, 0.55, 0.25); k.pin(s.oak_d, at + Vector3(a * 4.6, y - 1.5, b * 1.4), X * a, 0.55, 0.25)
			k.pin(s.oak_d, at + Vector3(0, 9.5, b * 4.6), Z * b, 0.55, 0.25)
	for a in [-1.0, 1.0]:
		k.timber(s.oak, Vector3(5, 13.4, 54), Vector3(a * 44, 64.6, 0), {r = 0.5, along = 2, seed = a}); k.timber(s.oak, Vector3(5, 6.5, 54), Vector3(a * 43, 9.5, 0), {r = 1.0, along = 2, amp = 0.2, seed = a + 6})
		k.timber(s.oak, Vector3(78, 2.8, 4.6), Vector3(0, 69.9, a * 32.6), {r = 0.4, seed = a + 1}); k.timber(s.oak, Vector3(78, 2.8, 4.6), Vector3(0, 58.6, a * 32.6), {r = 0.4, seed = a + 2})
		k.timber(s.oak, Vector3(78, 6.5, 5), Vector3(0, 9.5, a * 32), {r = 1.2, amp = 0.3, seed = a + 8})   # feet have rested on it
		for x in [-13.0, 13.0]: k.timber(s.oak, Vector3(2.6, 9, 4.4), Vector3(x, 64.2, a * 32.6), {r = 0.3, along = 1, n = 1})
		for i in 3: drawer(k, Vector3((i - 1) * 26.0, 64.2, a * 34.4), a, 9.0 if a > 0 and i == 0 else 0.0, i)
	for i in 5: k.timber(s.oak, Vector3(84, 1.8, 10.8), Vector3(0, 13.4, -22.4 + i * 11.2), {r = 0.3, seed = i * 2.0, amp = 0.12})
	k.done()
	s.candle(s.stone_g, -44, TOP, -30)

func drawer(k: Joiner, at: Vector3, out: float, open: float, i: int) -> void:
	var f := at + Z * out * open
	k.timber(s.oak_v, Vector3(23, 8.2, 1.8), f, {r = 0.5, along = 0, seed = i * 1.7 + out}); k.turn(box, [Vector2(0.6, 0.6), Vector2(0.7, 1.4), Vector2(1.35, 2.2), Vector2(1.3, 3.0), Vector2(0.6, 3.5), Vector2(0, 3.55)], f, Joiner.facing(Z * out), 12)
	if open == 0.0: return
	for q in [-1.0, 1.0]: k.timber(s.oak, Vector3(1.2, 7, open + 4), f + Vector3(q * 10.6, -0.4, -out * (open + 4) / 2), {r = 0.2, along = 2, n = 1})
	k.timber(s.oak_d, Vector3(20, 0.8, open + 4), f + Vector3(0, -3.4, -out * (open + 4) / 2), {r = 0.1, n = 1}); var st := k.put(type_m, 3)
	for n in 46: Cases.chip(st, f + Vector3(rng.randf_range(-9, 9), rng.randf_range(-2.4, -0.6), -out * rng.randf_range(2, open + 1)), Basis(Y, rng.randf() * TAU) * Basis(X, rng.randf_range(-0.5, 0.5)), Vector3(rng.randf_range(0.5, 1.6), 0.8, 2.2))   # printers' flowers and quotations

# ---------- what is played with ----------

## The page in its iron. Where things are is main.gd's and day.gd's business: they move the wedges and look for them.
func forme() -> void:
	s.forme = Wood.group(s, AT.x, TOP, AT.z); var k := Joiner.new(s.forme)
	for x in [-19.7, 21.5]: k.timber(wrought, Vector3(2, 2, 51.3), Vector3(x, 1, 1.05), {r = 0.25, along = 2, amp = 0.05})   # it sits close, so that all four sides can be seen round a page held near
	for z in [-23.6, 25.7]: k.timber(wrought, Vector3(39.4, 2, 2), Vector3(0.9, 1, z), {r = 0.25, along = 0, amp = 0.05})
	var fw := Wood.mat({wood = true, tone = 0.62, lo = 0.16, side = 0.4, wob = 0.4})
	for a in [[Vector3(1.45, 1.6, 40), Vector3(-17.75, 0.8, 0)], [Vector3(1.45, 1.6, 40), Vector3(-16.25, 0.8, 0)], [Vector3(3, 1.6, 40), Vector3(16.6, 0.8, 0)], [Vector3(37, 1.6, 2.3), Vector3(0, 0.8, -21.3)], [Vector3(37, 1.6, 1.6), Vector3(0, 0.8, 20.9)]]: k.timber(fw, a[0], a[1], {r = 0.22, along = 0 if a[0].x > 9 else 2, seed = a[1].x, amp = 0.05})
	k.done()
	s.page_g = Wood.group(s.forme)
	Wood.box(s.page_g, Shop.PAGE.x, 2.2, Shop.PAGE.y, s.lead, 0, 1.1, 0).name = "body"
	Wood.plane(s.page_g, Shop.PAGE.x, Shop.PAGE.y, s.forme_m, 0, Shop.FORME_TOP, 0).name = "flat"
	var fresh := Wood.mat({wood = true, tone = 1.7, lo = -0.02, side = 0.6, wob = 0.3, stuff = 21.0}); var old := Wood.mat({wood = true, tone = 0.6, lo = 0.18, side = 0.6, wob = 0.3})
	for q in [Vector3(19.2, 1.1, -11), Vector3(19.2, 1.1, 11), Vector3(-9, 1.1, 23.1), Vector3(9, 1.1, 23.1)]:
		# two wedges side by side: the dark one lies still, the pale one is knocked up along it
		var g := Wood.group(s.forme, q.x, q.y, q.z); var still := Wood.group(s.forme, q.x, 0, q.z)
		wedge(g, [[0.75, -3.4], [1.15, -3.4], [1.15, 3.4], [0.0, 3.4]], 2.3, fresh, q.x > 15, 0.04); wedge(still, [[-1.0, -3.0], [0.65, -3.0], [-0.1, 3.8], [-1.0, 3.8]], 2.1, old, q.x > 15, 1.05)
		s.quoins.append(g)

func wedge(g: Node3D, o: Array, h: float, m: Material, upright: bool, y: float) -> void:
	var p: Array = o.map(func(v): return Vector2(v[0], v[1]) if upright else Vector2(v[1], v[0] * 1.35))
	if Geometry2D.is_polygon_clockwise(PackedVector2Array(p)): p.reverse()
	var k := Joiner.new(g); k.cutout(m, p, h, Vector3(0, y, 0), Basis(X, PI / 2), 0.14, 1 if upright else 0); k.done()

func mallet() -> void:
	s.mallet = Wood.group(s, MALLET.x, MALLET.y, MALLET.z); var k := Joiner.new(s.mallet); var r := Joiner.facing(X)
	# a head of beech, its two faces beaten soft and round, and a handle that goes through and is wedged
	k.turn(beech, [Vector2(0, -5.7), Vector2(2.6, -5.65), Vector2(3.7, -5.3), Vector2(4.15, -4.7), Vector2(4.3, -3.4), Vector2(4.35, 0), Vector2(4.3, 3.4), Vector2(4.15, 4.7), Vector2(3.7, 5.3), Vector2(2.6, 5.65), Vector2(0, 5.7)], Vector3.ZERO, r, 28)
	for q in [-1.0, 1.0]: k.turn(s.oak_d, [Vector2(4.36, -0.12), Vector2(4.40, 0), Vector2(4.36, 0.12)], Vector3(q * 3.1, 0, 0), r, 28)   # two scored lines, as the turner left them
	k.turn(s.oak, [Vector2(1.25, -4.9), Vector2(1.3, 0), Vector2(1.25, 4), Vector2(1.05, 8), Vector2(1.15, 15), Vector2(1.5, 21), Vector2(1.6, 24), Vector2(1.3, 25.6), Vector2(0, 26)], Vector3.ZERO, Joiner.facing(Z), 16); k.turn(s.oak, [Vector2(1.25, 4.3), Vector2(1.1, 4.95), Vector2(0, 5.0)], Vector3.ZERO, Joiner.facing(-Z), 16)
	k.timber(box, Vector3(0.35, 2.1, 0.3), Vector3(0, 0, -5.05), {r = 0.05, n = 1, k = 1}); k.done()
	# the dressing-block of pear-tree that is laid on the type under the mallet, with a hollow for the fingers along each side
	s.planer = Wood.group(s, Shop.PLANER.x, Shop.PLANER.y, Shop.PLANER.z); k = Joiner.new(s.planer)
	k.cutout(pear, [Vector2(-4.7, -1.6), Vector2(4.7, -1.6), Vector2(4.75, -0.3), Vector2(4.2, 0.2), Vector2(4.2, 0.6), Vector2(4.7, 1.0), Vector2(4.6, 1.5), Vector2(4.2, 1.6), Vector2(-4.2, 1.6), Vector2(-4.6, 1.5), Vector2(-4.7, 1.0), Vector2(-4.2, 0.6), Vector2(-4.2, 0.2), Vector2(-4.75, -0.3)], 8.5, Vector3.ZERO, Basis(), 0.25, 2)
	k.done()
	# the shooting-stick: "a perfect wedge" of box
	s.shooter = Wood.group(s, Shop.SHOOTER.x, Shop.SHOOTER.y, Shop.SHOOTER.z); s.shooter.rotation.y = 0.5; k = Joiner.new(s.shooter)
	k.cutout(box, [Vector2(-9.5, -0.5), Vector2(8.7, -1.35), Vector2(9.4, -1.0), Vector2(9.5, 0), Vector2(9.4, 1.0), Vector2(8.7, 1.35), Vector2(-9.5, 0.6)], 3.4, Vector3.ZERO, Basis(), 0.3, 0); k.done()   # its thin end at -x

## The block-cutter's knife, its point at the origin and its handle up: day.gd holds it so.
static func knife(g: Node3D) -> void:
	var k := Joiner.new(g); var wrought := Cases.wrought_iron(); var steel := Wood.mat({square = true, tone = 0.8, lo = -0.02, side = 0.8, turn = 1.57, wob = 0.04, stuff = 20.0}); var box := Wood.mat({tone = 1.5, lo = -0.10, side = 0.75, wob = 0.1, stuff = 21.0})
	k.cutout(steel, [Vector2(-0.04, 0), Vector2(0.10, 0.1), Vector2(0.42, 2.2), Vector2(0.40, 4.4), Vector2(-0.40, 4.4), Vector2(-0.40, 1.3)], 0.22, Vector3.ZERO, Basis(), 0.05, 1)
	k.turn(wrought, [Vector2(0.5, 3.9), Vector2(0.62, 4.0), Vector2(0.62, 4.8), Vector2(0.55, 4.9)], Vector3.ZERO, Basis(), 14)
	k.turn(box, [Vector2(0.5, 4.8), Vector2(0.66, 5.4), Vector2(0.85, 7.4), Vector2(0.80, 9.4), Vector2(0.68, 10.8), Vector2(0.92, 12.2), Vector2(0.86, 13.1), Vector2(0, 13.5)], Vector3.ZERO, Basis(), 14); k.done()

## The small gouge that clears the waste: a broad thin blade, a short handle that fits the palm.
static func gouge(g: Node3D) -> void:
	var k := Joiner.new(g); var wrought := Cases.wrought_iron(); var steel := Wood.mat({square = true, tone = 0.8, lo = -0.02, side = 0.8, turn = 1.57, wob = 0.04, stuff = 20.0}); var box := Wood.mat({tone = 1.5, lo = -0.10, side = 0.75, wob = 0.1, stuff = 21.0})
	k.cutout(steel, [Vector2(-0.46, 0.05), Vector2(0, -0.06), Vector2(0.46, 0.05), Vector2(0.40, 1.5), Vector2(0.17, 2.6), Vector2(0.17, 4.2), Vector2(-0.17, 4.2), Vector2(-0.17, 2.6), Vector2(-0.40, 1.5)], 0.14, Vector3.ZERO, Basis(), 0.04, 1)
	k.turn(wrought, [Vector2(0.42, 3.9), Vector2(0.56, 4.0), Vector2(0.56, 4.6), Vector2(0.48, 4.7)], Vector3.ZERO, Basis(), 14)
	k.turn(box, [Vector2(0.46, 4.6), Vector2(0.62, 5.2), Vector2(0.70, 6.4), Vector2(0.95, 7.8), Vector2(1.25, 8.8), Vector2(1.22, 9.7), Vector2(0.8, 10.2), Vector2(0, 10.35)], Vector3.ZERO, Basis(), 16); k.done()

# ---------- what lies on it ----------

func laid_down() -> void:
	var k := Joiner.new(s.stone_g); var t := TOP
	roll(k, Vector3(-36, t, -8.5), 0.12)
	# a second stick with a line begun, and the bodkin that picks out a wrong letter
	var o := Wood.group(s.stone_g, -39, t + 0.3, 17); o.rotation.y = 1.42; Cases.stick(o, type_m, wrought, rng)
	var b := Joiner.facing(Vector3(0.10, -0.05, 1)); var at := Vector3(-28, t + 1.3, 6)
	k.turn(beech, [Vector2(0, 0), Vector2(1.0, 0.25), Vector2(1.35, 1.4), Vector2(1.2, 3.0), Vector2(0.75, 4.6), Vector2(0.95, 5.2), Vector2(0.6, 5.7)], at, b, 14); k.rod(steel, [at + b * Vector3(0, 5.5, 0), at + b * Vector3(0, 12.4, 0)], [0.27, 0.05], 6)
	pipe(k, Vector3(-46, t, 35.5), -0.02)
	k.turn(black, [Vector2(1.3, 0.05), Vector2(0.9, 0.35), Vector2(0, 0.5)], Vector3(-31, t, 37.6), Basis(), 9)   # the dottle knocked out of it
	ball(k, Vector3(-27, t, -29))
	Household.tankard(k, Wood.mat({tone = 0.9, lo = -0.06, side = 0.85, wob = 0.04, stuff = 20.0}), black, Vector3(43, t, -31), 0.9)
	# a handful of spare quoins, thrown down
	var h := [[30, -27, 0.3, 0], [33.4, -26, 0.5, 0], [31, -20, 2.4, 0], [38, -19, 1.1, 0], [36, -13.5, -0.4, 0], [28.5, -14, 1.8, 0], [32.2, -24, 1.7, 1]]
	for i in h.size():
		var l := 5.4 + (i * 7 % 5) * 0.4; k.cutout(pear if i % 3 else box, [Vector2(-l / 2, -1.2), Vector2(l / 2, -1.2), Vector2(l / 2, -0.1), Vector2(-l / 2, 1.0)], 2.0, Vector3(h[i][0], t + 1.0 + h[i][3] * 2.05, h[i][1]), Basis(Y, h[i][2]) * Basis(X, PI / 2), 0.14, 0)
	k.done()

## Gravers and gouges, each with its own edge, in a roll of leather half undone.
func roll(k: Joiner, at: Vector3, turn: float) -> void:
	var b := Basis(Y, turn)
	k.strip(hide, Joiner.crom([at + b * Vector3(-11, 0.2, 0), at + b * Vector3(-4, 0.35, 0), at + b * Vector3(5, 0.25, 0), at + b * Vector3(9.5, 0.4, 0), at + b * Vector3(12.2, 1.6, 0), at + b * Vector3(11.4, 3.3, 0), at + b * Vector3(9.4, 3.0, 0), at + b * Vector3(9.4, 1.4, 0)], 3), b * Z, 15, 0.3, 0.1)
	k.strip(hide, [at + b * Vector3(-10.4, 0.75, 3.2), at + b * Vector3(0, 0.95, 3.2), at + b * Vector3(8.4, 0.75, 3.2)], b * Z, 4.2, 0.25, 0.1)   # the band that holds them
	for i in 5:
		var d := b * Basis(Y, [0.05, -0.04, 0.03, -0.06, 0.10][i]) * Vector3(0, 0.02, -1); var p := at + b * Vector3(-8.4 + i * 3.7, 1.35, 8.6 + [0.0, 0.7, -0.4, 0.5, 0.2][i]); var r := Joiner.facing(d); var long: float = [15.0, 13.6, 14.6, 12.8, 14.0][i]
		k.turn(box, [Vector2(0, 0), Vector2(0.8, 0.15), Vector2(1.15, 1.0), Vector2(1.1, 2.2), Vector2(0.7, 4.2), Vector2(0.55, 5.6), Vector2(0.6, 6.2)], p, r, 12); k.turn(wrought, [Vector2(0.55, 6.1), Vector2(0.6, 6.2), Vector2(0.55, 6.9), Vector2(0.3, 7.0)], p, r, 10)
		k.rod(steel, [p + r * Vector3(0, 6.6, 0), p + r * Vector3(0, long - 2, 0), p + r * Vector3(0, long, 0) + Y * 0.15], [0.32, 0.30, 0.06] if i % 2 == 0 else [0.24, 0.42, 0.34], 6)

func pipe(k: Joiner, at: Vector3, turn: float, long := 27.0) -> void:   # a small bowl leaning forward, a milled rim, a spur to stand it on
	var b := Basis(Y, turn); var l := b * Basis(Z, 0.42)
	k.turn(white, [Vector2(0, 0), Vector2(0.55, 0), Vector2(0.55, 0.35), Vector2(0.9, 0.8), Vector2(1.32, 1.7), Vector2(1.38, 2.5), Vector2(1.14, 3.4), Vector2(1.18, 3.55), Vector2(1.06, 3.8), Vector2(0.76, 3.8), Vector2(0.74, 3.3)], at, l, 16); k.turn(black, [Vector2(0.75, 3.35), Vector2(0, 3.3)], at, l, 14)
	k.rod(white, Joiner.crom([at + b * Vector3(0.4, 0.95, 0), at + b * Vector3(8, 0.95, 0.15), at + b * Vector3(18, 0.6, 0.25), at + b * Vector3(long, 0.32, 0)], 3), [0.56, 0.54, 0.51, 0.48, 0.45, 0.42, 0.39, 0.36, 0.33, 0.30], 8)

## Page-cord, wound round and round, its end run out.
func ball(k: Joiner, at: Vector3) -> void:
	var c := at + Y * 3.5; k.turn(cord, [Vector2(0, -3.2), Vector2(1.9, -2.6), Vector2(3.1, -0.9), Vector2(3.1, 0.9), Vector2(1.9, 2.6), Vector2(0, 3.2)], c, Basis(), 12)
	for i in 15:
		var b := Basis(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized(), rng.randf() * TAU); var off := rng.randf_range(-1.7, 1.7); var r := sqrt(3.25 * 3.25 - off * off); var p := []
		for q in 15: p.append(c + b * Vector3(cos(q * TAU / 14) * r, off, sin(q * TAU / 14) * r))
		k.rod(cord, p, 0.2, 4)
	k.rod(cord, Joiner.crom([at + Vector3(-3, 1.0, 0.6), at + Vector3(-5, 0.2, 3), at + Vector3(-2, 0.2, 6), at + Vector3(3, 0.2, 5.4), at + Vector3(5, 0.2, 8.6), at + Vector3(2.4, 0.2, 10.5)], 4), 0.18, 5)

# ---------- beneath, and by the wall ----------

## Furniture sorted by its lengths, and a letter-board with a page that waits, tied up and wrapped.
func under() -> void:
	var k := Joiner.new(s.stone_g); var y := 14.4
	for p in [[-31.0, 5, 3, 44.0], [-12.0, 4, 4, 34.0], [2.5, 3, 3, 26.0]]:
		for row in int(p[2]):
			for i in int(p[1]):
				if row == int(p[2]) - 1 and i > 1: continue
				var w := 2.5; k.timber(s.oak if (i + row) % 3 else s.oak_d, Vector3(w, 2.3, p[3] + rng.randf_range(-0.8, 0.8)), Vector3(p[0] + (i - (p[1] - 1) / 2.0) * 2.8, y + 1.2 + row * 2.4, rng.randf_range(-1.5, 1.5)), {rot = Basis(Y, rng.randf_range(-0.02, 0.02)), r = 0.22, n = 1, along = 2, seed = i + row * 5.0})
	for b in 2:   # boards on two clamps, so that fingers can come under them
		var h := y + b * 5.4
		for q in [-1.0, 1.0]: k.timber(s.oak_d, Vector3(3, 2.4, 42), Vector3(25 + q * 9, h + 1.2, 0), {r = 0.3, n = 1, along = 2})
		k.timber(s.oak, Vector3(30, 2.4, 46), Vector3(25 + b * 0.8, h + 3.6, -b), {r = 0.4, along = 2, seed = b + 3.0, rot = Basis(Y, b * 0.03)})
	var top := y + 5.4 + 4.8; k.timber(type_m, Vector3(19, 2.2, 29), Vector3(26, top + 1.1, 1), {r = 0.1, n = 1, k = 1})
	for q in 3: k.rod(cord, [Vector3(16.3, top + 0.6 + q * 0.5, -13.7), Vector3(35.7, top + 0.6 + q * 0.5, -13.7), Vector3(35.7, top + 0.6 + q * 0.5, 15.7), Vector3(16.3, top + 0.6 + q * 0.5, 15.7), Vector3(16.3, top + 0.6 + q * 0.5, -13.7)], 0.17, 5)
	k.done()

## Blocks that have done their work: a pile by the wall, and three that stand with their black faces to the room.
func old_blocks() -> void:
	var k := Joiner.new(s); var y := 0.0
	for i in 7:
		var w := rng.randf_range(15, 25); var d := rng.randf_range(11, 17); k.timber(s.oak if i % 2 else pear, Vector3(w, 2.3, d), Vector3(92 + (i % 2) * 2, y + 1.15, -124 + (i % 3)), {rot = Basis(Y, rng.randf_range(-0.3, 0.3)), r = 0.2, n = 1, seed = i * 1.0}); y += 2.32
	for i in OLD.size():
		var art: Texture2D = load("res://art/blocks/%s.png" % OLD[i][0]); var w: float = OLD[i][1]; var h := w * art.get_height() / art.get_width()
		var foot: Vector3 = [Vector3(63, 0, -122), Vector3(91, y, -121), Vector3(76, 0, -108)][i]; var g := Wood.group(s, foot.x, foot.y, foot.z); g.rotation = Vector3(PI / 2 - [0.24, 0.42, 0.62][i], [0.10, -0.06, -0.22][i], 0)
		var kk := Joiner.new(g); kk.timber(pear, Vector3(w, 2.3, h), Vector3(0, -1.15, -h / 2), {r = 0.12, n = 1, along = 0}); kk.done()
		var m := Wood.mat({shader = preload("res://shaders/block.gdshader"), wood = true, tone = 0.8, ang = 0.0, wob = 0.3})
		var one := Image.create(2, 2, false, Image.FORMAT_L8); one.fill(Color.WHITE)
		for a in [["art", art], ["relief", load("res://art/relief/%s.png" % OLD[i][0])], ["size_cm", Vector2(w, h)], ["cut_map", ImageTexture.create_from_image(one)], ["inked", 1.0]]: m.set_shader_parameter(a[0], a[1])
		Wood.plane(g, w - 0.3, h - 0.3, m, 0, 0.06, -h / 2)
	k.done()
