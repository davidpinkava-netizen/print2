class_name House
extends RefCounted
## The building: floor, walls, posts and beams, the windows, a brick hearth with its fire, and an open door to the back room.
## Timber houses in London had chimneys of brick: wooden ones were forbidden. Sizes in centimetres; the shop lies between x -230 and 338, z -148 and 298.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const DOOR := [62.0, 138.0, 196.0]        # from z, to z, how high
const HEARTH := [-64.0, 48.0, -196.0]     # the chimney breast: from z, to z, how far it stands into the room
const MOUTH := [-48.0, 32.0, 90.0]        # where the fire burns: from z, to z, how high
const FAR := -470.0                       # the end of the back room
var s: Shop
var brick: ShaderMaterial; var soot: ShaderMaterial; var iron: ShaderMaterial; var ember: ShaderMaterial; var ash: ShaderMaterial; var lead: ShaderMaterial; var fr: ShaderMaterial; var white: ShaderMaterial
var pewter: ShaderMaterial; var clay: ShaderMaterial; var bark: ShaderMaterial; var black: ShaderMaterial; var herb: ShaderMaterial
var rng := RandomNumberGenerator.new()

func _init(shop: Shop) -> void:
	s = shop; rng.seed = 1666
	brick = Wood.mat({tone = 0.8, lo = 0.02, side = 0.35, wob = 0.25, smoke = 0.2, stuff = 25.0}); soot = Wood.mat({tone = 0.3, lo = 0.4, side = 0.3, wob = 0.3, stuff = 25.0}); ember = Wood.mat({tone = 0.9, stuff = 26.0})
	iron = Cases.wrought_iron(); ash = Wood.mat({tone = 1.1, lo = 0.05, side = 0.5, wob = 0.5}); lead = Wood.mat({tone = 0.0}); fr = Wood.mat({square = true, tone = 1.4}); white = Wood.mat({tone = 1.5, lo = 0.0, side = 0.6})
	pewter = Wood.mat({tone = 0.9, lo = -0.06, side = 0.85, wob = 0.04, stuff = 20.0}); clay = Wood.mat({tone = 0.7, lo = -0.03, side = 0.75, wob = 0.05}); bark = Wood.mat({tone = 0.6, lo = 0.12, side = 0.7, wob = 0.5}); black = Wood.mat({tone = 0.0}); herb = Wood.mat({tone = 0.6, lo = 0.15, side = 0.6, wob = 0.3})
	shell(); timbers(); windows(); hearth(); fire(); door(); back_room(); seat(); bare_patch()

# ---------- floor, walls, timbers ----------

func shell() -> void:
	var wall := Shop.plaster(); s.wall_m = wall; Shop.floor_boards(s, 580, 480, 54, 60, 27.0)
	s.left_m = Shop.plaster(); s.shade(0.0)   # by day the far side of the room lies in shade, so that the pale press stands out against it
	var up := func(z0: float, z1: float, y0: float, y1: float) -> void: Wood.box(s, 4, y1 - y0, z1 - z0, s.left_m, -232, (y0 + y1) / 2, (z0 + z1) / 2)
	up.call(-180.0, MOUTH[0], -5.0, 265.0); up.call(MOUTH[0], MOUTH[1], MOUTH[2], 265.0); up.call(MOUTH[1], DOOR[0], -5.0, 265.0); up.call(DOOR[0], DOOR[1], DOOR[2], 265.0); up.call(DOOR[1], 300.0, -5.0, 265.0)
	# the right wall, with the window the sun comes in by: high up, nearer us than the case
	Wood.box(s, 4, 161, 480, wall, 340, 75.5, 60); Wood.box(s, 4, 39, 480, wall, 340, 245.5, 60)
	Wood.box(s, 4, 70, 312, wall, 340, 191, -24); Wood.box(s, 4, 70, 88, wall, 340, 191, 256)
	Wood.box(s, 158, 270, 4, s.left_m, -157, 130, -150); Wood.box(s, 342, 270, 4, wall, 173, 130, -150)
	Wood.box(s, 80, 130, 4, wall, -38, 60, -150); Wood.box(s, 80, 60, 4, wall, -38, 236, -150)
	Wood.box(s, 580, 270, 4, wall, 54, 130, 300)

