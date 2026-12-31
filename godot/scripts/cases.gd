class_name Cases
extends RefCounted
## The compositor's place: a frame with two cases on it, capitals above and small letters below, the boxes full of type; more cases
## in the rack beneath; a stick with a line in it, a galley with a page tied up, and the copy held on a visorum. Sizes in centimetres.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const W := 90.0; const D := 40.0; const DEEP := 4.2
const LOW := Vector3(240, 90.5, -42); const LOW_TILT := 0.25; const HIGH := Vector3(240, 111, -82); const HIGH_TILT := 0.60
## The small letters: the oftener one is wanted the bigger its box, and the nearer to the hand. Each row: [width in units, into how many it is cut].
const ROWS := [[[1, 2], [1, 2], [2, 1], [2, 1], [2, 1], [2, 1], [2, 1], [1, 2], [1, 1], [1, 2], [1, 2]],
	[[1, 1], [1, 1], [2, 1], [2, 1], [2, 1], [2, 1], [1, 1], [1, 1], [1, 1], [1, 1], [1, 2], [1, 2]],
	[[1, 2], [1, 1], [2, 1], [2, 1], [2, 1], [2, 1], [2, 1], [1, 2], [1, 2], [2, 1]],
	[[1, 2], [2, 1], [2, 1], [3, 1], [3, 1], [2, 1], [1, 2], [2, 1]]]
var s: Shop
var metal: ShaderMaterial; var bed: ShaderMaterial; var wrought: ShaderMaterial; var cord: ShaderMaterial; var black: ShaderMaterial
var rng := RandomNumberGenerator.new()

func _init(shop: Shop) -> void:
	s = shop; rng.seed = 5
	metal = Wood.mat({tone = 0.8, ang = 0.6, lo = 0.04, side = 0.75, wob = 0.05, stuff = 24.0}); bed = Wood.mat({tone = 0.6, ang = 0.6, lo = 0.42, side = 0.5, wob = 0.2, stuff = 22.0}); wrought = Cases.wrought_iron()
	cord = Wood.mat({tone = 1.1, lo = 0.0, side = 0.7, wob = 0.05}); black = Wood.mat({tone = 0.0})
	frame(); rack()
	s.case_g = Wood.group(s, HIGH.x, HIGH.y, HIGH.z); s.case_g.rotation.x = HIGH_TILT
	var low := Wood.group(s, LOW.x, LOW.y, LOW.z); low.rotation.x = LOW_TILT
	case(s.case_g, upper(), 11); case(low, lower(), 21)
	stick_in(low); galley_on(s.case_g); copy_on(s.case_g); old_stick()
	Troughs.stand(s, Vector3(180, 0, -72), 97.0); s.candle(s, 180, 98, -72)

static func wrought_iron() -> ShaderMaterial: return Wood.mat({square = true, tone = 0.7, lo = 0.04, side = 0.7, turn = 1.57, wob = 0.05, smoke = 0.25, stuff = 23.0})

# ---------- the boxes ----------

static func upper() -> Array:   # two halves of seven by seven
	var o := []
	for r in 7:
		for c in 14: var w := (W / 2 - 1.0) / 7; o.append(Rect2((-W / 2 if c < 7 else 1.0) + (c % 7) * w, -D / 2 + r * D / 7, w, D / 7))
	return o
static func lower() -> Array:
	var o := []; var u := W / 16.0; var h := D / 4.0
	for r in 4:
		var x := -W / 2
		for b in ROWS[r]:
			for k in b[1]: o.append(Rect2(x, -D / 2 + (r + float(k) / b[1]) * h, b[0] * u, h / b[1]))
			x += b[0] * u
	return o
## The middle of the box of the i-th capital of Shop.CASE, on the floor of the upper case; and which one lies under a place, or -1.
static func cell(i: int) -> Vector3: var c: Vector2 = upper()[(2 + i / 7) * 14 + i % 7].get_center(); return Vector3(c.x, 0, c.y)
static func under(x: float, z: float) -> int:
	var c := int(floor((x + W / 2) / ((W / 2 - 1.0) / 7))); var r := int(floor((z + D / 2) / (D / 7))) - 2
	return r * 7 + c if c >= 0 and c < 7 and r >= 0 and r < 4 else -1

