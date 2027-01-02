class_name Backroom
extends RefCounted
## What is in the room with the hearth, besides the fire and the blocks: the window over the table, the oak round the walls, the table
## where the order book lies open, and the things people who sit there have about them. House builds the walls. Sizes in centimetres:
## the room lies between x -470 and -236, z -75 and 185; the window wall is the far one in z, and whoever sits at the table looks at it.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const WIN := [-413.0, -313.0, 92.0, 170.0]   # the hole in the wall: from x, to x, from y, to y
const DEEP := 17.0                          # how far back the glass stands
const DADO := 89.0
const TOP := 78.0                           # the table's
var s: Shop; var hh: Household
var rng := RandomNumberGenerator.new()
var k: Joiner   # all that stands square in the room is joined into one piece for each material: there is less to draw
var oak: ShaderMaterial; var oak_v: ShaderMaterial; var iron: ShaderMaterial; var brass: ShaderMaterial; var bowl: ShaderMaterial; var clear: ShaderMaterial; var leafy: ShaderMaterial; var straw: ShaderMaterial; var black: ShaderMaterial; var dull: ShaderMaterial

func _init(shop: Shop, household: Household) -> void:
	s = shop; hh = household; rng.seed = 1647; oak = s.oak; oak_v = s.oak_v; iron = s.iron; brass = s.brass
	black = Wood.mat({tone = 0.0}); bowl = Wood.mat({tone = 0.95, lo = 0.0, side = 0.75, wob = 0.05}); clear = Wood.mat({tone = 1.2, lo = -0.05, side = 0.9, wob = 0.04, stuff = 23.0}); leafy = Wood.mat({tone = 0.5, lo = 0.15, side = 0.6, wob = 0.3}); straw = Wood.mat({tone = 1.0, lo = 0.02, side = 0.6, wob = 0.25})
	dull = Wood.mat({tone = 0.3, lo = 0.25, side = 0.5, wob = 0.05})
	k = Joiner.new(s); window(); walls(); table(); mantel(); hanging(); var all := k; order_book(); floor_(); k = all

# ---------- the window ----------

