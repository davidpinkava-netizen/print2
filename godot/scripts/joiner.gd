class_name Joiner
extends RefCounted
## Builds worked timber, forged iron and turned things, in centimetres. Parts of one stuff that stand still
## towards each other are gathered into one mesh, so that a whole press frame costs a handful of draws.
## uv: on straight timbers uv.x is 0, or 9 on the worn edges, and the lines run along the object's axis `grain`.
## On anything bent, forged, moulded or turned the lines run along uv.x, and uv.y counts cm across them (grain 7).
var parent: Node3D
var parts := {}
static var tris := 0

func _init(p: Node3D) -> void: parent = p

func put(m: Material, g: int) -> SurfaceTool:
	var key := "%d/%d" % [m.get_instance_id(), g]
	if not parts.has(key):
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); s.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
		parts[key] = [s, m, g]
	return parts[key][0]

func done() -> void:
	for key in parts:
		var e: Array = parts[key]
		(e[0] as SurfaceTool).index()
		Wood.add(parent, e[0].commit(), Wood.grained(e[1], e[2]))
	parts.clear()

## A corner is [place, normal, uv]. Turned so that its outside faces its normals.
static func tri(s: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	var f: Vector3 = (c[0] - a[0]).cross(b[0] - a[0])
	if f.length_squared() < 1e-10: return
	tris += 1
	var knows := s.get_custom_format(0) != SurfaceTool.CUSTOM_MAX
	for v in ([a, b, c] if f.dot(a[1] + b[1] + c[1]) >= 0.0 else [a, c, b]):
		s.set_normal(v[1]); s.set_uv(v[2]); if knows: s.set_custom(0, v[3] if v.size() > 3 else Color(0, 0, 0, 0))
		s.add_vertex(v[0] * Wood.CM)
static func quad(s: SurfaceTool, a: Array, b: Array, c: Array, d: Array) -> void: tri(s, a, b, c); tri(s, a, c, d)

## What the shader must know to age a piece of wood as one piece: the place along and across this face, measured from its middle, and half
## its length and width in cm. Which timber it is, and which face of it, is hidden in the thousands of the first; an end has a length below 0.
static func own(which: float, face: int, x: float, y: float, hx: float, hy: float) -> Color:
	return Color(x + 512.0 * (1.0 + 4.0 * floorf(fposmod(sin(which * 12.9898 + 4.1) * 437.585, 1.0) * 60.0) + face), y, hx, hy)

## How a thing cut by hand strays from the true line, -1 to 1; x in cm.
static func stray(x: float, s: float) -> float:
	return 0.5 * sin(x * 0.045 + s * 1.7) + 0.35 * sin(x * 0.11 + s * 2.9) + 0.15 * sin(x * 0.23 + s)

## Runs a smooth line through the points.
static func crom(p: Array, sub := 5) -> Array:
	var o := []
	for i in p.size() - 1:
		var a = p[maxi(i - 1, 0)]; var b = p[i]; var c = p[i + 1]; var d = p[mini(i + 2, p.size() - 1)]
		for k in sub:
			var t := float(k) / sub
			o.append(0.5 * (2.0 * b + (c - a) * t + (2.0 * a - 5.0 * b + 4.0 * c - d) * t * t + (3.0 * b - a - 3.0 * c + d) * t * t * t))
	o.append(p[-1])
	return o

## The section of a squared timber with rounded edges: [place, normal, way round, corner]
## `tie` is the angle at which the shader passes from ruling one face to ruling the next: a corner is put exactly there, or lines break.
static func section(hb: float, hc: float, r: float, k: int, tie := PI / 4) -> Array:
	var o := []; var far := 0.0
	for q in 4:
		var mid: Vector2 = Vector2(hb - r, hc - r) * [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)][q]
		for j in k + 1:
			var phi := float(j) / k * PI / 2
			if k == 2 and j == 1: phi = tie if q % 2 == 0 else PI / 2 - tie
			var n := Vector2.from_angle(q * PI / 2 + phi)
			var p: Vector2 = mid + n * r
			if o.size(): far += p.distance_to(o[-1][0])
			o.append([p, n, far, q])
	return o

