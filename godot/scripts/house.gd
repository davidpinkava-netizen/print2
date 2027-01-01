class_name House
extends RefCounted
## The building: floor, walls, posts and beams, the windows, a brick hearth with its fire, and an open door to the back room.
## Timber houses in London had chimneys of brick: wooden ones were forbidden. Sizes in centimetres; the shop lies between x -230 and 338, z -148 and 298.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const DOOR := [62.0, 138.0, 196.0]        # from z, to z, how high
const HEARTH := [-122.0, 48.0, -196.0]     # the chimney breast: from z, to z, how far it stands into the room
const MOUTH := [-99.5, 25.5, 114.0]       # where the fire burns: from z, to z, how high
const FAR := -470.0                       # the end of the back room
var s: Shop
var brick: ShaderMaterial; var soot: ShaderMaterial; var iron: ShaderMaterial; var ember: ShaderMaterial; var ash: ShaderMaterial; var lead: ShaderMaterial; var fr: ShaderMaterial; var white: ShaderMaterial
var pewter: ShaderMaterial; var clay: ShaderMaterial; var bark: ShaderMaterial; var black: ShaderMaterial; var herb: ShaderMaterial
var cast: ShaderMaterial; var dross: ShaderMaterial; var mortar: ShaderMaterial; var coal: ShaderMaterial; var mortar_b: ShaderMaterial; var flag: ShaderMaterial; var scorched: ShaderMaterial; var bricks := []
var rng := RandomNumberGenerator.new()

func _init(shop: Shop) -> void:
	s = shop; rng.seed = 1666
	brick = Wood.mat({tone = 0.8, lo = 0.02, side = 0.35, wob = 0.25, smoke = 0.2, stuff = 25.0}); soot = Wood.mat({tone = 0.3, lo = 0.4, side = 0.3, wob = 0.3, stuff = 25.0}); ember = Wood.mat({tone = 0.9, stuff = 26.0})
	coal = Wood.mat({tone = 0.5, lo = 0.1, side = 0.5, stuff = 37.0}); cast = Wood.mat({square = true, tone = 0.6, lo = 0.05, side = 0.7, stuff = 36.0}); mortar = Wood.mat({tone = 1.3, lo = 0.1, side = 0.35, wob = 0.3, stuff = 29.0}); mortar_b = Wood.mat({tone = 0.3, lo = 0.4, side = 0.3, wob = 0.3, stuff = 29.0}); flag = Wood.mat({tone = 1.0, lo = -0.02, side = 0.6, wob = 0.2, smoke = 0.3, stuff = 30.0}); scorched = Wood.mat({wood = true, tone = 0.8, wob = 0.5, seed = 3.0, stuff = 28.0})
	for i in 8: bricks.append(Wood.mat({tone = 0.8 if i < 4 else 0.3, lo = 0.02, side = 0.5, wob = 0.25, smoke = 0.25, seed = float(i % 4), stuff = 29.0}))
	iron = Cases.wrought_iron(); ash = Wood.mat({tone = 1.1, lo = 0.05, side = 0.5, wob = 0.5}); dross = Wood.mat({tone = 1.1, lo = 0.05, side = 0.4, stuff = 38.0}); lead = Wood.mat({tone = 0.0}); fr = Wood.mat({square = true, tone = 1.4}); white = Wood.mat({tone = 1.5, lo = 0.0, side = 0.6})
	pewter = Wood.mat({tone = 0.9, lo = -0.06, side = 0.85, wob = 0.04, stuff = 20.0}); clay = Wood.mat({tone = 0.7, lo = -0.03, side = 0.75, wob = 0.05}); bark = Wood.mat({tone = 0.6, lo = 0.12, side = 0.7, wob = 0.5}); black = Wood.mat({tone = 0.0}); herb = Wood.mat({tone = 0.6, lo = 0.15, side = 0.6, wob = 0.3})
	shell(); timbers(); windows(); hearth(); fire(); door(); back_room(); seat(); street_door(); printed_sheet()

# ---------- floor, walls, timbers ----------


func shell() -> void:
	var wall := Shop.plaster(); s.wall_m = wall; Shop.floor_boards(s, 580, 480, 54, 60, 27.0)
	s.left_m = Shop.plaster(); s.shade(0.0)   # by day the far side of the room lies in shade, so that the pale press stands out against it
	var up := func(z0: float, z1: float, y0: float, y1: float) -> void: Wood.box(s, 4, y1 - y0, z1 - z0, s.left_m, -232, (y0 + y1) / 2, (z0 + z1) / 2)
	up.call(-180.0, DOOR[0], -5.0, 265.0); up.call(DOOR[0], DOOR[1], DOOR[2], 265.0); up.call(DOOR[1], 300.0, -5.0, 265.0)
	# the right wall, with the window the sun comes in by: high up, nearer us than the case
	Wood.box(s, 4, 161, 480, wall, 340, 75.5, 60); Wood.box(s, 4, 39, 480, wall, 340, 245.5, 60)
	Wood.box(s, 4, 70, 312, wall, 340, 191, -24); Wood.box(s, 4, 70, 88, wall, 340, 191, 256)
	Wood.box(s, 158, 270, 4, s.left_m, -157, 130, -150); Wood.box(s, 342, 270, 4, wall, 173, 130, -150)
	Wood.box(s, 80, 130, 4, wall, -38, 60, -150); Wood.box(s, 80, 60, 4, wall, -38, 236, -150)
	Wood.box(s, 180, 270, 4, wall, -146, 130, 300); Wood.box(s, 307, 270, 4, wall, 190.5, 130, 300); Wood.box(s, 93, 65, 4, wall, -9.5, 232.5, 300)   # the street door stands in the gap
	s.outside = Wood.group(s); Wood.box(s.outside, 96, 206, 2, Wood.mat({tone = 0.25, lo = 0.80, side = 0.1, deep = 0.95}), -9.5, 98, 303)