## Six lights of leaded glass in an oak frame, set back in the thickness of the wall, with a sill one can stand things on. One of the
## lower lights is an iron casement. Shutters of board are folded back on either hand: glass was dear, and the nights were cold.
func window() -> void:
	var x0: float = WIN[0]; var x1: float = WIN[1]; var y0: float = WIN[2]; var y1: float = WIN[3]; var zf := 185.0 + DEEP; var mx := (x0 + x1) / 2; var wide := x1 - x0; var g := Wood.group(s)
	# the thickness of the wall: plaster, splayed at the sides so that the light comes round, and oak above and below
	var splay := 5.0
	for q in [-1.0, 1.0]:
		var at := Vector3(mx + q * (wide / 2 - splay / 2 + 1.0), (y0 + y1) / 2, 185.0 + DEEP / 2)
		k.timber(s.back_m, Vector3(2.0, y1 - y0 + 2, DEEP + 2), at, {rot = Basis(Y, -q * atan2(splay, DEEP)), r = 0.2, n = 1, k = 1, along = 1})
	k.timber(oak, Vector3(wide + 22, 9, 7), Vector3(mx, y1 + 4.0, 183.4), {r = 1.0, amp = 0.35, n = 7}); k.timber(s.oak_d, Vector3(wide, 2, DEEP), Vector3(mx, y1 + 0.2, 185 + DEEP / 2), {r = 0.2, n = 2})
	k.timber(oak, Vector3(wide + 14, 3.6, DEEP + 11), Vector3(mx, y0 - 1.6, 185 + DEEP / 2 - 5.5), {r = 1.2, sag = 0.4, amp = 0.25, n = 8}); k.timber(oak, Vector3(wide + 6, 5, 3), Vector3(mx, y0 - 5.6, 182.6), {r = 0.8})   # the sill, with a strip under its lip
	# the frame: posts, two mullions and a transom, chamfered, and pegged where they meet
	var a := x0 + splay; var b := x1 - splay; var tr := y1 - 27.0; var w := (b - a - 2 * 4.6 - 2 * 5.0) / 3.0
	for x in [a + 2.3, b - 2.3]: k.timber(oak_v, Vector3(4.6, y1 - y0, 7.5), Vector3(x, (y0 + y1) / 2, zf), {r = 0.6})
	for y in [y0 + 2.4, y1 - 2.4]: k.timber(oak, Vector3(b - a, 4.8, 7.5), Vector3(mx, y, zf), {r = 0.6})
	for i in 2: k.timber(oak_v, Vector3(5.0, y1 - y0 - 4, 8.5), Vector3(a + 4.6 + w * (i + 1) + 5.0 * i + 2.5, (y0 + y1) / 2, zf - 0.4), {r = 1.5, amp = 0.2})
	k.timber(oak, Vector3(b - a - 4, 5.0, 8.0), Vector3(mx, tr, zf - 0.2), {r = 1.4, amp = 0.2})
	for i in 2: for y in [y0 + 2.4, tr, y1 - 2.4]: k.pin(oak, Vector3(a + 4.6 + w * (i + 1) + 5.0 * i + 2.5 + (0.8 if i else -0.8), y, zf - 4.6), -Z, 0.7, 0.5)
	for i in 3:
		var cx := a + 4.6 + w / 2 + i * (w + 5.0)
		for q in [[y0 + 4.8, tr - 2.5, 4.0], [tr + 2.5, y1 - 4.8, 1.5]]:
			var h: float = q[1] - q[0]; var cy: float = (q[0] + q[1]) / 2; var pw := w / 3.0; var ph: float = h / q[2]; var o := Vector3(cx, cy, zf + 0.6)
			var gm := House.glazed(pw, ph, 0.0); gm.set_shader_parameter("lift", 0.30); Wood.box(g, w, h, 0.8, gm, cx, cy, zf + 1.6, false); leads(k, o, w, h, pw, ph)
			if q[2] > 2.0:
				for y in [-0.25, 0.25]: k.rod(iron, [o + Vector3(-w / 2, y * h, -1.4), o + Vector3(w / 2, y * h, -1.4)], 0.42, 6)   # the bars the lead is tied to
			if i == 1 and q[2] > 2.0:   # the casement, with its turning catch
				for e in [-1.0, 1.0]: k.timber(iron, Vector3(1.7, h, 1.3), o + Vector3(e * (w / 2 - 0.9), 0, -1.7), {r = 0.2, n = 1, along = 1}); k.timber(iron, Vector3(w, 1.7, 1.3), o + Vector3(0, e * (h / 2 - 0.9), -1.7), {r = 0.2, n = 1})
				k.cutout(iron, [Vector2(-1.6, -3.6), Vector2(1.6, -3.6), Vector2(2.2, 0), Vector2(1.2, 4.6), Vector2(0, 6.0), Vector2(-1.2, 4.6), Vector2(-2.2, 0)], 0.5, o + Vector3(w / 2 - 1.2, -4, -2.6), Basis(), 0.15, 0)
				k.rod(iron, Joiner.crom([o + Vector3(w / 2 - 1.2, -4, -3), o + Vector3(w / 2 - 1.2, -4, -5.6), o + Vector3(w / 2 - 4.6, -4.6, -6.2), o + Vector3(w / 2 - 8.0, -7.4, -5.8), o + Vector3(w / 2 - 7.0, -9.0, -5.6)], 4), 0.55, 7)
	# the shutters: two boards each on ledges, their strap hinges to the window, a ring to pull them by
	for q in [-1.0, 1.0]:
		var wd := 42.0; var hx: float = mx + q * (wide / 2 + 5.0); var lean: float = 0.10 * q; var bs := Basis(Y, lean); var o := Vector3(hx, (y0 + y1) / 2, 180.0)
		for i in 3: k.timber(oak_v, Vector3(wd / 3 - 0.3, y1 - y0 + 4, 2.0), o + bs * Vector3(q * (wd / 3) * (i + 0.5), 0, 0.06 * (i % 2)), {rot = bs, r = 0.45, amp = 0.15, n = 6, seed = 30.0 + i + q * 4})
		for y in [-28.0, 28.0]:
			k.timber(oak, Vector3(wd - 4, 7, 1.8), o + bs * Vector3(q * wd / 2, y, -1.9), {rot = bs, r = 0.6, amp = 0.15})
			var strap := [Vector2(-3, -1.7), Vector2(25, -1.0), Vector2(28, -2.6), Vector2(33, 0), Vector2(28, 2.6), Vector2(25, 1.0), Vector2(-3, 1.7)]
			if q < 0.0: strap = strap.map(func(v): return Vector2(-v.x, v.y)); strap.reverse()
			k.cutout(dull, strap, 0.5, o + bs * Vector3(0, y, -3.7), bs, 0.12, 0)
			for i in 4: k.nail(iron, o + bs * Vector3(q * (3 + i * 7.5), y, -4.1), -Z, 0.7)
		k.rod(iron, Joiner.crom(range(0, 11).map(func(i): var t: float = TAU * i / 10; return o + bs * Vector3(q * (wd - 7) + sin(t) * 2.8, -4 + cos(t) * 2.8, -2.0)), 2), 0.45, 6)
	on_the_sill(Vector3(mx, y0 + 0.3, 185 + DEEP / 2 - 4))