## Splits and knocks are cut into the timber itself, so that the engraved lines over it stay straight.
## Old timber splits along its faces, from the ends or in the middle: corner before that face -> [where across it, where it is widest, how far it runs from there, half its width, how deep].
static func splits(sd: float, size: Vector3, a: int, least: float) -> Dictionary:
	var o := {}
	if least < 6.0 or size[a] < 36.0: return o
	for q in 4:
		var die := func(i: float) -> float: return fposmod(sin(sd * 12.9898 + q * 7.31 + i * 3.77) * 4375.85, 1.0)
		if die.call(1.0) > 0.72: continue
		var half := size[a] * 0.5; var at_end: bool = die.call(3.0) < 0.55; var far := minf(lerpf(24.0, 95.0, die.call(4.0)), size[a] * 0.75) * (1.0 if at_end else 0.55)
		o[q] = [lerpf(0.25, 0.75, die.call(2.0)), (half if die.call(7.0) < 0.5 else -half) if at_end else (die.call(7.0) - 0.5) * (size[a] - 2.0 * far) * 0.9, far, minf(lerpf(0.30, 0.75, die.call(5.0)), least * 0.045), minf(lerpf(1.4, 3.2, die.call(6.0)), least * 0.2)]
	return o
## Bits knocked off the edges: [how far along, which corner, half its length, how deep]
static func knocks(sd: float, size: Vector3, a: int, least: float) -> Array:
	var o := []
	if least < 3.5 or size[a] < 24.0: return o
	for i in clampi(int(size[a] / 34.0), 1, 6):
		var die := func(j: float) -> float: return fposmod(sin(sd * 78.233 + i * 5.17 + j * 2.93) * 2537.41, 1.0)
		if die.call(1.0) < 0.75: o.append([(die.call(2.0) - 0.5) * (size[a] - 14.0), int(die.call(3.0) * 4.0), lerpf(1.6, 7.0, die.call(4.0)), minf(lerpf(0.5, 1.6, die.call(5.0)), least * 0.13)])
	return o
## The section with its splits and knocks as they are at x.
static func worn_section(ring: Array, k: int, cuts: Dictionary, bits: Array, x: float, sd: float) -> Array:
	for b in bits:
		var t: float = 1.0 - absf(x - b[0]) / b[2]
		if t > 0.0:
			for j in k + 1:
				var v: Array = ring[b[1] * (k + 1) + j]; v[0] -= Vector2.from_angle(b[1] * PI / 2 + PI / 4) * b[3] * minf(t * 1.5, 1.0)
	if cuts.is_empty(): return ring
	var o := []
	for i in ring.size():
		o.append(ring[i]); var q: int = ring[i][3]
		if i % (k + 1) != k or not cuts.has(q): continue
		var c: Array = cuts[q]; var u: Vector2 = ring[i][0]; var w: Vector2 = ring[(i + 1) % ring.size()][0]; var way := (w - u).normalized(); var wide := u.distance_to(w); var no := Vector2.from_angle((q + 1) * PI / 2)
		var t: float = clampf(1.0 - absf(x - c[1]) / c[2], 0.0, 1.0); var open_: float = maxf(c[3] * pow(t, 0.7) * (1.0 + 0.3 * stray(x * 9.0, sd)), 0.004)
		var mid: float = wide * c[0] + 0.5 * stray(x * 3.0, sd + q)
		for e in [[-1.0, 0.0, 0.3], [0.25, 1.0, 0.5], [1.0, 0.0, 0.7]]: o.append([u + way * (mid + e[0] * open_) - no * e[1] * c[4] * t, no, ring[i][2] + mid + e[0] * open_, q + e[2]])
	return o

