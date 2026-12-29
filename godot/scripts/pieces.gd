class_name Pieces
extends Node3D
## The forme in real pieces: every letter a sort on its own body, spaces and quads lower, leads between the lines, rules, a border
## in lengths, each cut of the picture on its own squared block, and wooden furniture in the great gaps.
## Lines once set are kept, so that a click changes only what it must.

const P := Vector2(1024, 1400)     # the page as page.gd sets it out
const CM := 0.01
const CELL := 8                    # px of the squares in which free room is counted
const ROWS := 15                   # the type comes in so many rows
var metal: ShaderMaterial; var black: ShaderMaterial; var ink_map: Texture2D
var glyphs := {}; var lines := {}; var fills := {}
var rows := ROWS                   # how many rows are set so far
var st: SurfaceTool; var rng := RandomNumberGenerator.new()
var taken := PackedByteArray(); var W := int(P.x / CELL); var H := int(P.y / CELL)
var cuts: Node3D                   # the blocks of the picture
var last := ""

# A piece you choose is lifted out and hangs in the air, drifting a little; another comes down in its place; let go, it drops home.
signal touched(how: String, big: float)    # "up" or "down", and how large the piece is, 0 to 1
const HOVER := 3.4                 # cm above its bed
const FALL := 420.0                # cm a second, each second: a little gentler than the world's
var up := ""                       # the box whose piece is held up
var held := {}                     # {box: id, y and v in cm, off: how far it has still to slide, node, big, seed, home}}
var fresh := true                  # a new job: what lies here now belongs to the last one
var clock := 0.0

func _init() -> void:
	metal = Wood.mat({shader = preload("res://shaders/sort.gdshader"), tone = 2.2, ang = 0.75, lo = -0.05, wob = 0.02})
	black = Wood.mat({shader = preload("res://shaders/letter.gdshader"), tone = 1.6, ang = 0.75, wob = 0.02})

static func at(p: Vector2, y := 0.0) -> Vector3: return Vector3((0.5 - p.x / P.x) * Shop.PAGE.x, y, (p.y / P.y - 0.5) * Shop.PAGE.y) * CM

## Lays the pieces out as the page now stands. blocks: where each cut stands, in parts of the page, and whether it is yours. art: the picture alone.
func lay(page: Page, blocks: Array, art: Texture2D) -> void:
	var now := str([blocks, art.get_instance_id() if art else 0, page.vp.get_children().map(func(c): return [c.position, c.size, c.text if c is Label else ""])])
	if now == last: return
	last = now
	for c in get_children(): if c.has_meta("kept"): remove_child(c)
	for c in get_children(): if c != cuts and not c.has_meta("tossed"): c.free()
	taken.resize(W * H); taken.fill(0); var edge := 4.0
	for c in page.vp.get_children():
		if c is Label: words(c)
		elif c is ColorRect and c.size.y == 5: start(); brick(Rect2(c.position, c.size), 2.45, 1.0); piece(st.commit(), metal, c.position.y); take(Rect2(c.position, c.size))
		elif c is TextureRect and c.size == P: border(c.texture); edge = 48.0
	var were := held; held = {}; var old := cuts; cuts = Node3D.new(); add_child(cuts)
	if art:
		var r: Rect2 = page.pic_rect; var whole := on_stone(Rect2(r.position * P, r.size * P)); var m := carved(art, whole.size); var plain := carved(art, whole.size); plain.set_shader_parameter("crossed", false); var sketch := carved(art, whole.size); sketch.set_shader_parameter("drawn", 1.0)
		for b in blocks:
			var q := Rect2(b[2].position * P, b[2].size * P); take(q); var o := on_stone(q).grow(-0.02); var mid := o.get_center()
			var g := Node3D.new(); cuts.add_child(g); g.position = Vector3(mid.x, 0, mid.y) * CM; var a := slab(g, square(o), 2.4, sketch if b.size() > 3 and not b[3] else (m if o.get_area() > 70.0 else plain), whole); a.position = -g.position; g.set_meta("row", a.get_meta("row"))
			var w: Dictionary = were.get(b[0], {}); var one: bool = b[0] == "block"
			var h := {id = b[1], y = 0.0 if one else 13.0, v = 0.0, off = Vector2.ZERO, node = g, big = clampf(o.get_area() / 160.0, 0.0, 1.0), seed = rng.randf() * 90.0, home = mid}
			if not fresh and w.size() and w.id == b[1]: h.y = w.y; h.v = w.v; h.seed = w.seed; h.off = w.off + w.home - mid
			elif not fresh and w.size(): toss(w)
			held[b[0]] = h
	if not fresh:
		for k in were: if not held.has(k): toss(were[k])
	fresh = false; if old: old.queue_free()
	place()
	fill(edge, Rect2(page.pic_rect.position * P, page.pic_rect.size * P))
	show_rows(rows)
	if lines.size() > 160: lines.clear()
	if fills.size() > 60: fills.clear()

