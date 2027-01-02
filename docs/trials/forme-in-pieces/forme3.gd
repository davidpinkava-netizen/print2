class_name Forme3
## A trial: the forme in real pieces.
const P := Vector2(1024, 1400)
const CM := 0.01
var g; var root: Node3D; var bodies: SurfaceTool; var faces: SurfaceTool; var rng := RandomNumberGenerator.new()
var busy := {}   # cells of 8 px already filled
var glyphs := {}
func at(p: Vector2, y: float) -> Vector3: return Vector3((0.5 - p.x / P.x) * Shop.PAGE.x, y, (p.y / P.y - 0.5) * Shop.PAGE.y) * CM
func brick(r: Rect2, top: float, dark := 0.0, low := 0.0) -> void:
	var a := at(r.position, 0) / CM; var b := at(r.end, 0) / CM; var x0 := minf(a.x, b.x); var x1 := maxf(a.x, b.x); var z0 := minf(a.z, b.z); var z1 := maxf(a.z, b.z)
	var lot := Color(rng.randf(), dark, 0)
	var quad := func(q: Array, n: Vector3, s: Vector2) -> void:
		for k in [0, 1, 2, 0, 2, 3]:
			bodies.set_normal(n); bodies.set_color(lot); bodies.set_uv([Vector2.ZERO, Vector2(s.x, 0), s, Vector2(0, s.y)][k]); bodies.set_uv2(s); bodies.add_vertex(q[k] * CM)
	var s := Vector2(x1 - x0, z1 - z0); var h := top - low
	quad.call([Vector3(x0, top, z0), Vector3(x1, top, z0), Vector3(x1, top, z1), Vector3(x0, top, z1)], Vector3.UP, s)
	quad.call([Vector3(x0, low, z1), Vector3(x1, low, z1), Vector3(x1, top, z1), Vector3(x0, top, z1)], Vector3.BACK, Vector2(s.x, h))
	quad.call([Vector3(x0, low, z0), Vector3(x1, low, z0), Vector3(x1, top, z0), Vector3(x0, top, z0)], Vector3.FORWARD, Vector2(s.x, h))
	for e in [[x0, Vector3.LEFT], [x1, Vector3.RIGHT]]: quad.call([Vector3(e[0], low, z0), Vector3(e[0], low, z1), Vector3(e[0], top, z1), Vector3(e[0], top, z0)], e[1], Vector2(s.y, h))
func take(r: Rect2) -> void:
	for y in range(int(r.position.y / 8), ceili(r.end.y / 8)): for x in range(int(r.position.x / 8), ceili(r.end.x / 8)): busy[Vector2i(x, y)] = true
func letter(l: Label, ch: String, r: Rect2, size: int) -> void:
	var f: Font = l.get_theme_font("font"); var k := "%s %s %d" % [ch, f.resource_path, size]
	if not glyphs.has(k):
		var t := TextMesh.new(); t.text = ch; t.font = f; t.font_size = 72; t.pixel_size = Shop.PAGE.x / P.x * CM * size / 72.0; t.depth = 0.26 * CM; t.curve_step = 1.0 if size > 60 else 2.0
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; t.vertical_alignment = VERTICAL_ALIGNMENT_TOP; glyphs[k] = t
	faces.append_from(glyphs[k], 0, Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), at(r.position, 2.33)))