## A timber, middle at `at`. o: r worn edge, amp straying of the faces, sag, seed, n pieces along, k steps round an edge,
## along (the axis of the grain), rot (a Basis), thin (how much slighter the far end is, 0..1).
func timber(m: Material, size: Vector3, at: Vector3, o := {}) -> void:
	var a: int = o.get("along", size.max_axis_index()); var b := (a + 1) % 3; var c := (a + 2) % 3
	var least := minf(size[b], size[c])
	var r: float = minf(o.get("r", clampf(least * 0.09, 0.12, 1.1)), least * 0.49)
	var amp: float = o.get("amp", clampf(least * 0.018, 0.0, 0.28)); var sag: float = o.get("sag", 0.0)
	var sd: float = o.get("seed", at.x * 0.13 + at.y * 0.07 + at.z * 0.19)
	var rot: Basis = o.get("rot", Basis())
	var bent: bool = sag != 0.0 or o.has("rot") or o.has("thin")
	var n: int = o.get("n", clampi(int(size[a] / 26.0), 1, 7)); var k: int = o.get("k", 2 if least > 6.5 else 1)
	var thin: float = o.get("thin", 0.0)
	var s := put(m, 7 if bent else a)
	var half := size[a] * 0.5
	var ea := Vector3.ZERO; ea[a] = 1.0
	var eb := Vector3.ZERO; eb[b] = 1.0
	var ec := Vector3.ZERO; ec[c] = 1.0
	var weigh := Vector3(1.0, 1.04, 1.02)   # as in engrave() of wood.gdshaderinc
	var tie := atan(weigh[b] / weigh[c])
	var cuts := splits(sd, size, a, least) if m is ShaderMaterial and m.get_shader_parameter("timbered") == 1.0 and not o.has("whole") else {}; var bits := knocks(sd, size, a, least) if m is ShaderMaterial and m.get_shader_parameter("timbered") == 1.0 and not o.has("whole") else []
	var flat := worn_section(section(size[b] * 0.5, size[c] * 0.5, r, k, tie), k, cuts, [], 0.0, sd)
	var full: float = flat[-1][2] + flat[-1][0].distance_to(flat[0][0])
	var off := Vector2(fposmod(sd * 7.3, 50.0), fposmod(sd * 3.1, 50.0))
	var rows := []   # each: [corners, is it part of an end's rounding]
	var steps := []
	var lips := [0.0, 0.5, 1.0] if least > 5.0 else [0.0, 1.0]   # a small thing's ends are rounded in one step
	for e in lips: steps.append([-1.0, 1.0 - e])
	var inner := []
	for i in range(1, n): inner.append(float(i) / n)
	for q in cuts:
		for t in [-1.0, -0.8, -0.5, -0.2, 0.0, 0.2, 0.5, 0.8, 1.0]: inner.append((cuts[q][1] + cuts[q][2] * t + half - r) / (size[a] - 2.0 * r))
	for v in bits:
		for t in [-1.0, -0.35, 0.3, 1.0]: inner.append((v[0] + v[2] * t + half - r) / (size[a] - 2.0 * r))
	inner.sort(); var was := 0.0
	for t in inner:
		if t - was > 0.002 and t < 0.998: steps.append([0.0, t]); was = t
	for e in lips: steps.append([1.0, e])
	for st in steps:
		var phi: float = st[1] * PI / 2 if st[0] != 0.0 else 0.0
		var x: float = lerpf(-half + r, half - r, st[1]) if st[0] == 0.0 else st[0] * (half - r + r * sin(phi))
		var inn := r * (1.0 - cos(phi))
		var wide := 1.0 - thin * (x / half * 0.5 + 0.5)
		var rr := clampf(r * (1.0 + 0.45 * stray(x * 1.7, sd + 5.0)), 0.05, least * 0.49)
		var ring := section((size[b] * 0.5 + amp * stray(x, sd)) * wide - inn, (size[c] * 0.5 + amp * stray(x, sd + 2.0)) * wide - inn, maxf(rr - inn, rr * 0.06), k, tie)
		ring = worn_section(ring, k, cuts, bits, x, sd)
		var mid := ea * x + eb * (amp * stray(x, sd + 9.0)) + ec * (amp * stray(x, sd + 13.0))
		var row := []
		for j in ring.size():
			var q: Array = ring[j]
			var p: Vector3 = mid + eb * q[0].x + ec * q[0].y
			var no: Vector3 = (eb * q[1].x + ec * q[1].y) * cos(phi) + ea * (st[0] * sin(phi))
			row.append([rot * p + at + Vector3.DOWN * (sag * sin((x / half * 0.5 + 0.5) * PI)), rot * no, Vector2(x, flat[j][2]) + off])
		rows.append([row, st[0]])
	var cnt := flat.size()
	for i in rows.size() - 1:
		var lip: bool = rows[i][1] != 0.0 and rows[i][1] == rows[i + 1][1]
		for j in cnt:
			var j2 := (j + 1) % cnt
			var q := [rows[i][0][j].duplicate(), rows[i + 1][0][j].duplicate(), rows[i + 1][0][j2].duplicate(), rows[i][0][j2].duplicate()]
			if bent:
				if j2 == 0: q[2][2].y = full + off.y; q[3][2].y = full + off.y
			else:
				var edge := Vector2(9.0 if lip or (flat[j][3] == flat[j2][3] and j2 != 0) else 0.0, 0.0)
				for v in q: v[2] = edge
				if edge.x > 0.0 and (lip or k == 1):   # one plane, so that no line changes its way in the middle of it
					var no: Vector3 = (q[0][1] + q[1][1] + q[2][1] + q[3][1]).normalized()
					for v in q: v[1] = no
			var turn_: Vector2 = flat[j][1] + flat[j2][1]; var on_b := absf(turn_.x) > absf(turn_.y); var hy: float = (size[c] if on_b else size[b]) * 0.5
			var side_ := (0 if on_b else 2) + (0 if (turn_.x if on_b else turn_.y) > 0.0 else 1)
			for v in 4:
				var fj: Vector2 = flat[j if v == 0 or v == 1 else j2][0]
				q[v].append(own(sd, side_, (rot.inverse() * (q[v][0] - at))[a], fj.y if on_b else fj.x, half, hy))
			var part: float = flat[j][3] - floorf(flat[j][3])
			if part > 0.2 and part < 0.6:   # inside a split: the side turned from the light is black
				var wall: Vector3 = (q[1][0] - q[0][0]).cross(q[3][0] - q[0][0]).normalized(); if wall.dot(q[0][1]) < 0.0: wall = -wall
				var lit: bool = wall.dot(Vector3(0.45, 0.8, 0.4)) > 0.35
				for v in q: v[1] = wall
				quad(s if lit else put(depth(), 7), q[0], q[1], q[2], q[3])
			else: quad(s, q[0], q[1], q[2], q[3])
	for e in [0, -1]:
		var row: Array = rows[e][0]; var no: Vector3 = rot * ea * (-1.0 if e == 0 else 1.0)
		var hub := Vector3.ZERO
		for v in row: hub += v[0]
		hub /= cnt
		var flat_uv := func(p: Vector3) -> Vector2:
			var l: Vector3 = rot.inverse() * (p - at)
			return Vector2(l[b], l[c]) + off if bent else Vector2.ZERO
		var end_ := func(p: Vector3) -> Array: var l: Vector3 = rot.inverse() * (p - at); return [p, no, flat_uv.call(p), own(sd, 0, l[b], l[c], -size[b] * 0.5, size[c] * 0.5)]
		for j in cnt: tri(s, end_.call(hub), end_.call(row[j][0]), end_.call(row[(j + 1) % cnt][0]))

