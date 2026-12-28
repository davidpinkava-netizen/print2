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

## How each material is cut. A thing names its cut; whatever it sets itself comes first.
const CUT := {
	wood = {cross_from = 0.47, knots = 0.25, breaks = 0.22, dots = 0.3, smoke = 0.10},
	iron = {polish = 0.35, dots = 0.0, turn = 1.57, smoke = 0.0},
	leather = {polish = 0.10, dots = 0.8, turn = 1.0},
	rope = {twist = 1.0, dots = 0.0, lo = 0.12, side = 0.45},
	cloth = {dots = 0.6, turn = 0.5, smoke = 0.12},
	plaster = {cross_from = 0.42, crazed = 1.0, cracks = 0.08, dots = 0.35, turn = 1.57},
	paper = {dots = 0.0, smoke = 0.02, turn = 0.6},
}

static func mat(o := {}) -> ShaderMaterial:
	if o.has("cut"): o = o.merged(CUT[o.cut])
	var m := ShaderMaterial.new()
	m.shader = o.get("shader", shader)
	for k in ["tone", "ang", "wob", "glow", "grain", "open_at", "solid_at", "seed", "wrap", "pieces", "turn", "lo", "cross_from", "side", "deep", "cracks", "smoke", "loose", "axial", "knots", "breaks", "crazed", "polish", "dots", "twist"]:
		if o.has(k): m.set_shader_parameter(k, o[k])
	m.set_shader_parameter("crossed", crossed); m.set_shader_parameter("gap", fine)
	m.set_shader_parameter("lit_tex", lit); m.set_shader_parameter("paper_tex", preload("res://art/paper.png"))
	if o.get("wood", false): m.set_meta("wood", true)
	if o.get("square", false): m.set_meta("square", true)   # squared stuff that is not wood: lines keep to its own axes too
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
	if m.has_meta("square"): m = grained(m, 0 if w >= h and w >= d else (1 if h >= d else 2))
	var b := BoxMesh.new()
	b.size = Vector3(w, h, d) * CM
	return add(p, b, m, Vector3(x, y, z), shadow)