func build(game, way: int) -> void:
	g = game; rng.seed = 5; if root: root.queue_free()
	root = Wood.group(g.shop.forme); g.shop.page_g.visible = false
	bodies = SurfaceTool.new(); bodies.begin(Mesh.PRIMITIVE_TRIANGLES); faces = SurfaceTool.new(); faces.begin(Mesh.PRIMITIVE_TRIANGLES)
	busy = {}
	var edge := 4.0
	for c in g.page.vp.get_children():
		if c is Label:
			var size: int = c.get_theme_font_size("font_size"); var pitch := 0.0
			for i in c.text.length():
				var b: Rect2 = c.get_character_bounds(i); if b.size.x <= 0: continue
				b.position += c.position; pitch = b.size.y - int(size * 0.12)
				var body := Rect2(b.position + Vector2(0, (b.size.y - pitch) * 0.5), Vector2(b.size.x, pitch - 1.0)); take(body.grow(-3))
				if c.text[i] in [" ", "\n"]: brick(body, 1.75, 0.35)
				else: brick(body, 2.2); letter(c, c.text[i], b, size)
		elif c is ColorRect and c.size.y == 5: brick(Rect2(c.position, c.size), 2.45, 1.0); take(Rect2(c.position, c.size))
		elif c is TextureRect and c.size == P: border(c.texture); edge = 50.0
	blocks(way)
	# the rest is filled up: long low leads between the lines, square quads where there is room
	var W := int((P.x - edge) / 8); var H := int((P.y - edge) / 8); var x0 := ceili(edge / 8)
	for y in range(x0, H):
		var x := x0
		while x < W:
			if busy.has(Vector2i(x, y)): x += 1; continue
			var n := 0; while x + n < W and not busy.has(Vector2i(x + n, y)): n += 1
			var h := 1
			while h < 7 and y + h < H:
				var clear := true
				for k in n: if busy.has(Vector2i(x + k, y + h)): clear = false; break
				if not clear: break
				h += 1
			var step: int = mini(n, 38 if h < 3 else maxi(h, 4)); var k := 0
			while k < n:
				var m := mini(step, n - k); if n - k - m < 2: m = n - k
				var r := Rect2((x + k) * 8, y * 8, m * 8 - 1, h * 8 - 1); brick(r, 1.6 if h < 3 else 1.85, 0.3 if h < 3 else 0.0); take(r); k += m
			x += n
	var bm := Wood.mat({shader = preload("res://shaders/sort.gdshader"), tone = 2.2, ang = 0.75, lo = -0.05, wob = 0.02}); Wood.add(root, bodies.commit(), bm)
	faces.index(); Wood.add(root, faces.commit(), Wood.mat({shader = preload("res://shaders/letter.gdshader"), tone = 1.6, ang = 0.75, wob = 0.02}))
	Wood.box(root, Shop.PAGE.x, 0.6, Shop.PAGE.y, g.shop.lead, 0, 0.3, 0)
	for q in g.shop.quoins: q.visible = false
	for q in [[19.2, -11, 0], [19.2, 9, 0], [-9, 24.4, 1], [9, 24.4, 1]]: wedges(q[0], q[1], q[2])
func wedges(x: float, z: float, lying: int) -> void:
	var m := Wood.mat({square = true, tone = 1.9, lo = 0.02, side = 0.6})
	for s in [1, -1]:
		var o := PackedVector2Array([Vector2(0.05, -3.6), Vector2(0.55, -3.6), Vector2(1.45, 3.6), Vector2(0.05, 3.6)]) if s == 1 else PackedVector2Array([Vector2(-1.45, -3.6), Vector2(0.45, -3.6), Vector2(1.35, 3.6), Vector2(-1.45, 3.6)])
		if s == 1: o = PackedVector2Array([Vector2(0.55, -3.6), Vector2(1.45, -3.6), Vector2(1.45, 3.6), Vector2(1.45, 3.6)]); o = PackedVector2Array([Vector2(0.0, -3.4), Vector2(1.15, -3.4), Vector2(1.15, 3.4), Vector2(0.75, 3.4)])
		else: o = PackedVector2Array([Vector2(-1.0, -3.8), Vector2(-0.1, -3.8), Vector2(0.65, 3.0), Vector2(-1.0, 3.0)])
		for i in o.size(): o[i] = (Vector2(o[i].y, o[i].x) if lying else o[i]) + Vector2(x, z)
		slab(o, 2.3 if s == 1 else 2.1, m if s == 1 else Wood.mat({square = true, tone = 0.6, lo = 0.2, side = 0.6}), Rect2())