## Normals along an open or closed line of points: smooth where it runs on, square at a corner. Returns [at start, at end] of each piece.
static func line_normals(p: Array, closed: bool) -> Array:
	var out := []; var n := p.size() if closed else p.size() - 1
	for i in n:
		var g: Vector2 = (p[(i + 1) % p.size()] - p[i]).normalized(); out.append(Vector2(g.y, -g.x))
	var join := func(i: int, j: int) -> Vector2:
		if closed: j = posmod(j, n)
		return (out[i] + out[j]).normalized() if j >= 0 and j < n and out[i].dot(out[j]) > 0.45 else out[i]
	var o := []
	for i in n: o.append([join.call(i, i - 1), join.call(i, i + 1)])
	return o

static var dark_: ShaderMaterial
static func depth() -> ShaderMaterial:
	if dark_ == null: dark_ = Wood.mat({tone = 0.0})
	return dark_

## A joined leg: square where rails go into it, turned between, on a turned foot. Rails pegged at `pegs` (heights), seen from the sides out.x and out.z.
func leg(m: Material, peg: Material, at: Vector3, h: float, wide: float, out: Vector3, sd := 0.0) -> void:
	timber(m, Vector3(wide, 15.0, wide), at + Vector3.UP * (h - 7.5), {r = 0.6, along = 1, n = 2, seed = sd}); timber(m, Vector3(wide, 11.0, wide), at + Vector3.UP * 14.5, {r = 0.7, along = 1, n = 1, seed = sd + 2.0})
	turn(m, Joiner.baluster(wide * 0.56, 19.6, h - 14.6), at, Basis(), 16)
	turn(m, crom([Vector2(0, 0), Vector2(1.8, 0), Vector2(2.6, 1.0), Vector2(3.1, 3.0), Vector2(2.7, 5.2), Vector2(1.8, 6.8), Vector2(2.0, 7.6), Vector2(2.7, 8.4), Vector2(2.7, 9.6)], 2), at, Basis(), 16)
	for y in [h - 5.0, 14.5]: pin(peg, at + Vector3(out.x * wide * 0.49, y, 0.8 * out.z), Vector3.RIGHT * out.x, 0.65, 0.5); pin(peg, at + Vector3(-0.8 * out.x, y + 1.6, out.z * wide * 0.49), Vector3.BACK * out.z, 0.65, 0.5)
