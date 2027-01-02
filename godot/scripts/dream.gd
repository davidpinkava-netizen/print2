class_name Dream
extends Node3D
## The first of the printer's dreams, after docs/dream/script.md. A street at night in a perspective gone wrong, hung with the sheet you printed
## today. Something cries out behind you; the eye turns by itself, rushes in on the Devil out of the picture and back; and then you run.
## All sizes here are in metres; `s` is the way along the street, `x` across it.

signal over(caught: bool)

const TALL := 2.05                 # a man's height, and his horns
const LONG := 200.0
const AHEAD := 11.0                # how far off he stands when he is first seen
const RUN := 5.6; const ASIDE := 4.2; const BACK := 3.4
const CAUGHT := 1.35
const SIDE := 78.0                 # how far he is turned from you when he stands as in the print
const EYE := 82.0                  # a very wide eye: everything near is huge and everything far is tiny
const FAR := Vector3(1000, 0, 0)   # the street lies far from the shop, or the shop's own fire and candles would light it: the shaders know where they stand

var plate: Plate
var snd: Sounds
var jolt: Callable
var tier := "inflammatory"
var worn := 0.0
var ways := []             # the middle of the street, a point every half metre
var turns := PackedFloat32Array()
var moon := Vector3(0.05, 0.60, 1.0).normalized(); const LOW := Vector3(0.03, 0.175, 1.0)   # the light comes lower than the moon stands, so that his shadow runs out long before him
var moonlight: DirectionalLight3D; var moon_way := 0.0; var cast_way := 0.0; var cast_new := true
var s := 2.0
var x := 0.0
var speed := Vector2.ZERO  # across and onward, as you mean it
var yaw := 0.0; var pitch := 0.0   # where you look
var devil_s := 0.0; var devil_x := 0.0; var devil_v := 0.0
var devil: Node3D
var him: Devil
var stride := 0.0
var state := "asleep"      # film (the eye is led), run, caught, home, shop
var indoors := Callable()  # opens the shop itself to the dream, see day.gd; without it the dream ends at the door
var refuge: Refuge; var shade: Shade
var driver := Callable()   # the suite runs for you, see dream_suite.gd
var free_mouse := false    # the suite keeps the mouse for its sliders
const HALF := 98.0         # the middle: from here on it all grows worse
var walls: ShaderMaterial; var walls_late: ShaderMaterial   # the sheet that hangs on every wall, and what it says at the last
var film := 0.0            # how far the film has come, in seconds
var rouse := 0.0; var gape := 0.0
var clock := 0.0
var walked := 0.0
var beat := 0.0
var things := []           # in your way: {s, x, half, node, gone}
var houses := []
var sky: Node3D
var ui: CanvasLayer
var dark: ColorRect
var word: Label
var told: PanelContainer
var wind: AudioStreamPlayer; var breath: AudioStreamPlayer; var cry: AudioStreamPlayer
var rng := RandomNumberGenerator.new()
var mats := {}

func setup(p: Plate, sn: Sounds, hud: Hud, t: String, sheet_mat: ShaderMaterial, how_worn: float, seed_: int) -> void:
	plate = p; snd = sn; tier = t; worn = how_worn; rng.seed = seed_
	# the same stuffs the shop is made of: its lime plaster, its oak, and its light
	mats = {wall = Shop.plaster(), beam = Wood.mat({wood = true, tone = 0.8, wob = 0.5}), roof = Wood.mat({tone = 0.6, wob = 0.3, lo = 0.30, side = 0.25, deep = 0.90, loose = 1.5}),
		hole = Wood.mat({tone = 0.25, lo = 0.80, side = 0.1, deep = 0.95}), road = Wood.mat({tone = 0.9, lo = 0.0, stuff = 40.0}), iron = Wood.mat({square = true, tone = 0.5, lo = 0.3}),
		board = Wood.mat({tone = 1.32, wob = 0.5, lo = -0.10, side = 0.20, deep = 0.46}),   # deal and oak that have stood out in the weather go silver
		moulded = Wood.mat({tone = 1.05, lo = -0.16, side = 0.30, deep = 0.55, loose = 1.15}), glass = Wood.mat({tone = 0.7, lo = 0.35, stuff = 42.0}), tile = Wood.mat({tone = 0.7, lo = 0.10, side = 0.25, deep = 0.80, stuff = 43.0}), brick = Wood.mat({tone = 0.8, lo = 0.12, side = 0.25, deep = 0.75, stuff = 44.0}),
		horn_ = Wood.mat({tone = 3.0, glow = 1.0, stuff = 41.0, pieces = 0.165}),
		doorlight = Wood.mat({tone = 3.0, glow = 1.0, stuff = 41.0, pieces = 9.0}), bare = Wood.mat({tone = 3.0, lo = -0.6, side = 0.0, deep = -0.6, glow = 1.0}), lead = Wood.mat({tone = 0.7, lo = 0.25}), stone = Wood.mat({tone = 0.85, wob = 0.2, lo = 0.12, side = 0.30, deep = 0.62, loose = 1.5, turn = 1.57})}
	for k in 3: mats["roof%d" % k] = Wood.grained(mats.roof, k); mats["beam%d" % k] = Wood.grained(mats.beam, k); mats["board%d" % k] = Wood.grained(mats.board, k)
	walls = sheet_mat; walls_late = sheet_mat.duplicate(); lay_road(); lights(); build_town(); hang_sheets(sheet_mat); put_things(); take_light(); make_devil(); near_things(devil)
	make_ui(hud)

# ---------- the street ----------

## The street is a stage drawn in false perspective: broad and towering where you stand, and shrinking towards your own door, so that
## onward it looks a mile long, and backward everything leans over you.
static func wide(at_: float) -> float: return lerpf(5.3, 2.4, clampf((at_ + 20.0) / (LONG + 20.0), 0.0, 1.0))
static func big(at_: float) -> float: return lerpf(1.30, 0.92, clampf((at_ + 20.0) / (LONG + 20.0), 0.0, 1.0))

func lay_road() -> void:
	var p := FAR; var bend := rng.randf() * TAU
	for i in int((LONG + 190.0) * 2.0):
		var at_ := i * 0.5 - 90.0
		var a := (0.46 * sin(at_ * 0.048 + bend) + 0.18 * sin(at_ * 0.12 + 2.0 * bend)) * smoothstep(8.0, 34.0, at_) * (1.0 - smoothstep(LONG - 34.0, LONG - 14.0, at_)) + 1.25 * (1.0 - smoothstep(-50.0, -15.0, at_))   # behind him it turns away too, and only the lit fog is seen there
		turns.append(a); ways.append(p)
		p += Vector3(sin(a), 0, -cos(a)) * 0.5
	for part in range(0, ways.size() - 41, 40):   # in lengths of twenty metres, for no more than a few lanterns may shine on one thing
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(part, part + 40, 2):
			var a := frame(i * 0.5 - 90.0); var b := frame(i * 0.5 - 89.0); var w := wide(i * 0.5 - 90.0) + 1.6
			var c := [a * Vector3(-w, 0, 0), a * Vector3(w, 0, 0), b * Vector3(w, 0, 0), b * Vector3(-w, 0, 0)]
			for k in [0, 2, 1, 0, 3, 2]: st.set_normal(Vector3.UP); st.set_uv(Vector2.ZERO); st.add_vertex(c[k])
		Wood.add(self, st.commit(), mats.road)

## Where the street is at a distance along it: -z is onward, x across.
func frame(at_: float) -> Transform3D:
	var f := clampf((at_ + 90.0) * 2.0, 0.0, ways.size() - 1.001); var i := int(f)
	return Transform3D(Basis(Vector3.UP, -lerpf(turns[i], turns[i + 1], f - i)), (ways[i] as Vector3).lerp(ways[i + 1], f - i))
func onward(at_: float) -> float: return frame(at_).basis.get_euler().y
## The same place in the world, and back again near where one was.
func spot(at_: float, across: float) -> Vector3: return frame(at_) * Vector3(across, 0, 0)

func lights() -> void:
	var m := DirectionalLight3D.new(); m.light_energy = 4.0; m.light_cull_mask = 1
	m.shadow_enabled = true; m.shadow_bias = 0.06; m.shadow_normal_bias = 1.2; m.directional_shadow_max_distance = 48.0
	m.directional_shadow_mode = Pace.moon(); m.directional_shadow_pancake_size = 60.0
	add_child(m); m.look_at_from_position(moon, Vector3.ZERO); moonlight = m
	var ball := SphereMesh.new(); ball.radius = 170.0; ball.height = 340.0; ball.radial_segments = 48; ball.rings = 24
	var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/night.gdshader")
	sm.set_shader_parameter("lit_tex", Wood.lit); sm.set_shader_parameter("paper_tex", preload("res://art/paper.png")); sm.set_shader_parameter("gap", Wood.fine)
	var a := MeshInstance3D.new(); a.mesh = ball; a.material_override = sm; a.layers = 2; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.extra_cull_margin = 1000
	add_child(a); sky = a

## The moon keeps behind him, however the street turns, so that his shadow always runs before him to your feet.
func turn_moon(dt: float) -> void:
	moon_way = lerp_angle(moon_way, onward(s), 1.0 - exp(-dt * 0.7)); var to := Basis(Vector3.UP, moon_way) * moon
	var off := devil.position - plate.cam.global_position; var near_him := smoothstep(16.0, 9.0, Vector2(off.x, off.z).length()) if devil.visible else 0.0   # wherever the street bends, his shadow falls past your feet
	cast_way = lerp_angle(cast_way, lerp_angle(moon_way, atan2(off.x, off.z) + 0.10, near_him), 1.0 - exp(-dt * 6.0) if dt > 0.0 and not cast_new else 1.0); cast_new = not devil.visible
	var low := Basis(Vector3.UP, cast_way) * Vector3(LOW.x, LOW.y / DreamLook.now.long, LOW.z); moonlight.light_energy = 4.0 * DreamLook.now.moon; shade.fall(devil.global_position + Vector3(0, 1.0, 0), low, true, DreamLook.now.shade if devil.visible else 0.0)
	moonlight.look_at_from_position(low, Vector3.ZERO); him.mat.set_shader_parameter("moon", to); Inks.give("lamp", plate.cam.global_position + to * 900.0)

# ---------- the houses ----------

## Many timbers made into one thing for each way the graver cuts them, so that a whole street can be drawn.
class Pile:
	var by := {}; var all := SurfaceTool.new(); var j := Joiner.new(null); var oak: Material; var lies := Transform3D.IDENTITY; var close := false; var plain := false   # plain: to be seen only from afar, so mere boxes
	func _init(m: Dictionary) -> void: oak = m.beam; all.begin(Mesh.PRIMITIVE_TRIANGLES)
	func put(m: String, mesh: Mesh, t: Transform3D) -> void:
		if later: todo.append(lay.bind(m, mesh, lies * t))
		else: lay(m, mesh, lies * t)
	func lay(m: String, mesh: Mesh, at_: Transform3D) -> void:
		if not by.has(m): by[m] = SurfaceTool.new(); by[m].begin(Mesh.PRIMITIVE_TRIANGLES)
		by[m].append_from(mesh, 0, at_); all.append_from(mesh, 0, at_)
	func box(m: String, size: Vector3, at_: Vector3, turn := Vector3.ZERO) -> void:
		if m == "beam" and not plain and (minf(size.x, minf(size.y, size.z)) > 0.082 and size[size.max_axis_index()] > 0.6):   # squared by hand, split and knocked, as in the shop
			var o := {seed = at_.x * 3.1 + at_.y * 1.7 + at_.z * 2.3 + size.length()}
			if size[size.max_axis_index()] < 1.9 or minf(size.x, minf(size.y, size.z)) < 0.095: o.whole = true; o.k = 1; o.n = 1   # only the great posts and beams are worth splitting
			var b_ := lies.basis * Basis.from_euler(turn); if not b_.is_equal_approx(Basis.IDENTITY): o.rot = b_
			if later: todo.append(j.timber.bind(oak, size * 100.0, lies * at_ * 100.0, o))
			else: j.timber(oak, size * 100.0, lies * at_ * 100.0, o)
			return
		var b := BoxMesh.new(); b.size = size
		if m in ["roof", "beam", "board"]: m += "0" if size.x >= size.y and size.x >= size.z else ("1" if size.y >= size.z else "2")
		put(m, b, Transform3D(Basis.from_euler(turn), at_))
	## A shape cut out of a board `thick` through: `a` is its outline in x and y.
	func cut(m: String, a: PackedVector2Array, thick: float, t: Transform3D) -> void:
		if Geometry2D.is_polygon_clockwise(a): a = a.duplicate(); a.reverse()
		var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var h := thick / 2; var ix := Geometry2D.triangulate_polygon(a)
		for e in [1.0, -1.0]:
			for i in range(0, ix.size(), 3):
				var q := [a[ix[i]], a[ix[i + 1]], a[ix[i + 2]]]; if ((q[1] - q[0]).cross(q[2] - q[0]) > 0.0) == (e > 0.0): q.reverse()
				for v in q: s.set_normal(Vector3(0, 0, e)); s.set_uv(Vector2.ZERO); s.add_vertex(Vector3(v.x, v.y, e * h))
		for i in a.size():
			var u: Vector2 = a[i]; var v: Vector2 = a[(i + 1) % a.size()]; var no := Vector3(v.y - u.y, u.x - v.x, 0).normalized()
			for q in [Vector3(u.x, u.y, h), Vector3(u.x, u.y, -h), Vector3(v.x, v.y, -h), Vector3(u.x, u.y, h), Vector3(v.x, v.y, -h), Vector3(v.x, v.y, h)]: s.set_normal(no); s.set_uv(Vector2.ZERO); s.add_vertex(q)
		s.index(); put(m, s.commit(), t)   # numbered like the boxes, or it is lost among them
	## The work may be put off and done a piece at a time, see Dream.ahead().
	var later := false; var todo := []; var n := 0; var out := []   # out: [what it is, the name of its stuff, which way the grain runs]
	func tie() -> void:   # all its pieces are there: each stuff becomes one thing, and the whole once more for the shadows
		for m in by: todo.append(func(): out.append([by[m].commit(), m, -1]))
		for k in j.parts: var e: Array = j.parts[k]; todo.append(func(): e[0].index()); todo.append(func(): var mesh: ArrayMesh = e[0].commit(); out.append([mesh, "beam", e[2]]); all.append_from(mesh, 0, Transform3D.IDENTITY))
		todo.append(func(): out.append([all.commit(), "", -1]))
	func work(till: int) -> bool:   # until that time (usec); true when nothing is left
		while n < todo.size():
			todo[n].call(); n += 1
			if Time.get_ticks_usec() >= till: break
		if n < todo.size(): return false
		todo.clear(); n = 0; return true   # what is done is let go of
	func done(mats: Dictionary) -> Array:
		if not later: tie()
		work(1 << 62); return dressed(out, mats)
	static func dressed(what: Array, mats: Dictionary) -> Array: return what.map(func(e): return [e[0], null if e[1] == "" else mats[e[1]] if e[2] < 0 else Wood.grained(mats[e[1]], e[2])])