## Lead for one light: bars both ways and a drop of solder where they cross.
func leads(k: Joiner, o: Vector3, w: float, h: float, wide: float, tall: float) -> void:
	var hw := w / 2; var hh_ := h / 2; var lead := black
	for q in [-1.0, 1.0]:
		var n := int(ceilf((hw + hh_ * wide / tall) / wide)) + 1; var g: float = q * wide / tall
		for i in range(-n, n + 1):
			var x0 := i * wide; var a := -hh_; var b := hh_
			for e in [-hw, hw]:
				var y: float = (e - x0) / g
				if (e > 0) == (g > 0): b = minf(b, y)
				else: a = maxf(a, y)
			if b - a > 1.0: k.rod(lead, [o + Vector3(x0 + g * a, a, 0), o + Vector3(x0 + g * b, b, 0)], 0.42, 5)
	for i in range(-8, 9):
		for j in range(-9, 10):
			var p := Vector2(i * wide / 2, j * tall / 2)
			if (i + j) % 2 == 0 and absf(p.x) < hw - 1 and absf(p.y) < hh_ - 1: k.nail(lead, o + Vector3(p.x, p.y, -0.3), -Z, 0.75)

func on_the_sill(o: Vector3) -> void:
	# rosemary in a pot, kept for the smell, and against the plague
	var p := o + Vector3(33, 0, 0); hh.pot(k, bowl, [[0, 0], [4.6, 0], [5.0, 0.8], [6.6, 9.0], [7.4, 9.4], [7.4, 11.0], [6.4, 11.0], [6.0, 9.4]], p); k.turn(leafy, [Vector2(6.1, 9.8), Vector2(0, 10.4)], p, Basis(), 14)
	for i in 15:
		var t := TAU * i / 15.0 * 2.4; var out := rng.randf_range(1.5, 6.5); var h := rng.randf_range(12, 23); var a := p + Vector3(cos(t) * 2.6, 10, sin(t) * 2.2); var tip := p + Vector3(cos(t) * (2.6 + out), 10 + h, sin(t) * (1.4 + out * 0.5)); var mid: Vector3 = a.lerp(tip, 0.5) + Vector3(-cos(t), 1.5, 0)
		var stem := Joiner.crom([a, mid, tip], 3); k.rod(leafy, stem, [0.34, 0.30, 0.26, 0.22, 0.2, 0.16, 0.1], 4)
		for n in int(h * 0.9):
			var u := 0.18 + 0.82 * n / (h * 0.9); var at: Vector3 = stem[mini(int(u * 6), 5)].lerp(stem[mini(int(u * 6) + 1, 6)], fposmod(u * 6, 1.0)); var d := Vector3(cos(n * 2.4), 0.75, sin(n * 2.4)); k.rod(leafy, [at, at + d * (1.9 - u * 0.7)], [0.26, 0.07], 3)
	# an hourglass: two glasses in a cage of turned wood, run half through
	var q := o + Vector3(-30, 0, 1); for y in [0.0, 15.4]: k.turn(oak, [Vector2(0, y), Vector2(4.6, y), Vector2(4.9, y + 0.7), Vector2(4.6, y + 1.4), Vector2(0, y + 1.4)], q, Basis(), 18)
	for i in 4: var t := TAU * i / 4 + 0.5; k.turn(oak, [Vector2(0.45, 1.4), Vector2(0.75, 4), Vector2(0.45, 7), Vector2(0.9, 8.4), Vector2(0.45, 9.8), Vector2(0.75, 12.8), Vector2(0.45, 15.4)], q + Vector3(cos(t) * 3.8, 0, sin(t) * 3.8), Basis(), 8)
	k.turn(clear, [Vector2(0.6, 1.4), Vector2(2.6, 2.4), Vector2(3.0, 4.6), Vector2(2.3, 6.8), Vector2(0.4, 8.4), Vector2(2.3, 10.0), Vector2(3.0, 12.2), Vector2(2.6, 14.4), Vector2(0.6, 15.4)], q, Basis(), 16)
	# a green bottle, and a stub in a pan that somebody went to bed by
	var gl: ShaderMaterial = Wood.mat({tone = 0.5, lo = 0.12, side = 0.85, wob = 0.04, stuff = 23.0})
	k.turn(gl, [Vector2(0, 0), Vector2(5.0, 0), Vector2(6.0, 1.6), Vector2(6.1, 6.0), Vector2(4.6, 9.6), Vector2(1.8, 12.4), Vector2(1.3, 18.0), Vector2(1.8, 18.3), Vector2(1.8, 19.3), Vector2(1.2, 19.4)], o + Vector3(13, 0, 3), Basis(), 20); k.turn(oak, [Vector2(1.1, 18.6), Vector2(1.2, 21.0), Vector2(0, 21.2)], o + Vector3(13, 0, 3), Basis(), 10)
	pan(k, o + Vector3(-10, 0, -1), 3.4, 2.4)

