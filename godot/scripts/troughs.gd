class_name Troughs
extends RefCounted
## The two troughs and what belongs to them: the one the paper is wetted in, and the one the forme is washed in with lye.
## Both are boxes of thick boards lined with sheet lead, which is turned over the inner edge of the rim and nailed. Sizes in centimetres.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const WET_LEVEL := 81.0; const LYE_LEVEL := 65.9
var s: Shop
var lead: ShaderMaterial; var lye: ShaderMaterial; var clean: ShaderMaterial; var bristle: ShaderMaterial; var spongy: ShaderMaterial; var stone: ShaderMaterial; var linen: ShaderMaterial

func _init(shop: Shop) -> void:
	s = shop
	lead = Wood.mat({square = true, tone = 0.95, lo = 0.02, side = 0.45, turn = 1.57, wob = 0.5, smoke = 0.34, stuff = 22.0})
	clean = water_of(0.0); lye = water_of(1.0); s.waters = {wet = clean, wash = lye}
	bristle = Wood.mat({tone = 1.5, lo = 0.05, side = 0.7, wob = 0.1}); spongy = Wood.mat({tone = 1.5, lo = 0.06, side = 0.8, wob = 0.9, smoke = 0.4, stuff = 21.0})
	stone = Wood.mat({tone = 1.4, lo = 0.08, side = 0.7, wob = 0.3, smoke = 0.3}); linen = Wood.mat({tone = 1.5, grain = 7, turn = 0.5, lo = 0.0, side = 0.6})
	wetting(); washing()

static func water_of(murk: float) -> ShaderMaterial: return Wood.mat({shader = preload("res://shaders/water.gdshader"), murk = murk, seed = murk * 17.0})

## A box of boards lined with lead, open above: half sizes inside, the floor's height, the rim's height, thickness of the boards.
func trough(k: Joiner, c: Vector3, hx: float, hz: float, y0: float, y1: float, th: float) -> void:
	var h := y1 - y0 + 3.0; var mid := (y0 + y1 - 3.0) / 2.0 - 0.15
	k.timber(s.oak, Vector3(hx * 2 + th * 2 + 1.6, 2.6, hz * 2 + th * 2 + 1.6), c + Y * (y0 - 1.7), {r = 0.5, amp = 0.1})
	for q in [-1.0, 1.0]:
		k.timber(s.oak, Vector3(hx * 2 + th * 2 + 3.0, h, th), c + Vector3(0, mid, q * (hz + th / 2)), {r = 0.5, seed = q + 4.0})   # the long sides run past the ends
		k.timber(s.oak, Vector3(th, h - 0.5, hz * 2), c + Vector3(q * (hx + th / 2), mid, 0), {r = 0.4, along = 2, seed = q + 9.0})
		# the lead: inner faces, and the rim turned over the edge of the boards
		k.timber(lead, Vector3(hx * 2, y1 - y0, 0.3), c + Vector3(0, (y0 + y1) / 2, q * (hz - 0.15)), {r = 0.05, n = 1, k = 1}); k.timber(lead, Vector3(0.3, y1 - y0, hz * 2), c + Vector3(q * (hx - 0.15), (y0 + y1) / 2, 0), {r = 0.05, n = 1, k = 1, along = 2})
		k.timber(lead, Vector3(hx * 2 + th * 1.1, 0.4, th * 0.62), c + Vector3(0, y1 + 0.02, q * (hz + th * 0.22)), {r = 0.19, amp = 0.12, n = 7}); k.timber(lead, Vector3(th * 0.62, 0.4, hz * 2 + th * 0.5), c + Vector3(q * (hx + th * 0.22), y1 + 0.05, 0), {r = 0.19, amp = 0.12, n = 6, along = 2})
		var n := int(hx * 2 / 9.0)
		for i in n + 1: k.nail(s.iron, c + Vector3(lerpf(-hx, hx, float(i) / n), y1 + 0.2, q * (hz + th * 0.3)), Y, 0.42)
		n = int(hz * 2 / 9.0)
		for i in range(1, n): k.nail(s.iron, c + Vector3(q * (hx + th * 0.3), y1 + 0.24, lerpf(-hz, hz, float(i) / n)), Y, 0.42)
		# an iron strap round each corner
		for e in [-1.0, 1.0]:
			var y := y0 + (y1 - y0) * 0.30
			k.timber(s.iron, Vector3(9, 2.4, 0.4), c + Vector3(e * (hx + th - 3.2), y, q * (hz + th + 0.15)), {r = 0.12, n = 1, k = 1}); k.timber(s.iron, Vector3(0.4, 2.4, 8), c + Vector3(e * (hx + th + 1.6), y, q * (hz + th - 3.8)), {r = 0.12, n = 1, k = 1, along = 2})
			k.nail(s.iron, c + Vector3(e * (hx + th - 6.0), y, q * (hz + th + 0.35)), Z * q, 0.5)
	k.timber(lead, Vector3(hx * 2, 0.3, hz * 2), c + Y * (y0 + 0.05), {r = 0.05, amp = 0.05, k = 1})