## The houses of the street take seconds to build, so they are built beforehand, while the day's work goes on, a few thousandths of a
## second in every picture; and once built they are kept for every dream after. Whatever is wanting when you go to bed is built then.
static var ready_houses := []; static var mason: Dream; static var laying: Pile
static func ahead(ms: float) -> bool:
	var till := Time.get_ticks_usec() + int(ms * 1000.0)
	while ready_houses.size() < HOUSES.size() * 2:
		if laying == null:
			if mason == null: mason = Dream.new(); mason.mats = {beam = Wood.mat({wood = true, tone = 0.8, wob = 0.5})}   # the same oak as in setup(): it is asked whether it splits
			laying = mason.lay_house(ready_houses.size() / 2, ready_houses.size() % 2 == 1, true); laying.todo.append(laying.tie)
		elif laying.work(till): ready_houses.append(laying.out); laying = null
		if Time.get_ticks_usec() >= till: break
	if ready_houses.size() < HOUSES.size() * 2: return false
	if mason: mason.free(); mason = null
	return true

func stand(what: Array, parent: Node3D) -> Node3D:
	var g := Node3D.new(); parent.add_child(g)
	for w in what:
		var a := MeshInstance3D.new(); a.mesh = w[0]; g.add_child(a)
		if w[1]: a.material_override = w[1]; a.layers = 2; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else: a.material_override = Wood.grey_mat(); a.layers = 1; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	return g

## Crowded London, after the etchings J. T. Smith made of the houses the Fire had spared (Antiquities of London, 1791 to 1800): fronts of
## lime plaster with the timbers showing between, windows in long bands of many lights, bays set one over another, a moulded cornice under
## each overhang, ovals worked in the plaster, pent roofs, and brick stacks. By night the shops below are shuttered.
## Most are close-studded, oak and plaster by turns, like the Staple Inn in Holborn, and some braced across like the gatehouse of St Bartholomew's.
## w: how wide (narrow, so that they crowd one another), f: floors, up: how the upper floors are faced, lights: the windows, shop: is there
## one, twin: two gables, pent: a little roof under the gable, stack: a chimney. `sign` (sun, moon, crown, key) hangs one out: none does now.
## They are narrower than any house could be, and no two neighbours are of one make: close studs, herring-bone and lozenge framing, lapped
## boards, brick between the timbers, hung tiles, worked plaster. pitch: how steep the gable; roof = steps: a brick gable in steps, as the Dutch
## built them; top = gallery: an open gallery under the roof; hoist: a beam to haul goods up by; h: how high a floor is.
const HOUSES := [
	{w = 2.1, f = 4, up = "studs", lights = "slit", shop = false, pitch = 1.5},
	{w = 1.7, f = 5, up = "herring", lights = "slit", shop = false, pitch = 2.0, h = 2.0},
	{w = 2.5, f = 2, up = "studs", lights = "band", shop = false, stack = true},
	{w = 2.9, f = 3, up = "lozenge", lights = "band", shop = true, h = 2.35},
	{w = 1.9, f = 4, up = "boards", lights = "slit", shop = false, pitch = 1.3, hoist = true},
	{w = 2.4, f = 4, up = "lozenge", lights = "bay", shop = false, pitch = 1.3},
	{w = 2.2, f = 2, up = "brick", lights = "slit", shop = false, roof = "steps"},
	{w = 2.0, f = 5, up = "studs", lights = "bay", shop = false, pitch = 1.7, h = 2.05},
	{w = 2.7, f = 3, up = "worked", lights = "slit", shop = false, pitch = 1.1},
	{w = 1.5, f = 4, up = "scales", lights = "slit", shop = false, pitch = 2.4, h = 2.3},
	{w = 3.0, f = 4, up = "braced", lights = "bay", shop = true, stack = true},
	{w = 2.3, f = 3, up = "herring", lights = "band", shop = false, pent = true, pitch = 1.2},
	{w = 2.1, f = 4, up = "brick", lights = "band", shop = false, roof = "steps", h = 2.1},
	{w = 2.6, f = 4, up = "studs", lights = "box", shop = false, top = "gallery"},
	{w = 1.8, f = 3, up = "plain", lights = "slit", shop = false, pitch = 1.9, stack = true, h = 2.5},
	{w = 3.1, f = 2, up = "herring", lights = "bay", shop = true},
	{w = 2.8, f = 5, up = "braced", lights = "band", shop = true, pitch = 1.2, h = 2.05},
	{w = 2.2, f = 3, up = "boards", lights = "band", shop = false, top = "gallery", hoist = true}]

## What lies between the posts and the windows of a floor: from x0 to x1, y0 up through h.
func face_wall(p: Pile, up: String, x0: float, x1: float, y0: float, h: float, z: float) -> void:
	var w := x1 - x0; var cx := (x0 + x1) / 2
	if w < 0.12 or h < 0.12: return
	match up:
		"studs", "braced": studs(p, x0, x1, y0, h, z)
		"herring":   # short timbers laid aslant, row against row
			var n := maxi(1, int(round(w / 0.42))); var c := w / n; var long := c * 1.18; var k := int((h - c * 0.8) / 0.25) + 1
			for i in n + 1: p.box("beam", Vector3(0.085, h, 0.07), Vector3(x0 + i * c, y0 + h / 2, z + 0.022))
			for i in n: for j in k: p.box("beam", Vector3(0.095, long, 0.055), Vector3(x0 + (i + 0.5) * c, y0 + c * 0.4 + (j + 0.25) * (h - c * 0.8) / k, z + 0.016), Vector3(0, 0, 0.84 if i % 2 else -0.84))
		"lozenge":   # squares, and a lozenge in every one
			var n := maxi(1, int(round(w / 0.56))); var m := maxi(1, int(round(h / 0.56))); var c := Vector2(w / n, h / m); var l := c.length() / 2.0; var a := atan2(c.y, c.x)
			for i in n + 1: p.box("beam", Vector3(0.085, h, 0.07), Vector3(x0 + i * c.x, y0 + h / 2, z + 0.022))
			for j in m + 1: p.box("beam", Vector3(w, 0.085, 0.066), Vector3(cx, y0 + j * c.y, z + 0.022))
			for i in n: for j in m: for q in [[-1, -1], [1, 1], [-1, 1], [1, -1]]:
				p.box("beam", Vector3(l, 0.075, 0.05), Vector3(x0 + (i + 0.5 + q[0] * 0.25) * c.x, y0 + (j + 0.5 + q[1] * 0.25) * c.y, z + 0.015), Vector3(0, 0, -a * q[0] * q[1]))
		"boards": var n := maxi(1, int(h / 0.19)); for i in (1 if p.plain else n): p.box("board", Vector3(w, (h if p.plain else h / n + 0.02), 0.035), Vector3(cx, y0 + (i + 0.5) * h / (1 if p.plain else n), z + 0.022), Vector3(0.0 if p.plain else 0.10, 0, 0))
		"brick": p.box("brick", Vector3(w, h, 0.03), Vector3(cx, y0 + h / 2, z)); studs(p, x0, x1, y0, h, z, 0.55)
		"scales": p.box("tile", Vector3(w, h, 0.05), Vector3(cx, y0 + h / 2, z + 0.01))
		"worked": worked(p, cx, y0 + h / 2, w - 0.12, h - 0.16, z)

## A tall window by itself, its two shutters thrown back, one of them hanging.
func slit(p: Pile, cx: float, y0: float, ww: float, h: float, z: float, hangs: bool) -> void:
	window(p, cx, y0, ww, h, z, 1 if ww < 0.62 else 2)
	if p.plain: return
	for e in [-1.0, 1.0]:
		var was := p.lies; p.lies = was * Transform3D(Basis(Vector3.BACK, 0.07 * float(hangs and e > 0.0)) * Basis(Vector3.UP, -e * 0.42), Vector3(cx + e * (ww / 2 + 0.06), y0, z + 0.05)); var l := ww * 0.46
		for i in 2: p.box("board", Vector3(l / 2 - 0.01, h, 0.03), Vector3(e * (i + 0.5) * l / 2, h / 2, 0))
		for y in [0.18, 0.82]: p.box("beam", Vector3(l, 0.06, 0.025), Vector3(e * l / 2, h * y, 0.025))
		p.lies = was

## An open gallery: the dark behind, a rail on turned balusters, and posts with brackets to carry the roof.
func gallery(p: Pile, w: float, y: float, h: float, z: float) -> void:
	p.box("hole", Vector3(w - 0.4, h - 0.35, 0.04), Vector3(0, y + h / 2 + 0.05, z)); p.box("beam", Vector3(w, 0.11, 0.20), Vector3(0, y + 0.92, z + 0.10)); var n := int((w - 0.4) / 0.15)
	for i in n:
		var x_ := -w / 2 + 0.2 + (i + 0.5) * (w - 0.4) / n; p.box("beam", Vector3(0.045, 0.74, 0.045), Vector3(x_, y + 0.50, z + 0.10))
		if not p.plain: p.box("beam", Vector3(0.078, 0.10, 0.078), Vector3(x_, y + 0.42, z + 0.10), Vector3(0, PI / 4, 0)); p.box("beam", Vector3(0.07, 0.05, 0.07), Vector3(x_, y + 0.66, z + 0.10))
	for e in [-1.0, 0.0, 1.0]:
		p.box("beam", Vector3(0.11, h - 0.95, 0.11), Vector3(e * (w / 2 - 0.25), y + 0.92 + (h - 0.95) / 2, z + 0.10))
		for d in [-1.0, 1.0]: if d != e: p.cut("beam1", PackedVector2Array([Vector2(0, 0), Vector2(d * 0.34, 0), Vector2(d * 0.20, -0.07), Vector2(d * 0.07, -0.20), Vector2(0, -0.34)]), 0.07, Transform3D(Basis.IDENTITY, Vector3(e * (w / 2 - 0.25), y + h - 0.12, z + 0.10)))

## A brick gable in steps, each with its coping, a round light in the top.
func steps(p: Pile, w: float, y: float, z: float, deep: float) -> void:
	var n := 5; var up_ := w * 0.25
	for i in n:
		var ww := w * (1.0 - i / (n + 0.6)); p.box("brick", Vector3(ww, up_, 0.34), Vector3(0, y + (i + 0.5) * up_, z - 0.17))
		for e in [-1.0, 1.0]: p.box("stone", Vector3(w / (n + 0.6) / 2 + 0.10, 0.07, 0.44), Vector3(e * (ww / 2 - w / (n + 0.6) / 4), y + (i + 1) * up_ + 0.03, z - 0.17))
	var tri := PrismMesh.new(); tri.size = Vector3(w * 0.96, up_ * n * 0.92, deep); p.put("tile", tri, Transform3D(Basis.IDENTITY, Vector3(0, y + up_ * n * 0.46, z - deep / 2 - 0.2)))
	slit(p, 0, y + 0.25, minf(w * 0.30, 0.6), 0.85, z, false); p.box("stone", Vector3(0.30, 0.30, 0.05), Vector3(0, y + up_ * 3.4, z + 0.01), Vector3(0, 0, PI / 4)); p.box("hole", Vector3(0.20, 0.20, 0.06), Vector3(0, y + up_ * 3.4, z + 0.01), Vector3(0, 0, PI / 4))
	if not p.plain: for e in [-1.0, 1.0]: p.cut("iron", PackedVector2Array([Vector2(-0.03, -0.28), Vector2(0.03, -0.28), Vector2(0.03, -0.03), Vector2(0.14, 0.14), Vector2(0.08, 0.17), Vector2(0, 0.06), Vector2(-0.08, 0.17), Vector2(-0.14, 0.14), Vector2(-0.03, -0.03)]), 0.03, Transform3D(Basis.IDENTITY, Vector3(e * w * 0.30, y + up_ * 0.7, z + 0.02)))   # the irons that tie it to the beams