## A flat candlestick of brass with a ring to carry it by, and what is left of the candle.
func pan(k: Joiner, at: Vector3, left: float, turn_: float) -> void:
	k.turn(brass, [Vector2(0, 0), Vector2(6.4, 0), Vector2(7.6, 1.3), Vector2(7.2, 1.5), Vector2(6.0, 0.7), Vector2(2.4, 0.7), Vector2(1.7, 1.2), Vector2(1.6, 4.6), Vector2(2.1, 4.9), Vector2(1.5, 5.1)], at, Basis(), 22)
	var b := Basis(Y, turn_); k.rod(brass, Joiner.crom(range(0, 9).map(func(i): var t: float = TAU * i / 8; return at + b * Vector3(9.4 + cos(t) * 1.9, 1.4 + sin(t) * 1.9, 0)), 2), 0.35, 6)
	k.turn(hh.wax, [Vector2(1.35, 4.6), Vector2(1.3, 5 + left), Vector2(1.5, 5.3 + left), Vector2(0.6, 5.0 + left), Vector2(0, 5.0 + left)], at, Basis(), 12); k.rod(hh.black, [at + Y * (5.0 + left), at + Vector3(0.3, 6.6 + left, 0.2)], 0.14, 4)

# ---------- the walls ----------

## Oak as high as a chair's back: posts and rails with a board let in between, and over it the frame of the house with plaster between.
func wainscot(k: Joiner, from: Vector3, to: Vector3, out: Vector3, high := DADO) -> void:
	var run := to - from; var long := run.length(); var dir := run / long; var n := maxi(1, roundi(long / 33.0)); var w := long / n; var b := Basis(dir, Y, dir.cross(Y)); var rails := [[4.5, 11.0], [high * 0.52, 5.0], [high - 4.0, 6.0]]
	k.timber(s.oak_d, Vector3(long, high, 0.8), from + dir * long / 2 + out * 0.5 + Y * (high / 2 - 2), {rot = b, r = 0.05, n = 1, k = 1})
	for r in rails: k.timber(oak, Vector3(long, r[1], 2.6), from + dir * long / 2 + out * 1.6 + Y * r[0], {rot = b, r = 0.5, amp = 0.15, n = 6, seed = r[0] + from.x + from.z})
	for i in n + 1: k.timber(oak_v, Vector3(5.0, high - 4, 2.5), from + dir * clampf(w * i, 2.5, long - 2.5) + out * 1.55 + Y * (high / 2), {rot = b, r = 0.5, amp = 0.12, n = 4, seed = i * 2.0 + from.z, along = 1})
	for i in n:
		for r in 2:   # a raised field in each
			var y0: float = rails[r][0] + rails[r][1] / 2; var y1: float = rails[r + 1][0] - rails[r + 1][1] / 2; var h := y1 - y0
			k.timber(oak_v, Vector3(w - 11, h - 6, 1.2), from + dir * (w * (i + 0.5)) + out * 1.3 + Y * (y0 + h / 2), {rot = b, r = 0.55, n = 2, along = 1, seed = i * 5.0 + r})
		for r in rails: k.pin(oak, from + dir * clampf(w * i + 1.2, 2.5, long) + out * 2.9 + Y * (r[0] + 1.0), out, 0.45, 0.3)
	k.timber(oak, Vector3(long, 2.4, 4.6), from + dir * long / 2 + out * 2.4 + Y * (high + 0.6), {rot = b, r = 0.9, amp = 0.15, n = 7})   # the capping