func timbers() -> void:
	var k := Joiner.new(s)
	for i in 5:
		for z in [-145.0, 295.0]: k.timber(s.oak_v, Vector3(12, 262, 8), Vector3(-200 + i * 125, 130, z), {r = 1.0, amp = 0.35, n = 7, seed = i * 3.0 + z})
	for z in [-90.0, 55.0, 145.0, 225.0]: k.timber(s.oak_v, Vector3(8, 262, 12), Vector3(-226, 130, z), {r = 1.0, amp = 0.35, n = 7})
	for i in 4: k.timber(s.oak_v, Vector3(8, 262, 12), Vector3(334, 130, -90 + i * 105), {r = 1.0, amp = 0.35, n = 7})
	k.timber(s.oak, Vector3(578, 12, 8), Vector3(54, 122, -144), {r = 0.9, amp = 0.3, n = 12})
	k.timber(s.oak, Vector3(168, 12, 8), Vector3(-149, 122, 294), {r = 0.9, amp = 0.3}); k.timber(s.oak, Vector3(299, 12, 8), Vector3(193.5, 122, 294), {r = 0.9, amp = 0.3})   # the street door stands between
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

## Panes `wide` by `tall` from corner to corner, in two lights whose middles stand `middle` from the middle of the window.
static func glazed(wide: float, tall: float, middle: float) -> ShaderMaterial:
	var m := Wood.mat({shader = preload("res://shaders/pane.gdshader")}); m.set_shader_parameter("quarrel", Vector2(wide, tall)); m.set_shader_parameter("middle", middle); return m

func windows() -> void:
	# behind the press: two lights in an oak frame, one of them a casement of iron
	var g := Wood.group(s, -40, 168, -142); var k := Joiner.new(g); Wood.box(g, 76, 74, 1, glazed(11.5, 18.0, 19.75), 0, 0, -1.2, false)
	for q in [-1.0, 1.0]:
		k.timber(fr, Vector3(86, 6, 9), Vector3(0, q * 39, 2), {r = 0.6}); k.timber(fr, Vector3(6, 74, 9), Vector3(q * 40, 0, 2), {r = 0.6}); leads(k, Vector3(q * 19.75, 0, 0), X, Y, 34.5, 72, 11.5, 18.0)
		for y in [-12.0, 12.0]: k.rod(iron, [Vector3(q * 2.5, y, 1.6), Vector3(q * 37, y, 1.6)], 0.4, 6)   # the bars the lead is tied to
	k.timber(fr, Vector3(5, 73, 8), Vector3(0, 0, 2), {r = 0.6})
	for x in [4.0, 35.5]: k.timber(iron, Vector3(1.8, 70, 1.2), Vector3(x, 0, 2.6), {r = 0.2, n = 1})
	for y in [-34.5, 34.5]: k.timber(iron, Vector3(32, 1.8, 1.2), Vector3(19.7, y, 2.6), {r = 0.2, n = 1})
	k.rod(iron, Joiner.crom([Vector3(5, -6, 3), Vector3(6, -6, 5.4), Vector3(9, -7, 5.8), Vector3(12, -10, 5.4), Vector3(11, -12, 5.2)], 3), 0.5, 6)   # its catch
	k.timber(s.oak, Vector3(94, 3, 15), Vector3(0, -43.4, 5), {r = 0.6, sag = 0.2}); k.done()
	# the window of the sun
	g = Wood.group(s, 339, 191, 172); k = Joiner.new(g); Wood.box(g, 1, 70, 80, glazed(11.9, 16.5, 20.1), 2.5, 0, 0, false)
	for q in [-1.0, 1.0]: k.timber(fr, Vector3(9, 6, 90), Vector3(0, q * 36, 0), {r = 0.6}); k.timber(fr, Vector3(9, 68, 6), Vector3(0, 0, q * 41), {r = 0.6}); leads(k, Vector3(2, 0, q * 20.1), Z, Y, 35.7, 66, 11.9, 16.5)   # sized so that whole and half panes fill the light
	k.timber(fr, Vector3(7, 67, 4.5), Vector3.ZERO, {r = 0.5}); k.done()
	s.paper_window()

# ---------- the hearth ----------

const BEYOND := Vector3(-240, 0, 80)   # the hearth is drawn as if it stood in the shop's left wall, and set back by this into the room behind, in line with the open door
func hearth_at() -> Node3D: return Wood.group(s, BEYOND.x, BEYOND.y, BEYOND.z)