## A window of `n` lights between oak mullions, leaded in lozenges (see quarries() in street.gdshaderinc). Stands on y0.
func window(p: Pile, cx: float, y0: float, ww: float, h: float, z: float, n: int, transom := true) -> void:
	p.box("glass", Vector3(ww - 0.04, h - 0.04, 0.03), Vector3(cx, y0 + h / 2, z + 0.005))
	for e in [-1.0, 1.0]: p.box("beam", Vector3(0.09, h + 0.02, 0.11), Vector3(cx + e * (ww / 2 - 0.02), y0 + h / 2, z + 0.03))
	p.box("beam", Vector3(ww + 0.10, 0.08, 0.12), Vector3(cx, y0 + h, z + 0.035)); p.box("beam", Vector3(ww + 0.18, 0.07, 0.19), Vector3(cx, y0 - 0.01, z + 0.06))
	for i in range(1, n): p.box("beam", Vector3(0.055, h, 0.085), Vector3(cx - ww / 2 + i * ww / n, y0 + h / 2, z + 0.025))
	if transom: p.box("beam", Vector3(ww, 0.055, 0.08), Vector3(cx, y0 + h * 0.62, z + 0.026))

## Mouldings run along under an overhang or over a window, each step standing out beyond the one below.
func cornice(p: Pile, cx: float, y: float, ww: float, z: float, k := 1.0) -> void:
	p.box("beam", Vector3(ww, 0.10 * k, 0.10 * k), Vector3(cx, y - 0.17 * k, z + 0.05 * k))
	if not p.plain: p.box("beam", Vector3(ww + 0.04 * k, 0.045 * k, 0.17 * k), Vector3(cx, y - 0.098 * k, z + 0.085 * k))
	p.box("beam", Vector3(ww + 0.08 * k, 0.075 * k, 0.24 * k), Vector3(cx, y - 0.037 * k, z + 0.12 * k))
	if not p.plain: p.box("beam", Vector3(ww + 0.12 * k, 0.03, 0.29 * k), Vector3(cx, y + 0.012, z + 0.145 * k))
func teeth(p: Pile, cx: float, y: float, ww: float, z: float) -> void:
	if not p.plain: for i in int(ww / 0.15): p.box("beam", Vector3(0.07, 0.085, 0.07), Vector3(cx - ww / 2 + (i + 0.5) * ww / int(ww / 0.15), y, z + 0.13))

## Oak and plaster by turns, as close as they will stand, from y0 up.
func studs(p: Pile, x0: float, x1: float, y0: float, h: float, z: float, apart := 0.255) -> void:
	var n := maxi(1, int(round((x1 - x0) / apart)))
	for i in n: p.box("beam", Vector3(0.125, h, 0.06), Vector3(x0 + (i + 0.5) * (x1 - x0) / n, y0 + h / 2, z + 0.02))
## A great curved brace laid across the studs, from the foot at (x0, y0) bending up to (x1, y1).
func brace(p: Pile, x0: float, y0: float, x1: float, y1: float, z: float) -> void:
	var a := PackedVector2Array(); var b := PackedVector2Array(); var n := 4 if p.plain else 9; var d := Vector2(x1 - x0, y1 - y0); var side := Vector2(-d.y, d.x).normalized() * signf(d.x)
	for i in n + 1: var t := float(i) / n; var c := Vector2(x0, y0) + d * t + side * sin(t * PI) * d.length() * 0.13; var e := (d.normalized() + side * cos(t * PI) * 0.41).normalized().orthogonal() * 0.085; a.append(c + e); b.append(c - e)
	b.reverse(); a.append_array(b); p.cut("beam1", a, 0.085, Transform3D(Basis.IDENTITY, Vector3(0, 0, z + 0.05)))

## A square bay hung on the wall from y0 to y0 + h, two tiers of lights, with a moulded foot and a bracket under the middle.
func box_bay(p: Pile, cx: float, y0: float, ww: float, h: float, z: float, d: float, n: int) -> void:
	var was := p.lies; p.box("hole", Vector3(ww - 0.06, h, d - 0.05), Vector3(cx, y0 + h / 2, z + d / 2 - 0.04))
	window(p, cx, y0, ww, h, z + d, n)
	for e in [-1.0, 1.0]: p.lies = was * Transform3D(Basis(Vector3.UP, e * PI / 2), Vector3(cx + e * ww / 2, 0, z + d / 2)); window(p, 0, y0, d - 0.04, h, -0.02, 1)
	p.lies = was
	for q in [[0.10, 0.07, 0.10], [0.03, 0.06, 0.03], [-0.07, 0.05, -0.05]]: if not p.plain or q[0] > 0.05: p.box("beam", Vector3(ww + q[0] * 2.0, q[1], d + q[2]), Vector3(cx, y0 - 0.05 - (0.10 - q[0]) * 0.75, z + (d + q[2]) / 2))
	cornice(p, cx, y0 + h + 0.13, ww + 0.10, z + d - 0.10); bracket(p, cx, y0 - 0.19, z, d * 0.8, 0.34, 0.12)

## A bay, canted at the sides, from y0 up through h: a plastered apron below, lights above. It stands `d` out of the wall on carved brackets.
func bay(p: Pile, cx: float, y0: float, ww: float, h: float, z: float, d: float, n: int, foot: bool) -> void:
	var side := d * 1.05; var front := ww - 2.0 * side; var apron := h * 0.36; var was := p.lies
	for q in [[Vector3(cx, 0, z + d), 0.0, front, n], [Vector3(cx - ww / 2 + side / 2, 0, z + d / 2), -atan2(d, side), Vector2(d, side).length(), 1], [Vector3(cx + ww / 2 - side / 2, 0, z + d / 2), atan2(d, side), Vector2(d, side).length(), 1]]:
		p.lies = was * Transform3D(Basis(Vector3.UP, q[1]), q[0]); var l: float = q[2]
		p.box("wall", Vector3(l, apron, 0.08), Vector3(0, y0 + apron / 2, -0.04))
		p.box("beam", Vector3(l + 0.05, 0.10, 0.12), Vector3(0, y0 + 0.05, 0.02))
		window(p, 0, y0 + apron, l - 0.03, h - apron - 0.12, 0.0, q[3])
		cornice(p, 0, y0 + h, l + 0.06, -0.02, 0.85)
		if q[3] > 1:
			if p.close: studs(p, -l / 2 + 0.03, l / 2 - 0.03, y0 + 0.08, apron - 0.10, -0.01, 0.235)
			else: for i in q[3] / 2 + 1: p.box("beam", Vector3(0.07, apron, 0.07), Vector3(-l / 2 + 0.04 + i * (l - 0.08) / (q[3] / 2), y0 + apron / 2, 0.01))
	p.lies = was
	var floor_ := PackedVector2Array([Vector2(-ww / 2, 0), Vector2(-front / 2, d), Vector2(front / 2, d), Vector2(ww / 2, 0)])
	for y in [y0 + 0.02, y0 + h - 0.02]: p.cut("beam0", floor_, 0.05, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(cx, y, z)))
	if foot: for e in [-1.0, 1.0]: bracket(p, cx + e * front * 0.42, y0, z, d * 0.95, 0.42, 0.10)

## A bracket cut in an S, its back to the wall, its top at y.
func bracket(p: Pile, x: float, y: float, z: float, out: float, drop: float, thick: float) -> void:
	var a := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, -0.16)])
	if p.plain: a.append(Vector2(0, -1))
	else: a.append_array([Vector2(0.92, -0.28), Vector2(0.72, -0.34), Vector2(0.52, -0.38), Vector2(0.42, -0.48), Vector2(0.40, -0.62), Vector2(0.30, -0.76), Vector2(0.14, -0.84), Vector2(0.10, -1.0), Vector2(0, -1.0)])
	for i in a.size(): a[i] *= Vector2(out, drop)
	p.cut("beam1", a, thick, Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(x, y, z)))   # drawn sideways: its x runs out from the wall

## An oval worked in the plaster within a border, a lozenge in the midst of it.
func worked(p: Pile, cx: float, cy: float, ww: float, h: float, z: float) -> void:
	for e in [-1.0, 1.0]: ridge(p, Vector3(0.05, h, 0.05), Vector3(cx + e * ww / 2, cy, z + 0.02)); ridge(p, Vector3(ww + 0.05, 0.05, 0.05), Vector3(cx, cy + e * h / 2, z + 0.02))
	for q in ([[0.42, 0.05, 0.05]] if p.plain else [[0.42, 0.055, 0.06], [0.33, 0.03, 0.04]]):
		var n := 10 if p.plain else 20; var ring := PackedVector2Array(); var in_ := PackedVector2Array()
		for i in n + 1: var t := i * TAU / n; var d: Vector2 = Vector2(cos(t) * ww, sin(t) * h) * q[0]; ring.append(d); in_.append(d - d.normalized() * q[1])
		for i in n: raised(p, PackedVector2Array([ring[i], ring[i + 1], in_[i + 1], in_[i]]), q[2], Transform3D(Basis.IDENTITY, Vector3(cx, cy, z + q[2] / 2)))
	if p.plain: return
	var u := minf(ww, h) * 0.17
	raised(p, PackedVector2Array([Vector2(-u, 0), Vector2(0, u * 1.5), Vector2(u, 0), Vector2(0, -u * 1.5)]), 0.05, Transform3D(Basis.IDENTITY, Vector3(cx, cy, z + 0.025)))
	for e in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:   # a leaf in each corner
		var at_ := Vector3(cx + e.x * ww * 0.42, cy + e.y * h * 0.43, z + 0.02); raised(p, PackedVector2Array([Vector2.ZERO, Vector2(-e.x * u * 0.9, 0), Vector2(-e.x * u * 0.35, -e.y * u * 0.35), Vector2(0, -e.y * u * 0.9)]), 0.04, Transform3D(Basis.IDENTITY, at_))

func raised(p: Pile, a: PackedVector2Array, thick: float, t: Transform3D) -> void:
	p.cut("moulded", a, thick, t); p.cut("lead", a, 0.012, Transform3D(t.basis, Vector3(t.origin.x + 0.016, t.origin.y - 0.024, t.origin.z - thick / 2 + 0.008)))
func ridge(p: Pile, size: Vector3, at_: Vector3) -> void: p.box("moulded", size, at_); p.box("lead", Vector3(size.x, size.y, 0.012), at_ + Vector3(0.016, -0.022, -size.z / 2 + 0.008 + 0.005))

## A door of planks under a four-centred head, with its strap hinges and its ring.
func door(p: Pile, cx: float, ww: float, h: float, z: float, make_ := 0) -> void:
	p.box("hole", Vector3(ww, h, 0.04), Vector3(cx, h / 2 + 0.06, z - 0.005)); p.box("stone", Vector3(ww + 0.35, 0.14, 0.34), Vector3(cx, 0.07, z + 0.14))
	for e in [-1.0, 1.0]: p.box("beam", Vector3(0.15, h + 0.22, 0.17), Vector3(cx + e * (ww / 2 + 0.05), h / 2 + 0.1, z + 0.05))
	cornice(p, cx, h + 0.36, ww + 0.34, z + 0.02)
	if make_ > 0 and not p.plain: other_door(p, cx, ww, h, z, make_); return
	var n := 2 if p.plain else 5
	for i in n: p.box("board", Vector3(ww / n - 0.014, h - 0.12, 0.05), Vector3(cx + (i - (n - 1) / 2.0) * ww / n, h / 2 + 0.08, z + 0.025))
	var r := ww / 2; for e in [-1.0, 1.0]: p.cut("beam0", PackedVector2Array([Vector2(-r * e, 0.05), Vector2(-r * e, -0.34), Vector2(-r * e * 0.93, -0.20), Vector2(-r * e * 0.74, -0.10), Vector2(0, 0), Vector2(0, 0.05)]), 0.08, Transform3D(Basis.IDENTITY, Vector3(cx, h + 0.06, z + 0.06)))
	if p.plain: return
	for y in [0.45, 1.45]:
		p.box("iron", Vector3(ww * 0.78, 0.05, 0.015), Vector3(cx - ww * 0.10, y, z + 0.056)); p.box("iron", Vector3(0.10, 0.10, 0.015), Vector3(cx + ww * 0.29, y, z + 0.056), Vector3(0, 0, PI / 4))
		for i in 5: p.box("iron", Vector3(0.026, 0.026, 0.03), Vector3(cx + (i - 2) * ww / 5, y + 0.22, z + 0.056), Vector3(0, 0, PI / 4))
	var ring := TorusMesh.new(); ring.inner_radius = 0.045; ring.outer_radius = 0.062; ring.rings = 12; ring.ring_segments = 4; p.put("iron", ring, Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(cx + ww * 0.36, 1.02, z + 0.065)))