## Coopered of staves with a hoop above and below, two of the staves standing up to hold a rope.
func pail(k: Joiner, at: Vector3, r: float, h: float, full: float, w: ShaderMaterial, turn := 0.0) -> void:
	var n := 14; var b := Basis(Y, turn)
	for i in n:
		var t := TAU * i / n; var ear := i == 0 or i == n / 2; var o := Basis(Y, -t); var up := h + (6.5 if ear else 0.0)
		k.timber(s.oak_v, Vector3(1.3, up, TAU * r / n * 0.985), at + b * (o * Vector3(r * 0.95, up / 2, 0)), {rot = b * o * Basis(Z, -0.07), r = 0.25, along = 1, n = 1, k = 1, seed = float(i)})
	for y in [h * 0.2, h * 0.78]: var rr: float = r * (0.95 + 0.07 * (y / h - 0.5) * h / r) + 0.75; k.turn(s.iron, [Vector2(rr, y - 1.1), Vector2(rr + 0.35, y - 1.0), Vector2(rr + 0.45, y + 1.0), Vector2(rr + 0.1, y + 1.1)], at, b, 28, true)
	k.turn(s.oak_v, [Vector2(0, 0.8), Vector2(r * 0.9, 0.8)], at, b, 20)
	if full > 0.0: k.turn(w, [Vector2(r * 0.92, full), Vector2(0, full)], at, b, 24)
	var pts := [Vector3(-r - 0.6, h + 3.6, 0), Vector3(-r * 0.9, h + 5.4, r * 0.35), Vector3(-r * 0.5, h + 2.6, r * 0.86), Vector3(0, h + 1.4, r * 1.05), Vector3(r * 0.5, h + 2.6, r * 0.86), Vector3(r * 0.9, h + 5.4, r * 0.35), Vector3(r + 0.6, h + 3.6, 0)]
	k.rod(Wood.mat({tone = 1.1, lo = 0.0, side = 0.7, wob = 0.05}), Joiner.crom(pts, 4).map(func(v): return at + b * v), 0.65, 7)

func legs(k: Joiner, c: Vector3, hx: float, hz: float, h: float, th: float) -> void:   # splayed legs, joined low down
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			var top := c + Vector3(x * hx, h, z * hz); var foot := c + Vector3(x * (hx + 3.0), 0, z * (hz + 4.0)); var d := top - foot
			k.timber(s.oak_v, Vector3(th, d.length() + 0.5, th), (top + foot) / 2, {rot = Joiner.facing(d), along = 1, r = 0.8, seed = x * 3 + z})
		k.timber(s.oak, Vector3(th * 0.6, 7, hz * 2 + 5), c + Vector3(x * (hx + 2.1), h * 0.28, 0), {r = 0.5, along = 2}); k.timber(s.oak, Vector3(th * 0.7, 8, hz * 2 + 1), c + Vector3(x * hx, h - 4.2, 0), {r = 0.5, along = 2})
	k.timber(s.oak, Vector3(hx * 2 + 21, 4.6, th * 0.8), c + Vector3(0, h * 0.28 + 0.6, 0), {r = 0.6, sag = 0.3})   # it goes right through the rails, and a key is driven in behind them, so that the whole can be knocked apart and carried
	for x in [-1.0, 1.0]: k.timber(s.oak_v, Vector3(2.0, 13.0, 2.2), c + Vector3(x * (hx + 2.1 + th * 0.3 + 1.1), h * 0.28 + 1.4, 0.2 * x), {r = 0.35, along = 1, n = 1, rot = Basis(Vector3.BACK, 0.07 * x)})