func hearth() -> void:
	var z0: float = HEARTH[0]; var z1: float = HEARTH[1]; var f: float = HEARTH[2]; var m0: float = MOUTH[0]; var m1: float = MOUTH[1]; var h: float = MOUTH[2]; var home := hearth_at(); var k := Joiner.new(home); var d := f + 230.0; var mid := (m0 + m1) / 2; var back := -264.0; var slant := 20.0
	# the breast above, up to the ceiling. Below, a core of rough mortar with the mouth cut in it under a low arch, and real bricks laid before it one by one
	k.timber(brick, Vector3(d - 3, 101, z1 - z0), Vector3(f - 1.5 - d / 2, 189.5, (z0 + z1) / 2), {r = 0.8, n = 1, k = 1}); k.timber(mortar, Vector3(2, 101, z1 - z0 - 1), Vector3(f - 3.0, 189.5, (z0 + z1) / 2), {r = 0.1, n = 1, k = 1})
	var face := Basis(-Z, Y, X); var half := (m1 - m0) / 2; var spring := 91.0; var ring := (half * half + 18.0 * 18.0) / 36.0; var hub := spring + 18.0 - ring; var turn_ := asin(half / ring)
	var arc := func(r: float, n: int) -> Array: return range(n + 1).map(func(i): var t: float = lerpf(turn_, -turn_, float(i) / n); return Vector2(sin(t) * r, hub + cos(t) * r))
	var l0 := mid - z1; var l1 := mid - z0   # the breast's two edges, seen from the room
	var core: Array = [Vector2(half, 0), Vector2(l1 - 0.6, 0), Vector2(l1 - 0.6, 139), Vector2(l0 + 0.6, 139), Vector2(l0 + 0.6, 0), Vector2(-half, 0)]; var bow: Array = arc.call(ring, 18); bow.reverse(); core.append_array(bow)
	k.cutout(mortar, core, 14, Vector3(f - 9.0, 0, mid), face, 0.1, 1); k.cutout(soot, core, 19, Vector3(f - 24.8, 0, mid), face, 0.1, 1)
	# the arch: two rows of bricks stood on end, one over the other
	for row in 2:
		var r0: float = ring + row * 11.7; var n := int(2 * turn_ * (r0 + 5.4) / 6.2)
		for i in n:
			var t := lerpf(-turn_, turn_, (i + 0.5) / n); var sooty_ := absf(t) < 0.5 and rng.randf() < (0.85 if row == 0 else 0.4)
			k.timber(bricks[rng.randi() % 4 + (4 if sooty_ else 0)], Vector3(21.6, 10.7 - rng.randf() * 0.5, 5.2 - rng.randf() * 0.4), Vector3(f - 10.5 + rng.randf_range(-0.5, 0.7), hub + cos(t) * (r0 + 5.5), mid - sin(t) * (r0 + 5.5)), {rot = Basis(X, -t + rng.randf_range(-0.02, 0.02)), r = rng.randf_range(0.4, 0.95), n = 1, k = 2, amp = 0.2, along = 1})
	# the courses, a row of long sides and a row of ends; where they meet the arch they are cut to it
	var hole: Array = [Vector2(half, -5), Vector2(half, spring)]; var over: Array = arc.call(ring + 23.4, 18); hole.append_array(over); hole.append_array([Vector2(-half, spring), Vector2(-half, -5)])
	for c in 40:   # up to the ceiling
		var y := 3.0 + c * 6.0; var wide := 22.6 if c % 2 else 11.3; var x := l0 - (11.3 if c % 4 == 1 else 0.0) - (0.0 if c % 2 else 5.6)
		while x < l1:
			var e0 := maxf(x + 0.45, l0); var e1 := minf(x + wide - 0.45, l1); x += wide
			if e1 - e0 < 2.0: continue
			var up := rng.randf() * 0.4; var box := PackedVector2Array([Vector2(e0, y - 2.6), Vector2(e1, y - 2.6), Vector2(e1, y + 2.6 - up), Vector2(e0, y + 2.6 - up)])
			for part in Geometry2D.clip_polygons(box, PackedVector2Array(hole)):
				var area := 0.0
				for i in part.size(): area += part[i].cross(part[(i + 1) % part.size()]) / 2
				if absf(area) < 9.0: continue
				var line := Array(part)
				if area < 0: line.reverse()
				var near := clampf(1.0 - (absf((e0 + e1) / 2) - half) / 26.0, 0.0, 1.0) * smoothstep(20.0, 70.0, y) * (1.0 - smoothstep(140.0, 175.0, y)); var black_ := rng.randf() < 0.15 + 0.6 * near
				k.cutout(bricks[rng.randi() % 4 + (4 if black_ else 0)], line, 10.6, Vector3(f - 5.3 + rng.randf_range(-0.7, 0.7), 0, mid), face, rng.randf_range(0.7, 1.15), 0)
	for q in [[m0, 1.0], [m1, -1.0]]:   # the slanting sides
		for c in 19:
			var dir := Vector3(back - f, 0, slant * q[1]).normalized(); var at := 10.9
			while at < 60.0:
				var l: float = 22.4 if (c + int(at / 23)) % 2 else 11.0; var o: Vector3 = Vector3(f, 3.0 + c * 6.0, q[0]) + dir * (at + l / 2) + dir.cross(Y) * q[1] * 2.6
				laid(k, o, Vector3(l - 0.8, 5.2, 5.4), atan2(-dir.z, dir.x), true); at += l
	for z in [z0 - 0.6, z1 + 0.6]: k.timber(brick, Vector3(d - 0.6, 139, 1.6), Vector3(f - 0.3 - d / 2, 69.5, z), {r = 0.3, n = 1, k = 1})   # its two flanks
	# the back and the throat, black with years of smoke
	k.timber(mortar_b, Vector3(4, h + 30, m1 - m0), Vector3(back - 4.2, (h + 30) / 2, mid), {r = 0.1, n = 1, k = 1})
	for c in 23:   # laid like the rest, a row of long sides and a row of ends
		var wide := 22.6 if c % 2 else 11.3; var z := mid - 50.0 - (0.0 if c % 2 else 5.6)
		while z < mid + 50.0: laid(k, Vector3(back - 2.6 + rng.randf_range(-0.25, 0.35), 3.0 + c * 6.0, z + wide / 2), Vector3(5.4, 5.2, wide - 0.8), 0.0, true); z += wide
	for q in [[m0, 1.0], [m1, -1.0]]: var dir := Vector3(back - f, 0, slant * q[1]); k.timber(mortar_b, Vector3(dir.length(), h + 2, 2), Vector3((back + f) / 2, h / 2, q[0] + slant * q[1] / 2 - 1.6 * q[1]), {rot = Basis(Y, atan2(-dir.z, dir.x)), r = 0.1, n = 1, k = 1})
	k.timber(black, Vector3(66, 2, m1 - m0 + 4), Vector3((f + back) / 2 - 1, h + 5, mid), {r = 0.1, n = 1, k = 1})
	# hearthstones, a step above the boards, worn hollow before the fire; a kerb of brick on edge
	for i in 3: var w := (z1 - z0 - 4) / 3; k.timber(flag, Vector3(104, 9, w - 0.9), Vector3(-212, 2.2 + 0.35 * (i % 2), z0 + 2 + w * (i + 0.5)), {r = 1.7, amp = 0.4, along = 2, sag = 0.8 if i == 1 else 0.2, n = 5})
	# a long dark shelf over the arch, on two corbels
	k.timber(s.oak_v, Vector3(25, 4.2, z1 - z0 + 10), Vector3(f + 1.5, h + 26.6, (z0 + z1) / 2), {r = 0.9, sag = 0.7, n = 8})
	for z in [z0 + 12, z1 - 12]: k.cutout(s.oak, [Vector2(0, 0), Vector2(3, 0.6), Vector2(8, 5), Vector2(11, 6.4), Vector2(11, 10.2), Vector2(0, 10.2)], 6, Vector3(f, h + 14.4, z), Basis(X, Y, Z), 0.5, 1)
	# an iron pan on a nail
	k.nail(iron, Vector3(f + 0.6, 119, -111), X, 0.8); k.turn(iron, [Vector2(0, 0), Vector2(8.6, 0), Vector2(10.6, 4.4), Vector2(10.0, 4.4), Vector2(8.2, 0.8), Vector2(0, 0.8)], Vector3(f + 1.6, 77, -111), Joiner.facing(X), 22); k.rod(iron, [Vector3(f + 3.4, 87, -111), Vector3(f + 2.4, 104, -111), Vector3(f + 1.8, 116, -111)], [0.9, 0.7, 0.9], 6)
	k.rod(iron, range(0, 9).map(func(i): var t: float = TAU * i / 8.0; return Vector3(f + 1.8, 118 + cos(t) * 1.8, -111 + sin(t) * 1.8)), 0.4, 5)
	var y := h + 28.5; Household.tankard(k, pewter, black, Vector3(f + 5, y, 24), 0.6, 0.95)
	# the iron plate behind the fire, cast with a crown and a border, and its dogs
	var fb := Basis(-Z, Y, X) * Basis(X, 0.05); var fo := Vector3(back + 2.6, 6, mid)
	k.cutout(cast, [Vector2(-32, 0), Vector2(32, 0), Vector2(32, 46), Vector2(23, 55), Vector2(12, 58), Vector2(6, 66), Vector2(-6, 66), Vector2(-12, 58), Vector2(-23, 55), Vector2(-32, 46)], 2.6, fo, fb, 0.5, 1)
	var rim := [Vector2(-29, 2), Vector2(29, 2), Vector2(29, 45), Vector2(21, 52.5), Vector2(10.5, 55.5), Vector2(5, 63), Vector2(-5, 63), Vector2(-10.5, 55.5), Vector2(-21, 52.5), Vector2(-29, 45), Vector2(-29, 2)]
	for i in rim.size() - 1:   # a rope pressed into the sand of the mould
		var a: Vector2 = rim[i]; var e: Vector2 = rim[i + 1]; var n := maxi(int(a.distance_to(e) / 2.5), 1); var dir := (e - a).normalized(); var tilt := Vector2(dir.x - dir.y, dir.y + dir.x).normalized() * 1.25
		for q in n: var m: Vector2 = a.lerp(e, (q + 0.5) / n); k.rod(cast, [fo + fb * Vector3(m.x - tilt.x, m.y - tilt.y, 1.3), fo + fb * Vector3(m.x, m.y, 2.1), fo + fb * Vector3(m.x + tilt.x, m.y + tilt.y, 1.3)], [0.45, 0.85, 0.45], 5)
	# a crown over a rose, and a lily on either hand
	k.cutout(cast, [Vector2(-10, 42), Vector2(10, 42), Vector2(12.5, 53), Vector2(6.5, 48), Vector2(4, 55.5), Vector2(0, 48.5), Vector2(-4, 55.5), Vector2(-6.5, 48), Vector2(-12.5, 53)], 1.6, fo + fb * Vector3(0, 0, 1.8), fb, 0.3, 1); k.rod(cast, [fo + fb * Vector3(-10.4, 41, 2.4), fo + fb * Vector3(10.4, 41, 2.4)], 0.9, 6)
	for r in [[5, 6.4, 3.1], [5, 3.4, 2.1]]: for i in r[0]: var t: float = TAU * (i + (0.5 if r[1] < 5 else 0.0)) / r[0]; k.turn(cast, [Vector2(r[2], 0), Vector2(r[2] * 0.85, 0.9), Vector2(r[2] * 0.4, 1.3), Vector2(0, 1.2)], fo + fb * Vector3(sin(t) * r[1], 28 + cos(t) * r[1], 1.2), fb * Basis(X, PI / 2), 10)
	k.turn(cast, [Vector2(1.7, 0), Vector2(1.4, 1.6), Vector2(0, 2.1)], fo + fb * Vector3(0, 28, 1.4), fb * Basis(X, PI / 2), 10)
	for q in [-1.0, 1.0]:
		var lily := fo + fb * Vector3(q * 18.5, 26, 1.8)
		k.cutout(cast, [Vector2(-1.2, -2), Vector2(1.2, -2), Vector2(2.6, 3), Vector2(0, 10), Vector2(-2.6, 3)], 1.4, lily, fb, 0.3, 1); k.rod(cast, [lily + fb * Vector3(-3.4, -1.6, 0.4), lily + fb * Vector3(3.4, -1.6, 0.4)], 0.8, 6); k.cutout(cast, [Vector2(-1.0, -2), Vector2(1.0, -2), Vector2(2.4, -7), Vector2(0, -5.6), Vector2(-2.4, -7)], 1.2, lily, fb, 0.3, 1)
		for w in [-1.0, 1.0]: k.rod(cast, Joiner.crom([lily + fb * Vector3(w * 1.2, -1.6, 0.2), lily + fb * Vector3(w * 3.4, 3.4, 0.4), lily + fb * Vector3(w * 5.8, 4.4, 0.4), lily + fb * Vector3(w * 6.4, 1.6, 0.2)], 3), [0.7, 0.8, 1.0, 1.1, 1.1, 1.1, 1.0, 0.9, 0.8, 0.6], 6)
	# a basket of plain bars, for sea-coal
	for q in [-1.0, 1.0]:
		var z: float = mid + q * 31
		for x in [-246.0, -212.0]: k.timber(iron, Vector3(2.6, 46, 2.6), Vector3(x, 29, z), {r = 0.4, n = 2, along = 1})
		k.turn(iron, [Vector2(0, 0), Vector2(1.6, 0.4), Vector2(2.8, 2.6), Vector2(1.9, 5.0), Vector2(0, 5.8)], Vector3(-212, 51.6, z), Basis(), 14)
		for u in [24.0, 47.0]: k.rod(iron, [Vector3(-246, u, z), Vector3(-212, u, z)], 0.9, 6)
		for i in 4: k.rod(iron, [Vector3(-239 + i * 6.8, 24, z), Vector3(-239 + i * 6.8, 47, z)], 0.65, 6)
	for x in [-246.0, -212.0]:
		for u in [24.0, 47.0]: k.rod(iron, [Vector3(x, u, mid - 31), Vector3(x, u, mid + 31)], 1.1, 6)
	for i in 11: k.rod(iron, [Vector3(-212, 24, mid - 26 + i * 5.2), Vector3(-211.4, 36, mid - 26 + i * 5.2), Vector3(-212, 47, mid - 26 + i * 5.2)], 0.75, 6); k.rod(iron, [Vector3(-246, 24, mid - 26 + i * 5.2), Vector3(-212, 24, mid - 26 + i * 5.2)], 0.75, 5)
	k.rod(iron, Joiner.crom(range(0, 7).map(func(i): var t: float = PI * i / 6.0; return Vector3(-211.6, 8 + sin(t) * 12, mid - cos(t) * 29)), 2), 0.7, 6)
	# the lye kettle, hung well up over the flames on its hook and ratchet
	k.done(); k = Joiner.new(Wood.group(home, 0, 20, 0)); var kz := mid + 3; k.rod(iron, [Vector3(-236, h + 4, kz), Vector3(-236, 92, kz)], 0.8, 6); var teeth := [Vector2(0, 0), Vector2(3.2, 0)]
	for i in 8: teeth.append(Vector2(3.2, i * 3.2 + 1.0)); teeth.append(Vector2(1.6, i * 3.2 + 3.2))
	teeth.append(Vector2(0, 26.4)); k.cutout(iron, teeth, 0.9, Vector3(-236, 80, kz), Basis(-Z, Y, X), 0.1, 1); k.rod(iron, Joiner.crom([Vector3(-236, 81, kz), Vector3(-236, 77.6, kz + 1.4), Vector3(-236, 75.6, kz), Vector3(-236, 77.4, kz - 1.6)], 3), 0.7, 6)
	k.rod(iron, Joiner.crom(range(0, 9).map(func(i): var t: float = PI * i / 8.0; return Vector3(-236, 62 + sin(t) * 14.4, kz - cos(t) * 13.4)), 2), 0.65, 6)
	k.turn(iron, [Vector2(0, 45), Vector2(8, 45.6), Vector2(13, 49.4), Vector2(14.4, 55), Vector2(13, 61), Vector2(14, 62.8), Vector2(13, 62.8), Vector2(12, 60)], Vector3(-236, 0, kz), Basis(), 24); k.turn(Troughs.water_of(1.0), [Vector2(12.2, 60.4), Vector2(0, 60.4)], Vector3(-236, 0, kz), Basis(), 20)
	k.done(); k = Joiner.new(home)
	k.rod(iron, [Vector3(-226, 118, mid - 36), Vector3(-226, 90, mid - 36)], 0.6, 6); k.rod(iron, Joiner.crom([Vector3(-226, 90, mid - 36), Vector3(-226, 86, mid - 37.4), Vector3(-226, 81, mid - 36), Vector3(-226, 81.6, mid - 32), Vector3(-226, 85.6, mid - 31.4)], 4), 0.8, 6)   # a bare hook
	# shovel and tongs against the brick, bellows on the stone, a bin of sea-coal in the corner beside the breast
	k.rod(iron, [Vector3(-186, 9, 40), Vector3(-194.6, 72, 41.5)], 0.6, 6); k.timber(iron, Vector3(1.0, 13, 10), Vector3(-185.4, 13, 40), {r = 0.3, rot = Basis(Z, 0.13), n = 1}); k.turn(iron, [Vector2(0, 0), Vector2(1.6, 1), Vector2(1.6, 2.2), Vector2(0, 3.2)], Vector3(-194.6, 71.6, 41.5), Basis(), 10)
	for q in [-0.8, 0.8]: k.rod(iron, [Vector3(-184, 8, 32.6 + q * 2.0), Vector3(-194.2, 66, 33 + q)], 0.55, 6)
	k.rod(iron, Joiner.crom([Vector3(-194.2, 66, 32.2), Vector3(-194.6, 69, 33), Vector3(-194.2, 66, 33.8)], 3), 0.55, 6)
	for q in [-1.0, 1.0]: k.timber(s.oak, Vector3(40, 22, 2.2), Vector3(-207, 11.5, -134 + q * 11.6), {r = 0.4, amp = 0.2}); k.timber(s.oak_v, Vector3(2.2, 22, 21), Vector3(-207 + q * 18.6, 11.5, -134), {r = 0.4})
	for i in 60: lump(k, coal, Vector3(-207 + rng.randf_range(-15.5, 15.5), 15 + rng.randf() * 9.5, -134 + rng.randf_range(-8.5, 8.5)), rng.randf_range(3.5, 7.0))
	var b := Basis(Y, 0.9) * Basis(X, -PI / 2); var o := Vector3(-170, 10.4, 14); var cheek := range(0, 13).map(func(i): var t: float = PI * (0.12 + 1.76 * i / 12.0); return Vector2(sin(t) * 9.0, -cos(t) * 12.0 + 2.0))
	for q in [-1.0, 1.0]: k.cutout(s.oak, cheek, 1.1, o + Y * q * 3.0, b * Basis(X, q * 0.09), 0.3, 1); k.timber(s.oak, Vector3(2.6, 11, 1.2), o + Y * q * 4.0 + b * Vector3(0, 18, 0), {rot = b * Basis(X, q * 0.09), r = 0.4, n = 1})
	k.cutout(s.leather, cheek.map(func(v): return v * 0.93), 5.4, o, b, 1.6, 1); k.rod(iron, [o + b * Vector3(0, -9, 0), o + b * Vector3(0, -22, 0)], [1.5, 0.8], 8); k.done()

