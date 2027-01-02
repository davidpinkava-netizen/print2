class_name Stock
extends RefCounted
## What the shop has, seen in the shop itself (D, 2 January 2027): every ream and every pot of ink, a slip on the stone for each order
## promised, the blocks that have been cut, in their rack in the hearth room, and whatever has been bought to better the place. Nothing here is played with, and nothing of
## it is for show: what stands here is what the books say. Sizes in centimetres.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const REAMS := 10; const POTS := 9; const SLIPS := 6; const FACES := 7; const PILE := 46
const OLD := ["whale", "comet", "sun"]   # blocks that came with the shop: they have done their work
const RACK := Vector3(-314, 0, -75); const BOARDS := [88.0, 124.0, 160.0]; const LONG := 140.0   # against the side wall, out of the fire's reach, for heat splits wood; off the floor, for damp warps it
const OPEN := 6          # as many half-reams as lie open on the bench; the rest are still in their wrappers
var s: Shop
var g: Node3D; var reams := []; var pots := []; var slips := []; var faces := []; var pile: Node3D; var gear := {}   # reams and pots: what has stood there, and what has just come, each joined into one piece
var clutter: Clutter
var seen := {}           # what is shown now
var rng := RandomNumberGenerator.new()
var pear := Wood.mat({wood = true, tone = 0.95, lo = 0.02, side = 0.6, wob = 0.3, seed = 2.0}); var clay := Wood.mat({tone = 1.35, lo = -0.06, side = 0.7, wob = 0.05})
var cloth := Wood.mat({tone = 1.9, lo = -0.15, side = 0.7, wob = 0.1}); var wrap := Wood.mat({square = true, tone = 0.95, lo = 0.02, side = 0.55, wob = 0.15, stuff = 32.0}); var cord := Wood.mat({tone = 1.1, lo = 0.0, side = 0.7, wob = 0.05})
var type_m := Wood.mat({tone = 1.5, ang = 0.6, lo = -0.05, side = 0.75, wob = 0.05, stuff = 24.0}); var dark := Wood.mat({tone = 0.0})

func _init(shop: Shop, clutter_: Clutter) -> void: s = shop; clutter = clutter_; rng.seed = 1647; g = Wood.group(s); rack()

func clear(a: Array) -> void:
	for n in a: if n: g.remove_child(n); n.queue_free()
	a.clear()
func stack(a: Array, was: int, now: int, put: Callable) -> void:
	clear(a)
	for q in [[0, mini(was, now)], [was, now]]:
		if q[1] <= q[0]: continue
		var n := Wood.group(g); var k := Joiner.new(n)
		for i in range(q[0], q[1]): put.call(k, i)
		k.done(); n.set_meta("new", q[0] == was and now > was); a.append(n)
func ream(k: Joiner, i: int) -> void: clutter.ream(k, Vector3(-104 - (i % 2) * 1.5 + (i / 5) * 2, (i % 5) * 8.2, 116 + (i / 5) * 38), [0.10, -0.05, 0.04, 0.13, 0.0][i % 5] + (i / 5) * 0.12)

## A gallipot of ink, its mouth tied over with cloth.
func pot(k: Joiner, i: int) -> void:
	var at := Vector3(-67 + (i % 3) * 14.5, 0, 112 - (i / 3) * 15 + (i % 3) % 2 * 3)
	k.turn(clay, Joiner.crom([Vector2(0, 0), Vector2(5.0, 0), Vector2(6.2, 3), Vector2(6.6, 8), Vector2(5.8, 12.6), Vector2(4.9, 14), Vector2(5.4, 15.2)], 2), at, Basis(), 18)
	k.turn(cloth, [Vector2(5.9, 12.4), Vector2(5.2, 13.6), Vector2(5.5, 15.1), Vector2(4.6, 16.0), Vector2(0, 16.2 + (i % 3) * 0.2)], at, Basis(), 18); k.turn(cord, [Vector2(5.2, 13.3), Vector2(5.6, 13.6), Vector2(5.2, 13.9)], at, Basis(), 16)