func start_afresh() -> void: fresh = true; last = ""
func height(k: String) -> float: return held[k].y if held.has(k) and held[k].node.visible else 0.0

## A piece that is changed for another is tossed aside, over the edge of the forme.
func toss(h: Dictionary) -> void:
	if not is_instance_valid(h.node) or not h.node.visible: return
	h.node.reparent(self); h.node.remove_meta("row"); h.node.set_meta("tossed", true); var from: Vector3 = h.node.position; var side := -1.0 if from.x < 0 else 1.0
	var t := create_tween(); t.tween_method(func(u: float): h.node.position = from + Vector3(side * 52.0 * u * u, 7.0 * sin(u * PI) + 3.0 * u, -6.0 * u) * CM; h.node.rotation = Vector3(0.5 * u, side * -0.7 * u, side * -0.6 * u), 0.0, 1.0, 0.55); t.tween_callback(h.node.queue_free)

func _process(dt: float) -> void:
	clock += dt; var left := minf(dt, 0.1)
	while left > 0.0:
		var s := minf(left, 1.0 / 120.0); left -= s
		for k in held:
			var h: Dictionary = held[k]; if not cuts.visible or not h.node.visible: continue
			h.off *= exp(-9.0 * s)
			if k == up:
				if h.y < 0.05 and h.v <= 0.0: touched.emit("up", h.big)
				h.v += ((HOVER - h.y) * 70.0 - h.v * 13.0) * s; h.y = maxf(h.y + h.v * s, 0.0)
			elif h.y > 0.0:
				h.v -= FALL * s; h.y += h.v * s
				if h.y <= 0.0: h.y = 0.0; h.v = 0.0; touched.emit("down", h.big)
	place()

func place() -> void:
	for k in held:
		var h: Dictionary = held[k]; var a := clampf(h.y / HOVER, 0.0, 1.0) * (1.0 if k == up else 0.4); var t: float = clock + h.seed
		h.node.position = Vector3(h.home.x + h.off.x + a * 0.16 * sin(t * 0.83), h.y + a * 0.22 * sin(t * 1.31), h.home.y + h.off.y + a * 0.13 * sin(t * 0.61)) * CM
		h.node.rotation = Vector3(0.028 * sin(t * 0.97), 0.020 * sin(t * 0.53), 0.034 * sin(t * 0.71)) * a

func show_rows(n: int) -> void:
	rows = n
	for c in get_children(): if c.has_meta("row"): c.visible = c.get_meta("row") < n
	if cuts:
		for c in cuts.get_children(): c.visible = c.get_meta("row") < n

func row_of(y: float) -> int: return clampi(int(y / P.y * ROWS), 0, ROWS - 1)
func piece(mesh: Mesh, m: Material, y: float) -> MeshInstance3D:
	var a := Wood.add(self, mesh, m); a.set_meta("row", row_of(y)); return a

# ---------- metal ----------

func start() -> void: st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
func on_stone(r: Rect2) -> Rect2: var a := at(r.end) / CM; var b := at(r.position) / CM; return Rect2(a.x, b.z, b.x - a.x, a.z - b.z)