## A rail under a top, its lower edge cut to a bow between two brackets. `at` is the middle of its upper edge.
func apron(m: Material, long: float, deep: float, thick: float, at: Vector3, rot := Basis(), grain := 0) -> void:
	var x := long * 0.5; var o := [Vector2(x, 0), Vector2(-x, 0), Vector2(-x, -deep)]
	var bow := [Vector2(-1.0, -0.98), Vector2(-0.92, -0.72), Vector2(-0.86, -0.78), Vector2(-0.74, -0.56), Vector2(-0.3, -0.48), Vector2(0.3, -0.48), Vector2(0.74, -0.56), Vector2(0.86, -0.78), Vector2(0.92, -0.72), Vector2(1.0, -0.98)]
	o.append_array(crom(bow.map(func(v): return Vector2(v.x * (x - 1.4), v.y * deep)), 3)); o.append(Vector2(x, -deep)); cutout(m, o, thick, at, rot, 0.35, grain)

## A board cut to an outline (x, y); its thickness lies along z of `rot`. The lines keep to the axis `grain` of the whole mesh.
func cutout(m: Material, outline: Array, thick: float, at: Vector3, rot := Basis(), r := 0.6, grain := 2) -> void:
	var s := put(m, grain)
	var pts := outline.duplicate(); var area := 0.0
	for i in pts.size(): area += pts[i].cross(pts[(i + 1) % pts.size()])
	if area < 0.0: pts.reverse()   # now the outside is on the right of each piece
	var nn := line_normals(pts, true); var n := pts.size(); var inner := []
	for i in n: inner.append(pts[i] - (nn[i][0] + nn[posmod(i - 1, n)][1]).normalized() * r)
	var box_ := Rect2(pts[0], Vector2.ZERO)
	for p in pts: box_ = box_.expand(p)
	var run := Vector3.ZERO; run[mini(grain, 2)] = 1.0; run = rot.inverse() * run; var lying := absf(run.x) >= absf(run.y); var sd := at.x * 0.13 + at.y * 0.07 + at.z * 0.19; var hf := box_.size * 0.5
	var v := func(p: Vector2, z: float, no: Vector3, e: float) -> Array:
		var o := p - box_.get_center(); return [rot * Vector3(p.x, p.y, z) + at, (rot * no).normalized(), Vector2(e, 0), own(sd, 0 if z > 0.0 else 1, o.x if lying else o.y, o.y if lying else o.x, hf.x if lying else hf.y, hf.y if lying else hf.x)]
	var h := thick * 0.5
	for i in n:
		var j := (i + 1) % n
		var a: Vector2 = nn[i][0]; var b: Vector2 = nn[i][1]
		var na := Vector3(a.x, a.y, 0); var nb := Vector3(b.x, b.y, 0)
		quad(s, v.call(pts[i], -h + r, na, 0.0), v.call(pts[j], -h + r, nb, 0.0), v.call(pts[j], h - r, nb, 0.0), v.call(pts[i], h - r, na, 0.0))
		for e in [-1.0, 1.0]:
			var up := Vector3(0, 0, e)
			quad(s, v.call(pts[i], e * (h - r), na + up, 9.0), v.call(pts[j], e * (h - r), nb + up, 9.0), v.call(inner[j], e * h, nb + up, 9.0), v.call(inner[i], e * h, na + up, 9.0))
	var t := Geometry2D.triangulate_polygon(PackedVector2Array(inner))
	for e in [-1.0, 1.0]:
		for i in range(0, t.size(), 3): tri(s, v.call(inner[t[i]], e * h, Vector3(0, 0, e), 0.0), v.call(inner[t[i + 1]], e * h, Vector3(0, 0, e), 0.0), v.call(inner[t[i + 2]], e * h, Vector3(0, 0, e), 0.0))

