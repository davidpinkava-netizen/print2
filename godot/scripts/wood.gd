class_name Wood
extends RefCounted
## Builds everything in the shop. Sizes are in centimetres.
## Each thing is made twice: a grey copy (layer 1) that takes the candle light,
## and an engraved copy (layer 2) that the player sees.

const CM := 0.01
static var lit: Texture2D
static var grey: Dictionary = {}
static var shader: Shader = preload("res://shaders/wood.gdshader")

static func mat(o := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = o.get("shader", shader)
	for k in ["tone", "gap", "ang", "wob", "glow", "grain", "open_at", "solid_at", "cross_at", "seed"]:
		if o.has(k): m.set_shader_parameter(k, o[k])
	m.set_shader_parameter("lit_tex", lit)
	if o.get("wood", false): m.set_meta("wood", true)
	return m

static func grey_mat() -> StandardMaterial3D:
	if not grey.has("m"):
		var g := StandardMaterial3D.new()
		g.albedo_color = Color(0.8, 0.8, 0.8)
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
	var b := BoxMesh.new()
	b.size = Vector3(w, h, d) * CM
	# wood grain follows the long side of each piece
	if m is ShaderMaterial and m.has_meta("wood"):
		var g := 0 if w >= h and w >= d else (1 if h >= d else 2)
		m = grained(m, g)
	return add(p, b, m, Vector3(x, y, z), shadow)

static func grained(m: Material, g: int) -> Material:
	var key := "g%d" % g
	if not m.has_meta(key):
		var n: ShaderMaterial = m.duplicate()
		n.set_shader_parameter("grain", g)
		n.set_shader_parameter("lit_tex", lit)
		m.set_meta(key, n)
	return m.get_meta(key)

static func turned(m: Material) -> Material:
	return grained(m, 4) if m is ShaderMaterial and m.shader == shader else m

static func cyl(p: Node3D, r1: float, r2: float, h: float, m: Material, x := 0.0, y := 0.0, z := 0.0, seg := 28) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r1 * CM
	c.bottom_radius = r2 * CM
	c.height = h * CM
	c.radial_segments = seg
	return add(p, c, turned(m), Vector3(x, y, z))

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
	return add(p, st.commit(), turned(m), Vector3(x, y, z))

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