## One brick, laid by hand: no two of one size, burnt more or less, with the corners gone.
func laid(k: Joiner, at: Vector3, size: Vector3, turn: float, sooty := false) -> void:
	var lot := rng.randi() % 4; k.timber(bricks[lot + (4 if sooty else 0)], size - Vector3(0, rng.randf() * 0.35, rng.randf() * 0.4 if size.z > size.x else 0.0), at, {rot = Basis(Y, turn + rng.randf_range(-0.012, 0.012)) * Basis(Z, rng.randf_range(-0.01, 0.01)), r = rng.randf_range(0.3, 0.65), n = 1, k = 1, amp = 0.14, along = size.max_axis_index()})

func lump(k: Joiner, m: Material, at: Vector3, r: float) -> void:   # coal breaks in blocks with flat faces
	k.timber(m, Vector3(r, r * rng.randf_range(0.6, 0.9), r * rng.randf_range(0.7, 1.1)), at, {rot = Basis(Vector3(rng.randfn(), rng.randfn(), rng.randfn() + 0.01).normalized(), rng.randf() * TAU), r = r * 0.10, n = 1, k = 1, amp = 0.2})

func fire() -> void:
	var home := hearth_at(); var k := Joiner.new(home); var c := Vector3(-229, 0, (MOUTH[0] + MOUTH[1]) / 2)
	# what has fallen through: soft heaps of ash, deepest under the middle, with cinders lying in them
	for q in [[0.0, 0.0, 34.0, 5.4], [5.0, -17.0, 19.0, 3.8], [4.0, 15.0, 21.0, 4.2], [14.0, 3.0, 20.0, 2.4], [-6.0, 24.0, 13.0, 2.6], [2.0, -31.0, 15.0, 2.2], [19.0, -12.0, 17.0, 1.5], [21.0, 17.0, 14.0, 1.2]]:
		var r: float = q[2]; var up: float = q[3]; k.turn(dross, [Vector2(r, 6.4), Vector2(r * 0.86, 6.9), Vector2(r * 0.6, 6.8 + up * 0.55), Vector2(r * 0.3, 6.8 + up * 0.9), Vector2(0, 6.8 + up)], c + Vector3(q[0], 0, q[1]), Basis(Y, r) * Basis.from_scale(Vector3(0.52, 1, 1)), 22)
	for i in 34: var u := rng.randf_range(-1, 1); var v := rng.randf_range(-1, 1); lump(k, coal, c + Vector3(v * 13 + 3, 7.4 + 3.6 * (1.0 - u * u) * (1.0 - v * v), u * 26), rng.randf_range(1.0, 2.8))
	for i in 46: var far := absf(rng.randfn()) * 17.0; lump(k, coal, c + Vector3(16.0 + far, 6.9 + 0.2 * rng.randf(), rng.randfn() * 23.0), rng.randf_range(0.5, 1.5) if i % 6 else rng.randf_range(1.8, 2.6))   # and what has rolled or been raked out on to the stone
	# the coals: each is let fall where the heap is lowest and lies on those beneath it, so that none hangs in the air
	var deep := {}; var cell := 2.0
	for i in 620:
		var r := rng.randf_range(4.2, 7.6) if i < 480 else rng.randf_range(3.0, 5.2); var best := Vector3(0, 1e3, 0)
		for t in 7:
			var x := rng.randf_range(-15.0 + r * 0.42, 15.0 - r * 0.42); var z := rng.randf_range(-29.0 + r * 0.42, 29.0 - r * 0.42); var y := 24.6 + r * 0.40
			for a in range(int(floor((x - r * 0.36) / cell)), int(ceil((x + r * 0.36) / cell)) + 1): for b in range(int(floor((z - r * 0.36) / cell)), int(ceil((z + r * 0.36) / cell)) + 1): y = maxf(y, float(deep.get(Vector2i(a, b), 24.6)) + r * 0.30)
			if y < best.y: best = Vector3(x, y, z)
		var brim := 50.5 - 5.0 * pow(best.z / 29.0, 2.0) - 3.5 * pow(best.x / 15.0, 2.0)
		if best.y + r * 0.35 > brim: continue
		lump(k, coal, c + best, r)
		for a in range(int(floor((best.x - r * 0.36) / cell)), int(ceil((best.x + r * 0.36) / cell)) + 1): for b in range(int(floor((best.z - r * 0.36) / cell)), int(ceil((best.z + r * 0.36) / cell)) + 1): deep[Vector2i(a, b)] = best.y + r * 0.30
	k.timber(coal, Vector3(17, 12, 44), c + Vector3(-1, 32, 0), {r = 3.0, n = 1, k = 2})   # and between them one sees into the heart of it
	k.done()
	var o := Shop.blaze(home, Vector2(84, 76), 0.0); o.position = Vector3(-230, 46, c.z) * Wood.CM; o.rotation.y = PI / 2 - 0.12; s.fire.append(o)   # a filmed fire