## One case lying in g, its floor at y = 0: border, partitions, and in every box a heap of type, `many` pieces to a box of common size.
func case(g: Node3D, boxes: Array, many: int, full := 1.0) -> void:
	var k := Joiner.new(g)
	k.timber(s.oak_d, Vector3(W + 1, 0.8, D + 1), Vector3(0, -0.4, 0), {r = 0.1, k = 1, n = 1})
	for q in [-1.0, 1.0]:
		k.timber(s.oak, Vector3(W + 4.4, DEEP + 1.6, 1.7), Vector3(0, DEEP / 2 - 0.3, q * (D / 2 + 0.85)), {r = 0.4, seed = q + 3}); k.timber(s.oak, Vector3(1.7, DEEP + 1.6, D), Vector3(q * (W / 2 + 0.85), DEEP / 2 - 0.3, 0), {r = 0.4, along = 2, seed = q + 7})
		k.nail(wrought, Vector3(q * (W / 2 + 0.9), DEEP / 2, D / 2 + 1.7), Z, 0.4)
	# partitions: a wall wherever two boxes meet, long ones in one piece where they run on
	var walls := {}
	for b in boxes:
		if b.end.x < W / 2 - 0.1: var key := "x%.1f/%.1f" % [b.end.x, b.position.y]; walls[key] = [true, b.end.x, b.position.y, b.end.y]
		if b.end.y < D / 2 - 0.1: var key := "z%.1f/%.1f" % [b.end.y, b.position.x]; walls[key] = [false, b.end.y, b.position.x, b.end.x]
	for w in walls.values():
		var l: float = w[3] - w[2]; var m: float = (w[2] + w[3]) / 2
		if w[0]: k.timber(s.oak, Vector3(0.55, DEEP, l), Vector3(w[1], DEEP / 2, m), {r = 0.12, n = 1, k = 1, along = 2, amp = 0.02})
		else: k.timber(s.oak, Vector3(l, DEEP - 0.15, 0.55), Vector3(m, DEEP / 2, w[1]), {r = 0.12, n = 1, k = 1, along = 0, amp = 0.02})
	if boxes.size() == 98: k.timber(s.oak, Vector3(2.0, DEEP + 0.6, D), Vector3(0, DEEP / 2, 0), {r = 0.3, along = 2})
	# the type: a floor of it, and the pieces that lie uppermost
	var st := k.put(metal, 3)
	for b in boxes:
		var some := rng.randf_range(0.25, 0.8) * full
		if rng.randf() < 0.07: some = 0.0   # a box nearly out of sorts
		var mid: Vector2 = b.get_center(); var h := DEEP * some * 0.7
		if some > 0.0: k.timber(bed, Vector3(b.size.x - 0.6, maxf(h, 0.1), b.size.y - 0.6), Vector3(mid.x, h / 2, mid.y), {r = 0.05, n = 1, k = 1, amp = 0.0, along = 0})
		var n := int(clampf(many * b.get_area() / (56.0 if boxes.size() < 98 else 36.0), 5, 44)) if some > 0.0 else 3
		for i in n:
			var at := Vector3(mid.x + rng.randf_range(-0.5, 0.5) * (b.size.x - 2.4), h + rng.randf_range(0.1, 0.9), mid.y + rng.randf_range(-0.5, 0.5) * (b.size.y - 2.2))
			chip(st, at, Basis(Y, rng.randf() * TAU) * Basis(X, rng.randf_range(-0.5, 0.5)), Vector3(rng.randf_range(0.4, 0.8), 0.7, 2.0))
	k.done()

static func chip(st: SurfaceTool, at: Vector3, b: Basis, size: Vector3) -> void:   # one piece of metal, its underside left out
	var h := size / 2
	for f in [[Y, X, Z], [X, Y, Z], [-X, Y, Z], [Z, X, Y], [-Z, X, Y]]:
		var c := [[-1, -1], [1, -1], [1, 1], [-1, 1]].map(func(q): return [at + b * ((f[0] + f[1] * q[0] + f[2] * q[1]) * h), b * f[0], Vector2.ZERO])
		Joiner.quad(st, c[0], c[1], c[2], c[3])