## A moulding run round all four sides of a block hx by hz (half sizes): prof is (how far out, height), from below upwards. Closed above and below.
func cornice(m: Material, hx: float, hz: float, prof: Array, at: Vector3, sag := 0.0) -> void:
	var s := put(m, 7); var nn := line_normals(prof, false); var far := [0.0]
	for i in prof.size() - 1: far.append(far[i] + prof[i].distance_to(prof[i + 1]))
	var n := 6
	for q in 4:
		var along := Vector3(1, 0, 0) if q % 2 == 0 else Vector3(0, 0, 1)
		var out := [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][q] as Vector3
		var l := hx if q % 2 == 0 else hz; var w := hz if q % 2 == 0 else hx
		var pt := func(i: int, t: float, no: Vector2) -> Array:
			var x: float = t * (l + prof[i].x)
			var p: Vector3 = along * x + out * (w + prof[i].x + 0.12 * stray(x, q + 3.0)) + Vector3(0, prof[i].y, 0)
			p.y -= sag * cos(clampf(p.x / hx, -1, 1) * PI / 2)
			return [p + at, out * no.x + Vector3(0, no.y, 0), Vector2(x + 100.0 + q * 31.0, far[i] + 20.0 + q * 9.0)]   # a moulding keeps its straight lines: a wild grain would drown it
		var steps := n if q % 2 == 0 else 2
		for i in prof.size() - 1:
			for k in steps:
				var t0 := -1.0 + 2.0 * k / steps; var t1 := -1.0 + 2.0 * (k + 1) / steps
				quad(s, pt.call(i, t0, nn[i][0]), pt.call(i, t1, nn[i][0]), pt.call(i + 1, t1, nn[i][1]), pt.call(i + 1, t0, nn[i][1]))
	for e in [0, prof.size() - 1]:
		var up := Vector3(0, -1 if e == 0 else 1, 0); var x: float = hx + prof[e].x; var z: float = hz + prof[e].x
		for k in n:
			var c := []
			for q in [[k, -1], [k + 1, -1], [k + 1, 1], [k, 1]]:
				var px: float = lerpf(-x, x, float(q[0]) / n)
				c.append([Vector3(px, prof[e].y - sag * cos(clampf(px / hx, -1, 1) * PI / 2), q[1] * z) + at, up, Vector2(px, q[1] * z + 40.0)])
			quad(s, c[0], c[1], c[2], c[3])

## A turned thing: prof is (radius, height). Lines run along it, or round it when `rings`.
func turn(m: Material, prof: Array, at: Vector3, rot := Basis(), seg := 20, rings := false) -> void:
	var s := put(m, 7); var nn := line_normals(prof, false); var far := [0.0]; var wide := 0.0
	for i in prof.size() - 1: far.append(far[i] + prof[i].distance_to(prof[i + 1]))
	for v in prof: wide = maxf(wide, v.x)
	var once := Wood.round_cm(wide); var sd := at.x * 0.13 + at.y * 0.07 + at.z * 0.19
	var pt := func(i: int, j: int, no: Vector2) -> Array:
		var t := TAU * j / seg; var d := Vector3(cos(t), 0, sin(t))
		var uv := Vector2(far[i], once * j / seg)
		if rings: uv = Vector2(uv.y, uv.x)
		if absf(no.y) > 0.95: uv = Vector2(d.x, d.z) * prof[i].x + Vector2(30, 30)   # a flat end is ruled straight across
		var o := own(sd, 0, far[i] - far[-1] * 0.5, wide * t, far[-1] * 0.5, wide * 7.0 + 9.0) if absf(no.y) <= 0.95 else own(sd, 1, uv.x - 30.0, uv.y - 30.0, -wide, wide)
		return [rot * (d * prof[i].x + Vector3(0, prof[i].y, 0)) + at, (rot * (d * no.x + Vector3(0, no.y, 0))).normalized(), uv, o]
	for i in prof.size() - 1:
		for j in seg: quad(s, pt.call(i, j, nn[i][0]), pt.call(i, j + 1, nn[i][0]), pt.call(i + 1, j + 1, nn[i][1]), pt.call(i + 1, j, nn[i][1]))