## A pewter plate stood on its rim against the brick.
func charger(k: Joiner, at: Vector3, r: float, lean: float, out := X) -> void:
	k.turn(pewter, [Vector2(0, 1.0), Vector2(r * 0.62, 1.0), Vector2(r * 0.70, 1.7), Vector2(r * 0.97, 2.2), Vector2(r, 2.6), Vector2(r, 2.0), Vector2(r * 0.7, 0.8), Vector2(0, 0.2)], at, Joiner.facing((out + Y * lean).normalized()), 28, true)

# ---------- the door, and what lies behind it ----------

func door() -> void:
	var k := Joiner.new(s); var z0: float = DOOR[0]; var h: float = DOOR[2]
	k.timber(s.stone_m, Vector3(16, 4, DOOR[1] - z0), Vector3(-232, 0.4, (z0 + DOOR[1]) / 2), {r = 1.2, sag = 0.7, n = 5})   # the sill, hollowed by feet
	for z in [z0 + 1.0, DOOR[1] - 1.0]: k.timber(s.oak_v, Vector3(12, h, 3), Vector3(-233, h / 2, z), {r = 0.5}); k.timber(s.oak, Vector3(2, h, 3), Vector3(-237.5, h / 2, z + (2 if z < 80 else -2)), {r = 0.3})
	k.timber(s.oak, Vector3(12, 3, DOOR[1] - z0), Vector3(-233, h - 1.5, (z0 + DOOR[1]) / 2), {r = 0.5}); k.done()
	# the leaf: five boards on three ledges, strap hinges, a ring to pull it by. It stands open into the back room by day, and is shut for the night (day.gd shut_door).
	var g := Wood.group(s, -240, 0, z0 + 3.5); g.rotation.y = PI - 0.17; s.door = g; k = Joiner.new(g); var w := 14.2
	for i in 5: k.timber(s.oak if i % 2 else s.oak_v, Vector3(w - 0.3, h - 6, 2.4), Vector3(w * (i + 0.5), h / 2, 0.05 * (i % 2)), {r = 0.4, amp = 0.1, n = 6, seed = i * 7.0})
	for y in [24.0, 100.0, 176.0]: k.timber(s.oak, Vector3(w * 5 - 3, 11, 2.4), Vector3(w * 2.5, y, 2.5), {r = 0.5})
	for y in [24.0, 176.0]:
		k.cutout(iron, [Vector2(0, -2.6), Vector2(46, -1.2), Vector2(50, -3), Vector2(56, 0), Vector2(50, 3), Vector2(46, 1.2), Vector2(0, 2.6)], 0.6, Vector3(0, y + 9, -1.5), Basis(), 0.15, 0)
		for i in 5: k.nail(iron, Vector3(5 + i * 10, y + 9, -1.8), -Z, 0.9)
	for q in [-1.0, 1.0]:
		k.turn(iron, [Vector2(4, 0), Vector2(3.6, 0.6), Vector2(1, 1.0), Vector2(0.8, 2), Vector2(0, 2.2)], Vector3(62, 98, q * 1.3), Joiner.facing(Z * q), 14)
		k.rod(iron, Joiner.crom(range(0, 11).map(func(i): var t: float = TAU * i / 10; return Vector3(62 + sin(t) * 4.4, 94.4 + cos(t) * 4.4, q * 3.4)), 2), 0.55, 6)
	k.done()