## 1: in panels, with a grate to speak through; 2: a hatch, its upper half a little open on the dark; 3: planks laid aslant and studded, a small light over them.
func other_door(p: Pile, cx: float, ww: float, h: float, z: float, make_: int) -> void:
	var r := ww / 2
	match make_:
		1:
			for e in [-1.0, 0.0, 1.0]: p.box("beam", Vector3(0.09, h, 0.06), Vector3(cx + e * (r - 0.05), h / 2 + 0.06, z + 0.04))
			for y in [0.12, 0.62, 1.16, h]: p.box("beam", Vector3(ww, 0.10, 0.06), Vector3(cx, y, z + 0.042))
			for e in [-1.0, 1.0]:
				for y in [0.37, 0.89]: p.box("board", Vector3(r - 0.16, 0.34, 0.05), Vector3(cx + e * r * 0.48, y, z + 0.02)); p.box("beam", Vector3(0.15, 0.15, 0.05), Vector3(cx + e * r * 0.48, y, z + 0.045), Vector3(0, 0, PI / 4))
				for i in 3: p.box("iron", Vector3(0.022, h - 1.24, 0.022), Vector3(cx + e * (0.10 + i * (r - 0.18) / 2.6), (h + 1.18) / 2, z + 0.04))
			for y in [1.40, 1.62]: p.box("iron", Vector3(ww - 0.1, 0.022, 0.022), Vector3(cx, y, z + 0.045))
		2:
			var was := p.lies
			for half_ in 2:
				var tall := h * (0.54 if half_ == 0 else 0.44); p.lies = was * Transform3D(Basis(Vector3.UP, -0.55 * half_), Vector3(cx - r, 0.08 + half_ * h * 0.55, z + 0.03))
				for i in 4: p.box("board", Vector3(ww / 4 - 0.012, tall, 0.045), Vector3((i + 0.5) * ww / 4, tall / 2, 0))
				for y in [0.14, tall - 0.14]: p.box("beam", Vector3(ww, 0.10, 0.045), Vector3(r, y, 0.035))
				p.box("beam", Vector3(Vector2(ww, tall - 0.3).length() - 0.1, 0.08, 0.04), Vector3(r, tall / 2, 0.03), Vector3(0, 0, atan2(tall - 0.3, ww)))
			p.lies = was
		3:
			for i in 9:
				for e in [-1.0, 1.0]: p.box("board", Vector3(r * 1.30, 0.15, 0.04), Vector3(cx + e * r * 0.48, 0.24 + i * 0.165, z + 0.02), Vector3(0, 0, e * 0.72))
			p.box("beam", Vector3(0.08, h - 0.3, 0.06), Vector3(cx, (h - 0.3) / 2 + 0.06, z + 0.05)); p.box("beam", Vector3(ww, 0.09, 0.08), Vector3(cx, h - 0.24, z + 0.05)); p.box("glass", Vector3(ww, 0.24, 0.05), Vector3(cx, h - 0.07, z + 0.03))
			for e in [-1.0, 1.0]: p.box("beam", Vector3(0.10, h, 0.10), Vector3(cx + e * (r - 0.02), h / 2 + 0.06, z + 0.05)); for i in 6: p.box("iron", Vector3(0.05, 0.05, 0.04), Vector3(cx + e * r * 0.48, 0.34 + i * 0.24, z + 0.05), Vector3(0, 0, PI / 4))

## A shop put up for the night: a boarded front below, the board on which the wares lie by day, and the shutters barred over the window.
func shop_front(p: Pile, cx: float, ww: float, z: float) -> void:
	if p.close: studs(p, cx - ww / 2, cx + ww / 2, 0.20, 0.66, z)
	elif p.plain: p.box("board", Vector3(ww, 0.62, 0.05), Vector3(cx, 0.52, z + 0.01))
	else: for i in 3: p.box("board", Vector3(ww, 0.20, 0.035), Vector3(cx, 0.32 + i * 0.195, z + 0.02), Vector3(0.10, 0, 0))   # boards lapped one over another
	p.box("beam", Vector3(ww + 0.10, 0.07, 0.30), Vector3(cx, 0.90, z + 0.13))
	if not p.plain: for e in [-1.0, 0.0, 1.0]: bracket(p, cx + e * (ww / 2 - 0.12), 0.865, z, 0.24, 0.28, 0.07)
	p.box("hole", Vector3(ww, 1.16, 0.04), Vector3(cx, 1.50, z)); var n := maxi(2, int(round(ww / (0.6 if p.plain else 0.21))))
	for i in n: p.box("board", Vector3(ww / n - 0.012, 1.10 - 0.012 * (i % 3), 0.045), Vector3(cx + (i - (n - 1) / 2.0) * ww / n, 1.50, z + 0.02))
	for e in [-1.0, 1.0]: p.box("beam", Vector3(0.12, 1.24, 0.13), Vector3(cx + e * (ww / 2 + 0.02), 1.53, z + 0.04))
	p.box("beam", Vector3(ww + 0.2, 0.10, 0.14), Vector3(cx, 2.12, z + 0.045))
	p.box("glass", Vector3(ww, 0.24, 0.03), Vector3(cx, 2.28, z + 0.005)); p.box("beam", Vector3(ww + 0.2, 0.07, 0.12), Vector3(cx, 2.42, z + 0.04))
	for i in int(ww / 0.16) + 1: p.box("beam", Vector3(0.045, 0.24, 0.06), Vector3(cx - ww / 2 + i * ww / int(ww / 0.16), 2.28, z + 0.03))
	for e in [-1.0, 1.0]: p.cut("beam0", PackedVector2Array([Vector2(-e * ww / 2, 0), Vector2(-e * ww / 2, -0.26), Vector2(-e * ww * 0.47, -0.14), Vector2(-e * ww * 0.36, -0.06), Vector2(-e * ww * 0.18, 0)]), 0.07, Transform3D(Basis.IDENTITY, Vector3(cx, 2.07, z + 0.07)))
	if p.plain: return
	p.box("iron", Vector3(ww * 0.98, 0.055, 0.02), Vector3(cx, 1.50, z + 0.06)); p.box("iron", Vector3(0.09, 0.14, 0.05), Vector3(cx, 1.47, z + 0.075))
	for e in [-1.0, 1.0]: for y in [1.10, 1.90]: p.box("iron", Vector3(ww * 0.34, 0.04, 0.014), Vector3(cx + e * ww * 0.31, y, z + 0.05))

## What hangs out over the street: for those who cannot read, the sign is the house's name.
func hang_sign(p: Pile, what: String, x: float, y: float, z: float) -> void:
	p.box("iron", Vector3(0.035, 0.035, 1.25), Vector3(x, y, z + 0.62)); p.box("iron", Vector3(0.025, 0.025, 0.80), Vector3(x, y + 0.22, z + 0.36), Vector3(0.60, 0, 0))
	for q in [0.52, 1.06]: p.box("iron", Vector3(0.014, 0.12, 0.014), Vector3(x, y - 0.07, z + q))
	var c := Vector3(x, y - 0.46, z + 0.79); p.box("beam", Vector3(0.05, 0.66, 0.70), c)
	for e in [-1.0, 1.0]: p.box("beam", Vector3(0.075, 0.70, 0.045), c + Vector3(0, 0, e * 0.35)); p.box("beam", Vector3(0.075, 0.045, 0.74), c + Vector3(0, e * 0.33, 0))
	var all := []
	match what:
		"sun":
			var a := PackedVector2Array(); for i in 24: a.append(Vector2.from_angle(i * TAU / 24) * (0.25 if i % 2 else 0.155)); all.append(a)
		"moon":
			var a := PackedVector2Array(); for i in 13: a.append(Vector2.from_angle(lerpf(0.75, TAU - 0.75, i / 12.0)) * 0.24)
			for i in 9: a.append(Vector2(0.115, 0) + Vector2.from_angle(lerpf(TAU - 1.22, 1.22, i / 8.0)) * 0.172)
			all.append(a)
		"crown": all.append(PackedVector2Array([Vector2(-0.22, -0.17), Vector2(0.22, -0.17), Vector2(0.27, 0.16), Vector2(0.12, 0.0), Vector2(0.0, 0.22), Vector2(-0.12, 0.0), Vector2(-0.27, 0.16)]))
		"key":
			all.append(PackedVector2Array([Vector2(-0.03, -0.25), Vector2(0.03, -0.25), Vector2(0.03, 0.08), Vector2(-0.03, 0.08)])); all.append(PackedVector2Array([Vector2(0.03, -0.25), Vector2(0.16, -0.25), Vector2(0.16, -0.09), Vector2(0.11, -0.09), Vector2(0.11, -0.17), Vector2(0.03, -0.17)]))
			for i in 10: var u := Vector2.from_angle(i * TAU / 10); var v := Vector2.from_angle((i + 1) * TAU / 10); all.append(PackedVector2Array([Vector2(0, 0.16) + u * 0.11, Vector2(0, 0.16) + v * 0.11, Vector2(0, 0.16) + v * 0.055, Vector2(0, 0.16) + u * 0.055]))
	for a in all: p.cut("wall", a, 0.085, Transform3D(Basis(Vector3.UP, PI / 2), c))

## A gable from x0 to x1 standing on y: its boards cut in scallops, a post at the point of it, studs, and the garret's window.
func gable(p: Pile, x0: float, x1: float, y: float, z: float, deep: float, studs_: bool, pitch := 0.84) -> void:
	var w := x1 - x0; var cx := (x0 + x1) / 2; var rise := w * pitch; var slope := atan2(rise, w / 2); var long := Vector2(rise, w / 2).length() + 0.32
	var tri := PrismMesh.new(); tri.size = Vector3(w, rise, deep); p.put("wall", tri, Transform3D(Basis.IDENTITY, Vector3(cx, y + rise / 2, z - deep / 2)))
	for e in [-1.0, 1.0]:
		p.box("tile", Vector3(long, 0.13, deep + 0.7), Vector3(cx + e * (w / 4 + 0.08), y + rise / 2 - 0.03, z - deep / 2 + 0.1), Vector3(0, 0, -e * slope))
		var edge := PackedVector2Array([Vector2(-long / 2, 0.10), Vector2(-long / 2, -0.10)]); var n := 2 if p.plain else int(long / 0.30)
		if not p.plain: for i in n: for q in [[0.12, -0.16], [0.5, -0.20], [0.88, -0.16], [1.0, -0.10]]: edge.append(Vector2(-long / 2 + (i + q[0]) * long / n, q[1]))
		else: edge.append(Vector2(long / 2, -0.17))
		edge.append(Vector2(long / 2, 0.10))
		p.cut("beam0", edge, 0.07, Transform3D(Basis(Vector3.BACK, -e * slope), Vector3(cx + e * (w / 4 + 0.05), y + rise / 2 - 0.06, z + 0.44)))
	p.box("tile", Vector3(0.20, 0.10, deep + 0.7), Vector3(cx, y + rise + 0.06, z - deep / 2 + 0.1)); p.box("beam", Vector3(0.11, 0.95, 0.11), Vector3(cx, y + rise + 0.02, z + 0.46))
	if not p.plain: p.box("beam", Vector3(0.17, 0.17, 0.17), Vector3(cx, y + rise + 0.52, z + 0.46), Vector3(0, PI / 4, 0)); p.box("beam", Vector3(0.10, 0.10, 0.10), Vector3(cx, y + rise - 0.50, z + 0.46), Vector3(PI / 4, 0, PI / 4))
	# lights across the whole of it, the outer ones cut to the slope, and close studs above
	var y1 := 0.30; var h := minf(rise * 0.32, 0.95); var b := (1.0 - (y1 + h) / rise) * w / 2 - 0.13; var a := (1.0 - y1 / rise) * w / 2 - 0.13
	window(p, cx, y + y1, b * 2.0, h, z + 0.01, maxi(1, int(b * 2.0 / 0.34)), w > 3.0); p.box("beam", Vector3(w - 0.1, 0.16, 0.10), Vector3(cx, y + 0.08, z + 0.02)); p.box("beam", Vector3(a * 2.0 + 0.16, 0.07, 0.16), Vector3(cx, y + y1 - 0.01, z + 0.05))
	for e in [-1.0, 1.0]: p.cut("glass", PackedVector2Array([Vector2(e * b, 0), Vector2(e * a, 0), Vector2(e * b, h)]), 0.03, Transform3D(Basis.IDENTITY, Vector3(cx, y + y1, z + 0.01)))
	var top := y1 + h + 0.10; p.box("beam", Vector3((1.0 - top / rise) * w, 0.12, 0.10), Vector3(cx, y + top, z + 0.02))
	if studs_:
		var n := int((1.0 - top / rise) * w / 0.25) | 1
		for i in n: var x := (i - (n - 1) / 2.0) * 0.25; var t := (1.0 - absf(x) / (w / 2)) * rise - top - 0.08; if t > 0.1: p.box("beam", Vector3(0.115, t, 0.06), Vector3(cx + x, y + top + t / 2, z + 0.02))