## A forged rod or a cord through the points. r: one thickness, or one at each point.
func rod(m: Material, pts: Array, r, seg := 8) -> void:
	var s := put(m, 7); var rr := func(i: int) -> float: return r[i] if r is Array else r
	var once := Wood.round_cm(rr.call(pts.size() / 2)); var far := 0.0; var rows := []
	var d: Vector3 = (pts[1] - pts[0]).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	for i in pts.size():
		var d2: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		u = (u - d2 * u.dot(d2)).normalized(); var w := d2.cross(u)
		if i: far += pts[i].distance_to(pts[i - 1])
		var row := []
		for j in seg + 1:
			var n := u * cos(TAU * j / seg) + w * sin(TAU * j / seg)
			row.append([pts[i] + n * rr.call(i), n, Vector2(far, once * j / seg)])
		rows.append(row)
	for i in rows.size() - 1:
		for j in seg: quad(s, rows[i][j], rows[i + 1][j], rows[i + 1][j + 1], rows[i][j + 1])
	for e in [0, -1]:
		var no: Vector3 = (pts[0] - pts[1]).normalized() if e == 0 else (pts[-1] - pts[-2]).normalized()
		for j in seg: tri(s, [pts[e], no, Vector2.ZERO], [rows[e][j][0], no, Vector2(0, 0.3)], [rows[e][j + 1][0], no, Vector2(0.3, 0.3)])

## A squared strip that follows a line: w across it along `side`, h the other way.
func strip(m: Material, pts: Array, side: Vector3, w: float, h: float, r := 0.3) -> void:
	var s := put(m, 7); var far := 0.0; var rows := []; var ring := section(w * 0.5, h * 0.5, r, 2)
	var full: float = ring[-1][2] + ring[-1][0].distance_to(ring[0][0])
	var whole := 0.0
	for i in pts.size() - 1: whole += pts[i].distance_to(pts[i + 1])
	var mark := func(q: Array) -> Array: q.append(own(pts[0].x * 0.13 + pts[0].z * 0.19, 0, q[2].x - whole * 0.5, q[2].y - 3.0 - full * 0.5, whole * 0.5, full * 0.5 + 9.0)); return q
	for i in pts.size():
		var d: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized(); var up := side.cross(d).normalized()
		if i: far += pts[i].distance_to(pts[i - 1])
		var row := []
		for q in ring: row.append(mark.call([pts[i] + side * q[0].x + up * q[0].y, side * q[1].x + up * q[1].y, Vector2(far, q[2] + 3.0)]))
		var last: Array = row[0].slice(0, 3); last[2] = Vector2(far, full + 3.0); row.append(mark.call(last))
		rows.append(row)
	for i in rows.size() - 1:
		for j in ring.size(): quad(s, rows[i][j], rows[i + 1][j], rows[i + 1][j + 1], rows[i][j + 1])
	for e in [0, -1]:
		var no: Vector3 = (pts[0] - pts[1]).normalized() if e == 0 else (pts[-1] - pts[-2]).normalized()
		for j in ring.size(): tri(s, [pts[e], no, Vector2.ZERO], [rows[e][j][0], no, ring[j][0]], [rows[e][j + 1][0], no, ring[(j + 1) % ring.size()][0]])

## The worms of a screw: `starts` threads side by side, each rising `rise` in one turn; the lines run up along them.
func worms(m: Material, r: float, deep: float, rise: float, starts: int, y0: float, y1: float) -> void:
	var s := put(m, 7); var turns := (y1 - y0) / rise; var n := int(ceilf(turns * 18)); var pitch := rise / starts; var k := 6
	var place := func(u: float, v: float, a0: float) -> Vector3:
		var t := a0 - u * TAU   # right-handed
		var q := r - deep * pow(absf(2.0 * v), 2.4)
		return Vector3(cos(t) * q, y0 + u * rise + v * pitch, sin(t) * q)
	for w in starts:
		var a0 := TAU * w / starts
		var pt := func(i: int, j: int) -> Array:
			var u := turns * i / n; var v := float(j) / k - 0.5
			var no: Vector3 = (place.call(u + 0.005, v, a0) - place.call(u - 0.005, v, a0)).cross(place.call(u, v + 0.02, a0) - place.call(u, v - 0.02, a0)).normalized()
			var p: Vector3 = place.call(u, v, a0)
			if no.dot(Vector3(p.x, 0, p.z)) < 0: no = -no
			return [p, no, Vector2(u * TAU * r + w * 13.0, v * pitch + w * pitch)]
		for i in n:
			for j in k: quad(s, pt.call(i, j), pt.call(i + 1, j), pt.call(i + 1, j + 1), pt.call(i, j + 1))