# ---------- what carries them ----------

func frame() -> void:
	var k := Joiner.new(s)
	for q in [-1.0, 1.0]:
		var x: float = 240 + q * 44.5
		k.timber(s.oak_v, Vector3(6, 82, 6), Vector3(x, 41, -27), {r = 0.8, seed = q}); k.timber(s.oak_v, Vector3(6, 115, 6), Vector3(x, 57.5, -95), {r = 0.8, seed = q + 5})
		k.timber(s.oak, Vector3(4.6, 7, 41), LOW + Basis(X, LOW_TILT) * Vector3(q * 44.5, -4.6, 0), {rot = Basis(X, LOW_TILT), along = 2, r = 0.6}); k.timber(s.oak, Vector3(4.6, 7, 41), HIGH + Basis(X, HIGH_TILT) * Vector3(q * 44.5, -4.6, 0), {rot = Basis(X, HIGH_TILT), along = 2, r = 0.6})
		for y in [8, 60]: k.timber(s.oak, Vector3(4, 7, 64), Vector3(x, y, -61), {along = 2, r = 0.6})
		for y in [11, 63]:
			for z in [-27, -95]: k.pin(s.oak, Vector3(x + q * 3.0, y - 3, z), X * q, 0.8, 0.5)
		for i in 3: k.timber(s.oak, Vector3(3, 2.4, 66), Vector3(240 + q * 41, 17 + i * 15, -61), {along = 2, r = 0.3})   # runners
		# each side stands on a foot of its own, its toe run out in an ogee like the press's, and the one by the window is packed up with a chip where the floor falls away
		var toe := [Vector2(-104, 0), Vector2(-15, 0), Vector2(-15, 1.6)] + Joiner.crom([Vector2(-15.4, 2.1), Vector2(-18, 2.8), Vector2(-20.4, 4.8), Vector2(-22.4, 6.6)], 3) + [Vector2(-23.4, 7.0), Vector2(-98.6, 7.0)] + Joiner.crom([Vector2(-99.6, 6.6), Vector2(-101.4, 4.6), Vector2(-104, 2.6)], 3)
		toe = toe.map(func(v): return Vector2(-v.x, v.y)); toe.reverse()
		k.cutout(s.oak, toe, 8.4, Vector3(x, 0, 0), Basis(-Z, Y, X), 0.5, 2)
		# a bow under the upper rail
		k.apron(s.oak, 60.0, 9.0, 2.4, Vector3(x, 57.0, -61), Basis(-Z, Y, X), 2)
		# ledges that keep the cases from sliding down
	k.timber(s.oak, Vector3(94, 5.5, 2.6), LOW + Basis(X, LOW_TILT) * Vector3(0, -1.2, D / 2 + 3.0), {rot = Basis(X, LOW_TILT), r = 0.7}); k.timber(s.oak, Vector3(94, 5.0, 2.2), HIGH + Basis(X, HIGH_TILT) * Vector3(0, -1.6, D / 2 + 2.8), {rot = Basis(X, HIGH_TILT), r = 0.7})
	k.timber(s.oak, Vector3(84, 8, 3), Vector3(240, 106, -96), {r = 0.6}); k.timber(s.oak, Vector3(84, 4, 3), Vector3(240, 63.6, -27), {r = 0.6}); k.apron(s.oak, 83.0, 9.0, 2.4, Vector3(240, 62.2, -27))
	k.timber(s.oak_v, Vector3(9, 0.9, 6), Vector3(196, 0.3, -17), {r = 0.1, n = 1, k = 1, rot = Basis(Y, 0.3) * Basis(X, 0.06)})
	k.done()