## One house: its front on z = 0 facing +z. Each floor leans out over the one below. `plain`: to be seen from afar.
func house(kind: int, plain := false) -> Array: return lay_house(kind, plain).done(mats)
func lay_house(kind: int, plain := false, later := false) -> Pile:
	var o: Dictionary = HOUSES[kind]; var w: float = o.w; var floors: int = o.f; var p := Pile.new(mats); p.plain = plain; p.later = later; var y := 0.0; var out := 0.0; var deep := 5.0; var flip := -1.0 if kind % 2 else 1.0; p.close = not o.up in ["worked", "plain"]; var tall_: float = o.get("h", 2.2)
	for f in floors:
		var h: float = 2.6 if f == 0 else tall_; var z := out; var gal: bool = f == floors - 1 and o.get("top", "") == "gallery"
		p.box("wall", Vector3(w, h, deep), Vector3(0, y + h / 2, z - deep / 2))
		for e in [-1.0, 1.0]: p.box("beam", Vector3(0.20, h, 0.14), Vector3(e * (w / 2 - 0.10), y + h / 2, z + 0.03))
		if f == 0:
			p.box("stone", Vector3(w + 0.04, 0.20, 0.10), Vector3(0, 0.10, z + 0.03)); var dw := 0.92 if w > 2.6 else 0.80; var dx := flip * (w / 2 - 0.36 - dw / 2) if w > 1.95 else 0.0
			door(p, dx, dw, 1.92, z, kind % 4); var a := -flip * (w / 2 - 0.26); var b := dx - flip * (dw / 2 + 0.22); var cx := (a + b) / 2; var ww := absf(a - b)
			if w <= 1.95: pass   # a house no wider than its door
			elif ww < 0.55: face_wall(p, o.up if o.up != "worked" else "studs", minf(a, b), maxf(a, b), 0.25, 2.1, z)
			elif o.shop: shop_front(p, cx, ww - 0.10, z)
			else:   # a dwelling: a boarded foot, a long window with its sill, short studs under it
				window(p, cx, 1.05, ww - 0.10, 1.05, z, maxi(1, int(ww / 0.38))); p.box("beam", Vector3(ww + 0.1, 0.12, 0.09), Vector3(cx, 0.28, z + 0.02))
				face_wall(p, o.up if not o.up in ["worked", "plain"] else "studs", cx - ww / 2 + 0.05, cx + ww / 2 - 0.05, 0.33, 0.68, z)
		elif gal: p.box("beam", Vector3(w, 0.13, 0.12), Vector3(0, y + 0.065, z + 0.03)); gallery(p, w, y, h, z)
		else:
			p.box("beam", Vector3(w, 0.13, 0.12), Vector3(0, y + 0.065, z + 0.03)); var free := [[-w / 2 + 0.22, w / 2 - 0.22]]   # where there is still wall to face
			match o.lights:
				"band":   # one long window from side to side, as at the Staple Inn
					window(p, 0, y + 0.92, w - 0.46, h - 1.24, z, int((w - 0.4) / 0.42)); free = [[-w / 2 + 0.22, w / 2 - 0.22]]
				"slit":
					var sw := clampf(w * 0.30, 0.46, 0.74); slit(p, 0, y + 0.52, sw, h - 0.88, z, f == 2); free = [[-w / 2 + 0.22, -sw / 2 - 0.06], [sw / 2 + 0.06, w / 2 - 0.22]]
				"box":   # a square bay on the one hand, and a window in the wall close beside it
					var bw := maxf(w * 0.50, 1.15); var bx := -flip * (w / 2 - bw / 2 - 0.30); var x1 := bx + flip * bw / 2; var x2 := flip * (w / 2 - 0.22); box_bay(p, bx, y + 0.94, bw, h - 1.22, z, 0.34, 2 if w < 3.3 else 3)
					window(p, (x1 + x2) / 2, y + 0.94, absf(x2 - x1) - 0.14, h - 1.22, z, 1 if absf(x2 - x1) < 0.7 else 2)
				"bay":
					var bw := w * (0.46 if o.up == "braced" else 0.52); bw = clampf(bw, 1.28, w - 0.5); bay(p, 0, y + 0.02, bw, h - 0.24, z, 0.36, maxi(2, int((bw - 0.76) / 0.30)), f == 1); free = [[-w / 2 + 0.22, -bw / 2 - 0.04], [bw / 2 + 0.04, w / 2 - 0.22]]
				"bays":
					var bw := w * 0.36; free = [[-0.62, 0.62]]
					for e in [-1.0, 1.0]: bay(p, e * (w / 2 - bw / 2 - 0.16), y + 0.02, bw, h - 0.24, z, 0.30, 3, f == 1)
			for q in free:
				var ww: float = q[1] - q[0]; var cx: float = (q[0] + q[1]) / 2; var low: bool = o.lights in ["band", "box"]; var top := 0.86 if low else h - 0.26
				if ww < 0.12: continue
				if o.up == "worked": worked(p, cx, y + 0.13 + (top - 0.13) / 2, ww - 0.14, top - 0.34, z)
				elif p.close:   # close studding: as much oak as plaster, for show
					face_wall(p, o.up, q[0], q[1], y + 0.12, top - 0.10, z)
					if o.up == "braced":   # and great braces over it, from the posts' feet inward
						if low: for e in [-1.0, 1.0]: brace(p, e * (w / 2 - 0.16), y + 0.16, e * (w / 2 - 0.16 - w * 0.27), y + top - 0.02, z)
						else: var e := signf(cx); p.box("beam", Vector3(ww, 0.11, 0.09), Vector3(cx, y + h * 0.60, z + 0.03)); brace(p, e * (w / 2 - 0.16), y + 0.16, e * (w / 2 - 0.16 - ww * 0.92), y + h * 0.58, z)
				elif low: for i in 3: p.box("beam", Vector3(0.12, top - 0.10, 0.07), Vector3(q[0] + (i + 1) * ww / 4, y + 0.12 + (top - 0.10) / 2, z + 0.012))
				elif ww > 0.9:   # plain plaster, a small light in it
					window(p, cx, y + 0.98, minf(ww - 0.2, 0.62), 0.86, z, 2, false)
		if f < floors - 1:                 # what carries the next floor out: joists, brackets at the posts, and the moulding along the front
			var over := minf(0.40, 1.35 / (floors - 1)); var n := 4 if plain else maxi(4, int(w / 0.30))
			for i in n: p.box("beam", Vector3(0.12, 0.15, over + 0.12), Vector3(-w / 2 + 0.16 + i * (w - 0.32) / (n - 1), y + h - 0.02, z + over / 2))
			for e in [-1.0, 1.0]: bracket(p, e * (w / 2 - 0.10), y + h - 0.08, z + 0.08, over - 0.06, 0.62, 0.15)
			out += over; cornice(p, 0, y + h + 0.20, w + 0.02, out - 0.03)
			if o.up == "braced": teeth(p, 0, y + h + 0.03, w, out - 0.05)
		else: cornice(p, 0, y + h + 0.06, w + 0.04, z, 1.15); teeth(p, 0, y + h - 0.16, w, z)
		y += h
	if o.get("pent", false): p.box("tile", Vector3(w + 0.2, 0.07, 0.62), Vector3(0, y + 0.12, out + 0.24), Vector3(0.52, 0, 0)); out -= 0.0; y += 0.12
	if o.get("twin", false): gable(p, -w / 2, 0.0, y, out, deep, p.close); gable(p, 0.0, w / 2, y, out, deep, p.close)
	elif o.get("roof", "") == "steps": steps(p, w, y, out, deep)
	else: gable(p, -w / 2, w / 2, y, out, deep, p.close, o.get("pitch", 0.84))
	if o.get("hoist", false):
		p.box("beam", Vector3(0.13, 0.15, 1.3), Vector3(0, y + w * 0.62, out + 0.55)); p.box("iron", Vector3(0.10, 0.16, 0.05), Vector3(0, y + w * 0.62 - 0.15, out + 1.08)); p.box("iron", Vector3(0.018, 1.5, 0.018), Vector3(0, y + w * 0.62 - 0.95, out + 1.08)); p.box("iron", Vector3(0.10, 0.03, 0.03), Vector3(0.03, y + w * 0.62 - 1.70, out + 1.08))
	if o.get("stack", false):   # two flues set cornerwise upon one stack
		var r := y + w * 0.62 * maxf(1.0, o.get("pitch", 0.84) * 0.8); p.box("brick", Vector3(1.1, 2.6, 0.62), Vector3(w * 0.24, r - 0.7, out - 2.6)); p.box("brick", Vector3(1.24, 0.12, 0.76), Vector3(w * 0.24, r + 0.62, out - 2.6))
		for e in [-0.28, 0.28]: p.box("brick", Vector3(0.36, 1.2, 0.36), Vector3(w * 0.24 + e, r + 1.2, out - 2.6), Vector3(0, PI / 4, 0)); p.box("brick", Vector3(0.48, 0.12, 0.48), Vector3(w * 0.24 + e, r + 1.76, out - 2.6), Vector3(0, PI / 4, 0))
	if o.has("sign"): hang_sign(p, o.sign, -flip * w * 0.12, 3.35, 0.40)
	return p

