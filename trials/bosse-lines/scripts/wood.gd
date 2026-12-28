class_name Wood
extends RefCounted
## Builds everything in the shop. Sizes are in centimetres.
## Each thing is made twice: a grey copy (layer 1) that takes the candle light,
## and an engraved copy (layer 2) that the player sees.

const CM := 0.01
static var lit: Texture2D
static var fine := 2.2       # least px between lines at 720 high
static var crossed := true   # true: shade with lozenges instead of one swelling set; set before anything is made
static var grey: Dictionary = {}
static var shader: Shader = preload("res://shaders/wood.gdshader")

static func mat(o := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = o.get("shader", shader)
	for k in ["tone", "ang", "wob", "glow", "grain", "open_at", "solid_at", "cross_at", "third_at", "single_at", "seed", "wrap", "pieces"]:
		if o.has(k): m.set_shader_parameter(k, o[k])
	m.set_shader_parameter("crossed", crossed); m.set_shader_parameter("gap", fine)
	m.set_shader_parameter("lit_tex", lit)
	if o.get("wood", false): m.set_meta("wood", true)
	return m

static func grey_mat() -> StandardMaterial3D:
	if not grey.has("m"):
		var g := StandardMaterial3D.new()
		g.albedo_color = Color(0.8, 0.0, 0.0)   # red only: Plate puts the contours in green
		g.roughness = 1.0
		g.metallic_specular = 0.0
		g.cull_mode = BaseMaterial3D.CULL_DISABLED
		grey["m"] = g
	return grey["m"]

static func add(parent: Node3D, mesh: Mesh, m: Material, pos := Vector3.ZERO, shadow := true) -> MeshInstance3D:
	var a := MeshInstance3D.new()
	a.mesh = mesh
	a.material_override = m
	a.layers = 2
	a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.position = pos * CM
	parent.add_child(a)
	var b := MeshInstance3D.new()
	b.mesh = mesh
	b.material_override = grey_mat()
	b.layers = 1
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(b)
	return a

static func box(p: Node3D, w: float, h: float, d: float, m: Material, x := 0.0, y := 0.0, z := 0.0, shadow := true) -> MeshInstance3D:
	# wood grain follows the long side of each piece, and its edges are worn off
	if m is ShaderMaterial and m.has_meta("wood"):
		var g := 0 if w >= h and w >= d else (1 if h >= d else 2)
		return add(p, worn(Vector3(w, h, d), clampf(minf(w, minf(h, d)) * 0.09, 0.12, 0.9)), grained(m, g), Vector3(x, y, z), shadow)
	var b := BoxMesh.new()
	b.size = Vector3(w, h, d) * CM
	return add(p, b, m, Vector3(x, y, z), shadow)

## A box with its edges cut away by c cm.
static func worn(size: Vector3, c: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var q := size * 0.5
	var face := func(pts: Array) -> void:
		var mid := Vector3.ZERO
		for v in pts: mid += v
		mid /= pts.size()
		var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
		if n.dot(mid) < 0: n = -n; pts.reverse()
		for k in range(1, pts.size() - 1):
			for v in [pts[0], pts[k + 1], pts[k]]: st.set_normal(n); st.add_vertex(v * CM)
	for a in 3:
		var b := (a + 1) % 3; var e := (a + 2) % 3
		for s in [-1.0, 1.0]:
			var f := []
			for t in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var v := Vector3.ZERO; v[a] = q[a] * s; v[b] = (q[b] - c) * t[0]; v[e] = (q[e] - c) * t[1]; f.append(v)
			face.call(f)
			for t in [-1.0, 1.0]:   # the long edges that run along e
				var g := []
				for u in [[1, 0, -1], [0, 1, -1], [0, 1, 1], [1, 0, 1]]:
					var v := Vector3.ZERO
					v[a] = (q[a] - c * (1 - u[0])) * s; v[b] = (q[b] - c * (1 - u[1])) * t; v[e] = (q[e] - c) * u[2]; g.append(v)
				face.call(g)
			if a == 0:
				for t in [-1.0, 1.0]:
					for u in [-1.0, 1.0]:
						face.call([Vector3(q.x * s, (q.y - c) * t, (q.z - c) * u), Vector3((q.x - c) * s, q.y * t, (q.z - c) * u), Vector3((q.x - c) * s, (q.y - c) * t, q.z * u)])
	return st.commit()

## A moulding: the outline (x, y) in cm, drawn out along z for the given length.
static func moulding(p: Node3D, outline: Array, length: float, m: Material, x := 0.0, y := 0.0, z := 0.0, along := 2) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flat := PackedVector2Array(outline)
	if not Geometry2D.is_polygon_clockwise(flat): flat.reverse()
	var put := func(v: Vector2, z2: float) -> Vector3:
		return Vector3(v.x, v.y, z2) if along == 2 else Vector3(z2, v.y, v.x)
	var turn := along == 2
	for i in flat.size():
		var a := flat[i]; var b := flat[(i + 1) % flat.size()]
		var n2 := Vector2(-(b - a).y, (b - a).x).normalized()
		var n: Vector3 = put.call(n2, 0.0)
		var q := [put.call(a, -length / 2), put.call(b, -length / 2), put.call(b, length / 2), put.call(a, length / 2)]
		for k in ([0, 1, 2, 0, 2, 3] if turn else [0, 2, 1, 0, 3, 2]): st.set_normal(n); st.add_vertex(q[k] * CM)
	var tri := Geometry2D.triangulate_polygon(flat)
	for e in [-1.0, 1.0]:
		for k in tri: st.set_normal(put.call(Vector2.ZERO, e)); st.add_vertex(put.call(flat[k], e * length / 2) * CM)
	return add(p, st.commit(), grained(m, 2 if along == 2 else 0) if m.has_meta("wood") else m, Vector3(x, y, z))

static func grained(m: Material, g: int) -> Material:
	var key := "g%d" % g
	if not m.has_meta(key):
		var n: ShaderMaterial = m.duplicate()
		n.set_shader_parameter("grain", g)
		n.set_shader_parameter("lit_tex", lit)
		m.set_meta(key, n)
	return m.get_meta(key)

## Rings round a turned thing. The crossing lines climb a whole number of rings each turn, so that they meet.
static func turned(m: Material, r := 10.0) -> Material:
	if not (m is ShaderMaterial and m.shader == shader): return m
	var climb := TAU * r * 0.6
	var n := exp2(floorf(log(climb) / log(2.0)))
	if climb > n * 1.5: n *= 1.5
	var key := "r%d" % int(n * 64)
	if not m.has_meta(key):
		var o: ShaderMaterial = m.duplicate()
		if o.get_shader_parameter("grain") != 5: o.set_shader_parameter("grain", 4)
		o.set_shader_parameter("wrap", n)
		o.set_shader_parameter("lit_tex", lit)
		m.set_meta(key, o)
	return m.get_meta(key)
static func exp2(x: float) -> float: return pow(2.0, x)

static func cyl(p: Node3D, r1: float, r2: float, h: float, m: Material, x := 0.0, y := 0.0, z := 0.0, seg := 28) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r1 * CM
	c.bottom_radius = r2 * CM
	c.height = h * CM
	c.radial_segments = seg
	return add(p, c, turned(m, maxf(r1, r2)), Vector3(x, y, z))

## A turned shape: profile is a list of (radius, height).
static func lathe(p: Node3D, prof: Array, m: Material, x := 0.0, y := 0.0, z := 0.0, seg := 28) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(prof.size() - 1):
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[i + 1]
		for s in range(seg):
			var t0 := TAU * s / seg
			var t1 := TAU * (s + 1) / seg
			var q := [Vector3(cos(t0) * a.x, a.y, sin(t0) * a.x), Vector3(cos(t1) * a.x, a.y, sin(t1) * a.x), Vector3(cos(t1) * b.x, b.y, sin(t1) * b.x), Vector3(cos(t0) * b.x, b.y, sin(t0) * b.x)]
			var tan2 := (b - a).normalized()
			for k in [0, 1, 2, 0, 2, 3]:
				var t: float = t0 if k in [0, 3] else t1
				st.set_normal(Vector3(cos(t) * tan2.y, -tan2.x, sin(t) * tan2.y).normalized())
				st.add_vertex(q[k] * CM)
	var wide := 0.0
	for v in prof: wide = maxf(wide, v.x)
	return add(p, st.commit(), turned(m, wide), Vector3(x, y, z))

static func tube(p: Node3D, pts: Array, r: float, m: Material, seg := 10) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := []
	for i in pts.size():
		var d: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		var v := d.cross(u)
		var ring := []
		for s in seg:
			var t := TAU * s / seg
			ring.append([u * cos(t) + v * sin(t), pts[i]])
		rings.append(ring)
	for i in range(rings.size() - 1):
		for s in seg:
			var s2 := (s + 1) % seg
			for q in [[i, s], [i + 1, s], [i + 1, s2], [i, s], [i + 1, s2], [i, s2]]:
				var e = rings[q[0]][q[1]]
				st.set_normal(e[0])
				st.add_vertex((e[1] + e[0] * r) * CM)
	return add(p, st.commit(), m)

## A sheet lying flat (y up), its head towards -z.
static func plane(p: Node3D, w: float, d: float, m: Material, x := 0.0, y := 0.0, z := 0.0, sub := 0, shadow := false) -> MeshInstance3D:
	var q := PlaneMesh.new()
	q.size = Vector2(w, d) * CM
	q.subdivide_width = sub
	q.subdivide_depth = sub
	return add(p, q, m, Vector3(x, y, z), shadow)

static func group(p: Node3D, x := 0.0, y := 0.0, z := 0.0) -> Node3D:
	var g := Node3D.new()
	g.position = Vector3(x, y, z) * CM
	p.add_child(g)
	return g

static func glyph(p: Node3D, ch: String, size: float, depth: float, m: Material, font: Font) -> MeshInstance3D:
	var t := TextMesh.new()
	t.text = ch
	t.font = font
	t.font_size = 64
	t.pixel_size = size * CM / 64.0
	t.depth = depth * CM
	t.curve_step = 1.5
	return add(p, t, m)