# ---------- the paper ----------

func wetting() -> void:
	s.wet_g = Wood.group(s, Shop.WET.x, 0, Shop.WET.z); var g := s.wet_g; g.rotation.y = PI; var k := Joiner.new(g)
	# a bench of three boards that no longer lie quite level
	for i in 3: k.timber(s.oak, Vector3(170 + [0.0, 2.5, -1.0][i], 5, 17.2), Vector3(10 + [0.0, 0.6, -0.4][i], 70, (i - 1) * 17.5), {r = 0.8, amp = 0.16, seed = i * 5.0})
	legs(k, Vector3(10, 0, 0), 72, 19, 67.6, 7)
	var dark := Wood.mat({tone = 0.0})
	for x in [-1.0, 1.0]:   # the legs come up through the boards and are wedged there; an iron dog holds the boards together where they gape
		for z in [-1.0, 1.0]:
			k.timber(s.oak_v, Vector3(5.4, 0.5, 5.4), Vector3(10 + x * 71.6, 72.7, z * 18.6), {r = 0.2, along = 0, n = 1, k = 1}); k.timber(dark, Vector3(5.0, 0.2, 0.5), Vector3(10 + x * 71.6, 73.0, z * 18.6), {r = 0.05, n = 1, k = 1, rot = Basis(Vector3.UP, 0.2 * z)})
		k.rod(s.iron, [Vector3(10 + x * 80, 72.2, -13), Vector3(10 + x * 80, 73.3, -13), Vector3(10 + x * 80, 73.3, -4), Vector3(10 + x * 80, 72.2, -4)], 0.5, 6); k.rod(s.iron, [Vector3(10 + x * 79, 72.2, 4), Vector3(10 + x * 79, 73.3, 4), Vector3(10 + x * 79, 73.3, 13), Vector3(10 + x * 79, 72.2, 13)], 0.5, 6)
	trough(k, Vector3.ZERO, 30, 20, 74.6, 83.6, 2.4)
	# dry quires waiting their turn, no two quite square on each other
	for i in 9: k.timber(s.pale, Vector3(Shop.SHEET.y * 0.72, 0.84, Shop.SHEET.x), Vector3(-50 + fmod(i * 0.83, 0.9), 73.2 + i * 0.9, fmod(i * 0.7, 1.0)), {rot = Basis(Y, fmod(i * 0.013, 0.03) * (1 if i % 2 else -1)), r = 0.16, n = 2, k = 1, amp = 0.05})
	# below: two paper boards and the stone that is laid on the wetted heap overnight; a pail of clean water with a dipper
	for i in 2: k.timber(s.oak, Vector3(38, 2.2, 48), Vector3(62 + i * 1.5, 2.0 + i * 2.4, 2 - i * 2), {rot = Basis(Y, 0.05 + i * 0.09), r = 0.4, along = 2})
	k.timber(stone, Vector3(25, 11, 19), Vector3(60, 11.4, -1), {rot = Basis(Y, 0.3), r = 2.6, amp = 0.9, n = 4}); k.rod(s.iron, Joiner.crom([Vector3(-6, 16, -2), Vector3(-5, 21, -1), Vector3(5, 21, 1), Vector3(6, 16, 2)], 4).map(func(v): return Vector3(60, 0.6, -1) + Basis(Y, 0.3) * v), 0.7, 7)
	pail(k, Vector3(-34, 0, 34), 14, 25, 19.5, clean, 0.5)
	k.turn(s.oak, [Vector2(0, 0), Vector2(4.4, 0), Vector2(5.0, 6), Vector2(4.4, 6), Vector2(3.8, 0.8), Vector2(0, 0.8)], Vector3(-22, 73, -20), Basis(Z, 0.1), 16, true)   # the dipper, put down by the trough
	k.rod(s.oak, [Vector3(-18, 77, -21), Vector3(-1, 86.4, -23.5)], [1.0, 0.8], 7)
	k.done()
	Wood.plane(g, 59.6, 39.6, clean, 0, WET_LEVEL, 0)
	s.heap = Wood.group(g, 62, 73, 0); s.quire = Wood.group(g, -50, 84, 0)
	s.quire_ink = Wood.mat({tone = 1.9, ang = 0.8, wob = 0.1, lo = -0.15, side = 0.2, turn = 0.6})
	s.quire_m = Wood.box(s.quire, Shop.SHEET.y * 0.72, 1.4, Shop.SHEET.x, s.quire_ink)
	s.water = Wood.group(g, 0, WET_LEVEL + 0.3, 0)
	s.candle(g, 88, 72.5, -18)