func build_town() -> void:
	var made := []
	while not ahead(1000.0): pass
	for k in HOUSES.size(): made.append([Pile.dressed(ready_houses[k * 2], mats), Pile.dressed(ready_houses[k * 2 + 1], mats)])
	for side in [-1.0, 1.0]:
		var at_ := -84.0; var last := -1   # it runs on behind you as well, till the night has it
		while at_ < LONG + 1.5:
			var some := range(HOUSES.size()) if at_ > 6.0 else [2, 6, 15]   # only low ones behind you: the rest would stand before the moon
			var k: int = some[rng.randi() % some.size()]
			if k == last: k = some[(some.find(k) + 1) % some.size()]
			last = k
			var b := big(at_); var w: float = HOUSES[k].w * b
			var g := stand(made[k][0], self); var g2 := stand(made[k][1], self); var tall := b * (rng.randf_range(0.95, 1.30) if at_ > -9.0 else 0.92)
			# each bows over the street, and is wrung a little to one side as well
			var bow := rng.randf_range(0.07, 0.17) * (0.6 if HOUSES[k].f > 3 else 1.0) * smoothstep(LONG + 2.0, LONG - 12.0, at_); var wring := rng.randf_range(-0.10, 0.10)
			var crooked := Basis(Vector3(b, 0, 0), Vector3(wring * tall, tall, bow * tall), Vector3(0, 0, b))
			g.transform = frame(at_ + w / 2) * Transform3D(Basis(Vector3.UP, -side * PI / 2) * crooked, Vector3(side * (wide(at_ + w / 2) + rng.randf_range(0.0, 0.3)), 0, 0))
			g2.transform = g.transform; houses.append([g, at_ + w / 2, g2]); for q in [g, g2]: (q.get_child(-1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # the road lies in the moon from end to end, and only he, and what stands in your way, throw a shadow on it
			at_ += w * 0.95
	# your own shop shuts off the end of the lane, its door open and the candles lit
	var e := frame(LONG + 2.0); var p := Pile.new(mats); var lit_ := Pile.new(mats)
	own_house(p, lit_); stand(p.done(mats), self).transform = e; stand(lit_.done(mats), self).transform = e
	var l := OmniLight3D.new(); l.omni_range = 9.0; l.omni_attenuation = 1.1; l.light_energy = 1.0; l.light_cull_mask = 1; add_child(l); l.position = e * Vector3(0, 1.6, 1.0)
	# the church behind it, which is what he is measured by
	var c := Pile.new(mats)
	c.box("stone", Vector3(6, 15, 6), Vector3(0, 7.5, 0)); c.box("stone", Vector3(6.6, 0.6, 6.6), Vector3(0, 15, 0))
	for q in [-1.2, 1.2]: c.box("hole", Vector3(0.9, 2.8, 0.1), Vector3(q, 12, 3.02))
	var sp := CylinderMesh.new(); sp.top_radius = 0.05; sp.bottom_radius = 3.6; sp.height = 14; sp.radial_segments = 8; sp.rings = 1
	c.put("roof0", sp, Transform3D(Basis.IDENTITY, Vector3(0, 22.3, 0)))
	stand(c.done(mats), self).transform = e * Transform3D(Basis.IDENTITY, Vector3(-6, 0, -14))

## The printing-house, its door open and a light in every window: a stone step, a carved doorcase, two long windows on the street, a great
## canted bay above between bands of lights, and a gable with its own little jetty. Here the eye rests, so nothing on it is spared.
func own_house(p: Pile, lit_: Pile) -> void:
	p.close = true; var w := 5.6; var up_ := 2.75
	for e in [-1.0, 1.0]: p.box("wall", Vector3(w / 2 - 0.62, up_, 4), Vector3(e * (w / 4 + 0.31), up_ / 2, -2)); p.box("wall", Vector3(2.4, 9.0, 3.4), Vector3(e * (w / 2 + 1.2), 4.5, -2.6))
	p.box("wall", Vector3(1.3, 0.35, 4), Vector3(0, up_ - 0.13, -2)); lit_.box("doorlight", Vector3(1.3, 2.5, 0.1), Vector3(0, 1.25, -1.6)); lit_.box("doorlight", Vector3(1.24, 0.03, 1.8), Vector3(0, 0.155, -0.7))
	p.box("stone", Vector3(1.9, 0.14, 0.7), Vector3(0, 0.07, 0.35)); p.box("stone", Vector3(2.3, 0.07, 1.0), Vector3(0, 0.035, 0.5))
	# the doorcase: posts with their plinths and caps, a carved head, and a hood on two brackets
	for e in [-1.0, 1.0]:
		p.box("beam", Vector3(0.20, 2.36, 0.24), Vector3(e * 0.72, 1.28, 0.06)); p.box("beam", Vector3(0.28, 0.22, 0.32), Vector3(e * 0.72, 0.25, 0.07)); p.box("beam", Vector3(0.28, 0.10, 0.32), Vector3(e * 0.72, 2.10, 0.07))
		for y in [0.75, 1.15, 1.55]: p.box("beam", Vector3(0.11, 0.11, 0.06), Vector3(e * 0.72, y, 0.18), Vector3(0, 0, PI / 4))
		bracket(p, e * 0.72, 2.62, 0.16, 0.52, 0.52, 0.16)
		p.cut("beam0", PackedVector2Array([Vector2(-e * 0.64, 0.06), Vector2(-e * 0.64, -0.42), Vector2(-e * 0.60, -0.24), Vector2(-e * 0.46, -0.10), Vector2(0, 0.0), Vector2(0, 0.06)]), 0.12, Transform3D(Basis.IDENTITY, Vector3(0, 2.38, 0.06)))
	p.box("beam", Vector3(1.66, 0.18, 0.26), Vector3(0, 2.50, 0.07)); p.box("tile", Vector3(2.0, 0.07, 0.72), Vector3(0, 2.72, 0.40), Vector3(0.34, 0, 0)); cornice(p, 0, 2.66, 1.7, 0.12)
	# on either hand a long window, lit, over close studs; within it sheets hang to dry
	for e in [-1.0, 1.0]:
		var cx: float = e * (w / 4 + 0.41); var ww := w / 2 - 1.06; lit_.box("doorlight", Vector3(ww - 0.05, 1.12, 0.02), Vector3(cx, 1.56, 0.012)); panes(p, cx, 1.0, ww, 1.12, 0.0, 4)
		for i in 3: p.box("hole", Vector3(0.24, 0.33, 0.006), Vector3(cx - ww * 0.30 + i * ww * 0.30, 1.86 - 0.03 * i, 0.026), Vector3(0, 0, 0.03 * (i - 1)))
		studs(p, cx - ww / 2, cx + ww / 2, 0.24, 0.70, 0.0); p.box("stone", Vector3(w / 2 - 0.85, 0.24, 0.14), Vector3(e * (w / 4 + 0.42), 0.12, 0.03)); p.box("beam", Vector3(w / 2 - 0.85, 0.10, 0.12), Vector3(e * (w / 4 + 0.42), 2.30, 0.03))
		p.box("beam", Vector3(0.22, up_, 0.20), Vector3(e * (w / 2 - 0.11), up_ / 2, 0.05)); bracket(p, e * (w / 2 - 0.11), up_ - 0.02, 0.12, 0.40, 0.75, 0.20)
	# the first floor leans out upon its joists
	var y := up_; var z := 0.45; p.box("wall", Vector3(w, 2.4, 4), Vector3(0, y + 1.2, z - 2)); for i in 17: p.box("beam", Vector3(0.13, 0.17, 0.62), Vector3(-w / 2 + 0.16 + i * (w - 0.32) / 16, y - 0.04, z - 0.22))
	cornice(p, 0, y + 0.20, w, z); teeth(p, 0, y + 0.05, w, z - 0.04); p.box("beam", Vector3(w, 0.15, 0.14), Vector3(0, y + 0.28, z + 0.03))
	bay(p, 0, y + 0.24, 1.9, 2.06, z, 0.46, 3, true); lit_.box("doorlight", Vector3(0.90, 1.16, 0.02), Vector3(0, y + 1.58, z + 0.49))
	for e in [-1.0, 1.0]:
		var cx: float = e * (w / 4 + 0.40); lit_.box("doorlight", Vector3(1.22, 0.90, 0.02), Vector3(cx, y + 1.58, z + 0.012)); panes(p, cx, y + 1.12, 1.26, 0.92, z, 3); face_wall(p, "lozenge", e * 1.02 if e > 0.0 else -w / 2 + 0.24, w / 2 - 0.24 if e > 0.0 else -1.02, y + 0.38, 0.66, z)
		p.box("beam", Vector3(0.20, 2.4, 0.16), Vector3(e * (w / 2 - 0.10), y + 1.2, z + 0.04)); brace(p, e * (w / 2 - 0.16), y + 1.14, e * (w / 2 - 0.44), y + 2.2, z); bracket(p, e * (w / 2 - 0.10), y + 2.36, z + 0.10, 0.34, 0.6, 0.16)
	# and the garret over it
	y += 2.4; z += 0.36; for i in 17: p.box("beam", Vector3(0.12, 0.15, 0.50), Vector3(-w / 2 + 0.16 + i * (w - 0.32) / 16, y - 0.04, z - 0.18))
	cornice(p, 0, y + 0.18, w, z, 1.1); teeth(p, 0, y + 0.02, w, z - 0.04); gable(p, -w / 2, w / 2, y + 0.2, z, 4.0, true, 1.05); lit_.box("doorlight", Vector3(0.9, 0.8, 0.02), Vector3(0, y + 0.95, z + 0.03))
	for e in [-1.0, 1.0]: p.box("brick", Vector3(0.7, 3.4, 0.7), Vector3(e * 1.9, y + 3.6, z - 2.6)); p.box("brick", Vector3(0.84, 0.14, 0.84), Vector3(e * 1.9, y + 5.2, z - 2.6))
## The bars and leads of a window with a light behind it, and no glass to hide the light.
func panes(p: Pile, cx: float, y0: float, ww: float, h: float, z: float, n: int) -> void:
	for e in [-1.0, 1.0]: p.box("beam", Vector3(0.11, h + 0.04, 0.14), Vector3(cx + e * ww / 2, y0 + h / 2, z + 0.05))
	p.box("beam", Vector3(ww + 0.14, 0.10, 0.16), Vector3(cx, y0 + h, z + 0.05)); p.box("beam", Vector3(ww + 0.26, 0.09, 0.26), Vector3(cx, y0 - 0.02, z + 0.09)); p.box("beam", Vector3(ww, 0.06, 0.10), Vector3(cx, y0 + h * 0.62, z + 0.045))
	for i in range(1, n): p.box("beam", Vector3(0.07, h, 0.11), Vector3(cx - ww / 2 + i * ww / n, y0 + h / 2, z + 0.045))
	for i in n * 4: if i % 4: p.box("lead", Vector3(0.012, h, 0.012), Vector3(cx - ww / 2 + i * ww / (n * 4), y0 + h / 2, z + 0.03))
	for i in range(1, int(h / 0.15)): p.box("lead", Vector3(ww, 0.012, 0.012), Vector3(cx, y0 + i * h / int(h / 0.15), z + 0.03))

## Your sheet is on every wall, and it grows.
func hang_sheets(m: ShaderMaterial) -> void:
	for q in [m, walls_late]: q.set_shader_parameter("glow", 0.30)
	var at_ := 5.0; var side := 1.0
	while at_ < LONG - 3.0:
		var late := smoothstep(HALF + 8.0, LONG - 8.0, at_); var h := lerpf(lerpf(0.8, 1.3, at_ / LONG), 3.1, late)   # past the middle it grows, and hangs closer and closer
		var q := QuadMesh.new(); q.size = Vector2(h * 34.0 / 45.0, h)
		var n := Wood.add(self, q, m if late < 0.25 else walls_late, Vector3.ZERO, false); sheets.append(h)
		n.transform = frame(at_) * Transform3D(Basis(Vector3.UP, -side * PI / 2 + side * 0.10) * Basis(Vector3.RIGHT, 0.20 - 0.08 * late) * Basis(Vector3.BACK, rng.randf_range(-0.07, 0.07)), Vector3(side * (wide(at_) - 0.42 - 0.36 * late), maxf(1.55, h * 0.5 + 0.12), 0))
		side = -side; at_ += rng.randf_range(4.0, 6.5) * lerpf(1.0, 0.42, late)
var sheets := []           # how tall each is
func write_on_walls(art: Texture2D, later: Texture2D) -> void:
	for q in [[walls, art], [walls_late, later if later else art]]: if q[1]: q[0].set_shader_parameter("art", q[1]); q[0].set_shader_parameter("shift", Vector2.ZERO)

# ---------- what stands in your way ----------

func put_things() -> void:
	var at_ := 26.0; var side := 1.0 if rng.randf() < 0.5 else -1.0; var n := 0
	while at_ < LONG - 14.0:
		var g := Node3D.new(); add_child(g)
		var t := {s = at_, x = side * wide(at_) * rng.randf_range(0.18, 0.46), half = 1.05, node = g}
		if n % 2 == 0:
			for k in 2: Shop.cask(g, (k - 0.5) * 84.0, 0, k * 14.0, 38, 92)
			Shop.cask(g, 0, 92, 7, 34, 84); t.half = 0.95
		else:   # a hand-cart left where it stood
			var p := Pile.new(mats)
			p.box("beam", Vector3(1.5, 0.08, 1.9), Vector3(0, 0.72, 0)); p.box("beam", Vector3(0.07, 0.4, 1.9), Vector3(-0.74, 0.95, 0)); p.box("beam", Vector3(0.07, 0.4, 1.9), Vector3(0.74, 0.95, 0))
			p.box("beam", Vector3(1.5, 0.4, 0.07), Vector3(0, 0.95, 0.94)); p.box("beam", Vector3(0.09, 0.09, 1.6), Vector3(-0.55, 0.5, -1.5), Vector3(-0.35, 0, 0)); p.box("beam", Vector3(0.09, 0.09, 1.6), Vector3(0.55, 0.5, -1.5), Vector3(-0.35, 0, 0))
			for e in [-0.84, 0.84]:
				for k in 6: p.box("beam", Vector3(0.05, 1.2, 0.08), Vector3(e, 0.62, 0.1), Vector3(k * PI / 6, 0, 0))
				var w := TorusMesh.new(); w.inner_radius = 0.54; w.outer_radius = 0.64; w.rings = 28; w.ring_segments = 6
				p.put("beam1", w, Transform3D(Basis(Vector3.BACK, PI / 2), Vector3(e, 0.62, 0.1)))
			stand(p.done(mats), g)
		g.transform = frame(t.s) * Transform3D(Basis(Vector3.UP, t.x * 0.4), Vector3(t.x, 0, 0)); things.append(t)
		n += 1; at_ += rng.randf_range(12.0, 17.0); side = -side if rng.randf() < 0.72 else side

# ---------- the lanterns ----------

## Taken down by the designer (hang_lanterns is not called). Every householder was bound to hang one out on a winter's night. They are the only warm light, and each goes out as he comes to it.
var lanterns := []         # {s, at, light, node, burns, out}
func hang_lanterns() -> void:
	var side := -1.0
	for k in 9:
		var at_ := 30.0 + k * 33.0 + rng.randf_range(-2.0, 2.0); side = -side; if at_ > LONG - 8.0: break
		var p := Pile.new(mats); p.box("iron", Vector3(1.10, 0.05, 0.05), Vector3(0.55, 0.34, 0)); p.box("iron", Vector3(0.03, 0.14, 0.03), Vector3(0.02, 0.26, 0)); p.box("iron", Vector3(0.62, 0.04, 0.04), Vector3(0.80, 0.12, 0), Vector3(0, 0, -0.7))
		for q in [0.19, -0.19]: p.box("iron", Vector3(0.27, 0.035, 0.27), Vector3(0, q, 0))
		for x_ in [-0.115, 0.115]: for z_ in [-0.115, 0.115]: p.box("iron", Vector3(0.022, 0.36, 0.022), Vector3(x_, 0, z_))
		var box_ := Pile.new(mats); box_.box("horn_", Vector3(0.20, 0.33, 0.20), Vector3.ZERO)
		var t := frame(at_) * Transform3D(Basis(Vector3.UP, 0.0 if side > 0.0 else PI), Vector3(side * (wide(at_) - 0.95), 2.35, 0))
		stand(p.done(mats), self).transform = t; var horn := stand(box_.done(mats), self); horn.transform = t
		for q in horn.get_children(): if q.layers == 1: q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var l := OmniLight3D.new(); l.omni_range = 9.5; l.omni_attenuation = 1.25; l.light_energy = 0.0; l.light_cull_mask = 1; l.shadow_enabled = false; add_child(l); l.position = t.origin
		lanterns.append({s = at_, at = t.origin, light = l, node = horn, burns = 1.0, out = false})

func tend_lanterns(dt: float) -> void:
	var near := []
	for l in lanterns:
		if not l.out and devil_s > l.s - 5.0: l.out = true; if l.s > 0.0 and state == "run": snd.play("puff", 0.6, -8)
		if l.out: l.burns = maxf(l.burns - dt * 2.2, 0.0); l.node.visible = l.burns > 0.05
		var now: float = l.burns * (0.90 + 0.06 * sin(clock * 9.0 + l.s) + 0.04 * sin(clock * 23.0 + l.s * 2.0)); l.light.light_energy = now * 0.85; l.light.visible = now > 0.01 and absf(l.s - s) < 60.0; near.append([absf(l.s - s), l.at, now])
	near.append([absf(LONG - s), frame(LONG + 2.0) * Vector3(0, 1.6, 0.3), 0.8])   # your own door
	near = near.filter(func(q): return q[2] > 0.01); near.sort_custom(func(a, b): return a[0] < b[0])
	near.insert(0, [0.0, own_light.position, 0.62])   # your own is always the first
	for k in 3:
		var v := Vector4.ZERO
		if k < near.size(): v = Vector4(near[k][1].x, near[k][1].y, near[k][1].z, near[k][2] * (1.0 - smoothstep(40.0, 58.0, near[k][0])))
		Inks.give(["way_a", "way_b", "way_c"][k], v)

## A little light goes with you, and nothing is seen to give it. Beyond it there is not much to be made out: what stands in the way comes up out of the gloom.
var own_light: OmniLight3D
func take_light() -> void:
	var l := OmniLight3D.new(); l.omni_range = 12.0; l.omni_attenuation = 1.15; l.light_cull_mask = 1; l.shadow_enabled = true; l.shadow_bias = 0.06; l.shadow_normal_bias = 1.5; add_child(l); own_light = l
	l.shadow_caster_mask = NEAR   # it moves with you, and its shadows are made anew for every picture: only of him and of what stands in the way, never of whole houses
	for t in things: near_things(t.node)
const NEAR := 32
static func near_things(n: Node) -> void: for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): if m.layers & 1: m.layers |= NEAR
func carry_light(from: Vector3, b: Basis, bob: float, going: float) -> void:
	own_light.position = from + b * Vector3(0.36 + sin(bob) * 0.05 * going, -0.26 + absf(cos(bob)) * 0.05 * going, -0.50); own_light.light_energy = 0.76 * DreamLook.now.get("own", 1.0) * (0.93 + 0.04 * sin(clock * 11.0) + 0.03 * sin(clock * 27.0 + 1.0))

# ---------- the Devil ----------

func make_devil() -> void:
	devil = Node3D.new(); add_child(devil)
	him = Devil.new(); him.tall = TALL; him.mat.set_shader_parameter("worn", worn); him.mat.set_shader_parameter("moon", moon); him.mat.set_shader_parameter("least", 0.30); devil.add_child(him)
	devil_s = s - AHEAD; seat_devil(0.0)

func seat_devil(dt: float) -> void:
	var was := stride; stride += dt * devil_v / Devil.stride(TALL, 1.0, him.shape)   # as fast as his feet carry him over the ground, so they never slide
	if devil_v > 0.5 and int(was * 2.0) != int(stride * 2.0):
		var near := clampf(1.0 - gap() / 22.0, 0.0, 1.0); snd.play("knock", 0.75 + near * 0.2, -17 + near * 17.0); jolt.call(0.06 + near * 0.35)
	var gait := him.shape.duplicate(); gait.swipe *= smoothstep(4.6, 2.4, gap()) * float(state != "film")   # he holds his arms out before him as in the print, and strikes only when you are within reach
	# at first he stands sideways, just as he is cut on the block, and keeps his head quite still: only his jaw falls open
	var p: Dictionary = Devil.POSES.cut.duplicate(true)
	if rouse > 0.0: p = Devil.between(p, Devil.step(stride, 1.0, gait), rouse)
	p.jaw = Vector3(-18.0 * gape, 0, 0); him.pose(p); him.smear(dt, devil_v * rouse)
	devil.position = spot(devil_s, devil_x); var to := plate.cam.global_position - devil.position; devil.rotation = Vector3(0, atan2(to.x, to.z) - deg_to_rad(SIDE) * (1.0 - rouse), 0)

func gap() -> float: return Vector2(s - devil_s, x - devil_x).length()

# ---------- dreaming ----------

func make_ui(hud: Hud) -> void:
	ui = CanvasLayer.new(); ui.layer = 5; add_child(ui)
	dark = ColorRect.new(); dark.color = Hud.INK; dark.set_anchors_preset(Control.PRESET_FULL_RECT); dark.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(dark)
	word = hud.label("You dream.", 44, hud.ital); word.set_anchors_preset(Control.PRESET_FULL_RECT); word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; dark.add_child(word); dark.modulate.a = 0.0; word.visible = false
	told = hud.panel(Hud.BAR); told.mouse_filter = Control.MOUSE_FILTER_IGNORE
	told.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); told.grow_horizontal = Control.GROW_DIRECTION_BOTH; told.grow_vertical = Control.GROW_DIRECTION_BEGIN; told.offset_bottom = -26; told.offset_top = -26
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); told.add_child(v)
	for l in [[27, hud.roman], [19, hud.ital]]:
		var a := hud.label("", l[0], l[1]); lines.append(a); var ink_ := Looks.filmed(Hud.BARWORD); a.add_theme_color_override("font_color", Color(ink_.x, ink_.y, ink_.z)); a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(a)
	ui.add_child(told); told.visible = false