func timbers() -> void:
	var k := Joiner.new(s)
	for i in 5:
		for z in [-145.0, 295.0]: k.timber(s.oak_v, Vector3(12, 262, 8), Vector3(-200 + i * 125, 130, z), {r = 1.0, amp = 0.35, n = 7, seed = i * 3.0 + z})
	for z in [-90.0, 55.0, 145.0, 225.0]: k.timber(s.oak_v, Vector3(8, 262, 12), Vector3(-226, 130, z), {r = 1.0, amp = 0.35, n = 7})
	for i in 4: k.timber(s.oak_v, Vector3(8, 262, 12), Vector3(334, 130, -90 + i * 105), {r = 1.0, amp = 0.35, n = 7})
	for z in [-144.0, 294.0]: k.timber(s.oak, Vector3(578, 12, 8), Vector3(54, 122, z), {r = 0.9, amp = 0.3, n = 12})
	k.timber(s.oak, Vector3(10, 13, 90), Vector3(-226, 202, 100), {r = 1.0, amp = 0.3})   # the head of the door
	for x in [-200.0, -75.0, 50.0, 175.0, 300.0]: k.pin(s.oak, Vector3(x - 2, 124, -139.8), Z, 1.1, 0.7); k.pin(s.oak, Vector3(x + 2.4, 120, -139.8), Z, 1.1, 0.7)   # pegged where they cross
	for z in [57.0, 143.0]: k.pin(s.oak, Vector3(-220.8, 202, z), X, 1.1, 0.7)
	for i in 8: k.timber(s.oak_d, Vector3(16, 16, 480), Vector3(-200 + i * 74, 236, 60), {r = 2.0, amp = 0.4, n = 9})
	k.done(); Wood.box(s, 580, 4, 480, s.oak_d, 54, 247, 60, false)

# ---------- windows ----------

## Diamond panes in lead: every bar ends at the frame, with a drop of solder where two cross. o: the middle, u and v: across and up.
func leads(k: Joiner, o: Vector3, u: Vector3, v: Vector3, w: float, h: float, wide := 13.0, tall := 18.0) -> void:
	var hw := w / 2; var hh := h / 2; var out := u.cross(v)
	for q in [-1.0, 1.0]:
		var n := int(ceilf((hw + hh * wide / tall) / wide)) + 1
		for i in range(-n, n + 1):
			var x0 := i * wide; var a := -hh; var b := hh; var g: float = q * wide / tall      # x = x0 + g y
			for side in [-hw, hw]:
				var y: float = (side - x0) / g
				if (side > 0) == (g > 0): b = minf(b, y)
				else: a = maxf(a, y)
			if b - a > 1.0: k.rod(lead, [o + u * (x0 + g * a) + v * a, o + u * (x0 + g * b) + v * b], 0.5, 5)
	for i in range(-9, 10):
		for j in range(-9, 10):
			var p := Vector2(i * wide / 2, j * tall / 2)
			if (i + j) % 2 == 0 and absf(p.x) < hw - 1 and absf(p.y) < hh - 1: k.nail(lead, o + u * p.x + v * p.y + out * 0.3, out, 0.95)

func windows() -> void:
	s.glass_m = Wood.mat({glow = 3.0, lo = 0.74, ang = 0.5})
	# behind the press: two lights in an oak frame, one of them a casement of iron
	var g := Wood.group(s, -40, 168, -142); var k := Joiner.new(g); Wood.box(g, 76, 74, 1, s.glass_m, 0, 0, -8, false)
	for q in [-1.0, 1.0]:
		k.timber(fr, Vector3(86, 6, 9), Vector3(0, q * 39, 2), {r = 0.6}); k.timber(fr, Vector3(6, 74, 9), Vector3(q * 40, 0, 2), {r = 0.6}); leads(k, Vector3(q * 19, 0, 0), X, Y, 33, 72)
		for y in [-12.0, 12.0]: k.rod(iron, [Vector3(q * 2.5, y, 1.6), Vector3(q * 37, y, 1.6)], 0.4, 6)   # the bars the lead is tied to
	k.timber(fr, Vector3(5, 73, 8), Vector3(0, 0, 2), {r = 0.6})
	for x in [4.0, 35.5]: k.timber(iron, Vector3(1.8, 70, 1.2), Vector3(x, 0, 2.6), {r = 0.2, n = 1})
	for y in [-34.5, 34.5]: k.timber(iron, Vector3(32, 1.8, 1.2), Vector3(19.7, y, 2.6), {r = 0.2, n = 1})
	k.rod(iron, Joiner.crom([Vector3(5, -6, 3), Vector3(6, -6, 5.4), Vector3(9, -7, 5.8), Vector3(12, -10, 5.4), Vector3(11, -12, 5.2)], 3), 0.5, 6)   # its catch
	k.timber(s.oak, Vector3(94, 3, 15), Vector3(0, -43.4, 5), {r = 0.6, sag = 0.2}); k.done()
	# the window of the sun
	g = Wood.group(s, 339, 191, 172); k = Joiner.new(g); Wood.box(g, 1, 70, 80, s.glass_m, 8, 0, 0, false)
	for q in [-1.0, 1.0]: k.timber(fr, Vector3(9, 6, 90), Vector3(0, q * 36, 0), {r = 0.6}); k.timber(fr, Vector3(9, 68, 6), Vector3(0, 0, q * 41), {r = 0.6}); leads(k, Vector3(2, 0, q * 20), Z, Y, 35, 65, 15.0, 21.0)
	k.timber(fr, Vector3(7, 67, 4.5), Vector3.ZERO, {r = 0.5}); k.done()
	s.paper_window()