func back_room() -> void:   # where proofs are read and sheets are dried and kept: a room by itself, as Plantin had in Antwerp. The hearth is here, well away from the paper on the lines in the shop, and its fire is seen through the open door
	var pl := Shop.plaster(); var z0 := -75.0; var z1 := 185.0; var mz := (z0 + z1) / 2; var x0 := -234.0; var mx := (x0 + FAR) / 2; var wx := x0 - FAR
	s.back_m = pl; Shop.floor_boards(s, wx + 4, z1 - z0, mx, mz, 27.0); Wood.box(s, wx, 4, z1 - z0, s.oak_d, mx, 240, mz, false)
	var w0 := 26.0; var w1 := 82.0; var h0 := 92.0; var h1 := 164.0   # its window
	var f0: float = MOUTH[0] + BEYOND.z; var f1: float = MOUTH[1] + BEYOND.z   # the far wall opens for the hearth
	Wood.box(s, 4, 250, f0 - z0, pl, FAR - 2, 120, (z0 + f0) / 2); Wood.box(s, 4, 250, z1 - f1, pl, FAR - 2, 120, (f1 + z1) / 2); Wood.box(s, 4, 131, f1 - f0, pl, FAR - 2, 179.5, (f0 + f1) / 2)
	Wood.box(s, wx, 250, 4, pl, mx, 120, z0 - 2)
	var a0 := -388.0; var a1 := -332.0   # the window is in the side wall, over the table. What belongs to it is drawn as if for the far wall, and turned
	Wood.box(s, wx, h0 + 5, 4, pl, mx, (h0 - 5) / 2, z1 + 2); Wood.box(s, wx, 245 - h1, 4, pl, mx, (245 + h1) / 2, z1 + 2); Wood.box(s, a0 - FAR, h1 - h0, 4, pl, (a0 + FAR) / 2, (h0 + h1) / 2, z1 + 2); Wood.box(s, x0 - a1, h1 - h0, 4, pl, (x0 + a1) / 2, (h0 + h1) / 2, z1 + 2)
	var side := Wood.group(s, -414, 0, -285); side.rotation.y = PI / 2; Wood.box(side, 1, h1 - h0, w1 - w0, glazed(12.0, 17.0, 14.6), FAR - 2.2, (h0 + h1) / 2, (w0 + w1) / 2, false)
	var k := Joiner.new(side); var wz := (w0 + w1) / 2; var wy := (h0 + h1) / 2
	for q in [-1.0, 1.0]: k.timber(fr, Vector3(8, 6, w1 - w0 + 12), Vector3(FAR, wy + q * (h1 - h0 + 6) / 2, wz), {r = 0.6}); k.timber(fr, Vector3(8, h1 - h0, 6), Vector3(FAR, wy, wz + q * (w1 - w0 + 6) / 2), {r = 0.6}); leads(k, Vector3(FAR - 1, wy, wz + q * 14.6), -Z, Y, 25, h1 - h0, 12.0, 17.0)
	k.timber(fr, Vector3(7, h1 - h0, 4.4), Vector3(FAR, wy, wz), {r = 0.5})
	# the table where proofs are read against the copy: a sheet under correction, the copy beside it, ink and quills, books to look things up in; a bench
	for i in 3: k.timber(s.oak, Vector3(22, 4, 118), Vector3(-444 + i * 22.4, 76, 50), {r = 0.7, amp = 0.2})
	for x in [-446.0, -397.0]:
		for z in [0.0, 100.0]: k.turn(s.oak_v, Joiner.baluster(4.4, 0, 74), Vector3(x, 0, z), Basis(), 14)
		k.timber(s.oak, Vector3(4, 5, 100), Vector3(x, 12, 50), {r = 0.6})
	for i in 5: k.timber(s.pale, Vector3(34, 0.5, 24), Vector3(-420, 78.4 + i * 0.5, 76), {rot = Basis(Y, 0.1 * sin(i * 4.0)), r = 0.1, n = 1, k = 1})
	k.turn(pewter, [Vector2(0, 0), Vector2(5, 0), Vector2(5.2, 1), Vector2(3.6, 2), Vector2(3.4, 6), Vector2(4.2, 6.6), Vector2(3, 6.6), Vector2(2.8, 3)], Vector3(-428, 78, 46), Basis(), 18); k.rod(white, [Vector3(-428, 81, 46), Vector3(-424, 104, 50)], [0.4, 1.1], 5); k.rod(white, [Vector3(-428, 81, 46), Vector3(-433, 102, 42)], [0.4, 1.1], 5)
	for i in 3: k.timber(s.leather, Vector3(20 - i, 5 - i * 0.7, 28 - i * 2), Vector3(-434, 80.6 + i * 4.6, 16), {rot = Basis(Y, i * 0.17), r = 0.7, n = 1}); k.timber(s.pale, Vector3(20.4 - i, 3 - i * 0.6, 26 - i * 2), Vector3(-433.4, 80.6 + i * 4.6, 16), {rot = Basis(Y, i * 0.17), r = 0.2, n = 1, k = 1})
	k.timber(s.oak, Vector3(26, 4, 100), Vector3(-382, 45, 48), {r = 0.8, sag = 0.4}); for z in [6.0, 90.0]: k.timber(s.oak_v, Vector3(20, 43, 4), Vector3(-382, 21.5, z), {r = 0.5, along = 1})
	k.done(); k = Joiner.new(s)
	for z in [-62.0, 146.0]: k.timber(s.oak_v, Vector3(8, 240, 13), Vector3(FAR + 3, 120, z), {r = 1.0, amp = 0.4, n = 7})
	k.timber(s.oak, Vector3(8, 12, z1 - z0), Vector3(FAR + 2, 190, mz), {r = 1.0, amp = 0.4, n = 7})
	for x in [-290.0, -360.0, -430.0]: k.timber(s.oak_d, Vector3(14, 14, z1 - z0), Vector3(x, 231, mz), {r = 1.8, amp = 0.4, n = 6})
	# paper: printed heaps on boards along the wall, wrapped reams on a shelf, sheets over the lines
	for i in 3:
		var hh: float = [44, 62, 30][i]; var at := Vector3(-362, 0, -56 + i * 0.1) + X * i * 52
		k.timber(s.oak, Vector3(48, 3, 38), at + Y * 5, {r = 0.4}); k.timber(s.pale, Vector3(45, hh, 34), at + Y * (6.6 + hh / 2), {r = 0.3, amp = 0.5, n = 6}); k.timber(s.oak, Vector3(47, 2.4, 36), at + Y * (8 + hh), {rot = Basis(Y, 0.04), r = 0.4})
	k.timber(s.oak, Vector3(66, 2.6, 20), Vector3(-310, 128, -64), {r = 0.5}); for i in 4: k.timber(ash, Vector3(28, 8, 17), Vector3(-326 + (i % 2) * 31, 133.6 + (i / 2) * 8.4, -64), {rot = Basis(Y, 0.05 * sin(i * 5.0)), r = 0.8, n = 2, along = 0})
	for x in [-300.0, -345.0]: k.rod(white, [Vector3(x, 212, z0), Vector3(x, 207, mz), Vector3(x, 212, z1)], 0.45, 5)
	k.done(); var i := 0
	for x in [-300.0, -345.0]:
		for z in ([18.0, 57.0, 99.0] if x < -320 else [-8.0, 36.0]):
			var g := Node3D.new(); s.add_child(g); s.sheet_over(g, 0, 0, 0, i, Clutter.print_of(Clutter.SHEETS[i % 4])); g.transform = Transform3D(Basis(Y, PI / 2), Vector3(x, 208.4, z) * Wood.CM); i += 1