## The customer's words, as he left them: a slip in his hand, and no two hands alike.
func slip(n: Node3D, i: int, id: String) -> void:
	var r := RandomNumberGenerator.new(); r.seed = hash(id); var im := Image.create(140, 190, true, Image.FORMAT_L8); im.fill(Color.WHITE)
	var y := 34.0; var line := 0
	while y < 176.0:
		var x := 14.0 + (22.0 if line == 0 else 0.0); var end := (112.0 if line == 0 else r.randf_range(104, 128))
		while x < end:
			var long := r.randf_range(7, 24); var p := r.randf() * 6.0
			for q in int(long * 3.0):
				var a := x + q / 3.0; var b := y + sin(a * 1.45 + p) * 2.3 * (1.9 if sin(a * 0.41 + p) > 0.86 else 1.0) - (a - 70.0) * 0.02
				for d in (2 if line == 0 else 1): im.set_pixel(clampi(int(a) + d, 0, 139), clampi(int(b), 0, 189), Color.BLACK); im.set_pixel(clampi(int(a) + d, 0, 139), clampi(int(b) + 1, 0, 189), Color(0.25, 0.25, 0.25))
			x += long + 5.0
		y += 15.0 if line == 0 else 10.5; line += 1
	im.generate_mipmaps()
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.2, ang = 0.9, wob = 0.1, lo = -0.2, side = 0.0, turn = 0.6}); m.set_shader_parameter("art", ImageTexture.create_from_image(im))
	var one := Image.create(1, 1, false, Image.FORMAT_L8); one.fill(Color(0.52, 0.52, 0.52)); var t := ImageTexture.create_from_image(one)
	m.set_shader_parameter("ink_map", t); m.set_shader_parameter("press_map", t); m.set_shader_parameter("is_printed", 1.0); m.set_shader_parameter("lot", r.randf())
	var o := Clutter.sheet(n, Vector3.ZERO, [0.10, -0.16, 0.05, 0.22, -0.08, 0.14][i], m, 3.4, i % 2); o.scale = Vector3(0.31, 0.38, 0.29)
	n.position = (Stone.AT + Vector3([-9.0, 2.5, 14.0, 27.0, -8.0, 6.0][i], Stone.TOP + 0.1 + i * 0.1, [32.4, 33.2, 31.8, 12.0, -32.0, -32.4][i])) * Wood.CM

## A block of pear-tree, its cut face to the room.
func block(n: Node3D, id: String, w: float) -> void:
	var art: Texture2D = Bench.tex("res://art/blocks/%s.png" % id); var h := w * art.get_height() / art.get_width()
	if h > 27.0: w *= 27.0 / h; h = 27.0
	var k := Joiner.new(n); k.timber(pear, Vector3(w, 2.3, h), Vector3(0, -1.15, -h / 2), {r = 0.12, n = 1, along = 0, seed = float(hash(id) % 97)}); k.done()
	var m := Wood.mat({shader = preload("res://shaders/block.gdshader"), wood = true, tone = 0.8, ang = 0.0, wob = 0.3}); var one := Image.create(2, 2, false, Image.FORMAT_L8); one.fill(Color.WHITE)
	for a in [["art", art], ["relief", Bench.tex("res://art/relief/%s.png" % id)], ["size_cm", Vector2(w, h)], ["cut_map", ImageTexture.create_from_image(one)], ["inked", 1.0]]: m.set_shader_parameter(a[0], a[1])
	Wood.plane(n, w - 0.3, h - 0.3, m, 0, 0.06, -h / 2)
## Where the i-th face stands: five to a board, leaning on the wall.
func place(i: int) -> Node3D:
	var n := Wood.group(g, RACK.x + (i % 5 - 2) * 27.2 + [0.4, -0.6, 0.2, 0.7, -0.3][i % 5], BOARDS[1 - i / 5] + 1.4, RACK.z + 11.0 + (i * 3 % 4) * 0.5)
	n.rotation = Vector3(PI / 2 - 0.30 - (i * 7 % 5) * 0.012, [0.03, -0.05, 0.04, -0.02, 0.06][(i * 2) % 5], 0); return n