func walls() -> void:
	var z1 := 185.0; var x0: float = WIN[0]; var x1: float = WIN[1]; var h := 224.0
	wainscot(k, Vector3(-470, 0, z1), Vector3(-236, 0, z1), -Z); wainscot(k, Vector3(-236, 0, -75), Vector3(-470, 0, -75), Z); wainscot(k, Vector3(-470, 0, 128), Vector3(-470, 0, z1), X); wainscot(k, Vector3(-236, 0, z1), Vector3(-236, 0, 142), -X)
	# the frame of the window wall: posts beside the window, one in the corner, a plate along the top, and two braces that grew bent
	for x in [x0 - 50.0, x1 + 50.0, -242.0]: k.timber(oak_v, Vector3(11, h - DADO, 7), Vector3(x, (h + DADO) / 2, z1 - 2), {r = 1.0, amp = 0.4, n = 7, seed = x})
	k.timber(oak, Vector3(232, 12, 8), Vector3(-353, 218, z1 - 2.5), {r = 1.1, amp = 0.4, n = 9})
	for x in [x0 + 6.0, x1 - 6.0]: k.timber(oak_v, Vector3(9, 34, 6), Vector3(x, 196, z1 - 2), {r = 0.9, amp = 0.3, seed = x})
	# behind the blocks
	for x in [-241.0, -392.0, -463.0]: k.timber(oak_v, Vector3(11, h - DADO, 7), Vector3(x, (h + DADO) / 2, -72.5), {r = 1.0, amp = 0.4, n = 7, seed = x + 4})
	k.timber(oak, Vector3(232, 12, 8), Vector3(-353, 218, -72), {r = 1.1, amp = 0.4, n = 9})
	var bent := func(at: Vector3, sgn: float) -> void:
		var o := []; for i in 9: var t := i / 8.0; o.append(Vector2(t * 62.0, pow(t, 1.5) * 92.0))
		for i in range(8, -1, -1): var t := i / 8.0; o.append(Vector2(t * 62.0 - 7.0, pow(t, 1.5) * 92.0 + 8.0 + 2.0 * sin(t * 3.0)))
		if sgn < 0.0: o = o.map(func(v): return Vector2(-v.x, v.y)); o.reverse()
		k.cutout(oak_v, o, 5.5, at, Basis(), 0.8, 1)
	bent.call(Vector3(-458, 112, -73), 1.0)
	# left of the chimney: a shelf with pewter stood along it, and a ballad nailed up under it
	var wall := -468.0; k.timber(oak, Vector3(17, 2.8, 50), Vector3(wall + 8, 166, 155), {r = 0.5, sag = 0.3, along = 2}); k.timber(oak, Vector3(1.2, 2.2, 50), Vector3(wall + 15.6, 168, 155), {r = 0.3, along = 2})
	for z in [136.0, 174.0]: hh.bracket(k, Vector3(wall, 164.6, z), X, 14, 15)
	for q in [[139.0, 9.6], [156.0, 11.0], [172.0, 8.4]]: dish(k, Vector3(wall + 5.4, 167.8 + q[1], q[0]), q[1], 0.28, X)
	hh.tankard(k, hh.pewter, hh.black, Vector3(wall + 11, 167.4, 147), 1.3, 0.8)
	k.timber(oak, Vector3(2.4, 7, 50), Vector3(wall, 104, 155), {r = 0.5, along = 2}); for z in [138.0, 155.0, 172.0]: k.rod(oak_v, [Vector3(wall + 1, 104, z), Vector3(wall + 8.5, 106.4, z)], [1.1, 1.3], 8)   # pegs
	k.rod(leafy, Joiner.crom([Vector3(wall + 7, 105, 138), Vector3(wall + 8, 96, 137), Vector3(wall + 7, 90, 138.4), Vector3(wall + 6, 96, 139.4), Vector3(wall + 7, 105, 138)], 3), 0.3, 5)
	var key := Vector3(wall + 7.4, 88, 138.2); k.rod(iron, [key + Y * 2, key - Y * 7], 0.5, 6); k.rod(iron, Joiner.crom(range(0, 9).map(func(i): var t: float = TAU * i / 8; return key + Vector3(0, 3.6 + cos(t) * 1.8, sin(t) * 1.8)), 2), 0.4, 6); k.timber(iron, Vector3(0.7, 2.6, 2.4), key - Y * 5.6 + Z * 1.3, {r = 0.15, n = 1})   # the key of the street door
	for q in [[Vector3(-466.4, 134, 168), 0.03, 0.62, "ages-of-man"], [Vector3(-286, 196, 180.4), -0.02, 0.50, "goat-ride"]]:
		var m := Clutter.sheet(s, q[0], 0.0, Clutter.print_of(q[3]), 1.4, 0); m.basis = (Basis(Y, PI / 2) if q[0].x < -460 else Basis(Y, PI)) * Basis(X, PI / 2) * Basis(Y, q[1]) * Basis.from_scale(Vector3.ONE * q[2])