## The basis whose y points along d.
static func facing(d: Vector3) -> Basis: return Basis(Quaternion(Vector3.UP, d.normalized())) if d.normalized().y > -0.999 else Basis(Vector3.RIGHT, PI)
## A nail's hammered head, and a wooden pin standing a little proud.
func nail(m: Material, at: Vector3, d: Vector3, r := 0.5) -> void: turn(m, [Vector2(r, -0.1), Vector2(r * 0.85, r * 0.35), Vector2(0, r * 0.7)], at, facing(d), 6, true)
func pin(m: Material, at: Vector3, d: Vector3, r := 1.2, h := 0.8) -> void: turn(m, [Vector2(r, -0.5), Vector2(r * 0.96, h * 0.7), Vector2(r * 0.7, h), Vector2(0, h * 1.1)], at, facing(d), 10)
## A nut with two ears, to be turned by hand.
func eared(m: Material, at: Vector3, d: Vector3, side: Vector3, big := 1.0) -> void:
	turn(m, [Vector2(2.1, 0) * big, Vector2(2.2, 0.8) * big, Vector2(1.7, 2.0) * big, Vector2(0.9, 2.2) * big, Vector2(0.9, 3.6) * big, Vector2(0, 3.7) * big], at, facing(d), 12)
	for q in [-1.0, 1.0]: rod(m, crom([at + (d * 0.9 + side * q * 1.4) * big, at + (d * 1.3 + side * q * 3.0) * big, at + (d * 2.9 + side * q * 4.0) * big, at + (d * 4.1 + side * q * 3.3) * big], 3), 0.62 * big, 6)

## Outlines for the lathe, from y0 to y1 with greatest radius r.
static func shaped(p: Array, r: float, y0: float, y1: float) -> Array:
	var o := []
	for c in p:
		for v in (crom(c, 3 if c.size() > 4 else 2) if c.size() > 2 else c): o.append(Vector2(v.x * r, lerpf(y0, y1, v.y)))
	return o
## A long post, a little fuller below the middle, ringed at both ends (Moxon's Plate 3).
static func column(r: float, y0: float, y1: float) -> Array:
	return shaped([[Vector2(0.8, 0), Vector2(1, 0.012), Vector2(1, 0.035), Vector2(0.8, 0.045)], [Vector2(0.72, 0.05), Vector2(0.72, 0.065)], [Vector2(0.86, 0.075), Vector2(0.86, 0.09)], [Vector2(0.70, 0.10), Vector2(0.80, 0.30), Vector2(0.78, 0.55), Vector2(0.64, 0.90)], [Vector2(0.84, 0.91), Vector2(0.84, 0.925)], [Vector2(0.68, 0.935), Vector2(0.68, 0.95)], [Vector2(0.8, 0.955), Vector2(1, 0.965), Vector2(1, 0.988), Vector2(0.8, 1)]], r, y0, y1)
## A table leg of the time: ring, vase, neck, ring.
static func baluster(r: float, y0: float, y1: float) -> Array:
	return shaped([[Vector2(0.7, 0), Vector2(1, 0.02), Vector2(1, 0.055), Vector2(0.7, 0.075)], [Vector2(0.56, 0.085), Vector2(0.56, 0.105)], [Vector2(0.62, 0.115), Vector2(0.92, 0.22), Vector2(1.0, 0.34), Vector2(0.86, 0.50), Vector2(0.62, 0.70), Vector2(0.54, 0.86)], [Vector2(0.78, 0.875), Vector2(0.78, 0.90)], [Vector2(0.58, 0.91), Vector2(0.58, 0.925)], [Vector2(0.75, 0.93), Vector2(0.98, 0.95), Vector2(0.98, 0.98), Vector2(0.75, 1)]], r, y0, y1)