## A piece with any outline (cm, on the stone), standing h high.
func slab(o: PackedVector2Array, h: float, m: Material, whole: Rect2, y0 := 0.0) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if Geometry2D.is_polygon_clockwise(o): o.reverse()
	var tri := Geometry2D.triangulate_polygon(o)
	for k in tri:
		st.set_normal(Vector3.UP); st.set_uv((o[k] - whole.position) / whole.size if whole.size.x > 0 else o[k]); st.add_vertex(Vector3(o[k].x, h, o[k].y) * CM)
	for i in o.size():
		var a := o[i]; var b := o[(i + 1) % o.size()]; var n := Vector2((b - a).y, -(b - a).x).normalized()
		for q in [[a, y0], [b, y0], [b, h], [a, y0], [b, h], [a, h]]: st.set_normal(Vector3(n.x, 0, n.y)); st.set_uv(Vector2.ZERO); st.add_vertex(Vector3(q[0].x, q[1], q[0].y) * CM)
	Wood.add(root, st.commit(), m)
func border(tex: Texture2D) -> void:
	var rel := relief_of(tex.get_image()); var m := carved(tex, rel, Shop.PAGE); m.set_shader_parameter("depth_cm", 0.3)
	var whole := Rect2(-Shop.PAGE / 2, Shop.PAGE); var t := 46.0; var n := 9; var v := 13
	var put := func(r: Rect2) -> void:
		take(r); var a := at(r.end, 0) / CM; var b := at(r.position, 0) / CM; var c := Rect2(a.x, b.z, b.x - a.x, a.z - b.z).grow(-0.02)
		slab(PackedVector2Array([c.position, Vector2(c.end.x, c.position.y), c.end, Vector2(c.position.x, c.end.y)]), 2.45, m, whole)
	for i in n: for y in [0.0, P.y - t]: put.call(Rect2(P.x / n * i, y, P.x / n, t))
	for i in v: for x in [0.0, P.x - t]: put.call(Rect2(x, t + (P.y - 2 * t) / v * i, t, (P.y - 2 * t) / v))
func carved(tex: Texture2D, rel: Texture2D, s: Vector2) -> ShaderMaterial:
	var m := Wood.mat({shader = preload("res://shaders/carved.gdshader"), tone = 1.9, ang = 0.2, lo = 0.02, side = 0.6, wob = 0.3})
	m.set_shader_parameter("art", tex); m.set_shader_parameter("relief", rel); m.set_shader_parameter("size_cm", s); return m
func relief_of(src: Image) -> Texture2D:
	var a: Image = src.duplicate(); if a.is_compressed(): a.decompress()
	a.clear_mipmaps(); a.convert(Image.FORMAT_L8); var s := 900.0 / maxi(a.get_width(), a.get_height()); a.resize(int(a.get_width() * s), int(a.get_height() * s), Image.INTERPOLATE_TRILINEAR)
	var w := a.get_width(); var h := a.get_height(); var b := a.get_data(); var far := PackedFloat32Array(); far.resize(w * h)
	for i in w * h: far[i] = 0.0 if b[i] < 128 else 60.0
	for y in h: for x in w: var i := y * w + x; far[i] = minf(far[i], minf(far[i - 1] + 1.0 if x else 60.0, far[i - w] + 1.0 if y else 60.0))
	for y in range(h - 1, -1, -1): for x in range(w - 1, -1, -1): var i := y * w + x; far[i] = minf(far[i], minf(far[i + 1] + 1.0 if x < w - 1 else 60.0, far[i + w] + 1.0 if y < h - 1 else 60.0))
	for i in w * h: b[i] = int(255 * clampf(exp(-far[i] * 0.4) + absf(sin(i % w / 5.0 + sin(i / w * 0.03) * 2.0)) * clampf((far[i] - 5.0) / 12.0, 0, 1) * 0.14, 0, 1))
	return ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_L8, b))