## A pewter plate on edge, leaning back.
func dish(k: Joiner, at: Vector3, r: float, lean: float, out: Vector3) -> void:
	k.turn(hh.pewter, [Vector2(0, 1.0), Vector2(r * 0.60, 1.0), Vector2(r * 0.68, 1.6), Vector2(r * 0.96, 2.1), Vector2(r, 2.5), Vector2(r, 1.9), Vector2(r * 0.68, 0.8), Vector2(0, 0.2)], at, Joiner.facing((out + Y * lean).normalized()), 28, true)

# ---------- the table ----------

func table() -> void:
	var y := TOP
	# Brandt's old books to look things up in, a proof or two with its corrections, and ink
	hh.book(k, Vector3(-408, y + 2.9, 158), Household.flat(0.06), Vector3(5.8, 21, 29), hh.calf, true); hh.book(k, Vector3(-407, y + 8.0, 157), Household.flat(-0.10), Vector3(4.4, 18, 25), hh.vellum); hh.book(k, Vector3(-409, y + 11.9, 158), Household.flat(0.20), Vector3(3.4, 15, 20), hh.calf)
	for i in 3: hh.book(k, Vector3(-397 + i * 5.6, y, 164), Basis(Y, PI) * Basis(Z, -0.0 if i < 2 else 0.16), Vector3([5.0, 4.2, 3.6][i], [24, 21, 19][i], 15), [hh.calf, hh.calf, hh.vellum][i])
	k.turn(hh.pewter, [Vector2(0, 0), Vector2(8.6, 0), Vector2(8.8, 0.8), Vector2(8.0, 1.3), Vector2(3.6, 1.5), Vector2(3.3, 5.6), Vector2(4.0, 6.2), Vector2(3.0, 6.4), Vector2(2.7, 4.6)], Vector3(-371, y, 155), Basis(), 24); k.turn(hh.black, [Vector2(2.8, 5.0), Vector2(0, 5.0)], Vector3(-371, y, 155), Basis(), 14)
	feather(k, Vector3(-371, y + 4, 155), Vector3(-9, 23, 3)); feather(k, Vector3(-370.4, y + 4, 155.6), Vector3(7, 21, 5))
	feather(k, Vector3(-352.5, y + 0.9, 118), Vector3(-13, 0.9, 15)); k.turn(bowl, [Vector2(0, 0), Vector2(3.0, 0), Vector2(3.4, 1.4), Vector2(2.6, 4.6), Vector2(3.2, 5.4), Vector2(1.4, 5.1), Vector2(0, 4.9)], Vector3(-357, y, 160), Basis(), 18)   # one laid down, and the pounce to dry the ink with
	# a pair of spectacles that pinch the nose
	for q in [-1.0, 1.0]: k.rod(hh.black, Joiner.crom(range(0, 13).map(func(i): var t: float = TAU * i / 12; return Vector3(-374 + q * 2.9 + cos(t) * 2.2, y + 0.6, 112 + sin(t) * 2.2)), 2), 0.28, 5)
	k.rod(hh.black, Joiner.crom([Vector3(-375.1, y + 0.6, 113.6), Vector3(-374, y + 0.9, 115.0), Vector3(-372.9, y + 0.6, 113.6)], 3), 0.3, 5)
	tall_stick(k, Vector3(-312.5, y, 158)); hh.tankard(k, hh.pewter, hh.black, Vector3(-414, y, 124), 2.2, 0.95)
	for q in [[Vector3(-388, y + 0.2, 126), 2.96, 0.62, "dog-fight", 1], [Vector3(-394, y + 0.5, 130), 3.30, 0.62, "comet", 0]]:
		var m := Clutter.sheet(s, q[0], 0.0, Clutter.print_of(q[3]), 2.6, q[4]); m.basis = Basis(Y, q[1]) * Basis.from_scale(Vector3(q[2], 1, q[2]))

## A goose quill: a pale stem and a vane on either hand, one broader than the other.
func feather(k: Joiner, a: Vector3, d: Vector3) -> void:
	var side := d.cross(Vector3(0.2, 0, 1)).normalized() if absf(d.y) > 4.0 else d.cross(Y).normalized()
	k.rod(hh.wax, [a, a + d * 0.6, a + d], [0.32, 0.25, 0.1], 5); var us := [0.34, 0.46, 0.60, 0.76, 0.92, 1.03]; var ws := [0.25, 0.9, 1.15, 1.05, 0.65, 0.08]
	for e in [-1.0, 1.0]: Household.skin(k, hh.linen, range(6).map(func(i): var c: Vector3 = a + d * us[i]; var w: float = ws[i] * (1.7 if e > 0 else 0.9); return [c, c + side * e * w * 0.55 + d * 0.006, c + side * e * w + d * 0.02]))