# ---------- the hearth ----------

func hearth() -> void:
	var z0: float = HEARTH[0]; var z1: float = HEARTH[1]; var f: float = HEARTH[2]; var m0: float = MOUTH[0]; var m1: float = MOUTH[1]; var h: float = MOUTH[2]; var k := Joiner.new(s); var d := f + 230.0
	# the breast, up to the ceiling; the mouth goes on through the wall
	for q in [[z0, m0], [m1, z1]]: k.timber(brick, Vector3(d, h, q[1] - q[0]), Vector3(f - d / 2, h / 2, (q[0] + q[1]) / 2), {r = 0.5, n = 1, k = 1})
	k.timber(brick, Vector3(d, 240 - h, z1 - z0), Vector3(f - d / 2, (240 + h) / 2, (z0 + z1) / 2), {r = 0.5, n = 1, k = 1})
	k.timber(soot, Vector3(4, h + 8, m1 - m0 + 8), Vector3(-259, h / 2, (m0 + m1) / 2), {r = 0.1, n = 1, k = 1})
	for z in [m0 - 1.0, m1 + 1.0]: k.timber(soot, Vector3(61.4, h, 2.4), Vector3(-227.6, h / 2, z + (0.8 if z < 0 else -0.8)), {r = 0.1, n = 1, k = 1})
	k.timber(soot, Vector3(61, 2, m1 - m0), Vector3(-227.6, h - 0.6, (m0 + m1) / 2), {r = 0.1, n = 1, k = 1})
	# the hearthstones, worn, a hand's breadth above the boards
	for i in 3: var w := (z1 - z0) / 3; k.timber(s.stone_m, Vector3(96, 5, w - 0.7), Vector3(-212, 1.4 + 0.3 * (i % 2), z0 + w * (i + 0.5)), {r = 1.2, amp = 0.3, along = 2})
	# a great oak beam over the mouth, scorched beneath, and the shelf on it
	k.timber(s.oak, Vector3(9, 19, z1 - z0 + 8), Vector3(f - 1.0, h + 8.6, (z0 + z1) / 2), {r = 1.6, amp = 0.5, n = 7}); k.timber(s.oak_v, Vector3(20, 3.4, z1 - z0 + 16), Vector3(f + 5, h + 20, (z0 + z1) / 2), {r = 0.7, sag = 0.4, n = 6})
	for z in [z0 + 6, z1 - 6]: k.pin(s.oak, Vector3(f + 3.6, h + 9, z), X, 1.2, 0.8)
	var y := h + 21.9; var hh := Household.tankard
	hh.call(k, pewter, black, Vector3(f + 6, y, 38), 0.6, 0.85); charger(k, Vector3(f + 1.8, y + 12.2, 14), 12.0, 0.17); charger(k, Vector3(f + 3.4, y + 9.4, 29), 9.2, 0.2)
	k.turn(clay, [Vector2(0, 0), Vector2(5, 0), Vector2(6.4, 3), Vector2(6.0, 9), Vector2(4.2, 12), Vector2(4.8, 13), Vector2(4.0, 13), Vector2(3.6, 11)], Vector3(f + 6, y, -30), Basis(), 20); k.turn(s.oak, [Vector2(4.4, 13), Vector2(4.2, 14.4), Vector2(1, 14.8), Vector2(1.1, 16.4), Vector2(0, 16.8)], Vector3(f + 6, y, -30), Basis(), 14)   # the tobacco
	k.turn(iron, [Vector2(6, 0), Vector2(5.4, 0.8), Vector2(1.2, 1.4), Vector2(1.0, 9), Vector2(3.0, 9.6), Vector2(1.4, 10.4), Vector2(1.4, 12), Vector2(0, 12)], Vector3(f + 6, y, -52), Basis(), 14); k.turn(white, [Vector2(1.2, 12), Vector2(1.1, 18), Vector2(0.2, 18.2), Vector2(0.15, 19.4), Vector2(0, 19.4)], Vector3(f + 6, y, -52), Basis(), 10)
	# the iron plate behind the fire, cast with a crown, and its dogs
	k.cutout(iron, [Vector2(-24, 0), Vector2(24, 0), Vector2(24, 40), Vector2(17, 47), Vector2(9, 49), Vector2(5, 55), Vector2(-5, 55), Vector2(-9, 49), Vector2(-17, 47), Vector2(-24, 40)], 2.4, Vector3(-254, 4, -8), Basis(-Z, Y, X) * Basis(X, 0.05), 0.5, 1)
	for q in [-1.0, 1.0]:
		var z: float = -8 + q * 19; k.rod(iron, [Vector3(-246, 13, z), Vector3(-210, 13, z)], 1.0, 6); k.timber(iron, Vector3(2.2, 9, 2.2), Vector3(-245, 8.6, z), {r = 0.3, n = 1})
		k.turn(iron, Joiner.baluster(2.4, 0, 27), Vector3(-209, 9, z), Basis(), 12); k.turn(iron, [Vector2(0, 0), Vector2(1.6, 0.4), Vector2(2.6, 2.4), Vector2(1.8, 4.6), Vector2(0, 5.2)], Vector3(-209, 35.4, z), Basis(), 12)
		k.rod(iron, Joiner.crom([Vector3(-209, 11, z), Vector3(-208.4, 9, z + 3), Vector3(-208, 5, z + 6.4), Vector3(-207.6, 4.2, z + 8)], 3), 0.9, 6); k.rod(iron, Joiner.crom([Vector3(-209, 11, z), Vector3(-208.4, 9, z - 3), Vector3(-208, 5, z - 6.4), Vector3(-207.6, 4.2, z - 8)], 3), 0.9, 6)
	# the lye kettle on its hook and ratchet
	k.rod(iron, [Vector3(-234, 89, -8), Vector3(-234, 66, -8)], 0.7, 6); k.timber(iron, Vector3(0.8, 26, 3), Vector3(-234, 72, -6), {r = 0.2, n = 1}); k.rod(iron, Joiner.crom([Vector3(-234, 60, -8), Vector3(-234, 57, -6.8), Vector3(-234, 55.4, -8), Vector3(-234, 57, -9.4)], 3), 0.6, 6)
	k.rod(iron, Joiner.crom(range(0, 9).map(func(i): var t: float = PI * i / 8.0; return Vector3(-234, 43 + sin(t) * 13.4, -8 - cos(t) * 11.4)), 2), 0.55, 6)
	k.turn(iron, [Vector2(0, 28), Vector2(7, 28.6), Vector2(11, 32), Vector2(12.2, 37), Vector2(11, 42), Vector2(11.8, 43.6), Vector2(11, 43.6), Vector2(10, 41)], Vector3(-234, 0, -8), Basis(), 22)
	# tongs and shovel against the brick, split logs at the side, a pair of bellows
	k.rod(iron, [Vector3(-190, 5, 41), Vector3(-195, 62, 42.5)], 0.55, 6); k.timber(iron, Vector3(1.0, 12, 9), Vector3(-189.4, 9, 41), {r = 0.3, rot = Basis(Z, 0.09), n = 1}); k.turn(iron, [Vector2(0, 0), Vector2(1.4, 1), Vector2(1.4, 2), Vector2(0, 3)], Vector3(-195, 61.6, 42.5), Basis(), 10)
	for q in [-0.8, 0.8]: k.rod(iron, [Vector3(-188, 4.4, 36.6 + q * 1.8), Vector3(-194.6, 58, 37 + q)], 0.5, 6)
	k.rod(iron, Joiner.crom([Vector3(-194.6, 58, 36.2), Vector3(-194.9, 61, 37), Vector3(-194.6, 58, 37.8)], 3), 0.5, 6)
	for i in 9: log_(k, Vector3(-176 + (i % 2) * 1.5, 4.6 + (i / 3) * 7.6, -92 + (i % 3) * 8.6 + (i / 3 % 2) * 3.6), 34, 4.2 + (i * 7 % 4) * 0.35, Basis(Y, (i * 5 % 7 - 3) * 0.03))
	var b := Basis(Y, 0.7) * Basis(X, -PI / 2); var o := Vector3(-168, 6.4, 40); var face := range(0, 13).map(func(i): var t: float = PI * (0.12 + 1.76 * i / 12.0); return Vector2(sin(t) * 9.0, -cos(t) * 12.0 + 2.0))
	for q in [-1.0, 1.0]: k.cutout(s.oak, face, 1.1, o + Y * q * 3.0, b * Basis(X, q * 0.09), 0.3, 1); k.timber(s.oak, Vector3(2.6, 11, 1.2), o + Y * q * 4.0 + b * Vector3(0, 18, 0), {rot = b * Basis(X, q * 0.09), r = 0.4, n = 1})
	k.cutout(s.leather, face.map(func(v): return v * 0.93), 5.4, o, b, 1.6, 1); k.rod(iron, [o + b * Vector3(0, -9, 0), o + b * Vector3(0, -22, 0)], [1.5, 0.8], 8); k.done()