# ---------- somewhere to sit ----------

func seat() -> void:   # a joined chair, drawn up to the fire: turned front legs, a panelled back that leans, a flat cushion
	var g := Wood.group(s, -396, 0, -8); g.rotation.y = -0.75; var k := Joiner.new(g)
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

## The door to the street: shut, for customers send word and do not come in. Planks, straps, a wooden lock, a bar in its hooks, daylight along the sill.
## The leaf and the bar are things by themselves, for in the dream it is shut and barred before your eyes (refuge.gd).
func street_door() -> void:
	var k := Joiner.new(s); var x0 := -56.0; var h := 198.0
	for x in [x0 - 5, 37.0]: k.timber(s.oak_v, Vector3(10, 240, 10), Vector3(x, 118, 293), {r = 1.0, amp = 0.3, n = 7})
	k.timber(s.oak, Vector3(106, 12, 10), Vector3(-9.5, h + 7, 293), {r = 1.0, amp = 0.3})
	for x in [x0 - 5, 37.0]: k.rod(iron, Joiner.crom([Vector3(x, 128, 289), Vector3(x, 126, 285), Vector3(x, 127, 280.6), Vector3(x, 135, 280.2)], 3), 1.0, 6)   # the hooks are in the posts: what holds the door must not go with it
	k.timber(s.stone_m, Vector3(94, 4, 16), Vector3(-9.5, 0.6, 290), {r = 1.2, sag = 0.5, n = 5}); k.done()
	s.leaf_out = Wood.group(s, x0, 0, 296); k = Joiner.new(s.leaf_out); var o := Vector3(-x0, 0, -296)
	for i in 5: k.timber(s.oak if i % 2 else s.oak_v, Vector3(17.2, h - 3, 3), Vector3(x0 + 8.8 + i * 17.5, h / 2 + 1, 294.6 + 0.1 * (i % 2)) + o, {r = 0.5, amp = 0.12, n = 6, seed = 60.0 + i})
	for y in [30.0, 168.0]:
		k.cutout(iron, [Vector2(0, -3), Vector2(62, -1.4), Vector2(68, -3.6), Vector2(75, 0), Vector2(68, 3.6), Vector2(62, 1.4), Vector2(0, 3)], 0.7, Vector3(x0, y, 292.7) + o, Basis(), 0.15, 0)
		for i in 6: k.nail(iron, Vector3(x0 + 5 + i * 11.5, y, 292.3) + o, -Z, 1.0)
	k.timber(s.oak, Vector3(22, 15, 6), Vector3(20, 104, 290.4) + o, {r = 0.7}); k.turn(black, [Vector2(1.0, 0), Vector2(0, 0.1)], Vector3(17, 104, 287.3) + o, Joiner.facing(-Z), 9); k.done()
	s.bolt = Wood.group(s, -12, 131, 284.4); k = Joiner.new(s.bolt); k.timber(s.oak_v, Vector3(116, 8, 5), Vector3.ZERO, {r = 0.8, amp = 0.2}); k.done()

## Nailed to the wall: the title-leaf of a pamphlet printed in London this same year, to be looked at close by. See "examine" in day.gd.
const LEAF := Vector3(-228.6, 172.0, -18.0)
func printed_sheet() -> void:
	var g := Node3D.new(); s.add_child(g); s.leaf = Clutter.sheet(g, LEAF, 0.0, Clutter.print_of("world-upside-down"), 1.6, 0); s.leaf.basis = Basis(Y, PI / 2) * Basis(X, PI / 2) * Basis(Y, 0.03) * Basis.from_scale(Vector3(0.62, 0.62, 0.62))
	var k := Joiner.new(g)
	for q in [-1.0, 1.0]: k.nail(iron, LEAF + X * 0.9 + Y * 12.6 + Z * q * 9.2, X, 0.55)
	k.done()