func tall_stick(k: Joiner, at: Vector3) -> void:   # a turned brass candlestick with half a candle in it
	k.turn(brass, [Vector2(0, 0), Vector2(6.6, 0), Vector2(6.8, 0.8), Vector2(5.8, 1.8), Vector2(3.0, 2.8), Vector2(1.6, 4.2), Vector2(2.6, 5.4), Vector2(1.5, 6.6), Vector2(1.1, 10.0), Vector2(1.9, 11.4), Vector2(1.2, 12.6), Vector2(1.6, 16.2), Vector2(2.8, 16.8), Vector2(2.8, 17.4), Vector2(1.5, 17.5)], at, Basis(), 24)
	k.turn(hh.wax, [Vector2(1.35, 17.0), Vector2(1.3, 26.0), Vector2(1.55, 26.4), Vector2(0.5, 26.0), Vector2(0, 26.0)], at, Basis(), 12); k.rod(hh.black, [at + Y * 26.0, at + Vector3(0.3, 27.8, 0)], 0.15, 4)
	k.rod(hh.wax, [at + Vector3(1.4, 26.2, 0.2), at + Vector3(1.55, 22, 0.3), at + Vector3(1.5, 19.4, 0.3)], [0.3, 0.42, 0.25], 5)

## The order book, open at this week, toward whoever sits at the table: the left leaf full and mostly struck out, the right half written.
const BOOK := Vector3(-336, TOP, 134)
func order_book() -> void:
	var g := Wood.group(s, BOOK.x, BOOK.y, BOOK.z); g.rotation.y = PI + 0.07; k = Joiner.new(g); var w := 23.0; var h := 33.0
	for q in [-1.0, 1.0]:
		k.timber(hh.calf, Vector3(w + 1.4, 0.7, h + 1.6), Vector3(q * (w + 1.4) / 2, 0.4, 0), {r = 0.25, n = 2, amp = 0.05}); var o := []
		for i in 11: var u := i / 10.0; o.append(Vector2(q * u * w, lift(u) - 0.12))
		o.append(Vector2(q * w, 0.8)); o.append(Vector2(0, 0.8))
		if q < 0: o.reverse()
		k.cutout(s.pale, o, h - 0.5, Vector3.ZERO, Basis(), 0.02, 0)
	for y in [-9.0, 9.0]: k.timber(hh.calf, Vector3(6, 0.5, 1.6), Vector3(w + 4.2, 0.5, y), {r = 0.15, n = 1, rot = Basis(Y, y * 0.02)})   # the ties, undone
	k.done(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var f := func(a: float, b: float) -> Vector3: var x := (a - 0.5) * 2.0; return Vector3(x * w, lift(absf(x)) + 0.05 + (0.5 * pow(maxf(x, 0.0), 6.0) * pow(1.0 - b, 2.0)), (b - 0.5) * h)
	for i in 28: for j in 6: for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
		var a := float(i + q[0]) / 28; var b := float(j + q[1]) / 6; var p: Vector3 = f.call(a, b); st.set_normal(((f.call(a, b + 0.02) - p) as Vector3).cross(f.call(a + 0.01, b) - p).normalized()); st.set_uv(Vector2(a, b)); st.add_vertex(p * Wood.CM)
	Wood.add(g, st.commit(), Clutter.print_of("order-book"), Vector3.ZERO)
	k = Joiner.new(g); k.rod(hh.calf, Joiner.crom([Vector3(0.4, 3.0, -h / 2), Vector3(0.9, 2.2, 0), Vector3(1.6, 2.4, h / 2), Vector3(3.0, 0.5, h / 2 + 5), Vector3(2.4, 0.3, h / 2 + 9)], 4), 0.28, 5); k.done()   # a lace to keep the place
static func lift(u: float) -> float: return 1.7 + 1.9 * smoothstep(0.0, 0.16, u) - 1.3 * smoothstep(0.14, 1.0, u)

# ---------- over the fire, overhead, underfoot ----------

## Paper under the blocks, in its wrappers, on boards to keep it from the damp of the floor.
func heaps(c: Clutter) -> void:
	for i in 3:
		var at := Vector3(-362 + i * 52, 0, -54); k.timber(oak, Vector3(49, 3, 38), at + Y * 5, {r = 0.4}); var y := 6.6
		for n in [5, 7, 3][i]: var h: float = 7.6 + (n * 5 + i * 3) % 4 * 0.5; c.ream(k, at + Vector3(rng.randf_range(-0.8, 0.8), y, rng.randf_range(-0.6, 0.6)), rng.randf_range(-0.05, 0.05), h); y += h + 0.2
	k.done()

func mantel() -> void:
	var x := -431.0; var y := 142.9
	for q in [[-22.0, 12.5], [4.0, 14.5], [30.0, 12.5]]: dish(k, Vector3(x - 1.5, y + q[1], q[0]), q[1], 0.20, X)
	hh.greybeard(k, Vector3(x + 2, y, 52), 1.1, 1.0); hh.pot(k, bowl, [[0, 0], [5, 0], [6.6, 3], [6.4, 8], [4.6, 11.4], [5.4, 13], [4.7, 13], [4.0, 10]], Vector3(x + 2, y, 84), 0.9, [[4.6, 11.4], [8.2, 11.6], [9.0, 7.6], [6.2, 4.4]])
	tall_stick(k, Vector3(x + 4, y, -34)); tall_stick(k, Vector3(x + 4, y, 120))
	k.timber(oak, Vector3(3.0, 9, 172), Vector3(x + 10.2, y - 7.5, 43), {r = 0.6, amp = 0.2, along = 2, n = 8})   # a moulded edge to the shelf
	var dags := [Vector2(85, 0), Vector2(-85, 0), Vector2(-85, -1.5)]
	for i in 17:
		for a in 6: var t := PI * a / 5.0; dags.append(Vector2(-85 + (i + 0.5) * 10.0 - cos(t) * 4.4, -1.5 - sin(t) * 3.4))
	dags.append(Vector2(85, -1.5)); k.cutout(oak, dags, 1.2, Vector3(x + 11.0, y - 11.6, 43), Basis(-Z, Y, X), 0.2, 0)

func hanging() -> void:
	# herbs drying from the beam, heads down; onions in a rope
	for q in [[Vector3(-430, 222, 84), 15.0], [Vector3(-430, 222, 108), 19.0], [Vector3(-430, 222, -18), 17.0]]:
		var o: Vector3 = q[0]; k.rod(hh.cord, [o + Y * 2, o - Y * 7], 0.25, 4); k.turn(hh.cord, [Vector2(1.2, -8.6), Vector2(1.5, -7.6), Vector2(1.2, -6.6)], o, Basis(), 8)
		for i in 26:
			var t := i * 2.4; var w := sqrt(i / 26.0) * 6.4; var h: float = q[1] * rng.randf_range(0.8, 1.15); var a := o - Y * 7; var e := o + Vector3(cos(t) * w, -7 - h, sin(t) * w); k.rod(leafy, [a + Vector3(cos(t), 4.5, sin(t)) * 0.8, a, a.lerp(e, 0.5) + Vector3(cos(t), 0, sin(t)) * 0.9, e], [0.12, 0.2, 0.2, 0.5], 4)
			for n in 4: var at := a.lerp(e, 0.45 + n * 0.16); k.rod(leafy, [at, at + Vector3(cos(t + n * 2.0) * 1.9, -1.5, sin(t + n * 2.0) * 1.9)], [0.45, 0.06], 3)
	var r := Vector3(-290, 222, 150); k.rod(hh.cord, [r + Y * 2, r - Y * 40], 0.4, 5)
	for i in 15: var t := i * 2.2; var at := r + Vector3(cos(t) * 3.4, -8 - i * 2.3, sin(t) * 3.4); k.turn(hh.crust, [Vector2(0, -2.5), Vector2(1.6, -2.3), Vector2(2.8, -0.6), Vector2(2.4, 1.1), Vector2(0.7, 2.3), Vector2(0.3, 3.8), Vector2(0, 3.9)], at, Basis(Z, -0.5 * cos(t)) * Basis(X, 0.5 * sin(t)), 12)

## A mat of plaited rushes before the fire, as on every floor that had none of the new carpets; a footstool by the chair.
func floor_() -> void:
	var g := Wood.group(s, -366, 0, 30); g.rotation.y = 0.06; k = Joiner.new(g)
	for i in 15:
		var z := (i - 7) * 7.0
		for j in 16: k.timber(straw, Vector3(6.6, 1.0, 2.6), Vector3((j - 7.5) * 5.2 + (2.6 if i % 2 else 0.0), 0.9 + 0.12 * (j % 2), z + (1.6 if j % 2 else -1.6)), {rot = Basis(Y, 0.62 if j % 2 else -0.62), r = 0.45, n = 1, k = 1})
	for q in [-1.0, 1.0]: k.rod(straw, [Vector3(-44, 1.0, q * 53), Vector3(0, 1.1, q * 53.4), Vector3(44, 1.0, q * 53)], 0.9, 6); k.rod(straw, [Vector3(q * 44, 1.0, -53), Vector3(q * 44.5, 1.1, 0), Vector3(q * 44, 1.0, 53)], 0.9, 6)
	k.done()