func log_(k: Joiner, at: Vector3, long: float, r: float, b: Basis) -> void:   # split wood: bark on the round side
	var sec := range(0, 7).map(func(i): return Vector2.from_angle(PI * i / 6.0) * r); sec.append(Vector2(0.6, -r * 0.55)); sec.append(Vector2(-0.6, -r * 0.5))
	k.cutout(bark, sec, long, at, b * Basis(Z, Y, -X), 0.5, 2)
	for q in [-1.0, 1.0]: k.cutout(s.oak, sec.map(func(v): return v * 0.86), 0.5, at + b * X * q * (long / 2 + 0.1), b * Basis(Z, Y, -X), 0.1, 1)

func fire() -> void:
	var k := Joiner.new(s); var c := Vector3(-232, 0, -8)
	k.turn(ash, [Vector2(27, 4.0), Vector2(20, 5.4), Vector2(9, 8.2), Vector2(0, 9.0)], c, Basis.from_scale(Vector3(0.72, 1, 1)), 22)
	var logs := [[Vector3(-238, 17, -8), 58, 5.4, 0.05], [Vector3(-226, 16.6, -8), 54, 4.6, -0.07], [Vector3(-232, 24.6, -7), 48, 4.8, 0.16]]
	for l in logs: log_(k, l[0], l[1], l[2], Basis(Y, PI / 2 + l[3]) * Basis(X, l[3] * 6))
	for i in 46:
		var t := rng.randf() * TAU; var d := sqrt(rng.randf()); k.timber(ember, Vector3(1, 0.8, 1) * rng.randf_range(1.4, 3.4), c + Vector3(cos(t) * d * 12, 9.4 + rng.randf() * 2.4 - d * 3.0, sin(t) * d * 20), {rot = Basis(Y, t * 3), r = 0.4, n = 1, k = 1})
	k.done()
	# flames: leaves of fire, each on its own foot, so that it can leap
	var glow := Wood.mat({glow = 4.0})
	for i in 11:
		var h: float = [20, 34, 26, 44, 32, 40, 24, 36, 20, 27, 17][i]; var g := Wood.group(s, -232 + [5, -4, 3, -3, 5, -5, 2, 3, -3, 6, 6][i], 13 + (i % 3) * 3.5, -29 + i * 4.1); var j := Joiner.new(g)
		for e in ([[1.0, ember], [0.62, glow]] if h > 16 else [[1.0, ember]]):
			var w: float = e[0]; var rows := []
			for q in 8:
				var u := q / 7.0; var r: float = maxf(h * 0.17 * sin(pow(u, 0.62) * PI) * w, 0.04) if q else 0.6 * w; var lean := Vector3(sin(i * 1.9), 0, cos(i * 2.7)) * u * u * h * 0.13
				rows.append(range(0, 8).map(func(a): var t: float = TAU * a / 8; return lean + Vector3(cos(t) * r * 0.55 + (1.6 if w < 1.0 else 0.0), u * h * lerpf(0.72, 1.0, (w - 0.62) / 0.38), sin(t) * r)))
			Household.skin(j, e[1], rows, true)
		j.done(); g.set_meta("i", i); s.fire.append(g)
		for m in g.get_children():
			for q in m.find_children("*", "MeshInstance3D", true, false): (q as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if m is MeshInstance3D: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## A pewter plate stood on its rim against the brick.
func charger(k: Joiner, at: Vector3, r: float, lean: float, out := X) -> void:
	k.turn(pewter, [Vector2(0, 1.0), Vector2(r * 0.62, 1.0), Vector2(r * 0.70, 1.7), Vector2(r * 0.97, 2.2), Vector2(r, 2.6), Vector2(r, 2.0), Vector2(r * 0.7, 0.8), Vector2(0, 0.2)], at, Joiner.facing((out + Y * lean).normalized()), 28, true)

# ---------- the door, and what lies behind it ----------

func door() -> void:
	var k := Joiner.new(s); var z0: float = DOOR[0]; var h: float = DOOR[2]
	k.timber(s.stone_m, Vector3(16, 4, DOOR[1] - z0), Vector3(-232, 0.4, (z0 + DOOR[1]) / 2), {r = 1.2, sag = 0.7, n = 5})   # the sill, hollowed by feet
	for z in [z0 + 1.0, DOOR[1] - 1.0]: k.timber(s.oak_v, Vector3(12, h, 3), Vector3(-233, h / 2, z), {r = 0.5}); k.timber(s.oak, Vector3(2, h, 3), Vector3(-237.5, h / 2, z + (2 if z < 80 else -2)), {r = 0.3})
	k.timber(s.oak, Vector3(12, 3, DOOR[1] - z0), Vector3(-233, h - 1.5, (z0 + DOOR[1]) / 2), {r = 0.5}); k.done()
	# the leaf: five boards on three ledges, strap hinges, a ring to pull it by. It stands open into the back room.
	var g := Wood.group(s, -240, 0, z0 + 3.5); g.rotation.y = PI - 0.17; k = Joiner.new(g); var w := 14.2
	for i in 5: k.timber(s.oak if i % 2 else s.oak_v, Vector3(w - 0.3, h - 6, 2.4), Vector3(w * (i + 0.5), h / 2, 0.05 * (i % 2)), {r = 0.4, amp = 0.1, n = 6, seed = i * 7.0})
	for y in [24.0, 100.0, 176.0]: k.timber(s.oak, Vector3(w * 5 - 3, 11, 2.4), Vector3(w * 2.5, y, 2.5), {r = 0.5})
	for y in [24.0, 176.0]:
		k.cutout(iron, [Vector2(0, -2.6), Vector2(46, -1.2), Vector2(50, -3), Vector2(56, 0), Vector2(50, 3), Vector2(46, 1.2), Vector2(0, 2.6)], 0.6, Vector3(0, y + 9, -1.5), Basis(), 0.15, 0)
		for i in 5: k.nail(iron, Vector3(5 + i * 10, y + 9, -1.8), -Z, 0.9)
	for q in [-1.0, 1.0]:
		k.turn(iron, [Vector2(4, 0), Vector2(3.6, 0.6), Vector2(1, 1.0), Vector2(0.8, 2), Vector2(0, 2.2)], Vector3(62, 98, q * 1.3), Joiner.facing(Z * q), 14)
		k.rod(iron, Joiner.crom(range(0, 11).map(func(i): var t: float = TAU * i / 10; return Vector3(62 + sin(t) * 4.4, 94.4 + cos(t) * 4.4, q * 3.4)), 2), 0.55, 6)
	k.done()

func back_room() -> void:   # the kitchen behind the shop: nobody goes in, but its window is lit by day
	var pl := Shop.plaster(); var z0 := -75.0; var z1 := 185.0; var mz := (z0 + z1) / 2; var x0 := -234.0; var mx := (x0 + FAR) / 2; var wx := x0 - FAR
	s.back_m = pl; Shop.floor_boards(s, wx + 4, z1 - z0, mx, mz, 27.0); Wood.box(s, wx, 4, z1 - z0, s.oak_d, mx, 240, mz, false)
	var w0 := 26.0; var w1 := 82.0; var h0 := 92.0; var h1 := 164.0   # its window
	Wood.box(s, 4, h0 + 5, z1 - z0, pl, FAR - 2, (h0 - 5) / 2, mz); Wood.box(s, 4, 245 - h1, z1 - z0, pl, FAR - 2, (245 + h1) / 2, mz); Wood.box(s, 4, h1 - h0, w0 - z0, pl, FAR - 2, (h0 + h1) / 2, (w0 + z0) / 2); Wood.box(s, 4, h1 - h0, z1 - w1, pl, FAR - 2, (h0 + h1) / 2, (w1 + z1) / 2)
	Wood.box(s, wx, 250, 4, pl, mx, 120, z0 - 2); Wood.box(s, wx, 250, 4, pl, mx, 120, z1 + 2); Wood.box(s, 1, h1 - h0, w1 - w0, s.glass_m, FAR - 5, (h0 + h1) / 2, (w0 + w1) / 2, false)
	var k := Joiner.new(s); var wz := (w0 + w1) / 2; var wy := (h0 + h1) / 2
	for q in [-1.0, 1.0]: k.timber(fr, Vector3(8, 6, w1 - w0 + 12), Vector3(FAR, wy + q * (h1 - h0 + 6) / 2, wz), {r = 0.6}); k.timber(fr, Vector3(8, h1 - h0, 6), Vector3(FAR, wy, wz + q * (w1 - w0 + 6) / 2), {r = 0.6}); leads(k, Vector3(FAR - 1, wy, wz + q * 14.6), -Z, Y, 25, h1 - h0, 12.0, 17.0)
	k.timber(fr, Vector3(7, h1 - h0, 4.4), Vector3(FAR, wy, wz), {r = 0.5})
	for z in [-8.0, 100.0]: k.timber(s.oak_v, Vector3(8, 240, 13), Vector3(FAR + 3, 120, z), {r = 1.0, amp = 0.4, n = 7})
	k.timber(s.oak, Vector3(8, 12, z1 - z0), Vector3(FAR + 2, 190, mz), {r = 1.0, amp = 0.4, n = 7})
	for x in [-290.0, -360.0, -430.0]: k.timber(s.oak_d, Vector3(14, 14, z1 - z0), Vector3(x, 231, mz), {r = 1.8, amp = 0.4, n = 6})
	# a table at the window, with bread-board, jug and a bowl; a stool; plates on a rail; onions and herbs from the beam
	for i in 3: k.timber(s.oak, Vector3(20, 4, 104), Vector3(-442 + i * 20.4, 75, 44), {r = 0.7, amp = 0.2})
	for x in [-444.0, -399.0]:
		for z in [0.0, 88.0]: k.turn(s.oak_v, Joiner.baluster(4.2, 0, 73), Vector3(x, 0, z), Basis(), 14)
		k.timber(s.oak, Vector3(4, 5, 88), Vector3(x, 12, 44), {r = 0.6})
	k.turn(clay, [Vector2(0, 0), Vector2(6, 0), Vector2(9.4, 7), Vector2(9.0, 14), Vector2(5, 20), Vector2(4.6, 25), Vector2(5.8, 27), Vector2(4.8, 27), Vector2(3.8, 22)], Vector3(-424, 77, 34), Basis(), 22); k.rod(clay, Joiner.crom([Vector3(-424, 102, 38), Vector3(-424, 103, 45), Vector3(-424, 96, 48), Vector3(-424, 89, 43)], 4), 0.9, 7)
	k.turn(pewter, [Vector2(0, 0), Vector2(6, 0), Vector2(12, 5), Vector2(14, 5.6), Vector2(13.6, 6.2), Vector2(11, 5.4), Vector2(6, 1), Vector2(0, 1)], Vector3(-412, 77, 64), Basis(), 26)
	for i in 5: var t: float = TAU * i / 5; k.turn(clay, [Vector2(0, 0), Vector2(2.6, 0.8), Vector2(3.6, 3), Vector2(2.6, 5.6), Vector2(0.5, 6.4), Vector2(0, 6.0)], Vector3(-412 + cos(t) * 5.2 * (1 if i else 0), 79.4 + (0 if i else 2), 64 + sin(t) * 5.2), Basis(Z, sin(t) * 0.5), 12)
	k.timber(s.oak, Vector3(9, 2.4, 60), Vector3(FAR + 9, 176, -38), {r = 0.5}); for i in 3: charger(k, Vector3(FAR + 8, 188.0 + i % 2, -58 + i * 21.0), 10.5 + i % 2, 0.15)
	for i in 4: herbs(k, Vector3(-352 + (i % 2) * 5, 224, 8 + i * 17), i)
	k.done()

func herbs(k: Joiner, at: Vector3, i: int) -> void:   # a bunch hung up to dry; every second one is a rope of onions
	k.rod(white, [at, at - Y * 9], 0.35, 5)
	if i % 2:
		for j in 9: var t: float = j * 2.4; k.turn(clay, [Vector2(0, 0), Vector2(2.2, 0.8), Vector2(3.0, 2.6), Vector2(2.0, 4.6), Vector2(0.4, 6), Vector2(0, 6)], at + Vector3(cos(t) * 2.6, -14 - j * 3.4, sin(t) * 2.6), Basis(Z, -cos(t) * 0.8), 10)
		return
	for j in 22: var t: float = j * 2.4; var r := 1.0 + (j % 5) * 1.7; k.rod(herb, [at + Vector3(cos(t) * 0.8, -7, sin(t) * 0.8), at + Vector3(cos(t) * r * 0.6, -18, sin(t) * r * 0.6), at + Vector3(cos(t) * r * 1.3, -30 - (j * 7 % 9), sin(t) * r * 1.3)], [0.3, 0.5, 1.2], 5)

# ---------- somewhere to sit ----------

func seat() -> void:   # a joined chair, drawn up to the fire: turned front legs, a panelled back that leans, a flat cushion
	var g := Wood.group(s, -138, 0, 2); g.rotation.y = -PI / 2 + 0.35; var k := Joiner.new(g)
	for q in [-1.0, 1.0]:
		k.turn(s.oak_v, Joiner.baluster(2.7, 0, 45), Vector3(q * 22, 0, 19), Basis(), 14); k.turn(s.oak_v, Joiner.baluster(2.2, 0, 21), Vector3(q * 22, 45, 19), Basis(), 12)
		k.timber(s.oak_v, Vector3(5, 46, 5), Vector3(q * 20, 23, -19), {r = 0.5}); k.timber(s.oak_v, Vector3(5, 64, 4.4), Vector3(q * 20, 76, -23.4), {r = 0.6, rot = Basis(X, -0.14)})
		k.timber(s.oak, Vector3(5.4, 3, 46), Vector3(q * 22, 67.4, -0.5), {r = 1.0, rot = Basis(X, 0.03), sag = 0.8}); k.timber(s.oak, Vector3(3, 5, 34), Vector3(q * 21, 9, 0), {r = 0.5}); k.timber(s.oak, Vector3(3, 7, 34), Vector3(q * 21, 40, 0), {r = 0.5})
	for z in [-19.0, 19.0]: k.timber(s.oak, Vector3(40, 7 if z < 0 else 8, 3), Vector3(0, 40, z), {r = 0.5}); k.timber(s.oak, Vector3(40, 5, 3), Vector3(0, 9, z), {r = 0.5})
	k.timber(s.oak, Vector3(52, 2.6, 43), Vector3(0, 45.6, 1), {r = 0.9}); var b := Basis(X, -0.14)
	k.timber(s.oak, Vector3(36, 7, 3), Vector3(0, 54, -20.2), {r = 0.5, rot = b}); k.timber(s.oak_v, Vector3(35, 40, 1.4), Vector3(0, 77, -23.6), {r = 0.2, rot = b}); k.timber(s.oak, Vector3(36, 7, 3), Vector3(0, 98, -26.4), {r = 0.5, rot = b})
	k.cutout(s.oak, [Vector2(-24, 0), Vector2(24, 0), Vector2(23, 6), Vector2(14, 8), Vector2(7, 13), Vector2(0, 15), Vector2(-7, 13), Vector2(-14, 8), Vector2(-23, 6)], 3.6, Vector3(0, 106, -27.6), b, 0.5, 0)
	for y in [70.0, 84.0]:   # lozenges cut in the panel
		var o := b * Vector3(0, y - 77, 1.1) + Vector3(0, 77, -23.6); k.cutout(s.oak, [Vector2(0, -7), Vector2(11, 0), Vector2(0, 7), Vector2(-11, 0)], 0.9, o, b, 0.3, 0)
	k.timber(s.leather, Vector3(40, 5.4, 34), Vector3(0, 49.4, 2), {r = 2.4, sag = 1.2, n = 6}); k.done()

## Low down on the front wall the plaster has come off, and the brick between the timbers is seen.
func bare_patch() -> void:
	var k := Joiner.new(s); var c := Vector2(90, 34); var o := []; var r := RandomNumberGenerator.new(); r.seed = 12
	for i in 26: var t: float = TAU * i / 26; o.append(c + Vector2(cos(t) * 31, sin(t) * 23) * (1.0 + 0.16 * sin(t * 3 + 1) + 0.10 * sin(t * 7) + r.randf_range(-0.07, 0.07)))
	k.cutout(brick, o, 0.5, Vector3(0, 0, -147.8), Basis(), 0.1, 2); var rim := o.duplicate(); rim.append(o[0])
	k.rod(white, rim.map(func(v): return Vector3(v.x, v.y, -147.7)), 0.75, 5)
	for i in 9: k.timber(white, Vector3(r.randf_range(1.5, 5), 0.9, r.randf_range(1.5, 4)), Vector3(72 + r.randf() * 44, 0.5, -143 + r.randf() * 9), {rot = Basis(Y, r.randf() * TAU), r = 0.3, n = 1, k = 1})   # crumbs of it, not swept up
	k.done()