## A box with its edges cut away by c cm.
static func worn(size: Vector3, c: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var q := size * 0.5
	var face := func(pts: Array, edge := 9.0) -> void:
		var mid := Vector3.ZERO
		for v in pts: mid += v
		mid /= pts.size()
		var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
		if n.dot(mid) < 0: n = -n; pts.reverse()
		for k in range(1, pts.size() - 1):
			for v in [pts[0], pts[k + 1], pts[k]]: st.set_normal(n); st.set_uv(Vector2(edge, 0)); st.add_vertex(v * CM)
	for a in 3:
		var b := (a + 1) % 3; var e := (a + 2) % 3
		for s in [-1.0, 1.0]:
			var f := []
			for t in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var v := Vector3.ZERO; v[a] = q[a] * s; v[b] = (q[b] - c) * t[0]; v[e] = (q[e] - c) * t[1]; f.append(v)
			face.call(f, 0.0)   # uv.x tells the shader which are the worn edges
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
	# lines run the longer way, along the stick or along its shaped side
	var wide := 0.0
	for v in flat: wide = maxf(wide, absf(v.x) * 2.0)
	return add(p, st.commit(), grained(m, (2 if along == 2 else 0) if length > wide else (0 if along == 2 else 2)) if m.has_meta("wood") else m, Vector3(x, y, z))

static func grained(m: Material, g: int) -> Material:
	var key := "g%d" % g
	if not m.has_meta(key):
		var n: ShaderMaterial = m.duplicate()
		n.set_shader_parameter("grain", g)
		n.set_shader_parameter("lit_tex", lit)
		m.set_meta(key, n)
	return m.get_meta(key)

## Lines for a turned thing: rings round squat ones, lines along slender ones, and the other set across
## in the shade. One turn is counted as a round number of cm, so that the lines meet.
static func turned(m: Material, r := 10.0, slender := false, arcs := false) -> Material:
	if not (m is ShaderMaterial and m.shader == shader): return m
	var n := round_cm(r)
	var key := "r%d%s%s" % [int(n * 64), "s" if slender else "", "a" if arcs else ""]
	if not m.has_meta(key):
		var o: ShaderMaterial = m.duplicate()
		if o.get_shader_parameter("grain") != 5: o.set_shader_parameter("grain", 4)
		if slender: o.set_shader_parameter("axial", true)
		o.set_shader_parameter("arcs", arcs)
		o.set_shader_parameter("wrap", n)
		o.set_shader_parameter("lit_tex", lit)
		m.set_meta(key, o)
	return m.get_meta(key)
static func round_cm(r: float) -> float:
	var climb := TAU * r * 0.6
	var n := exp2(floorf(log(climb) / log(2.0)))
	return n * 1.5 if climb > n * 1.5 else n
static func exp2(x: float) -> float: return pow(2.0, x)

static func cyl(p: Node3D, r1: float, r2: float, h: float, m: Material, x := 0.0, y := 0.0, z := 0.0, seg := 28) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r1 * CM
	c.bottom_radius = r2 * CM
	c.height = h * CM
	c.radial_segments = seg
	return add(p, c, turned(m, maxf(r1, r2), h > 3.0 * maxf(r1, r2)), Vector3(x, y, z))

## A turned shape: profile is a list of (radius, height).
static func lathe(p: Node3D, prof: Array, m: Material, x := 0.0, y := 0.0, z := 0.0, seg := 28) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# the way along the profile, and normals that run smoothly on wherever the profile does
	var far := [0.0]; var out := []
	for i in range(prof.size() - 1):
		far.append(far[i] + prof[i].distance_to(prof[i + 1]))
		var g: Vector2 = (prof[i + 1] - prof[i]).normalized(); out.append(Vector2(g.y, -g.x))
	var bend := func(i: int, j: int) -> Vector2:
		return (out[i] + out[j]).normalized() if j >= 0 and j < out.size() and out[i].dot(out[j]) > 0.35 else out[i]
	for i in range(prof.size() - 1):
		var na: Vector2 = bend.call(i, i - 1); var nb: Vector2 = bend.call(i, i + 1)
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[i + 1]
		for s in range(seg):
			var t0 := TAU * s / seg
			var t1 := TAU * (s + 1) / seg
			var q := [Vector3(cos(t0) * a.x, a.y, sin(t0) * a.x), Vector3(cos(t1) * a.x, a.y, sin(t1) * a.x), Vector3(cos(t1) * b.x, b.y, sin(t1) * b.x), Vector3(cos(t0) * b.x, b.y, sin(t0) * b.x)]
			for k in [0, 1, 2, 0, 2, 3]:
				var t: float = t0 if k in [0, 3] else t1
				var no: Vector2 = na if k < 2 else nb
				st.set_normal(Vector3(cos(t) * no.x, no.y, sin(t) * no.x).normalized())
				st.set_uv(Vector2(far[i] if k < 2 else far[i + 1], 0.0))
				st.add_vertex(q[k] * CM)
	var wide := 0.0
	var tall := 0.0
	for v in prof: wide = maxf(wide, v.x); tall = maxf(tall, v.y - prof[0].y)
	return add(p, st.commit(), turned(m, wide, tall > 3.0 * wide, true), Vector3(x, y, z))

static func tube(p: Node3D, pts: Array, r: float, m: Material, seg := 10) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := []; var far := [0.0]; var once := round_cm(r)
	for i in range(1, pts.size()): far.append(far[i - 1] + pts[i].distance_to(pts[i - 1]))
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
			for q in [[i, s, 0], [i + 1, s, 0], [i + 1, s2, 1], [i, s, 0], [i + 1, s2, 1], [i, s2, 1]]:
				var e = rings[q[0]][q[1]]
				st.set_normal(e[0])
				st.set_uv(Vector2(far[q[0]], once * (s + q[2]) / seg))
				st.add_vertex((e[1] + e[0] * r) * CM)
	return add(p, st.commit(), grained(m, 7) if m is ShaderMaterial and m.shader == shader else m)   # lines along it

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