## The rack below: three cases more, the top one left drawn out.
func rack() -> void:
	for i in 3:
		var g := Wood.group(s, 240 + [0.4, -0.5, 0.2][i], 19.4 + i * 15, -55.0 + [2.0, 0.0, 15.0][i]); g.scale = Vector3(0.86, 1, 1)
		if i == 2: case(g, lower(), 9, 0.7)
		else:   # only their fronts are seen
			var k := Joiner.new(g); k.timber(s.oak, Vector3(W + 4.4, 0.9, D), Vector3(0, -0.4, 0), {r = 0.2}); k.timber(s.oak, Vector3(W + 4.4, DEEP + 1.6, 1.7), Vector3(0, DEEP / 2 - 0.3, D / 2), {r = 0.4, seed = i * 3.0}); k.timber(s.oak_d, Vector3(W + 2, DEEP - 1, D - 3), Vector3(0, DEEP / 2 - 0.4, -1), {r = 0.2, n = 1}); k.done()
		var h := Joiner.new(g)   # drop handles
		for q in [-24.0, 24.0]:
			for e in [-3.4, 3.4]: h.nail(wrought, Vector3(q + e, 2.6, D / 2 + 1.0 + (0.7 if i == 2 else 0.0)), Z, 0.7)
			h.rod(wrought, Joiner.crom([Vector3(q - 3.4, 2.5, D / 2 + 2), Vector3(q - 3.0, 0.4, D / 2 + 2.6), Vector3(q, -0.4, D / 2 + 2.8), Vector3(q + 3.0, 0.4, D / 2 + 2.6), Vector3(q + 3.4, 2.5, D / 2 + 2)], 3), 0.36, 6)
		h.done()

# ---------- what lies on them ----------

## An iron composing-stick with a line begun in it, laid across the boxes.
func stick_in(low: Node3D) -> void:
	var o := Wood.group(low, -19, DEEP + 0.5, 11.5); o.rotation.y = 0.22; stick(o, metal, wrought, rng)
static func stick(o: Node3D, metal: Material, wrought: Material, rng: RandomNumberGenerator) -> void:
	var k := Joiner.new(o); var st := k.put(metal, 3)
	k.timber(wrought, Vector3(25, 0.35, 5.2), Vector3.ZERO, {r = 0.1, k = 1, n = 1}); k.timber(wrought, Vector3(25, 2.2, 0.35), Vector3(0, 1.0, 2.6), {r = 0.1, k = 1, n = 1, along = 0}); k.timber(wrought, Vector3(0.5, 2.2, 5.2), Vector3(12.3, 1.0, 0), {r = 0.1, k = 1, n = 1, along = 2})
	k.timber(wrought, Vector3(9, 0.4, 1.6), Vector3(-7.6, 1.2, 1.4), {r = 0.1, k = 1, n = 1}); k.timber(wrought, Vector3(0.6, 2.2, 5.0), Vector3(-3.2, 1.0, 0), {r = 0.1, k = 1, n = 1, along = 2})   # the slide, and the screw that holds it
	k.eared(wrought, Vector3(-8, 1.3, 1.4), Y, X, 0.55)
	var x := -2.6
	while x < 7.4: var w := rng.randf_range(0.34, 0.72); chip(st, Vector3(x + w / 2, 1.25 + (0.0 if rng.randf() < 0.8 else -0.35), 1.2), Basis(), Vector3(w - 0.07, 2.2, 1.5)); x += w
	k.done()