func begin() -> void:
	shade = Shade.new(); shade.plate = plate; add_child(shade); DreamLook.step("devil", "street", -1.0)
	wind = AudioStreamPlayer.new(); wind.stream = howl(); wind.volume_db = -40; add_child(wind); wind.play()
	breath = AudioStreamPlayer.new(); breath.stream = panting(); breath.volume_db = -40; add_child(breath)
	cry = AudioStreamPlayer.new(); cry.stream = ghastly(); cry_door = placed(cry.stream, 0.10, 0.8, 0.8, 1.9); cry_right = placed(cry.stream, 0.6, 0.35, 1.0); for k in ["creak", "wood"]: rights[k] = placed(snd.bank[k], 1.0, 0.16, 1.0)
	aside_ = AudioStreamPlayer.new(); add_child(aside_); aside2 = AudioStreamPlayer.new(); add_child(aside2); cry.volume_db = 2; add_child(cry); yaw = onward(s); moon_way = yaw; seat_eye(0.0); turn_moon(0.0); tend_lanterns(0.0); Inks.give("street", 1.0)
	if Looks.film: create_tween().tween_method(func(v: float): Looks.film.set_shader_parameter("dreaming", v), float(Looks.film.get_shader_parameter("dreaming") if Looks.film.get_shader_parameter("dreaming") != null else 0.0), 1.0, 1.5)
func _exit_tree() -> void:
	DreamLook.leave()
	if Looks.film: Looks.film.set_shader_parameter("dreaming", 0.0)
	if is_instance_valid(plate): plate.sweep(0.0, 0.0)

## The sheet is torn, and you stand in the street.
func open() -> void:
	state = "film"; film = -2.6; breath.play(); create_tween().tween_property(wind, "volume_db", -13.0, 3.0); create_tween().tween_property(breath, "volume_db", -14.0, 2.5)

var lines := []; var telling: Tween
func tell(a: String, b: String, long := 0.0) -> void:
	lines[0].text = a; lines[1].text = b; told.visible = true; told.offset_left = 0; told.offset_right = 0; told.offset_top = -26; told.offset_bottom = -26; told.modulate.a = 0.0
	if telling: telling.kill()
	telling = create_tween(); telling.tween_property(told, "modulate:a", 1.0, 0.3)
	if long > 0.0: telling.tween_interval(long); telling.tween_property(told, "modulate:a", 0.0, 0.8)

func wait(t: float) -> Signal: return get_tree().create_timer(t, false).timeout