## One squared piece. r in px of the page, top in cm above the stone.
func brick(r: Rect2, top: float, hatch := 0.0, wood := 0.0) -> void:
	var q := on_stone(r); var a := q.position; var b := q.end; var s := q.size; st.set_color(Color(rng.randf(), hatch, wood))
	var side := func(v: Array, n: Vector3, z: Vector2) -> void:
		st.set_normal(n); st.set_uv2(z)
		for k in [0, 1, 2, 0, 2, 3]: st.set_uv(Vector2(0.0 if k in [0, 3] else z.x, 0.0 if k < 2 else z.y)); st.add_vertex(v[k] * CM)
	side.call([Vector3(a.x, top, a.y), Vector3(b.x, top, a.y), Vector3(b.x, top, b.y), Vector3(a.x, top, b.y)], Vector3.UP, s)
	for z in [[a.y, Vector3.FORWARD], [b.y, Vector3.BACK]]: side.call([Vector3(a.x, 0, z[0]), Vector3(b.x, 0, z[0]), Vector3(b.x, top, z[0]), Vector3(a.x, top, z[0])], z[1], Vector2(s.x, top))
	for x in [[a.x, Vector3.LEFT], [b.x, Vector3.RIGHT]]: side.call([Vector3(x[0], 0, a.y), Vector3(x[0], 0, b.y), Vector3(x[0], top, b.y), Vector3(x[0], top, a.y)], x[1], Vector2(s.y, top))

func take(r: Rect2) -> void:
	for y in range(maxi(0, int(r.position.y / CELL)), mini(H, ceili(r.end.y / CELL))): for x in range(maxi(0, int(r.position.x / CELL)), mini(W, ceili(r.end.x / CELL))): taken[y * W + x] = 1

func words(l: Label) -> void:
	var size: int = l.get_theme_font_size("font_size"); var f: Font = l.get_theme_font("font"); var rows_ := {}
	for i in l.text.length():
		var b := l.get_character_bounds(i); if b.size.x <= 0 or l.text[i] == "\n": continue
		if not rows_.has(b.position.y): rows_[b.position.y] = []
		rows_[b.position.y].append([l.text[i], b])
	for y in rows_:
		var r: Array = rows_[y]
		while r.size() and r[-1][0] == " ": r.pop_back()
		if r.is_empty(): continue
		var o: Vector2 = r[0][1].position; var key := "%s|%s|%d" % ["".join(r.map(func(c): return c[0])), f.resource_path, size]
		var tall: float = r[0][1].size.y; var pitch := tall - int(size * 0.12)
		if not lines.has(key): lines[key] = set_line(r, o, f, size, tall, pitch)
		var g: Node3D = lines[key]; if g.get_parent(): g = lines[key].duplicate()   # the same line twice on one sheet
		else: g.set_meta("kept", true)
		add_child(g); g.position = at(o + l.position) - at(Vector2.ZERO); g.set_meta("row", row_of(o.y + l.position.y + tall / 2))
		take(Rect2(o + l.position + Vector2(0, (tall - pitch) / 2), Vector2(r[-1][1].end.x - o.x, pitch - 1.0)).grow(-3))

func set_line(r: Array, o: Vector2, f: Font, size: int, tall: float, pitch: float) -> Node3D:
	var g := Node3D.new(); start(); var faces := SurfaceTool.new(); faces.begin(Mesh.PRIMITIVE_TRIANGLES)
	for c in r:
		var b: Rect2 = c[1]; var p := b.position - o; var space: bool = c[0] == " "
		brick(Rect2(p + Vector2(0, (tall - pitch) / 2), Vector2(b.size.x, pitch - 1.0)), 1.65 if space else 2.1)
		if space: continue
		var key := "%s|%s|%d" % [c[0], f.resource_path, size]
		if not glyphs.has(key):
			var t := TextMesh.new(); t.text = c[0]; t.font = f; t.font_size = 72; t.pixel_size = Shop.PAGE.x / P.x * CM * size / 72.0; t.depth = 0.3 * CM; t.curve_step = 1.0 if size > 60 else 2.5
			t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; t.vertical_alignment = VERTICAL_ALIGNMENT_TOP; glyphs[key] = t
		faces.append_from(glyphs[key], 0, Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), at(p, 2.25)))   # type is a mirror image
	Wood.add(g, st.commit(), metal); Wood.add(g, faces.commit(), black); return g