func rack() -> void:
	var k := Joiner.new(s)
	for i in 3:
		k.timber(s.oak, Vector3(LONG, 2.6, 21), Vector3(RACK.x, BOARDS[i], RACK.z + 11.5), {r = 0.5, amp = 0.2, sag = 0.5, n = 7, seed = 80.0 + i})
		k.timber(s.oak_v, Vector3(LONG, 2.6, 1.6), Vector3(RACK.x, BOARDS[i] + 2.4, RACK.z + 21.4), {r = 0.4, amp = 0.1, seed = 84.0 + i})   # a lath along the edge, so that nothing slides off
	for q in [-1.0, 1.0]:
		for z in [2.6, 20.0]: k.timber(s.oak_v, Vector3(4.6, 112, 4.6), Vector3(RACK.x + q * (LONG / 2 + 2.3), 132, RACK.z + z), {r = 0.5, along = 1, amp = 0.2, seed = 88.0 + q + z})
		for y in BOARDS: k.timber(s.oak, Vector3(3.0, 5, 20), Vector3(RACK.x + q * (LONG / 2 + 2.3), y - 2, RACK.z + 11), {r = 0.4, along = 2, seed = y})
		for i in 3: k.nail(s.iron, Vector3(RACK.x + q * (LONG / 2 + 2.3), BOARDS[i] - 2, RACK.z + 22.4), Z, 0.6)
	k.done()
	for i in OLD.size(): block(place([7, 9, 5][i]), OLD[i], [25.0, 20.0, 14.0][i])
## The last that were cut stand with their faces out, the others on edge like books on the board above them.
func blocks(ids: Array) -> void:
	clear(faces); clear([pile]); pile = null; ids = ids.filter(func(b): return not b in OLD)
	var up := ids.slice(-FACES); up.reverse(); var down := mini(ids.size() - up.size(), PILE)
	for i in up.size(): var n := place([2, 1, 3, 0, 4, 6, 8][i]); block(n, up[i], 24.0); faces.append(n)
	if down == 0: return
	pile = Wood.group(g); var k := Joiner.new(pile)
	for i in down:
		var h := 15.0 + (i * 7 % 6) * 1.5; var x := RACK.x - LONG / 2 + 3.0 + i * 2.75
		k.timber(pear if i % 3 else s.oak, Vector3(2.3, h, 15 - i % 4), Vector3(x, BOARDS[2] + 1.4 + h / 2, RACK.z + 11), {r = 0.15, n = 1, along = 2, seed = i * 1.3}); k.timber(dark, Vector3(0.25, h - 0.6, 14.4 - i % 4), Vector3(x + 1.2, BOARDS[2] + 1.4 + h / 2, RACK.z + 11), {r = 0.05, n = 1, k = 1})
	k.done()

## The way up to the drying loft: a ladder, and the trap it goes up through.
func ladder() -> Node3D:
	var n := Wood.group(g, 22, 0, -92); var k := Joiner.new(n); var top := Vector3(0, 236, -34)
	for q in [-1.0, 1.0]: k.rod(s.oak, [Vector3(q * 20, 0, 0), Vector3(q * 18, 118, -17), top + X * q * 16], [2.5, 2.3, 2.0], 9)
	for i in 8: var t := (i + 0.7) / 8.2; var at := top * t; k.rod(s.oak_v, [at - X * (20.5 - 4 * t), at + X * (20.5 - 4 * t)], 1.5, 8)
	for q in [-1.0, 1.0]: k.timber(s.oak_d, Vector3(4, 5, 52), Vector3(q * 29, 232, -24), {r = 0.5, along = 2, seed = q}); k.timber(s.oak_d, Vector3(62, 5, 4), Vector3(0, 232, -24 + q * 26), {r = 0.5, seed = q + 4.0})
	k.timber(dark, Vector3(56, 0.6, 50), Vector3(0, 233.6, -24), {r = 0.1, n = 1, k = 1}); k.done(); return n