## The picture: every piece its own piece of boxwood, squared or sawn round the figure.
func blocks(way: int) -> void:
	var square := way == 2
	g.is_open(true); var tex: Texture2D = g.box.cut_picture(g.order, g.pic); g.is_open(false)
	var src := tex.get_image(); if src.is_compressed(): src.decompress()
	var R: Rect2 = g.page.pic_rect; var a := at(R.end * P, 0) / CM; var b := at(R.position * P, 0) / CM; var whole := Rect2(a.x, b.z, b.x - a.x, a.z - b.z)
	var m := carved(tex, relief_of(src), whole.size)
	var s := src.duplicate() as Image; s.clear_mipmaps(); s.convert(Image.FORMAT_L8); var W := 900; var H := int(900.0 * s.get_height() / s.get_width()); s.resize(W, H, Image.INTERPOLATE_TRILINEAR)
	var bm := BitMap.new(); bm.create(Vector2i(W, H)); for y in H: for x in W: bm.set_bit(x, y, s.get_pixel(x, y).r < 0.55)
	bm.grow_mask(9, Rect2i(0, 0, W, H))
	for poly in bm.opaque_to_polygons(Rect2i(0, 0, W, H), 1.6):
		if poly.size() < 3: continue
		var box := Rect2(poly[0], Vector2.ZERO); for v in poly: box = box.expand(v)
		if box.size.x * box.size.y < 280: continue
		if square: box = box.grow(3).intersection(Rect2(0, 0, W, H)); poly = PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)])
		var o := PackedVector2Array(); for v in poly: o.append(Vector2(whole.end.x - v.x / W * whole.size.x, whole.position.y + v.y / H * whole.size.y))
		slab(o, 2.5, m, whole)
		if square: take(Rect2(R.position * P + box.position / Vector2(W, H) * R.size * P, box.size / Vector2(W, H) * R.size * P))
	if way == 0: take(Rect2(R.position * P, R.size * P))
## The looking glass, held over a place on the forme (cm, on the stone); returns its middle and its edge on the screen.
var lens: Node3D
func glass(x: float, z: float, r := 8.0) -> Array:
	if lens: lens.queue_free()
	lens = Node3D.new(); g.shop.add_child(lens); var c := Vector3(240 + x, 100, 120 + z) * CM; lens.position = c
	var up: Vector3 = (g.cam.global_position - c).normalized(); var right: Vector3 = Vector3.RIGHT.slide(up).normalized(); lens.global_basis = Basis(right, up, right.cross(up))
	var brass := Wood.mat({tone = 1.3, ang = 0.4, lo = 0.05, side = 0.7}); var horn := Wood.mat({wood = true, tone = 0.45, lo = 0.35})
	Wood.lathe(lens, [Vector2(r, -0.5), Vector2(r + 0.7, -0.5), Vector2(r + 1.0, 0), Vector2(r + 0.7, 0.5), Vector2(r, 0.5), Vector2(r, -0.5)], brass, 0, 0, 0, 72)
	var arm := Wood.group(lens); arm.rotation.y = -PI / 4
	var h := Wood.lathe(arm, [Vector2(0.01, 0), Vector2(0.7, 0.1), Vector2(0.75, 1.2), Vector2(0.45, 1.6), Vector2(0.55, 2.2), Vector2(0.95, 5.0), Vector2(0.9, 8.0), Vector2(0.6, 9.2), Vector2(0.01, 9.6)], horn, 0, 0, 0, 24); h.rotation.z = -PI / 2; h.position.x = (r + 0.5) * CM
	var vp: Vector2 = g.cam.unproject_position(c); return [c, vp, vp.distance_to(g.cam.unproject_position(c + right * r * CM))]