## What is left is filled up: leads between the lines, quads where there is room, wood in the great gaps beside a picture.
func fill(edge: float, pic: Rect2) -> void:
	var key := str([edge, pic, hash(taken)])
	if not fills.has(key):
		var by_row := []; for i in ROWS: by_row.append(null)
		var x0 := ceili(edge / CELL); var x1 := int((P.x - edge) / CELL); var y1 := int((P.y - edge) / CELL)
		for y in range(x0, y1):
			var x := x0
			while x < x1:
				if taken[y * W + x]: x += 1; continue
				var n := 0; while x + n < x1 and not taken[y * W + x + n]: n += 1
				var wood := n > 4 and (y + 0.5) * CELL > pic.position.y and (y + 0.5) * CELL < pic.end.y and (x + n + 1) * CELL > pic.position.x and (x - 1) * CELL < pic.end.x; var most := 9 if wood else 6; var h := 1
				while h < most and y + h < y1 and (not wood or (y + h) * CELL < pic.end.y):
					var clear := true
					for k in n: if taken[(y + h) * W + x + k]: clear = false; break
					if not clear: break
					h += 1
				var i := row_of((y + h * 0.5) * CELL)
				if by_row[i] == null: start(); by_row[i] = st
				st = by_row[i]
				var step := (30 if wood else maxi(h, 4)) if h > 2 else 38; var k := 0
				while k < n:
					var m := mini(step, n - k); if n - k - m < 3: m = n - k
					var r := Rect2((x + k) * CELL, y * CELL, m * CELL - 1, h * CELL - 1)
					if h < 3: brick(r, 1.5, 0.3)
					elif wood: brick(r, 1.45, 0.0, 1.0)
					else: brick(r, 1.75)
					take(r); k += m
				x += n
		fills[key] = by_row.map(func(s): return s.commit() if s else null)
	for i in ROWS: if fills[key][i]: piece(fills[key][i], metal, (i + 0.5) / ROWS * P.y)

# ---------- wood ----------

func carved(tex: Texture2D, s: Vector2, deep := 0.9) -> ShaderMaterial:
	var m := Wood.mat({shader = preload("res://shaders/carved.gdshader"), tone = 1.5, ang = 0.2, lo = 0.02, side = 0.6, wob = 0.3})
	for k in [["art", tex], ["size_cm", s], ["page_cm", Shop.PAGE], ["depth_cm", deep], ["ink_map", ink_map]]: m.set_shader_parameter(k[0], k[1])
	return m
static func square(r: Rect2) -> PackedVector2Array: return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])

## A piece of any outline (cm on the stone), standing h high; its top shows its own part of the whole picture.
static func slab(to: Node3D, o: PackedVector2Array, h: float, m: Material, whole := Rect2()) -> MeshInstance3D:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var mid := 0.0
	if Geometry2D.is_polygon_clockwise(o): o.reverse()
	for k in Geometry2D.triangulate_polygon(o): s.set_normal(Vector3.UP); s.set_uv((o[k] - whole.position) / whole.size if whole.size.x > 0 else o[k]); s.add_vertex(Vector3(o[k].x, h, o[k].y) * CM)
	for i in o.size():
		var a := o[i]; var b := o[(i + 1) % o.size()]; var n := Vector2((b - a).y, -(b - a).x).normalized(); mid += a.y / o.size()
		for q in [[a, 0.0], [b, 0.0], [b, h], [a, 0.0], [b, h], [a, h]]: s.set_normal(Vector3(n.x, 0, n.y)); s.set_uv(Vector2.ZERO); s.add_vertex(Vector3(q[0].x, q[1], q[0].y) * CM)
	var a := Wood.add(to, s.commit(), m); a.set_meta("row", clampi(int((mid / Shop.PAGE.y + 0.5) * ROWS), 0, ROWS - 1)); return a

func border(tex: Texture2D) -> void:
	var m := carved(tex, Shop.PAGE, 0.35); var whole := Rect2(-Shop.PAGE / 2, Shop.PAGE); var t := 46.0; var n := 9; var v := 13
	var all := []
	for i in n: for y in [0.0, P.y - t]: all.append(Rect2(P.x / n * i, y, P.x / n, t))
	for i in v: for x in [0.0, P.x - t]: all.append(Rect2(x, t + (P.y - 2 * t) / v * i, t, (P.y - 2 * t) / v))
	for r in all: take(r); slab(self, square(on_stone(r).grow(-0.02)), 2.4, m, whole)