# ---------- the forme ----------

func washing() -> void:
	s.wash_g = Wood.group(s, Shop.WASH.x, 0, Shop.WASH.z); var g := s.wash_g; var k := Joiner.new(g)
	legs(k, Vector3.ZERO, 36, 26, 60.4, 7.5)
	trough(k, Vector3.ZERO, 40.8, 32.8, 65.0, 79.6, 2.8)
	# the hole it is let out by, stopped with a wooden plug, and its lead spout over the slop pail
	k.turn(s.lead, [Vector2(2.6, 0.32), Vector2(0, 0.32)], Vector3(-33, 65, 25), Basis(), 14); k.turn(s.oak, [Vector2(1.9, 0), Vector2(2.3, 5), Vector2(1.6, 5.6), Vector2(0, 5.8)], Vector3(-33, 65, 25), Basis(X, 0.12), 12, true)
	k.turn(lead, [Vector2(2.3, 53), Vector2(2.1, 53), Vector2(2.4, 60), Vector2(3.6, 62.4)], Vector3(-33, 0, 25), Basis(), 14)
	pail(k, Vector3(-33, 0, 25), 12.5, 22, 15.0, lye, 2.2)
	# a jug of fresh lye on the board between the legs
	k.timber(s.oak, Vector3(30, 2, 40), Vector3(16, 23, 4), {r = 0.4, along = 2})
	k.turn(Wood.mat({tone = 0.7, lo = -0.03, side = 0.75, wob = 0.05}), [Vector2(0, 0), Vector2(5, 0), Vector2(8.8, 6), Vector2(9.2, 11), Vector2(6.4, 18), Vector2(4.2, 21), Vector2(5.0, 24), Vector2(4.2, 24), Vector2(3.6, 21)], Vector3(16, 24, 12), Basis(), 20)
	k.done()
	s.tub = Wood.plane(g, 81.2, 65.2, lye, 0, LYE_LEVEL, 0); s.tub.visible = false
	sponge(g, Vector3(17, 65.2, 14)); wrung_cloth()
	s.brush = Wood.group(g); s.lay_brush(); brush_in(s.brush)
	Troughs.stand(s, Vector3(-102, 0, 262)); s.candle(s, -102, 82, 262)
	# what is let out runs along a gully of stone and through the wall into the yard
	k = Joiner.new(g); for x in [-39.5, -26.5]: k.timber(s.stone_m, Vector3(5, 4, 60), Vector3(x, 1.4, 18), {r = 1.0, amp = 0.3})
	k.timber(Wood.mat({tone = 0.0}), Vector3(12, 14, 1), Vector3(-33, 7, 47.6), {r = 0.2, n = 1, k = 1}); k.done()

## A turned pillar on three feet with a round top for a candle.
static func stand(s: Shop, at: Vector3, h := 81.2) -> void:
	var k := Joiner.new(s)
	k.turn(s.oak, [Vector2(0, h - 1.8), Vector2(8.2, h - 1.8), Vector2(9.2, h - 1.0), Vector2(9.4, h - 0.2), Vector2(8.8, h + 0.3), Vector2(8.0, h), Vector2(0, h)], at, Basis(), 24)
	k.turn(s.oak_v, Joiner.baluster(3.7, 12, h - 1.6), at, Basis(), 16)
	for i in 3:
		var d := Vector3(cos(TAU * i / 3 + 0.5), 0, sin(TAU * i / 3 + 0.5))
		k.strip(s.oak_v, Joiner.crom([at + Y * 19 + d * 2, at + Y * 16 + d * 9, at + Y * 6 + d * 14, at + Y * 1.8 + d * 20], 4), d.cross(Y).normalized(), 3.0, 3.6, 0.6)
	k.done()