## A wooden galley on the capitals, with a page set and tied round with page-cord.
func galley_on(high: Node3D) -> void:
	var o := Wood.group(high, 28, DEEP + 0.9, 2.5); var k := Joiner.new(o); var st := k.put(metal, 3)
	k.timber(s.oak, Vector3(23, 1.0, 33), Vector3.ZERO, {r = 0.2, along = 2})
	for q in [-1.0, 1.0]: k.timber(s.oak, Vector3(1.5, 2.6, 33), Vector3(q * 11, 1.2, 0), {r = 0.3, along = 2})
	k.timber(s.oak, Vector3(22, 2.6, 1.5), Vector3(0, 1.2, 15.8), {r = 0.3})
	var z := 13.6
	for i in 13:
		var x := -9.0; var stop := 9.0 if i != 6 else 0.0; var word := rng.randi_range(2, 7)
		while x < stop:   # letter by letter, and a low space after every word
			var w := rng.randf_range(0.34, 0.66); word -= 1
			if word < 0: word = rng.randi_range(2, 7); x += 0.5; continue
			chip(st, Vector3(x + w / 2, 1.6 + rng.randf() * 0.12, z), Basis(), Vector3(w - 0.09, 2.1, 0.86)); x += w
		z -= 1.5
	k.timber(black, Vector3(18.4, 1.2, 13.6 - z), Vector3(0, 1.0, (13.6 + z) / 2 + 0.7), {r = 0.05, n = 1, k = 1, along = 0})
	var top := z + 0.4
	for y in [1.2, 1.9, 2.5]: k.rod(cord, [Vector3(-9.4, y, 14.4), Vector3(9.3, y + 0.1, 14.4), Vector3(9.4, y, top), Vector3(-9.3, y + 0.1, top), Vector3(-9.4, y + 0.2, 14.4)], 0.2, 5)
	k.rod(cord, Joiner.crom([Vector3(9.2, 2.6, top), Vector3(7, 2.9, top - 1.6), Vector3(3.4, 0.9, top - 3.0), Vector3(-1, 0.8, top - 2.4)], 4), 0.2, 5)
	k.done()

## The written copy, folded over a visorum: a lath pricked into the border of the case by an iron point, with a split stick across to mark the line.
func copy_on(high: Node3D) -> void:
	var o := Wood.group(high, -30, DEEP + 0.4, -D / 2 - 0.8); o.rotation = Vector3(-HIGH_TILT - 0.22, 0.12, 0); var k := Joiner.new(o)
	k.timber(s.oak, Vector3(2.4, 27, 0.7), Vector3(0, 12, 0), {r = 0.2}); var ink := Wood.mat({tone = 0.0})
	var leaf := func(a: float, b: float) -> Vector3: return Vector3((a - 0.5) * 17.0, 25.0 - b * 22.0, 0.8 + 0.5 * sin(b * 3.0) + 0.7 * pow(absf(a - 0.5) * 2.0, 2.0) * b)
	var st := k.put(s.pale, 7)
	for i in 6:
		for j in 6:
			var c := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]].map(func(q): return [leaf.call(q[0] / 6.0, q[1] / 6.0), Z, Vector2(q[1] * 3.6, q[0] * 2.8)])
			Joiner.quad(st, c[0], c[1], c[2], c[3])
	for i in 13:   # a running hand
		var x := 0.09; var end := 0.92 if i % 5 != 4 else 0.5
		while x < end:
			var w := minf(rng.randf_range(0.05, 0.16), end - x); var pts := []
			var n := maxi(int((w - 0.02) / 0.0075), 4)
			for q in n:   # small strokes up and down, and now and then a tall letter or a tail
				var tall := 0.030 if rng.randf() < 0.16 else 0.011
				pts.append(leaf.call(x + (w - 0.02) * q / (n - 1.0) + rng.randf_range(-0.002, 0.002), 0.08 + i * 0.066 + tall * rng.randf_range(0.6, 1.0) * (0.5 if q % 2 else -1.0)) + Z * 0.12)
			k.rod(ink, pts, 0.075, 3); x += w
	k.timber(s.oak, Vector3(20, 1.0, 0.6), Vector3(0, 11.8, 1.9), {rot = Basis(Z, 0.02), r = 0.2, n = 1, k = 1})
	k.done()

## The great stick of the first game, in which a word was set letter by letter (main.gd). Out of sight until it is wanted.
func old_stick() -> void:
	s.stick = Wood.group(s, 240, 92, -18); s.stick.rotation.x = 0.31; s.stick.visible = false
	for b in [[64, 1, 11, 0, 0, 0], [64, 5, 1, 0, 2, 5.4], [3, 6, 11, -31, 2.5, 0], [6, 4, 9, 27, 2.2, -0.6]]: Wood.box(s.stick, b[0], b[1], b[2], s.iron, b[3], b[4], b[5])