## The joiner's press for the book work: two cheeks, a head, a screw of wood with a bar through it, and books drying under the board.
func standing_press() -> Node3D:
	var n := Wood.group(g, -168, 0, 14); n.rotation.y = 0.95; var k := Joiner.new(n)
	k.timber(s.oak, Vector3(84, 14, 34), Vector3(0, 11, 0), {r = 1.0, amp = 0.25, seed = 61.0}); k.timber(s.oak, Vector3(84, 17, 24), Vector3(0, 146, 0), {r = 1.1, amp = 0.25, seed = 62.0}); k.timber(s.oak_v, Vector3(90, 4, 30), Vector3(0, 157, 0), {r = 0.8, seed = 63.0})
	for q in [-1.0, 1.0]:
		k.timber(s.oak, Vector3(11, 150, 17), Vector3(q * 36, 79, 0), {r = 0.9, along = 1, amp = 0.25, seed = 64.0 + q}); k.timber(s.oak_d, Vector3(13, 6, 46), Vector3(q * 36, 3, 0), {r = 0.8, along = 2, seed = 66.0 + q})
		for y in [11.0, 146.0]: k.pin(s.oak_d, Vector3(q * 36, y, 12.5 if y > 99 else 17.5), Z, 1.3, 0.8)
	k.worms(s.oak_v, 5.2, 1.2, 7.0, 2, 84, 138); k.turn(s.oak_v, [Vector2(0, 66), Vector2(6.4, 66), Vector2(8.4, 68), Vector2(8.6, 80), Vector2(6.0, 83), Vector2(5.2, 85)], Vector3.ZERO, Basis(), 20)
	k.rod(s.iron, [Vector3(-30, 74, 21), Vector3(9, 74, -6)], 1.5, 8)
	k.timber(s.oak, Vector3(56, 6, 34), Vector3(0, 63, 0), {r = 0.7, seed = 70.0}); var y := 18.0
	for i in 9:   # books in sheets, boards between them
		var h := [4.4, 3.6, 5.2, 4.0, 4.8, 3.4, 4.6, 3.8, 4.2][i] as float
		for q in [-1.0, 1.0]: k.timber(wrap if (i + int(q)) % 3 else s.pale, Vector3(21, h - 0.5, 27), Vector3(q * 12 + sin(i * 2.0), y + h / 2, cos(i * 3.0)), {r = 0.3, n = 1, rot = Basis(Y, sin(i * 5.0 + q) * 0.05)})
		y += h - 0.2; k.timber(s.oak_d, Vector3(50, 1.0, 31), Vector3(0, y + 0.3, 0), {r = 0.2, n = 1}); y += 0.8
	k.done(); return n

## New letter from the founder, page by page in paper and cord; one is undone.
func fount() -> Node3D:
	var n := Wood.group(g, 164, 0, -64); var k := Joiner.new(n)
	for i in 7:
		var at := Vector3([-9.0, 9.0, -8.0, 10.0, -9.5, 24.0, 8.0][i], [0, 0, 6, 6, 12, 0, 12][i], [0, 1, 0.6, -0.6, 0, 9, 0][i]); var b := Basis(Y, [0.05, -0.08, 0.1, 0.02, -0.06, 0.5, 0.12][i])
		k.timber(wrap, Vector3(16, 5.8, 21), at + Y * 2.9, {r = 0.5, rot = b, n = 2, amp = 0.15}); 
		for c in [Vector3(0.5, 6.1, 21.4), Vector3(16.4, 6.1, 0.5)]: k.timber(cord, c, at + Y * 2.9, {r = 0.15, rot = b, n = 1, k = 1})
	var on := Vector3(-27, 0, 10); k.timber(wrap, Vector3(26, 0.3, 28), on + Y * 0.2, {r = 0.1, rot = Basis(Y, 0.3), n = 2}); k.timber(type_m, Vector3(14, 2.4, 19), on + Y * 1.6, {r = 0.1, rot = Basis(Y, 0.24), n = 1, k = 1}); k.done(); return n

## Shows what there is. What comes in while you look on is set down; what goes is gone. Says whether anything was set down.
func show(wrapped: int, led: Ledger, quiet: bool) -> bool:
	var now := {reams = mini(wrapped, REAMS), pots = mini(led.ink, POTS), slips = led.promised.slice(0, SLIPS).map(func(q): return q.id), blocks = led.shelf.keys().filter(func(b): return ResourceLoader.exists("res://art/relief/%s.png" % b)), gear = led.gear.duplicate()}
	if now == seen: return false
	var came := 0
	for p in [["reams", reams, ream], ["pots", pots, pot]]:
		if seen.get(p[0], 0) != now[p[0]]: stack(p[1], seen.get(p[0], 0), now[p[0]], p[2]); came += int(now[p[0]] > seen.get(p[0], 0))
	if seen.get("slips", []) != now.slips:
		clear(slips)
		for i in now.slips.size(): var n := Wood.group(g); slip(n, i, now.slips[i]); slips.append(n)
	if seen.get("blocks", []) != now.blocks: blocks(now.blocks)
	for q in {loft = ladder, bookpress = standing_press, type = fount}:
		if q in now.gear and not gear.has(q): gear[q] = {loft = ladder, bookpress = standing_press, type = fount}[q].call()
		elif not q in now.gear and gear.has(q): clear([gear[q]]); gear.erase(q)
	s.screw("screw" in now.gear); seen = now
	if quiet or came == 0: return false
	for n in reams + pots:
		if n.get_meta("new"): n.position.y = 0.16; n.create_tween().tween_property(n, "position:y", 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	return true