## Hog bristle set in rows through a beech stock with a waist to hold it by.
func brush_in(b: Node3D) -> void:
	var k := Joiner.new(b); var side := []
	for i in 9: var u := i / 8.0; side.append(Vector2(3.9 - 0.9 * exp(-pow((u - 0.5) * 5.0, 2.0)) - 1.7 * pow(absf(u - 0.5) * 2.0, 6.0), lerpf(-9.4, 9.4, u)))
	var out := side.duplicate(); var back := side.duplicate(); back.reverse()
	for v in back: out.append(Vector2(-v.x, v.y))
	k.cutout(s.oak, out, 2.5, Vector3(0, 4.7, 0), Basis(X, Z, -Y), 0.8, 2)
	k.timber(s.oak, Vector3(3.6, 1.6, 13), Vector3(0, 6.3, 0), {r = 0.75, along = 2, n = 3})
	for i in 4:
		for j in 9:
			var x := (i - 1.5) * 1.75; var z := (j - 4) * 2.0; var a := Vector3(x * 0.86, 3.6, z * 0.96)
			k.rod(bristle, [a, a + Vector3(x * 0.16 + 0.12 * sin(j * 7.0 + i), -3.5, z * 0.07)], [0.62, 0.95], 5)
	k.done()

func sponge(g: Node3D, at: Vector3) -> void:
	var o := Wood.group(g, at.x, at.y, at.z); var k := Joiner.new(o); var rng := RandomNumberGenerator.new(); rng.seed = 7
	var f := func(d: Vector3) -> Vector3: return Vector3(d.x * 7.4, maxf(d.y * 3.9 + 3.2, 0.0), d.z * 5.6) * (1.0 + 0.10 * sin(d.x * 5.0 + d.z * 3.0) + 0.07 * sin(d.z * 9.0 - d.y * 6.0))
	var st := k.put(spongy, 3); var n := 18; var v := func(i: int, j: int) -> Vector3: var t := TAU * i / n; var h := PI * j / 10.0; return Vector3(cos(t) * sin(h), cos(h), sin(t) * sin(h))
	for i in n:
		for j in 10:
			var c := [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]].map(func(q): var d: Vector3 = v.call(q[0], q[1]); return [f.call(d), d, Vector2.ZERO])
			Joiner.quad(st, c[0], c[1], c[2], c[3])
	for i in 60:
		var d := Vector3(rng.randfn(), absf(rng.randfn()) + 0.15, rng.randfn()).normalized(); var r := rng.randf_range(0.22, 0.62)
		k.turn(s.lead, [Vector2(r, 0.07), Vector2(0, 0.03)], f.call(d), Joiner.facing(Vector3(d.x / 7.4, d.y / 3.9, d.z / 5.6)), 7)
	k.done()

## A linen clout hung over the back of the trough to dry, its corner lower than the rest.
func wrung_cloth() -> void:
	var f := func(a: float, b: float) -> Vector3:
		var t := lerpf(-13.0, 23.0 + 5.0 * a, b); var d := absf(t); var q := 1.0 if t > 0 else -1.0; var fold := sin(a * 15.0 + 0.6) * 0.6 + sin(a * 31.0) * 0.25
		var drop := maxf(d - 2.2, 0.0)
		return Vector3((a - 0.5) * 25.0 * (1.0 - 0.10 * minf(drop / 10.0, 1.0)), 1.1 - drop - 0.05 * d, q * (minf(d, 2.2) + 0.3 + (0.5 + fold) * 0.9 * minf(drop / 6.0, 1.0)))
	s.surf(f, 40, 24, linen, Shop.WASH.x + 6, 79.6, Shop.WASH.z - 34.2, Vector2(25, 41))