## Four seconds of wind that joins on to itself.
func howl() -> AudioStreamWAV:
	var n := Sounds.RATE * 4; var d := PackedByteArray(); d.resize(n * 2); var r := RandomNumberGenerator.new(); r.seed = 7
	var a := 0.0; var b := 0.0
	for turn in 2:   # the second time round it starts from where it left off, so there is no click
		r.seed = 7
		for i in n:
			var t := float(i) / n
			a += (r.randf_range(-1, 1) - a) * (0.030 + 0.020 * sin(TAU * t)); b += (a - b) * 0.12
			if turn == 1: d.encode_s16(i * 2, int(clampf(b * 3.2 * (0.65 + 0.35 * sin(TAU * t * 2.0 + 1.0)) + 0.05 * sin(TAU * 41.0 * t * 4.0), -1, 1) * 30000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = Sounds.RATE; w.data = d; w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = n
	return w

## Your own breath, in and out, a little faster than it should be.
func panting() -> AudioStreamWAV:
	var n := int(Sounds.RATE * 1.3); var d := PackedByteArray(); d.resize(n * 2); var r := RandomNumberGenerator.new(); r.seed = 3; var a := 0.0; var b := 0.0
	for i in n:
		var t := float(i) / n; var in_ := pow(maxf(0.0, sin(clampf(t / 0.40, 0.0, 1.0) * PI)), 1.5); var out_ := pow(maxf(0.0, sin(clampf((t - 0.48) / 0.46, 0.0, 1.0) * PI)), 1.2)
		var w := r.randf_range(-1, 1); a = lerpf(a, w, 0.55); b = lerpf(b, w, 0.16)
		d.encode_s16(i * 2, int(clampf((a - b) * 0.30 * in_ + b * 0.95 * out_, -1, 1) * 30000))
	var w_ := AudioStreamWAV.new(); w_.format = AudioStreamWAV.FORMAT_16_BITS; w_.mix_rate = Sounds.RATE; w_.data = d; w_.loop_mode = AudioStreamWAV.LOOP_FORWARD; w_.loop_end = n; return w_

## The same sound from another place: dulled by a door (`clear` under 1), and nearer one ear.
var cry_door: AudioStreamWAV; var cry_right: AudioStreamWAV; var rights := {}; var aside_: AudioStreamPlayer; var aside2: AudioStreamPlayer
static func placed(w: AudioStreamWAV, clear: float, l: float, r: float, loud := 1.0) -> AudioStreamWAV:
	if w.format != AudioStreamWAV.FORMAT_16_BITS or w.stereo: return w
	var n := w.data.size() / 2; var o := PackedByteArray(); o.resize(n * 4); var a := 0.0
	for i in n: a += (w.data.decode_s16(i * 2) * loud - a) * clear; o.encode_s16(i * 4, int(clampf(a * l, -32000, 32000))); o.encode_s16(i * 4 + 2, int(clampf(a * r, -32000, 32000)))
	var z := AudioStreamWAV.new(); z.format = w.format; z.mix_rate = w.mix_rate; z.stereo = true; z.data = o; return z
func on_right(what: String, pitch_: float, db: float) -> void: var p := aside2 if aside_.playing else aside_; p.stream = rights[what]; p.pitch_scale = pitch_; p.volume_db = db; p.play()

## What cries out behind you: a goat's bleat, far too slow and far too deep, with a second voice under it that is not in tune.
func ghastly() -> AudioStreamWAV:
	var n := int(Sounds.RATE * 3.0); var d := PackedByteArray(); d.resize(n * 2); var r := RandomNumberGenerator.new(); r.seed = 11
	var ph := [0.0, 0.0]; var y1 := [0.0, 0.0, 0.0]; var y2 := [0.0, 0.0, 0.0]
	for i in n:
		var t := float(i) / Sounds.RATE; var u := t / 3.0; var shake := 0.5 + 0.5 * sin(TAU * (7.6 * t - 0.7 * t * t))   # the bleat, slowing down
		var src := 0.0
		for v in 2:
			ph[v] = fmod(ph[v] + (lerpf(178.0, 92.0, u) * [1.0, 0.707][v] * (1.0 + 0.035 * sin(TAU * 7.0 * t))) / Sounds.RATE, 1.0); src += (pow(1.0 - ph[v], 3.0) - 0.25) * [0.8, 0.6][v]
		src = src * (0.35 + 0.65 * shake) + r.randf_range(-1, 1) * (0.10 + 0.16 * u)
		var o := 0.0   # a throat: three hollows, opening and closing again
		for k in 3:
			var f: float = [lerpf(520.0, 390.0, u) + 240.0 * sin(PI * u), 1180.0 - 260.0 * u, 2450.0][k]; var c := exp(-PI * [90.0, 130.0, 260.0][k] / Sounds.RATE)
			var y: float = src * (1.0 - c) + 2.0 * c * cos(TAU * f / Sounds.RATE) * y1[k] - c * c * y2[k]; y2[k] = y1[k]; y1[k] = y; o += y * [1.0, 0.75, 0.5][k]
		d.encode_s16(i * 2, int(clampf(tanh(o * 3.2) * smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(2.1, 3.0, t)), -1, 1) * 30000))
	var w := AudioStreamWAV.new(); w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = Sounds.RATE; w.data = d; return w

## Which of its looks the dream now wears, see DreamLook.
func scene() -> String:
	if state == "shop": return "press" if refuge.t > Refuge.STIR - 0.4 and tier == "inflammatory" else "shop"
	return "face" if eye_in > 0.02 else "last" if state != "film" and s > HALF + 26.0 else "street"

func tick(dt: float, _mouse: Vector2, screen: Vector2, _held: bool, kick: float) -> void:
	DreamLook.step("devil", scene(), get_process_delta_time())
	if state == "shop": refuge.tick(minf(dt, 0.05), _mouse, screen, _held, kick); return
	dt = minf(dt, 0.05); clock += dt   # on a slow machine the dream runs slow; nobody is caught by a stutter
	shutter = dt
	if state == "film": show_film(dt)
	elif state == "caught": take(dt)
	elif state == "run" and driver.is_valid(): driver.call(dt)
	elif state == "run":
		var k := func(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_key_pressed(b) else 0.0
		go_on(dt, Vector2(k.call(KEY_D, KEY_RIGHT) - k.call(KEY_A, KEY_LEFT), k.call(KEY_W, KEY_UP) - k.call(KEY_S, KEY_DOWN)))
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:   # where the mouse may not be caught, it turns you as long as it is at the edge of the window
			var e := (_mouse.x / screen.x - 0.5) * 2.0; yaw -= signf(e) * smoothstep(0.55, 1.0, absf(e)) * 2.6 * dt
			if _held: hold_mouse()
	seat_eye(dt, kick); seat_devil(dt); turn_moon(dt); tend_lanterns(dt)

func moved_mouse(rel: Vector2, _screen: Vector2) -> void:
	if state == "shop": refuge.look(rel)
	if state == "run": yaw = wrapf(yaw - rel.x * 0.0026, -PI, PI); pitch = clampf(pitch - rel.y * 0.0022, -0.9, 0.9)
func hold_mouse() -> void: if not free_mouse and DisplayServer.get_name() != "headless": Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE: Inks.give("street", 0.0); for k in ["way_a", "way_b", "way_c"]: Inks.give(k, Vector4.ZERO)
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_EXIT_TREE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif what == NOTIFICATION_UNPAUSED and state in ["run", "shop"]: hold_mouse()

## The eye is led: the street, empty; the cry; it turns and draws a little nearer to him, turns again; and it is yours. He is never seen
## clearly here (D): what it is that hunts you is not known until he climbs out from behind the press.
const CRY := 3.0; const TURN := 3.45; const RUSH := 4.75; const TIP := 5.45; const BACK_ := 6.85; const AGAIN := 7.25; const YOURS := 8.0
const NEARER := 2.2
var eye_in := 0.0          # how far the eye has drawn nearer to him
func show_film(dt: float) -> void:
	var was := film; film += dt; var on := onward(s); var at := func(t: float) -> bool: return was < t and film >= t
	if at.call(CRY): cry.play(); jolt.call(0.9); breath.volume_db = -60.0
	if at.call(CRY + 0.35): var g_: AudioStreamPlayer = snd.groan(true); if g_: g_.pitch_scale = 0.45; g_.volume_db = -3.0; create_tween().tween_property(g_, "volume_db", -50.0, 2.4); wait(2.5).connect(g_.stop)
	yaw = on + PI * (Motion.smooth((film - TURN) / 1.0) + Motion.smooth((film - AGAIN) / 0.75)); pitch = 0.0
	if at.call(RUSH): snd.play("thud", 0.4, -6)
	eye_in = smoothstep(RUSH - 0.5, BACK_ + 0.1, film) * (1.0 - Motion.smooth((film - BACK_) / 0.6))
	gape = smoothstep(TIP + 0.5, TIP + 1.1, film)
	if at.call(BACK_): snd.play("knock", 0.5, 4); jolt.call(1.0)
	rouse = smoothstep(BACK_ - 0.1, BACK_ + 0.5, film); devil_v = 3.0 * smoothstep(BACK_ + 0.1, YOURS, film); devil_s += devil_v * dt
	if film >= YOURS: set_off()

func set_off() -> void:
	state = "run"; walked = 0.0; yaw = wrapf(onward(s), -PI, PI); pitch = 0.0; eye_in = 0.0; rouse = 1.0; breath.volume_db = -9.0; breath.pitch_scale = 1.35; hold_mouse()
	tell("Run, before he catcheth thee!", "W, A, S and D to run, the mouse to look about you. The lit door at the end of the street is yours.", 5.0)

## `want`: how far you mean to go aside and onward, as you look.
func go_on(dt: float, want: Vector2) -> void:
	walked += dt; want = want.limit_length(1.0); speed = speed.lerp(Vector2(want.x * ASIDE, want.y * (RUN if want.y > 0.0 else BACK)), 1.0 - exp(-dt * 6.0))
	var v := Basis(Vector3.UP, yaw - onward(s)) * Vector3(speed.x, 0, -speed.y); var from := s
	s = maxf(s - v.z * dt, -30.0); x += v.x * dt
	for t in things:   # they stand fast; you go round them
		var d := Vector2(x - t.x, s - t.s)
		if d.length() < t.half + 0.35:
			d = (d.normalized() if d.length() > 0.01 else Vector2(1, 0)) * (t.half + 0.35); x = t.x + d.x; s = t.s + d.y
			if speed.length() > 3.0: snd.play("wood", 0.7, -4); jolt.call(0.7); speed *= 0.45
	var room := wide(s) - 0.62; x = clampf(x, -room, room)
	if s > LONG - 0.2 and absf(x) > 0.55: s = minf(s, maxf(from, LONG - 0.2))   # only the door lets you through
	if int((walked - dt) * 2.9) != int(walked * 2.9) and speed.length() > 1.5: snd.play("dab", 0.8 + rng.randf() * 0.25, -9)
	# he is a little faster than you when he is far, and never so near by speed alone that a clean run is lost
	var g := gap(); devil_v = move_toward(devil_v, 7.4 if g > 15.0 else lerpf(RUN - 0.22, RUN + 0.75, smoothstep(3.8, 11.0, g)), dt * 3.0)
	devil_s += devil_v * dt * signf(s - devil_s); his_way(dt); g = gap(); gape = 0.4 + 0.6 * smoothstep(8.0, 3.0, g)
	beat_heart(dt, 1.2 + 1.8 * clampf(1.0 - g / 16.0, 0, 1))
	if g < CAUGHT: caught()
	elif s > LONG + 0.6: home()

## At the last the door draws off from you: the eye widens as fast as you come nearer, and lets go at the end.
func drawn_out() -> float: return smoothstep(HALF + 26.0, LONG - 26.0, s) * (1.0 - smoothstep(LONG - 15.0, LONG - 5.0, s))

## Where he sets his feet: straight after you, but round whatever stands in his way, by the open side, and without a jerk.
var devil_aside := 0.0
func his_way(dt: float) -> void:
	var on := signf(s - devil_s); var want := x
	for t in things:
		var far: float = (t.s - devil_s) * on
		if far > -t.half - 0.5 and far < 7.5 and (s - t.s) * on > -t.half and absf(want - t.x) < t.half + 0.65: want = t.x - signf(t.x) * (t.half + 0.65); break
	devil_aside = lerpf(devil_aside, clampf((want - devil_x) * 3.0, -3.4, 3.4), 1.0 - exp(-dt * 7.0)); devil_x += devil_aside * dt

func beat_heart(dt: float, rate: float) -> void:
	beat += dt * rate
	if beat > 1.0: beat = 0.0; snd.play("thud", 0.55, -13); wait(0.17).connect(func(): if is_instance_valid(snd): snd.play("thud", 0.48, -17))

func face() -> Vector3: return him.skel.global_transform * him.skel.get_bone_global_pose(him.bone["snout"]).origin
func seat_eye(_dt: float, kick := 0.0) -> void:
	var c := plate.cam; var going := minf(speed.length() / 4.0, 1.0) if state == "run" else 0.0; var bob := walked * 2.9 * PI
	var from := spot(s, x) + Vector3(0, 1.60 + absf(sin(bob)) * 0.06 * going - kick * 0.03, 0); var b := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch + 0.03 - deg_to_rad(kick) * 1.4) * Basis(Vector3.BACK, sin(bob) * 0.010 * going)
	c.fov = lerpf(EYE, 114.0, drawn_out()) if state == "run" else EYE; carry_light(from, b, bob, going)
	if eye_in > 0.0:   # a little nearer to him, and no more
		var to := face(); from += (to - from).normalized() * Vector3(1, 0, 1) * NEARER * eye_in; c.fov = lerpf(EYE, 66.0, eye_in)
		b = b.slerp(Basis.looking_at(to - Vector3(0, 0.35, 0) - from, Vector3.UP), eye_in)
	c.position = from; c.basis = b.orthonormalized(); sky.position = c.position; look_back(_dt)
	plate.follow(); look_sharp(c)
	for h in houses: var d: float = h[1] - s; h[0].visible = absf(d) < 7.5; h[2].visible = not h[0].visible and d > -60.0 and d < 42.0

## Looking back on the run you see him, but never what he is (D): the fog behind you closes in, and he is a dark shape in it without eyes or lines.
const BEHIND := 5.0
var veiled := 0.0
func look_back(dt: float) -> void:
	var to := (devil.position - plate.cam.position) * Vector3(1, 0, 1); var on_him := smoothstep(-0.1, 0.55, to.normalized().dot(-plate.cam.basis.z)) if to.length() > 0.01 else 0.0
	var want := on_him if state == "run" else (1.0 if state == "caught" else 0.0)
	veiled = want if dt <= 0.0 and state != "caught" else lerpf(veiled, want, 1.0 - exp(-dt * 9.0)); DreamLook.thick = lerpf(1.0, BEHIND, veiled); him.mat.set_shader_parameter("veiled_", veiled)

## What the eye is fixed on is sharp, and the rest swims: but he himself, when it draws nearer to him or he has you, never comes quite clear.
var soft := 0.0; var sharp := 6.0; var shutter := 0.0
func look_sharp(c: Camera3D) -> void:
	var to := face() - c.position; var on_him := devil.visible and to.normalized().dot(-c.basis.z) > 0.72; var far := clampf(-(c.basis.inverse() * to).z, 0.5, 11.0)
	var k := 0.30 if state != "run" else 0.16 + 0.22 * drawn_out()
	if on_him: k = maxf(k, 0.42)
	sharp = lerpf(sharp, far if on_him else 7.0, 0.16); soft = lerpf(soft, k, 0.10)
	if eye_in > 0.0: sharp = lerpf(sharp, 3.5, eye_in); soft = lerpf(soft, 0.75, eye_in)
	if state == "caught": sharp = lerpf(sharp, 7.0, 0.4); soft = lerpf(soft, 1.0, 0.4)
	plate.air(soft * DreamLook.now.get("focus", 1.0), c.position - c.basis.z * sharp, false); plate.sweep(shutter, DreamLook.now.get("blur", 1.0))

## He has you. The same as at the press: the picture turns into flowing colours, then inside out, then black (D), as long and as strong as
## the suite has it there; and he comes on all the while, a black shape that is never quite clear.
var taken := -1.0; var held_at := 0.0
func caught() -> void:
	state = "caught"; speed = Vector2.ZERO; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; told.visible = false; taken = 0.0; held_at = gap()
	cry.pitch_scale = 1.25; cry.play(); jolt.call(2.0); var from := yaw; var way := face() - plate.cam.global_position
	create_tween().tween_method(func(v: float): yaw = lerp_angle(from, atan2(-way.x, -way.z), v); pitch = 0.20 * v; gape = 0.4 + 0.6 * v, 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(cry, "pitch_scale", 0.34, taking())
static func taking() -> float: var q := DreamLook.of("devil", "press"); return q.end_long + q.inv_long + q.blk_long
func take(dt: float) -> void:
	var was := taken; taken += dt; var q := DreamLook.of("devil", "press"); var a: float = q.end_long; var b: float = a + q.inv_long; var e := taking()
	devil_v = maxf(held_at - 0.62, 0.1) / e; devil_s += devil_v * dt * signf(s - devil_s)
	if was < b and taken >= b: create_tween().tween_property(cry, "volume_db", -50.0, q.blk_long + 0.3)
	DreamLook.trip(smoothstep(0.0, a * 0.6, taken), smoothstep(a - q.inv_soft * 0.5, a + q.inv_soft * 0.5, taken), smoothstep(b, e, taken), dt)
	if taken >= e and was < e: dark.color = Color.BLACK; devil.visible = false; finish(true, "")

func home() -> void:
	state = "home"; speed = Vector2.ZERO; told.visible = false; create_tween().tween_property(self, "s", LONG + 2.2, 0.3)
	await wait(0.22)
	if not indoors.is_valid(): finish(false, "The door shuts."); return
	word.visible = false; var last_ := held_picture(); await get_tree().process_frame
	leave_street(); refuge = Refuge.new(); add_child(refuge); indoors.call(refuge); refuge.begin(self); state = "shop"
	if last_ == null: return
	for i in 2: await get_tree().process_frame   # the shop is there before the street goes
	var tw := create_tween().set_parallel(); tw.tween_property(last_, "modulate:a", 0.0, 0.85).set_trans(Tween.TRANS_SINE); tw.tween_property(last_, "scale", Vector2.ONE * 1.12, 0.95); tw.chain().tween_callback(last_.queue_free)

## The last that was seen of the street, kept before the eye while it melts into the shop.
func held_picture() -> TextureRect:
	if DisplayServer.get_name() == "headless": return null
	var r := TextureRect.new(); r.texture = ImageTexture.create_from_image(get_viewport().get_texture().get_image()); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.size = get_viewport().get_visible_rect().size; r.pivot_offset = r.size / 2.0; ui.add_child(r); return r

## Nothing of the street is left but he.
func leave_street() -> void:
	for c in get_children(): if c is Node3D and c != devil: c.visible = false
	Inks.give("street", 0.0); for k in ["way_a", "way_b", "way_c"]: Inks.give(k, Vector4.ZERO)
	him.mat.set_shader_parameter("moon", Vector3.ZERO); him.smear(0.1, 0.0); veiled = 0.0; DreamLook.thick = 1.0; him.mat.set_shader_parameter("veiled_", 0.0)

## The street as it is seen from within through the open door, until it falls to: its last stretch is set before the doorstep of the shop,
## with the moon and the lit fog at the far end, and he before them. Nothing else of the street is drawn.
var town: Node3D
func street_at_door(step_: Vector3) -> void:
	if town: return
	town = Node3D.new(); add_child(town); town.transform = Transform3D(Basis.IDENTITY, step_) * frame(LONG + 2.0).affine_inverse(); var take := []
	for h in houses:
		if h[1] < LONG - 1.5 and h[1] > LONG - 62.0: take.append(h[0] if h[1] > LONG - 14.0 else h[2])
	for c in get_children(): if c is MeshInstance3D and c.material_override in [mats.road, walls, walls_late]: take.append(c)
	for c: Node3D in take:
		c.reparent(town, false); c.visible = true
		for m: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false): if m.layers & 1: m.layers |= DOOR_MOON
	sky.visible = true; moonlight.visible = true; moonlight.light_cull_mask = DOOR_MOON; moonlight.shadow_enabled = false; moonlight.light_energy = 2.8 * DreamLook.now.moon   # it lights the street only, and not the shop
	moonlight.look_at_from_position(OVER_DOOR, Vector3.ZERO); him.mat.set_shader_parameter("moon", OVER_DOOR); Inks.give("street", 2.0)
const DOOR_MOON := 64; const OVER_DOOR := Vector3(0.05, 0.30, 1.0)
func seen_through_door(eye_at: Vector3) -> void: sky.position = eye_at; var w := eye_at + OVER_DOOR.normalized() * 900.0; Inks.give("way_a", Vector4(w.x, w.y, w.z, 0.0))
func street_from_door() -> void:
	if not town: return
	for c in town.get_children(): c.visible = false; c.reparent(self, false)
	town.queue_free(); town = null; sky.visible = false; moonlight.visible = false; moonlight.light_cull_mask = 1; moonlight.shadow_enabled = true
	him.mat.set_shader_parameter("moon", Vector3.ZERO); Inks.give("street", 0.0); Inks.give("way_a", Vector4.ZERO)

## Out again into the street, for the suite.
func back_to_street() -> void:
	refuge.leave(); refuge = null; dark.modulate.a = 0.0; Inks.give("street", 1.0)
	for c in get_children(): if c is Node3D: c.visible = true

func finish(was_caught: bool, said: String) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; told.visible = false; dark.modulate.a = 1.0; word.text = said; word.visible = true; word.modulate.a = 0.0; create_tween().tween_property(word, "modulate:a", 1.0, 0.6)
	create_tween().tween_property(wind, "volume_db", -50.0, 1.2); create_tween().tween_property(breath, "volume_db", -60.0, 0.6)
	await wait(2.2)
	over.emit(was_caught)
