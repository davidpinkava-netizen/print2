class_name Shop
extends Node3D
## The room and everything in it.

const CASE := ["A","B","C","D","E","F","G","H","I","K","L","M","N","O","P","Q","R","S","T","V","W","X","Y","Z","Æ","J","U","&"]
const SHEET := Vector2(34, 45)   # the paper
const PAGE := Vector2(29, 39.6)  # the type on it
const FORME_TOP := 2.4

var roman: Font = preload("res://fonts/IMFellEnglish.ttf")
var oak: ShaderMaterial; var oak_v: ShaderMaterial; var oak_d: ShaderMaterial
var iron: ShaderMaterial; var pale: ShaderMaterial; var leather: ShaderMaterial; var stone_m: ShaderMaterial
var worn: ShaderMaterial; var brass: ShaderMaterial; var handle: ShaderMaterial; var vellum: ShaderMaterial; var ink_m: ShaderMaterial; var marble: ShaderMaterial
var lead: ShaderMaterial; var lead_face: ShaderMaterial
var forme_m: ShaderMaterial

var case_g: Node3D; var stick: Node3D
var stone_g: Node3D; var forme: Node3D; var quoins := []
var wet_g: Node3D; var quire: Node3D; var quire_m: MeshInstance3D; var quire_ink: ShaderMaterial; var heap: Node3D
var press: Node3D; var coffin: Node3D; var tympan: Node3D; var frisket: Node3D
var platen: Node3D; var bar: Node3D; var rounce: Node3D; var balls: Node3D
var inkblock := Vector3(-78, 80, 72)
var wash_g: Node3D; var brush: Node3D; var waters := {}; var stirs := {}
var line_g: Node3D
var drum: Node3D; var girths := []; var mallet: Node3D; var water: Node3D; var ball := []; var page_g: Node3D; var tub: Node3D
const WET := Vector3(118, 0, 240); const WASH := Vector3(-168, 0, 250)   # the bench where paper is wetted, turned to face the shop, and the wash trough in the corner
const PLANER := Vector3(277, 81.7, 129); const SHOOTER := Vector3(277, 81.4, 116)   # where they lie when nobody wants them
var planer: Node3D; var shooter: Node3D
var flames := []; var fire := []; var leaf: Node3D; var door: Node3D; var leaf_out: Node3D; var bolt: Node3D; var outside: Node3D; var back_m: ShaderMaterial
var white: Node3D; var done: Node3D; var top_sheet: MeshInstance3D; var top_blank: MeshInstance3D   # the two heaps on the paper bench
var stock: Stock; var screws := []
var wall_m: ShaderMaterial; var left_m: ShaderMaterial; var patch_m: ShaderMaterial

func _ready() -> void:
	oak = Wood.mat({wood = true, tone = 0.8, wob = 0.5})
	oak_v = Wood.mat({wood = true, tone = 0.8, wob = 0.5, seed = 3.0})
	oak_d = Wood.mat({wood = true, tone = 0.5, lo = 0.36, wob = 0.5, seed = 5.0})
	iron = Cases.wrought_iron()
	worn = Wood.mat({square = true, tone = 0.8, lo = -0.02, side = 0.75, turn = 1.57, wob = 0.05, stuff = 23.3})   # iron that hands and grease keep bright
	brass = Wood.mat({square = true, tone = 0.8, lo = 0.02, side = 0.85, turn = 1.57, wob = 0.05, stuff = 21.0}); handle = Wood.mat({tone = 1.3, wob = 0.1, lo = -0.03, side = 0.75, stuff = 21.3})
	vellum = Wood.mat({tone = 1.2, ang = 0.0, lo = 0.02, side = 0.15, wob = 0.1, turn = 0.6, stuff = 32.0}); ink_m = Wood.mat({shader = preload("res://shaders/ink.gdshader"), seed = 3.0})
	marble = Wood.mat({tone = 0.42, ang = 0.0, lo = 0.30, wob = 0.05, stuff = 31.0, marbled = 1.0})
	pale = Wood.mat({tone = 1.7, ang = 0.9, lo = -0.2, side = 0.0, turn = 0.6, wob = 0.1})
	leather = Wood.mat({tone = 0.6, ang = 0.8, lo = -0.08, side = 0.95, turn = 0.5, wob = 0.1, stuff = 33.0})
	stone_m = Wood.mat({tone = 0.42, ang = 0.0, lo = 0.12, wob = 0.05, stuff = 30.0})
	lead = Wood.mat({tone = 0.35, ang = 1.2, wob = 0.05})
	lead_face = Wood.mat({tone = 3.0, ang = 1.2, glow = 0.75})
	forme_m = Wood.mat({shader = preload("res://shaders/forme.gdshader"), tone = 0.8, ang = 0.0, lo = 0.25, turn = 1.57, deep = 0.88, wob = 0.05})
	House.new(self); make_press(); Cases.new(self); Stone.new(self); Troughs.new(self); make_lines(); braces(); make_bench(); var back := Backroom.new(self, Household.new(self)); var clutter := Clutter.new(self); back.heaps(clutter); still_life(); stock = Stock.new(self, clutter)

## The grey copies of all that never moves are joined into a few large ones, by the part of the room they stand in.
## They only carry light and shadow, so nothing is seen of it, but there is far less to draw.
func still_life() -> void:
	var moving := [planer, shooter, white, done, forme, stick, wet_g, platen, bar, head, cheeks[0], cheeks[1], rounce, coffin, drum, balls, brush, tub, mallet, door, leaf_out, bolt, outside] + girths + flames + fire
	var sets := {}; var todo: Array = [self]
	while todo.size():
		var n: Node = todo.pop_back()
		for c in n.get_children():
			if c in moving: continue
			todo.append(c)
			if not (c is MeshInstance3D) or c.layers != 1 or c.mesh == null: continue
			var t: Transform3D = global_transform.affine_inverse() * c.global_transform
			var key := [c.cast_shadow, floori(t.origin.x / 1.6), floori(t.origin.z / 1.6)]
			if not sets.has(key): sets[key] = [PackedVector3Array(), PackedVector3Array(), PackedInt32Array()]
			var to: Array = sets[key]; var turned: Basis = t.basis.inverse().transposed()
			for i in c.mesh.get_surface_count():
				var a: Array = c.mesh.surface_get_arrays(i); var from: int = to[0].size(); var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				to[0].append_array(t * vs)
				to[1].append_array(Transform3D(turned, Vector3.ZERO) * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array))
				var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
				var out := PackedInt32Array(); out.resize(ix.size())   # the mirrored letters in the case stay turned inside out: that keeps their metal dark
				for q in ix.size(): out[q] = ix[q] + from
				to[2].append_array(out)
			c.queue_free()
	for key in sets:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = sets[key][0]; a[Mesh.ARRAY_NORMAL] = sets[key][1]; a[Mesh.ARRAY_INDEX] = sets[key][2]
		for i in a[Mesh.ARRAY_NORMAL].size(): a[Mesh.ARRAY_NORMAL][i] = a[Mesh.ARRAY_NORMAL][i].normalized()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var g := MeshInstance3D.new(); g.mesh = m; g.material_override = Wood.grey_mat(); g.layers = 1; g.cast_shadow = key[0]; add_child(g)

static func plaster() -> ShaderMaterial: return Wood.mat({tone = 0.9, wob = 0.22, lo = -0.12, side = 0.18, deep = 0.58, open_at = 0.72, loose = 1.15, turn = 1.57, cracks = 0.08, smoke = 0.26})

## How dark the shaded side is: k is 0 by day, 1 by the one candle, when the light itself does the work.
func shade(k: float) -> void:
	left_m.set_shader_parameter("lo", lerpf(0.30, -0.12, k)); left_m.set_shader_parameter("deep", lerpf(0.80, 0.93, k))

## By the case, a window of paper pasted on a wooden lattice, as journeymen made new every year. One pane has been patched.
func paper_window() -> void:
	var g := Wood.group(self, 113, 179, -147); var fr := Wood.mat({square = true, tone = 1.1}); var bar := Wood.mat({square = true, tone = 0.5, lo = 0.3})
	var oiled := Wood.mat({shader = preload("res://shaders/pane.gdshader")}); oiled.set_shader_parameter("oiled", 1.0); oiled.set_shader_parameter("spoiled", preload("res://art/blocks/lovers.png")); Wood.box(g, 84, 84, 1, oiled, 0, 0, 0, false)
	for q in [-1, 1]: Wood.box(g, 94, 5.5, 7, fr, 0, q * 44, 2); Wood.box(g, 5.5, 94, 7, fr, q * 44, 0, 2)
	for i in [-2, -1, 0, 1, 2]:
		var w := 3.4 if i == 0 else 1.9
		Wood.box(g, w, 84, 2, bar, i * 14.2, 0, 1.2, false); Wood.box(g, 84, w, 2, bar, 0, i * 14.2, 1.6, false)
	patch_m = oiled.duplicate(); patch_m.set_shader_parameter("seed", 2.0); var pt := Wood.box(g, 13, 12, 0.3, patch_m, 21.6, -21, 2.8, false); pt.rotation.z = 0.12
	Wood.box(g, 98, 3, 15, oak, 0, -48, 5)   # the sill

static func floor_boards(p: Node3D, w: float, d: float, x: float, z: float, stuff := 0.0) -> void:
	Wood.box(p, w, 3, d, Wood.mat({stuff = stuff, tone = 0.62, wob = 0.2, grain = 6, pieces = 26.0, lo = 0.28, side = 0.10, turn = -1.3}), x, -1.5, z, false)

## One flat sheet of flame, see fire.gdshader. It is drawn over the hanging air, or that would blot it out.
static func blaze(p: Node3D, size: Vector2, n: float) -> MeshInstance3D:
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/fire.gdshader"); m.render_priority = 55; m.set_shader_parameter("strip", preload("res://art/flames.png")); m.set_shader_parameter("seed", 0.2 + 0.7 * n)
	var o := MeshInstance3D.new(); var pl := QuadMesh.new(); pl.size = size * Wood.CM; o.mesh = pl; o.material_override = m; o.layers = 2; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.add_child(o); return o

func candle(p: Node3D, x: float, y: float, z: float) -> void:
	var g := Wood.group(p, x, y, z)
	# an iron pan with a turned-up rim, a socket and a ring for the finger; a tallow candle that has guttered
	var k := Joiner.new(g); var tallow := Wood.mat({tone = 1.5, lo = -0.05, side = 0.30}); var way := float(flames.size()) * 1.9
	k.turn(iron, [Vector2(0, 0), Vector2(5.4, 0), Vector2(6.4, 0.5), Vector2(6.9, 1.7), Vector2(6.6, 1.8), Vector2(6.0, 0.9), Vector2(2.7, 0.7), Vector2(2.5, 2.9), Vector2(2.0, 3.0)], Vector3.ZERO, Basis(), 22)
	k.rod(iron, range(0, 10).map(func(i): return Basis(Vector3.UP, way) * Vector3(8.5 - cos(i * TAU / 9.0) * 2.0, 1.5 + sin(i * TAU / 9.0) * 1.4, 0)), 0.35, 6)
	k.turn(tallow, [Vector2(1.95, 1.2), Vector2(1.9, 6), Vector2(1.8, 11.4), Vector2(1.6, 12.3), Vector2(1.0, 12.2), Vector2(0, 11.8)], Vector3.ZERO, Basis(), 16)
	for i in 4:
		var d := Vector3(cos(way + i * 1.7), 0, sin(way + i * 1.7)); var low := 10.2 - fmod(i * 2.7 + way, 6.0); k.rod(tallow, [d * 1.6 + Vector3.UP * 12.1, d * 1.95 + Vector3.UP * 11.0, d * 1.98 + Vector3.UP * (low + 0.6), d * 1.95 + Vector3.UP * low], [0.25, 0.32, 0.42, 0.3], 6)
	k.done()
	var f := blaze(g, Vector2(44, 44), float(flames.size())); f.material_override.set_shader_parameter("taper", true); f.position = Vector3(0, 12.6, 0) * Wood.CM; f.extra_cull_margin = 0.5
	flames.append(f)

## The press is the old-fashioned one of Moxon's Plate 3: plain cheeks and cap, turned hind-posts, a thin till,
## a square wooden hose, a swelling eye to the spindle. His sizes are scaled up by about a quarter, to the bed of this game.
var head: Node3D            # the beam that takes the thrust of the screw, and the two uprights that hold it: they give a little under the pull
var cheeks: Array[Node3D] = []
## k: 0 at rest, 1 when the pull is home. The head is thrust up a hair, and the cheeks lean apart from their feet.
func strain(k: float) -> void:
	head.position.y = k * 0.75 * Wood.CM
	for i in 2: cheeks[i].rotation.z = deg_to_rad(0.17) * k * (1.0 if i == 0 else -1.0)
## Dust shaken out of the old wood; `since` is how long ago, in seconds.
var shaken: MeshInstance3D
func dusting(since: float) -> void: shaken.visible = since < 3.4; shaken.material_override.set_shader_parameter("since", since)
func make_dust() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 90:
		for c in [Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)]: st.add_vertex(c)
		for q in [0, 1, 2, 0, 2, 3]: st.add_index(i * 4 + q)
	shaken = MeshInstance3D.new(); shaken.mesh = st.commit(); shaken.layers = 2; shaken.extra_cull_margin = 100.0; shaken.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/shaken.gdshader"); m.render_priority = 59; shaken.material_override = m; shaken.visible = false; press.add_child(shaken)

func make_press() -> void:
	press = Wood.group(self); head = Wood.group(press); cheeks = [Wood.group(press), Wood.group(press)]; make_dust()
	var kh := Joiner.new(head); var kc := [Joiner.new(cheeks[0]), Joiner.new(cheeks[1])]
	var X := Vector3.RIGHT; var Y := Vector3.UP; var Z := Vector3.BACK
	var black := Wood.mat({tone = 0.0})
	var k := Joiner.new(press)
	for s in [-1.0, 1.0]:
		# the feet: the toe runs out in an ogee, the heel is bevelled
		var foot := [Vector2(-63, 0), Vector2(36, 0), Vector2(36, 2.2)] + Joiner.crom([Vector2(35.4, 2.8), Vector2(31, 4.0), Vector2(27.5, 7.0), Vector2(25.5, 10.2), Vector2(22, 12.6)], 4) + [Vector2(20, 13), Vector2(-57, 13), Vector2(-59.5, 12.4), Vector2(-63, 5)]
		k.cutout(oak, foot, 18.6, Vector3(s * 41.9, 0, 0), Basis(-Z, Y, X), 0.8, 2)   # drawn along z, laid across x
		# the cheeks, each one timber, with a bead planted on the fore side
		var c: Joiner = kc[0 if s < 0.0 else 1]
		c.timber(oak_v, Vector3(15.2, 192, 26), Vector3(s * 41.9, 108.4, 0), {r = 1.3, amp = 0.32, n = 8, seed = 3.0 + s})
		c.timber(oak_v, Vector3(2.6, 186, 1.7), Vector3(s * 47.2, 110, 13.2), {r = 0.8, amp = 0.1, seed = 8.0 + s})
		c.timber(oak_v, Vector3(1.7, 186, 1.5), Vector3(s * 35.4, 110, 13.2), {r = 0.7, amp = 0.08, seed = 18.0 + s})
		for z in [-11.0, 10.6]:   # and two more down the outside, a broad one and a fine one
			c.timber(oak_v, Vector3(1.6, 186, 2.4), Vector3(s * 49.6, 110, z), {r = 0.75, amp = 0.1, seed = 28.0 + s + z}); c.timber(oak_v, Vector3(1.0, 186, 0.9), Vector3(s * 49.6, 110, z - signf(z) * 2.3), {r = 0.42, amp = 0.06, seed = 38.0 + s + z})
		for v in [[45.6, 13.05, 0], [36.6, 13.05, 0], [49.55, -9.4, 1], [49.55, -7.5, 1], [49.55, 9.0, 1], [49.55, 7.1, 1]]:   # the groove beside each, full of old ink and dust
			c.timber(black, Vector3(0.42, 180, 0.2) if v[2] == 0 else Vector3(0.2, 180, 0.42), Vector3(s * v[0], 110, v[1]), {r = 0.05, amp = 0.0, n = 1, k = 1})
		# winter and till come right through the cheeks, and are held there by folding wedges, driven up again whenever the press works loose
		for w in [[52.4, 13.0, 8.6, 3.2], [122.0, 4.6, 12.0, 2.0]]:
			c.timber(black, Vector3(0.6, w[1] + 1.2, w[2] + 1.0), Vector3(s * 49.45, w[0], 0), {r = 0.1, amp = 0.0, n = 1, k = 1}); c.timber(oak, Vector3(w[3] * 2.0, w[1], w[2]), Vector3(s * 49.6, w[0], 0), {r = 0.5, along = 0, n = 1, seed = w[0] + s})
			for q in [-1.0, 1.0]: c.timber(oak_v, Vector3(3.6, 2.3, 17.5), Vector3(s * 51.4, w[0] - w[1] * 0.5 - 2.0 + q * 1.05, q * 1.6), {r = 0.35, along = 2, n = 1, rot = Basis(X, q * 0.05), seed = w[0] * 0.3 + q + s})
		# the head's tenon, seen in its mortise, and the two pins that wedge it
		c.timber(black, Vector3(0.6, 20.4, 10.2), Vector3(s * 49.45, 168.2, 0), {r = 0.1, amp = 0.0, n = 1, k = 1})
		c.timber(oak, Vector3(1.4, 18.4, 10.0), Vector3(s * 49.6, 167.2, 0), {r = 0.5, along = 1})
		for q in [-1.0, 1.0]:
			k.rod(oak, [Vector3(s * 47, 178.6 + q * 0.4, q * 3.0), Vector3(s * 56.5, 182.4 + q * 1.5, q * 3.4 + 1.0), Vector3(s * 57, 182.6 + q * 1.5, q * 3.4 + 1.0)], [1.5, 1.05, 0.7], 8)
		# pins through the joints: foot, winter, cap
		for z in [-7.0, 6.6]:
			k.pin(oak, Vector3(s * 51.2, 6.4 + z * 0.06, z), X * s, 1.3); k.pin(oak, Vector3(s * 49.5, 52.5 - z * 0.08, z), X * s, 1.35)
		k.pin(oak, Vector3(s * 51.2, 6.2, -50), X * s, 1.2)
		# the hind-post: square where the rails come in, turned between, with a ball on top
		var hx: float = s * 41.9
		k.turn(oak_v, Joiner.column(5.0, 22.5, 50), Vector3(hx, 0, -50), Basis(), 16)
		k.turn(oak_v, Joiner.column(4.8, 63, 97), Vector3(hx, 0, -50), Basis(), 16)
		for b in [[17.6, 10.6], [56.5, 13.6], [103.0, 12.6]]: k.timber(oak_v, Vector3(10.2, b[1], 10.2), Vector3(hx, b[0], -50), {r = 0.8, along = 1, n = 2})
		k.turn(oak_v, [Vector2(4.6, 109)] + Joiner.crom([Vector2(4.4, 110), Vector2(4.6, 111), Vector2(2.6, 112.2), Vector2(2.5, 113.4)], 3) + Joiner.crom([Vector2(3.4, 114), Vector2(5.1, 116.4), Vector2(5.5, 119), Vector2(4.7, 121.8), Vector2(2.6, 123.8), Vector2(0, 124.3)], 3), Vector3(hx, 0, -50), Basis(), 16)
		for y in [56.8, 103.4]:
			k.timber(oak, Vector3(5.0, 9.0, 34), Vector3(s * 41.9, y, -29), {r = 0.7, seed = y + s})
			k.pin(oak, Vector3(s * 47.0, y + 1.0, -50.6), X * s, 0.9)
	# rails between the hind-posts; the lower one also carries the tail of the carriage
	k.timber(oak, Vector3(76, 9.6, 5.4), Vector3(0, 56.5, -50), {r = 0.7}); k.timber(oak, Vector3(76, 7.8, 4.6), Vector3(0, 103.6, -50), {r = 0.7, seed = 4.0})
	# at the floor: a rail between the heels, and a stay laid cornerwise from foot to foot
	k.timber(oak, Vector3(66, 7.2, 6.4), Vector3(0, 8.4, -44), {r = 0.7, seed = 9.0})
	var d := Vector3(66, 0, 48)
	k.timber(oak, Vector3(d.length(), 6.4, 6.0), Vector3(0, 6.2, -14), {r = 0.7, rot = Basis(Y, -atan2(d.z, d.x))})
	# the cap, moulded round three sides, held to the cheeks by an iron pin at each end
	var cap := [Vector2(0, 0), Vector2(0, 2.6)] + Joiner.crom([Vector2(0.5, 2.7), Vector2(1.5, 3.2), Vector2(1.7, 4.0), Vector2(1.3, 4.8), Vector2(0.4, 5.2)], 2) + [Vector2(0.3, 9.0), Vector2(0.9, 9.1), Vector2(0.9, 9.9)] + Joiner.crom([Vector2(1.2, 10.0), Vector2(1.7, 11.4), Vector2(3.4, 12.6), Vector2(4.6, 13.4), Vector2(5.1, 14.4)], 3) + [Vector2(5.8, 14.5), Vector2(5.8, 16.0), Vector2(5.3, 16.4)]
	k.cornice(oak, 50.0, 13.6, cap, Vector3(0, 203, 0), 0.7)
	for s in [-1.0, 1.0]: k.pin(iron, Vector3(s * 42.5, 210.2, 14.2), Z, 1.5, 0.9)
	# the head, that takes the thrust of the screw; it hangs from the cap by two bolts with eared nuts
	kh.timber(oak, Vector3(69.6, 20, 26.6), Vector3(0, 168, 0), {r = 1.2, amp = 0.25})
	for s in [-1.0, 1.0]:
		kh.rod(iron, [Vector3(s * 23, 176, 0), Vector3(s * 23, 221.4, 0)], 1.25, 10)
		kh.timber(iron, Vector3(6.4, 1.0, 6.4), Vector3(s * 23, 218.9, 0), {r = 0.3, along = 0, n = 1})
		kh.eared(iron, Vector3(s * 23, 219.4, 0), Y, Vector3(0.9, 0, 0.43 * s), 1.1)
		# an iron strap goes round it at each bolt, since it cracked, drawn tight below by square nuts
		for z in [-13.7, 13.7]:
			kh.timber(iron, Vector3(3.2, 24.6, 0.8), Vector3(s * 23, 167.4, z), {r = 0.22, amp = 0.1, n = 4}); kh.timber(iron, Vector3(2.0, 5.6, 2.0), Vector3(s * 23, 154.0, z), {r = 0.8, amp = 0.0, n = 1})
			kh.timber(iron, Vector3(4.2, 2.0, 4.2), Vector3(s * 23, 154.6, z), {r = 0.35, along = 1, amp = 0.05, n = 1, rot = Basis(Y, 0.3 * s + z * 0.02)}); kh.nail(iron, Vector3(s * 23, 176, z + signf(z) * 0.4), Z * signf(z), 0.8)
		kh.timber(iron, Vector3(4.6, 1.0, 31.0), Vector3(s * 23, 156.9, 0), {r = 0.25, amp = 0.05, along = 2}); kh.timber(iron, Vector3(3.2, 0.9, 28.2), Vector3(s * 23, 179.2, 0), {r = 0.25, amp = 0.05, along = 2})
	kh.turn(brass, [Vector2(4.7, 154.8), Vector2(6.4, 155.0), Vector2(6.8, 155.6), Vector2(6.8, 157.0), Vector2(8.4, 157.2), Vector2(8.6, 158.4)], Vector3.ZERO, Basis(), 26, true)   # the nut, of brass, let up into the head
	# scratched along the head by the joiner who made it, with the year; and on the near cheek a flower drawn with the compasses, to keep off witches
	for y in [160.4, 161.4, 174.8, 175.8]: kh.timber(black, Vector3(67, 0.26, 0.12), Vector3(0, y, 13.46), {r = 0.05, amp = 0.0, n = 1, k = 1})
	var year := Wood.glyph(head, "1598", 10.0, 0.15, black, roman); year.position = Vector3(0, 168.4, 13.42) * Wood.CM
	var fl := Vector3(41.4, 146, 13.14); var ring := func(c: Vector3, r: float, a0: float, a1: float, n: int) -> Array: return range(0, n + 1).map(func(i): var u := lerpf(a0, a1, float(i) / n); return c + Vector3(cos(u) * r, sin(u) * r, 0))
	kc[1].rod(black, ring.call(fl, 4.6, 0.0, TAU, 30), 0.13, 4)
	for i in 6: var u := TAU * i / 6; kc[1].rod(black, ring.call(fl + Vector3(cos(u), sin(u), 0) * 4.6, 4.6, u + PI - PI / 3, u + PI + PI / 3, 10), 0.11, 4)
	kh.done(); kc[0].done(); kc[1].done()
	# the winter, that carries the carriage and the pull
	k.timber(oak, Vector3(69.6, 18, 25), Vector3(0, 52.4, 0), {r = 1.1, amp = 0.28, seed = 2.0})
	# the till: a board in two halves, with the hose through its middle, wedged down in the cheeks
	for t in [-1.0, 1.0]:
		k.timber(oak, Vector3(69.4, 4.0, 4.9), Vector3(0, 122, t * 10.5), {r = 0.45, sag = 1.3, seed = 6.0 + t})
		for s in [-1.0, 1.0]:
			k.timber(oak, Vector3(26.2, 3.8, 7.9), Vector3(s * 21.3, 121.9, t * 4.0), {r = 0.3, amp = 0.05, seed = 3.0 * s + t, rot = Basis(Vector3.BACK, s * 0.03)})
			k.timber(oak_v, Vector3(3.2, 2.6, 13), Vector3(s * 32.8, 125.2, t * 5.0), {r = 0.4, rot = Basis(X, 0.07 * t)})
		k.timber(oak_v, Vector3(3.6, 4.6, 24), Vector3(t * 32.8, 117.6, 0), {r = 0.8, seed = t})
	# the carriage: a frame of oak with two ribs shod with iron, lying on the winter and on a turned stay
	for s in [-1.0, 1.0]:
		k.timber(oak, Vector3(5.6, 8.6, 198), Vector3(s * 25, 66.1, 40), {r = 0.7, sag = 0.7, amp = 0.2, n = 8, seed = 11.0 + s})
		k.timber(oak, Vector3(5.0, 5.4, 190), Vector3(s * 10.8, 67.2, 40), {r = 0.5, amp = 0.15, n = 8, seed = 14.0 + s})
		k.timber(iron, Vector3(2.0, 0.6, 192), Vector3(s * 10.8, 70.3, 40), {r = 0.25, amp = 0.0, n = 2})
		for z in [-54.0, 134.0]: k.pin(oak, Vector3(s * 27.6, 66.4, z), X * s, 0.8)
		# the iron sockets the rounce turns in, each with two leaves nailed to the frame
		var at := Vector3(s * 28.0, 62, 46)
		k.turn(iron, [Vector2(2.7, -0.4), Vector2(2.7, 0.8), Vector2(2.2, 1.3), Vector2(1.4, 1.3)], at, Joiner.facing(X * s), 14, true)
		for q in [-1.0, 1.0]:
			k.strip(iron, Joiner.crom([at + Vector3(0, 1.4, q * 1.2), at + Vector3(0, 4.0, q * 2.6), at + Vector3(0, 5.6, q * 5.4), at + Vector3(0, 4.6, q * 7.6)], 3), X, 0.9, 2.0, 0.3)
			k.nail(iron, at + Vector3(s * 0.5, 5.5, q * 5.0), X * s, 0.45)
	k.timber(oak, Vector3(44.6, 7.6, 6), Vector3(0, 66.0, 135.6), {r = 0.7}); k.timber(oak, Vector3(44.6, 7.6, 6), Vector3(0, 66.0, -55.6), {r = 0.7})
	k.turn(oak_v, Joiner.baluster(4.3, 14, 54), Vector3(0, 0, 134), Basis(), 16)
	k.timber(oak_v, Vector3(8.6, 8.4, 8.0), Vector3(0, 58, 134), {r = 0.7, along = 1}); k.timber(oak_v, Vector3(8.6, 9.6, 8.0), Vector3(0, 9.6, 134), {r = 0.7, along = 1})
	k.cutout(oak, [Vector2(-17, 0), Vector2(17, 0), Vector2(17, 1.6)] + Joiner.crom([Vector2(16.4, 2.0), Vector2(12.6, 2.8), Vector2(9.6, 4.6), Vector2(7.6, 5.4)], 3) + Joiner.crom([Vector2(-7.6, 5.4), Vector2(-9.6, 4.6), Vector2(-12.6, 2.8), Vector2(-16.4, 2.0)], 3) + [Vector2(-17, 1.6)], 10, Vector3(0, 0, 134), Basis(), 0.5, 0)
	# the foot-step the pressman sets his foot against
	var step := Basis(Y, 0.25) * Basis(X, 0.42)
	k.timber(oak, Vector3(26, 2.6, 34), Vector3(14, 8.6, 74), {r = 0.5, rot = step}); k.timber(oak, Vector3(18, 9, 5), Vector3(14 - 1.6, 4.4, 74 - 9), {r = 0.5, rot = Basis(Y, 0.25)})
	# the white pointer under the platen's edge
	Wood.box(press, 1.8, 0.8, 26, iron, 33.7, 80.6, 0)
	Wood.box(press, 5, 1.0, 1.6, Wood.mat({glow = 3.0}), 31.4, 80.6, 11.0, false)
	# the catch on the far cheek, where the bar comes to rest
	k.cutout(oak, [Vector2(12.8, 114), Vector2(15.4, 114.6), Vector2(16.4, 122)] + Joiner.crom([Vector2(17.4, 125.4), Vector2(21, 126.6), Vector2(25.4, 126.8), Vector2(27, 128.0)], 3) + [Vector2(26.4, 129.2), Vector2(12.8, 130.4)], 4.6, Vector3(-40.4, 0, 0), Basis(-Z, Y, X), 0.5, 1)
	k.nail(iron, Vector3(-40.4, 118, 15.9), Z, 0.7)
	k.done()
	make_platen(black)
	make_bar(black)
	# coffin
	coffin = Wood.group(press, 0, 71, 70)
	var c := Joiner.new(coffin)
	c.timber(oak, Vector3(56, 3, 91), Vector3(0, 1.5, 12), {r = 0.4, amp = 0.1, seed = 2.0})   # the plank of the carriage
	for s in [-1.0, 1.0]:
		c.timber(oak, Vector3(3.6, 6.1, 70.6), Vector3(s * 27.9, 5.9, 0), {r = 0.4, amp = 0.05, seed = 5.0 + s})
		c.timber(oak, Vector3(52.4, 5.8, 3.5), Vector3(0, 5.8, s * 33.6), {r = 0.4, amp = 0.05, seed = 7.0 + s})
		for t in [-1.0, 1.0]:   # an iron plate over each corner, riveted
			c.timber(iron, Vector3(3.4, 0.35, 11), Vector3(s * 27.9, 9.0, t * 29.9), {r = 0.12, amp = 0.0, n = 1, k = 1}); c.timber(iron, Vector3(8, 0.35, 3.2), Vector3(s * 22.4, 9.0, t * 33.7), {r = 0.12, amp = 0.0, n = 1, k = 1})
			for z in [26.2, 33.4]: c.nail(iron, Vector3(s * 27.9, 9.1, t * z), Y, 0.42)
			c.nail(iron, Vector3(s * 20, 9.1, t * 33.7), Y, 0.42)
			# and one round each side of it, for the corners take every blow
			c.timber(iron, Vector3(0.4, 5.6, 11.5), Vector3(s * 29.85, 5.8, t * 29.8), {r = 0.12, amp = 0.0, n = 1, k = 1, along = 2}); c.timber(iron, Vector3(8.5, 5.6, 0.4), Vector3(s * 25.6, 5.8, t * 35.5), {r = 0.12, amp = 0.0, n = 1, k = 1, along = 0})
			for p in [[25.6, 3.8], [25.6, 7.6], [29.8, 5.7], [33.6, 3.8], [33.6, 7.6]]: c.nail(iron, Vector3(s * 30.0, p[1], t * p[0]), X * s, 0.75)
			for p in [[23.0, 3.8], [23.0, 7.6], [27.6, 5.7]]: c.nail(iron, Vector3(s * p[0], p[1], t * 35.65), Z * t, 0.75)
		# the joints the tympan turns on
		for q in 5: c.turn(iron, [Vector2(0, -0.82), Vector2(1.05, -0.8), Vector2(1.25, -0.5), Vector2(1.25, 0.5), Vector2(1.05, 0.8), Vector2(0, 0.82)], Vector3(s * 14 + (q - 2) * 1.7, 9.4, 33.8), Joiner.facing(X), 12, true)
		c.timber(iron, Vector3(8.2, 5.6, 0.4), Vector3(s * 14, 6.2, 35.5), {r = 0.15, amp = 0.0, n = 1, k = 1})
		for p in [[-2.9, 4.4], [2.9, 4.4], [0.0, 6.0], [-2.9, 7.6], [2.9, 7.6]]: c.nail(iron, Vector3(s * 14 + p[0], p[1], 35.65), Z, 0.65)
		# the gallows: two curved standards on sliding feet, and a round bar for the open tympan to lean on
		c.timber(oak, Vector3(4.4, 2.2, 21), Vector3(s * 17, 4.0, 46.6), {r = 0.4})
		c.strip(oak_v, Joiner.crom([Vector3(s * 17, 4.6, 42), Vector3(s * 17, 9, 45.6), Vector3(s * 17, 14, 49.6), Vector3(s * 17, 20, 50.2), Vector3(s * 17, 26, 47.0), Vector3(s * 17, 31, 44.6), Vector3(s * 17, 34.6, 45.4)], 4), X, 2.6, 3.8, 0.6)
	c.turn(oak_v, Joiner.shaped([[Vector2(0, 0), Vector2(0.8, 0.003), Vector2(1, 0.02), Vector2(0.75, 0.045)], [Vector2(0.75, 0.05), Vector2(0.8, 0.3), Vector2(0.8, 0.7), Vector2(0.75, 0.95)], [Vector2(0.75, 0.955), Vector2(1, 0.98), Vector2(0.8, 0.997), Vector2(0, 1)]], 1.75, -24, 24), Vector3(0, 34.3, 45.4), Joiner.facing(X), 12)
	c.done()
	Wood.box(coffin, 50, 1.6, 60, marble, 0, 4.6, 0)
	# two black marks on the near side: bring each to the white pointer under the platen's front edge
	for z in [1.0, 21.0]: Wood.box(coffin, 3.7, 0.5, 1.1, black, 27.9, 8.8, z, false)
	make_tympan()
	# the girths: straps from the drum under the rails to both ends of the carriage
	drum = Wood.group(press, 0, 62, 46)
	var dm := Wood.mat({tone = 0.9, lo = 0.02, side = 0.7})
	var dk := Joiner.new(drum); var over := Joiner.facing(X)
	dk.turn(dm, [Vector2(0, -7.4), Vector2(5.0, -7.4), Vector2(5.4, -7.0), Vector2(5.4, -6.4), Vector2(4.5, -6.0), Vector2(4.4, -0.7), Vector2(5.0, -0.5), Vector2(5.0, 0.5), Vector2(4.4, 0.7), Vector2(4.5, 6.0), Vector2(5.4, 6.4), Vector2(5.4, 7.0), Vector2(5.0, 7.4), Vector2(0, 7.4)], Vector3.ZERO, over, 24)
	for q in [-1.0, 1.0]:   # what is left of each strap goes round the barrel
		dk.turn(leather, [Vector2(4.4, q * 3.2 - 2.3), Vector2(4.8, q * 3.2 - 2.2), Vector2(4.8, q * 3.2 + 2.2), Vector2(4.4, q * 3.2 + 2.3)], Vector3.ZERO, over, 24, true)
		for z in [-1.2, 1.2]: dk.nail(iron, Vector3(q * 3.2 + z, q * 4.7, 0), Y * q, 0.5)
	dk.done()
	girths = [Wood.box(press, 4.4, 0.5, 100, leather, -3.2, 66.5, 0), Wood.box(press, 4.4, 0.5, 100, leather, 3.2, 66.5, 0)]
	rounce = Wood.group(press, 30, 62, 46)
	var rk := Joiner.new(rounce)
	rk.rod(iron, [Vector3(-60, 0, 0), Vector3(6.6, 0, 0)], 1.25, 10)
	rk.turn(iron, [Vector2(2.3, 3.6), Vector2(2.5, 4.0), Vector2(2.5, 6.0), Vector2(1.9, 6.6), Vector2(1.0, 6.7), Vector2(1.0, 7.4), Vector2(0, 7.5)], Vector3.ZERO, over, 12, true)
	rk.strip(worn, Joiner.crom([Vector3(5, 0, 0), Vector3(5, -3.6, 1.6), Vector3(5, -8, 2.7), Vector3(5, -12.6, 2.0), Vector3(5, -17, 0)], 4), X, 1.7, 2.7, 0.5)
	rk.turn(iron, [Vector2(0, 3.9), Vector2(1.7, 3.9), Vector2(1.9, 4.3), Vector2(1.9, 5.9), Vector2(1.6, 6.3)], Vector3(0, -17, 0), over, 12, true)
	rk.turn(handle, Joiner.crom([Vector2(1.5, 0), Vector2(1.9, 0.8), Vector2(2.4, 3.4), Vector2(2.6, 6.4), Vector2(2.3, 9.6), Vector2(2.4, 11.4), Vector2(1.7, 12.8), Vector2(0, 13)], 3), Vector3(6, -17, 0), over, 16)
	rk.done()
	make_ink_table()
	var arm := Wood.group(press, -41, 138, 14.2)   # an iron arm on the cheek holds the pressman's candle
	var ak := Joiner.new(arm)
	ak.timber(iron, Vector3(6, 9, 0.8), Vector3(0, 0, -0.7), {r = 0.25, along = 1, n = 1})
	for y in [-3.2, 3.2]: ak.nail(iron, Vector3(0, y, -0.3), Z, 0.6)
	ak.rod(iron, Joiner.crom([Vector3(0, 0, -0.6), Vector3(-0.8, -1.4, 3.6), Vector3(-3, -2, 7.4), Vector3(-6, -1.6, 9.4), Vector3(-8, 0, 9.8)], 4), 0.75, 8)
	ak.done()
	candle(arm, -8, 0, 9.8)

## Platen, pan, hose and the cords that hold them together: these go down together.
func make_platen(black: Material) -> void:
	var hemp := Wood.mat({tone = 0.95, lo = 0.05, side = 0.7, wob = 0.05, stuff = 32.0})
	platen = Wood.group(press)
	var Y := Vector3.UP; var k := Joiner.new(platen)
	k.timber(oak, Vector3(38, 4.4, 22.4), Vector3(0, 84.4, 0), {r = 0.35, amp = 0.0})
	k.cornice(oak, 18.6, 10.8, [Vector2(0, 0), Vector2(0, 0.9)] + Joiner.crom([Vector2(-0.6, 1.0), Vector2(-0.9, 1.7), Vector2(-2.2, 2.5), Vector2(-3.6, 2.8)], 3) + [Vector2(-3.8, 3.5), Vector2(-4.2, 3.7)], Vector3(0, 86.4, 0))
	# the pan the toe of the spindle turns in, and the spindle's shank coming down out of the hose
	k.timber(iron, Vector3(14, 0.7, 10), Vector3(0, 90.2, 0), {r = 0.25, amp = 0.0, n = 1})
	k.turn(iron, Joiner.crom([Vector2(4.6, 90.4), Vector2(3.4, 91.2), Vector2(3.3, 92.4), Vector2(4.5, 94.0), Vector2(5.0, 95.0)], 3) + [Vector2(4.5, 95.1), Vector2(3.4, 94.0), Vector2(1.6, 93.6)], Vector3.ZERO, Basis(), 20, true)
	k.turn(worn, [Vector2(0, 93.0), Vector2(1.6, 93.4), Vector2(2.6, 94.8), Vector2(3.3, 100.5)], Vector3.ZERO, Basis(), 16)
	# the hose: a square box of oak round the shank, one iron band at its foot and one at its head
	k.timber(oak_v, Vector3(14.8, 39, 14.8), Vector3(0, 118.4, 0), {r = 0.9, amp = 0.12, along = 1, n = 5})
	for y in [101.2, 135.4]:
		k.timber(iron, Vector3(15.7, 2.2, 15.7), Vector3(0, y, 0), {r = 0.45, amp = 0.05, along = 0, n = 1})
		for x in [-5.0, 5.0]: k.nail(iron, Vector3(x, y, 7.9), Vector3.BACK, 0.5)
	# the slot for the key that keeps the spindle's neck in the hose
	k.timber(black, Vector3(9.6, 2.6, 0.3), Vector3(0, 129.4, 7.45), {r = 0.1, amp = 0.0, n = 1, k = 1})
	k.timber(iron, Vector3(8.0, 1.5, 1.6), Vector3(-0.5, 129.0, 7.7), {r = 0.4, n = 1})
	# hooks on the hose and on the platen, laced together with whipcord
	for s in [-1.0, 1.0]:
		for t in [-1.0, 1.0]:
			k.rod(iron, Joiner.crom([Vector3(s * 7.2, 101.2, t * 7.2), Vector3(s * 9.4, 101.4, t * 8.0), Vector3(s * 11.2, 100.0, t * 8.5), Vector3(s * 11.8, 98.4, t * 8.7), Vector3(s * 12.7, 98.8, t * 8.9), Vector3(s * 12.8, 100.0, t * 9.0)], 3), [1.0, 0.95, 0.9, 0.85, 0.8, 0.8, 0.8, 0.75, 0.75, 0.7, 0.7, 0.65, 0.6, 0.55, 0.5, 0.4], 7)
			k.rod(iron, Joiner.crom([Vector3(s * 15.6, 87.6, t * 8.0), Vector3(s * 15.6, 91.0, t * 8.0), Vector3(s * 15.2, 92.6, t * 8.0), Vector3(s * 14.2, 92.8, t * 8.0), Vector3(s * 13.8, 91.6, t * 8.0)], 3), 0.5, 7)
			k.turn(iron, [Vector2(1.5, 0), Vector2(1.2, 0.5), Vector2(0, 0.7)], Vector3(s * 15.6, 89.6, t * 8.0), Basis(), 10, true)
			for q in 4: k.rod(hemp, [Vector3(s * (11.3 + q * 0.35), 98.8, t * (8.4 + q * 0.25)), Vector3(s * (14.6 - q * 0.1), 92.2, t * (7.5 + q * 0.35))], 0.26, 5)
			k.rod(hemp, Joiner.crom([Vector3(s * 12.3, 95.2, t * 7.7), Vector3(s * 14.1, 95.6, t * 8.2), Vector3(s * 13.8, 95.3, t * 9.2), Vector3(s * 12.2, 95.8, t * 8.7), Vector3(s * 12.4, 96.2, t * 7.7), Vector3(s * 14.0, 96.4, t * 8.2)], 2), 0.28, 5)
	k.done()

## The spindle with its worms, its swelling eye, and the bar through it.
func make_bar(_black: Material) -> void:
	bar = Wood.group(press, 0, 143, 0)
	var Z := Vector3.BACK; var k := Joiner.new(bar)
	for m in [oak_v, worn]:   # a screw of wood, until the smith makes one of iron
		var one := Wood.group(bar); var kk := Joiner.new(one); kk.worms(m, 4.5, 1.0, 8.4, 4, 6.6, 18.5); kk.done(); screws.append(one)
	screw(false)
	k.turn(worn, [Vector2(5.4, -5.2), Vector2(6.2, -5.0), Vector2(6.4, -4.4), Vector2(6.2, -3.9), Vector2(5.0, -3.7)] + Joiner.crom([Vector2(4.8, -3.4), Vector2(5.9, -1.8), Vector2(6.6, 0.4), Vector2(6.3, 2.8), Vector2(5.2, 4.8)], 3) + Joiner.crom([Vector2(5.3, 5.0), Vector2(5.8, 5.5), Vector2(5.3, 6.1)], 2) + [Vector2(4.4, 6.3), Vector2(3.4, 7.0)], Vector3.ZERO, Basis(), 36, true)
	# the bar: forged iron, square where it goes through, bowed to come to the hand, with an eared nut behind
	k.timber(iron, Vector3(3.4, 3.4, 15.5), Vector3(0, 0, 0.6), {r = 0.5, amp = 0.05, n = 1})
	k.timber(iron, Vector3(5.6, 5.6, 1.9), Vector3(0, 0, 7.4), {r = 0.7, amp = 0.05, along = 0, n = 1})
	k.eared(iron, Vector3(0, 0, -6.4), -Z, Vector3(0.94, 0.34, 0), 1.15)
	var way := Joiner.crom([Vector3(0, 0, 7.6), Vector3(0, 0.5, 13), Vector3(0.1, 0.2, 19), Vector3(0.5, -2.6, 25), Vector3(1.0, -7.4, 30.5), Vector3(1.5, -11.0, 36.5), Vector3(1.8, -12.2, 43), Vector3(2, -11.4, 49.5), Vector3(2, -10.2, 55), Vector3(2, -10, 60)], 4)
	var thick := []
	for i in way.size(): thick.append(lerpf(2.0, 1.45, smoothstep(0.0, 0.3, float(i) / way.size())))
	k.rod(worn, way, thick, 10)
	k.turn(iron, [Vector2(2.2, 0), Vector2(3.1, 0.2), Vector2(3.2, 1.0), Vector2(3.0, 1.7)], Vector3(2, -10, 53.4), Joiner.facing(Z), 16, true)
	k.turn(handle, Joiner.crom([Vector2(2.9, 0), Vector2(3.35, 1.4), Vector2(3.5, 6), Vector2(3.2, 14), Vector2(2.7, 22), Vector2(2.45, 27), Vector2(2.1, 29.2), Vector2(0, 30)], 3), Vector3(2, -10, 54.6), Joiner.facing(Z), 20)
	k.done()

func screw(of_iron: bool) -> void: screws[0].visible = not of_iron; screws[1].visible = of_iron

## The table for the ink, on the far side: a thick old top on four turned legs, railed on three sides, and the two balls.
func make_ink_table() -> void:
	var ib := Wood.group(press, inkblock.x, 0, inkblock.z)
	var X := Vector3.RIGHT; var Y := Vector3.UP; var Z := Vector3.BACK
	var k := Joiner.new(ib)
	# the top: two planks that have shrunk apart a little and gone hollow
	for t in [-1.0, 1.0]:
		k.timber(oak, Vector3(48, 6.0, 20.9), Vector3(-1, 76.6, t * 10.6), {r = 0.95, amp = 0.35, sag = 0.4, n = 5, seed = 21.0 + t * 4.0})
		for s in [-1.0, 1.0]: k.pin(oak_v, Vector3(s * 18.6 - 1, 79.0, t * 13.6), Y, 0.9, 0.7)
	for s in [-1.0, 1.0]:
		for t in [-1.0, 1.0]:
			var a := Vector3(s * 17.4 - 1, 0, t * 14.6)
			k.timber(oak_v, Vector3(6.6, 13.2, 6.6), a + Y * 67.0, {r = 0.6, along = 1, n = 2, seed = s + 3.0 * t})
			k.turn(oak_v, Joiner.baluster(3.7 + 0.12 * s * t, 21, 60.4), a, Basis(), 16)
			k.timber(oak_v, Vector3(6.4, 9.6, 6.4), a + Y * 16.4, {r = 0.7, along = 1, n = 1, seed = 2.0 * s + t})
			k.turn(oak_v, Joiner.crom([Vector2(0, 0), Vector2(2.0, 0), Vector2(2.9, 1.2), Vector2(3.4, 3.6), Vector2(3.0, 6.2), Vector2(1.9, 8.4), Vector2(2.0, 9.4), Vector2(2.9, 10.6), Vector2(2.9, 11.8)], 2), a, Basis(), 18)
			for y in [65.0, 16.6]: k.pin(oak, a + Vector3(s * 3.2, y, 0.8 * t), X * s, 0.65, 0.5); k.pin(oak, a + Vector3(-0.8 * s, y + 1.6, t * 3.2), Z * t, 0.65, 0.5)
	for s in [-1.0, 1.0]:   # rails under the top, their lower edge cut to a bow, and stretchers worn by feet
		var low := [Vector2(13.6, 73.6), Vector2(-13.6, 73.6), Vector2(-13.6, 63.4)] + Joiner.crom([Vector2(-11.4, 63.6), Vector2(-10.0, 65.4), Vector2(-5, 67.2), Vector2(0, 67.8), Vector2(5, 67.2), Vector2(10.0, 65.4), Vector2(11.4, 63.6)], 3) + [Vector2(13.6, 63.4)]
		k.cutout(oak, low, 2.4, Vector3(-1, 0, s * 15.6), Basis(), 0.35, 0)
		var short := []
		for v in low: short.append(Vector2(v.x * 0.82, v.y))
		k.cutout(oak, short, 2.4, Vector3(s * 18.4 - 1, 0, 0), Basis(-Z, Y, X), 0.35, 2)
		k.timber(oak, Vector3(28.6, 4.6, 3.6), Vector3(-1, 16.4, s * 14.6), {r = 0.8, sag = -0.25, seed = 31.0 + s}); k.timber(oak, Vector3(3.6, 4.6, 23), Vector3(s * 17.4 - 1, 16.4, 0), {r = 0.8, sag = -0.2, seed = 35.0 + s})
	Wood.box(ib, 34, 0.6, 30, marble, 0, 79.8, 0)
	# the ledge round it: whole behind, sloping down at the open side
	k.timber(oak, Vector3(1.8, 7.4, 35.6), Vector3(-18.2, 82.4, 0), {r = 0.5, amp = 0.12})
	for s in [-1.0, 1.0]:
		k.cutout(oak, [Vector2(-18.8, 78.8), Vector2(20, 78.8), Vector2(20, 80.4)] + Joiner.crom([Vector2(19.4, 81.2), Vector2(16, 82.0), Vector2(12.6, 84.2), Vector2(8.6, 85.8)], 3) + [Vector2(-18.8, 86.2)], 1.7, Vector3(0, 0, s * 16.6), Basis(), 0.4, 0)
		for x in [-15.0, 0.0, 14.0]: k.nail(iron, Vector3(x, 80.6, s * 17.4), Z * s, 0.4)
		k.nail(iron, Vector3(-19.1, 82, s * 12), -X, 0.4)
	k.done()
	# the ink: a black pool in the far corner, rubbed out thin before it, and dabs where the balls have been
	var ink_ := ink_m; var q := Joiner.new(ib)
	pool_m = Wood.mat({shader = preload("res://shaders/ink.gdshader"), seed = 3.0}); pool_m.set_shader_parameter("pool", true)
	var lies := Wood.plane(ib, 33.0, 29.0, pool_m, 0, 80.14, 0, 64); lies.get_child(0).queue_free()   # its thickness is in the shader
	# the brayer that rubs it out, and the slice it is taken up with
	q.turn(oak_v, Joiner.crom([Vector2(0, 0), Vector2(3.4, 0), Vector2(3.5, 1.6), Vector2(2.4, 3.2), Vector2(1.5, 5.0), Vector2(1.4, 8.0), Vector2(2.1, 10.2), Vector2(1.6, 11.8), Vector2(0, 12.2)], 3), Vector3(-11.5, 80.9, 9.5), Basis(), 16)
	q.turn(ink_, [Vector2(3.55, 0), Vector2(3.65, 1.3)], Vector3(-11.5, 80.8, 9.5), Basis(), 16)
	var sl := Basis(Y, 0.5); q.timber(iron, Vector3(10, 0.3, 8), Vector3(14.5, 80.7, -10), {rot = sl, r = 0.1, n = 2}); q.timber(oak, Vector3(15, 1.6, 1.8), Vector3(14.5, 81.4, -10) + sl * Vector3(11, 0.4, 0), {rot = sl, r = 0.6, n = 1})
	# on a board across the stretchers: a glazed pot of ink with a stick in it, a jug of linseed oil, a rag
	q.timber(oak, Vector3(31, 1.6, 27), Vector3(-1, 19.6, 0), {r = 0.3, amp = 0.15, n = 3})
	q.turn(brass, Joiner.crom([Vector2(0, 20.4), Vector2(5.0, 20.4), Vector2(6.4, 24), Vector2(6.6, 28), Vector2(5.6, 32), Vector2(5.9, 33.4), Vector2(5.4, 33.5), Vector2(5.0, 32)], 2), Vector3(-8, 0, -3), Basis(), 18); q.turn(ink_, [Vector2(5.2, 32), Vector2(0, 32)], Vector3(-8, 0, -3), Basis(), 18); q.rod(oak, [Vector3(-7, 26, -3), Vector3(-1.6, 45, -5)], 0.7, 6)
	q.turn(iron, Joiner.crom([Vector2(0, 20.4), Vector2(3.6, 20.4), Vector2(4.8, 24), Vector2(4.4, 28), Vector2(2.2, 32), Vector2(2.0, 35), Vector2(2.6, 36)], 2), Vector3(8, 0, 4), Basis(), 16); q.rod(iron, Joiner.crom([Vector3(10, 34.6, 4), Vector3(13.4, 34, 4), Vector3(14.2, 30, 4), Vector3(12.6, 26, 4)], 3), 0.5, 6)
	q.done()
	balls = Wood.group(self, -78, 81, 72)
	for s in [-1, 1]:
		var b := Wood.group(balls, 0, 0, s * 6.6)
		ink_ball(b, s)
		b.rotation.x = s * 0.16
		ball.append(b)

const PLEATS := 16
## One ball: sheepskin stuffed with wool, drawn up in pleats over the rim of a turned stock and nailed there.
func ink_ball(b: Node3D, s: int) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := Joiner.crom([Vector2(0.0, 0.0), Vector2(2.4, 0.12), Vector2(4.6, 0.9), Vector2(6.2, 2.7), Vector2(6.75, 4.7), Vector2(6.4, 6.3), Vector2(5.85, 7.4), Vector2(5.75, 8.0), Vector2(5.95, 8.7)], 2)
	var far := [0.0]
	for i in side.size() - 1: far.append(far[i] + side[i].distance_to(side[i + 1]))
	var whole: float = far[-1]; var n := PLEATS * 4
	var place := func(d: float, t: float) -> Vector3:   # d cm up the side, t round
		d = clampf(d, 0.0, whole)
		var i := 0
		while i < side.size() - 2 and far[i + 1] < d: i += 1
		var p: Vector2 = side[i].lerp(side[i + 1], (d - far[i]) / (far[i + 1] - far[i]))
		var up := smoothstep(0.56, 0.90, d / whole)                              # pleats run out over the belly
		var fold := pow(absf(sin(t * PLEATS / 2.0 + 0.35 * sin(t * 3.0 + s))), 0.7)     # sharp valleys at the nails
		var lump := 0.16 * sin(t * 2.0 + s) + 0.10 * sin(t * 5.0 + d * 0.8 + s * 2.0)  # the wool never lies even
		var r := p.x + (up * (fold - 0.72) * 0.85 + lump * smoothstep(0.1, 0.4, d / whole))
		var y := p.y + (0.45 * (fold - 0.5) + 0.25 * sin(t * 3.0 + s)) * smoothstep(0.93, 1.0, d / whole)
		return Vector3(cos(t) * r, y, sin(t) * r)
	var pt := func(i: int, j: int) -> Array:
		var d: float = far[i]; var t := TAU * j / n
		var no: Vector3 = (place.call(d, t + 0.02) - place.call(d, t - 0.02)).cross(place.call(minf(d + 0.12, whole), t) - place.call(maxf(d - 0.12, 0.02), t)).normalized()
		if d < 0.3: no = Vector3.DOWN
		var p: Vector3 = place.call(d, t)
		if no.dot(p - Vector3(0, 5, 0)) < 0: no = -no
		return [p, no, Vector2(d, 0)]
	for i in side.size() - 1:
		for j in n: Joiner.quad(st, pt.call(i, j), pt.call(i, j + 1), pt.call(i + 1, j + 1), pt.call(i + 1, j))
	st.index(); Wood.add(b, st.commit(), Wood.turned(Wood.mat({tone = 0.9, ang = 0.8, lo = -0.08, side = 0.85, turn = 0.5, wob = 0.1, seed = s + 2.0, stuff = 35.0}), 6.6, false, true))
	var k := Joiner.new(b)
	k.turn(ink_m, Joiner.crom([Vector2(0, -0.12), Vector2(2.5, 0.0), Vector2(4.8, 0.75), Vector2(6.45, 2.6), Vector2(6.75, 3.4)], 3), Vector3.ZERO, Basis(), 28)   # the face, black with ink
	k.turn(Wood.mat({tone = 0.7, wob = 0.05, lo = -0.05, side = 0.75}), Joiner.crom([Vector2(5.5, 7.4), Vector2(5.4, 8.6), Vector2(4.4, 9.8), Vector2(2.7, 11.0), Vector2(1.7, 12.6), Vector2(1.45, 14.6), Vector2(1.5, 16.6), Vector2(1.9, 18.0), Vector2(2.6, 19.4), Vector2(2.8, 20.9), Vector2(2.3, 22.3), Vector2(1.1, 23.0), Vector2(0, 23.1)], 2), Vector3.ZERO, Basis(), 16)
	for q in PLEATS:
		var t := TAU * q / PLEATS; t -= 0.35 * sin(t * 3.0 + s) * 2.0 / PLEATS
		var p: Vector3 = place.call(whole * 0.89, t); var o := Vector3(cos(t), 0.1, sin(t))
		k.nail(iron, p, o, 0.62)
	k.done()

## Straight oak from the head of the press to the wall and the side of the house, so that it cannot start or tremble;
## and the stay that the open frisket leans on, hung from the beams.
func braces() -> void:
	var k := Joiner.new(self); var Y := Vector3.UP; var Z := Vector3.BACK
	for s in [-1.0, 1.0]:
		k.timber(oak_d, Vector3(12.5, 12, 134), Vector3(s * 41.9, 217, -80), {r = 1.1, amp = 0.25, n = 6, seed = 40.0 + s})
		k.timber(oak, Vector3(17, 17, 3), Vector3(s * 41.9, 217, -146), {r = 0.6})
	var a := Vector3(-48, 212, 2); var b := Vector3(-229, 156, -108); var d := b - a
	var up_ := Vector3(50, 176, -9); var to_ := Vector3(94, 231, -9); k.timber(oak_v, Vector3(9, up_.distance_to(to_) + 6, 8.4), (up_ + to_) / 2, {r = 0.9, amp = 0.25, n = 5, along = 1, rot = Joiner.facing(to_ - up_), seed = 51.0})   # from the near cheek up to a beam
	k.pin(iron, Vector3(57, 185, -4.6), Z, 1.2, 0.6); k.pin(iron, Vector3(88, 224, -4.6), Z, 1.2, 0.6)
	k.timber(oak, Vector3(d.length(), 11.5, 11.5), (a + b) / 2, {r = 1.0, amp = 0.25, n = 7, rot = Basis(Quaternion(Vector3.LEFT, d.normalized())), seed = 47.0}); k.timber(oak, Vector3(3, 24, 18), Vector3(-228.6, 156, -108), {r = 0.6})
	k.timber(oak, Vector3(88, 3.4, 6), Vector3(-15, 226.4, 161.5), {r = 0.5}); k.timber(oak_v, Vector3(6, 58, 3), Vector3(0, 197, 160.8), {r = 0.5, sag = 0.3})
	for x in [-52.0, 22.0]: k.pin(iron, Vector3(x, 226, 164.6), Z, 0.8, 0.4)
	k.pin(iron, Vector3(0, 222, 162.4), Z, 0.7, 0.4)
	k.done()

const SLABS := 12         # as many half-reams as a heap can show
## The paper bench at the tympan's end, a little off the square: white paper nearest the press-man, printed beyond it.
func make_bench() -> void:
	var g := Wood.group(self, 13, 0, 182); g.rotation.y = 0.26; var k := Joiner.new(g)
	for t in [-1.0, 1.0]: k.timber(oak, Vector3(89.6, 4.4, 26), Vector3(0, 72.8, t * 13.2), {r = 0.8, amp = 0.25, sag = 0.3, n = 6, seed = 50.0 + t})
	for s in [-1.0, 1.0]:
		k.timber(oak, Vector3(5.0, 4.8, 53.4), Vector3(s * 47.4, 72.8, 0), {r = 0.8, amp = 0.2, seed = 57.0 + s})   # a cleat across each end keeps the boards flat; they have shrunk since, and it stands proud
		for t in [-1.0, 1.0]:
			for z in [6.0, 20.0]: k.pin(oak_v, Vector3(s * 47.4, 75.0, t * z), Vector3.UP, 0.8, 0.5)
			k.leg(oak_v, oak, Vector3(s * 41, 0, t * 19.6), 70.6, 6.6, Vector3(s, 0, t), 60.0 + s + 3.0 * t)
		k.timber(oak, Vector3(3.8, 5, 34), Vector3(s * 41, 14.5, 0), {r = 0.8, sag = -0.2, seed = 65.0 + s}); k.apron(oak, 33.0, 10.0, 2.6, Vector3(s * 41.6, 70.6, 0), Basis(-Vector3.BACK, Vector3.UP, Vector3.RIGHT), 2)
		k.apron(oak, 76.0, 11.0, 2.6, Vector3(0, 70.6, s * 20.2))
		# the long stretcher goes through the short ones, and is drawn tight by a key
		k.timber(oak_v, Vector3(1.9, 11.0, 2.0), Vector3(s * 45.0, 15.0, 0.2), {r = 0.35, along = 1, n = 1, rot = Basis(Vector3.RIGHT, 0.06 * s)})
		k.timber(oak, Vector3(40, 1.6, 49), Vector3(s * 23.5, 75.8, 0), {r = 0.3, amp = 0.1})   # the boards the heaps stand on
	k.timber(oak, Vector3(97, 3.4, 5.4), Vector3(0, 14.5, 0), {r = 0.6, sag = 0.4, seed = 68.0}); k.done()
	white = heap_of(g, 23.5); top_blank = Wood.plane(white, SHEET.x, SHEET.y, pale, 0, 0.2, 0, 2); done = heap_of(g, -23.5)
	top_sheet = Wood.plane(done, SHEET.x, SHEET.y, pale, 0, 0.2, 0, 2)
	set_heaps(8, 0)

func heap_of(g: Node3D, x: float) -> Node3D:
	var h := Wood.group(g, x, 76.6, 0); var r := RandomNumberGenerator.new(); r.seed = int(x * 10); var edge := Wood.mat({tone = 1.5, ang = 0.0, lo = -0.15, side = 0.62, turn = 1.57, wob = 0.15})
	for i in SLABS:
		var one := Wood.group(h, r.randf_range(-0.5, 0.5), i * 1.9, r.randf_range(-0.6, 0.6)); one.rotation.y = r.randf_range(-0.025, 0.025)
		var k := Joiner.new(one); k.timber(edge, Vector3(SHEET.x, 1.9, SHEET.y), Vector3(0, 0.95, 0), {r = 0.12, amp = 0.12, n = 5, along = 2, seed = i * 1.7})
		if i % 2: k.timber(pale, Vector3(3.6, 0.1, 5), Vector3(-17.6, 1.9, 20.5 - (i % 3)), {rot = Basis(Vector3.BACK, 0.5), r = 0.03, n = 1, k = 1})   # a corner turned down marks each token
		k.done()
	return h

## How many half-reams stand on each heap.
func set_heaps(w: int, d: int) -> void:
	for p in [[white, w], [done, d]]:
		for i in SLABS: p[0].get_child(i).visible = i < p[1]
	top_blank.visible = w > 0; top_blank.position.y = (mini(w, SLABS) * 1.9 + 0.15) * Wood.CM
	top_sheet.visible = d > 0; top_sheet.position.y = (mini(d, SLABS) * 1.9 + 0.15) * Wood.CM

func make_tympan() -> void:
	tympan = Wood.group(coffin, 0, 9.4, 33)
	var f := Wood.mat({wood = true, tone = 0.8})
	var X := Vector3.RIGHT; var k := Joiner.new(tympan)
	for s in [-1.0, 1.0]:
		k.timber(f, Vector3(2.6, 1.6, 60), Vector3(s * 23, 0, -31), {r = 0.3, amp = 0.05, seed = s})
		# iron: the joints on the coffin, the corner sockets of the thin end, the joints of the frisket
		k.timber(iron, Vector3(2.6, 0.5, 4.2), Vector3(s * 18.4, 0.85, -2.2), {r = 0.15, amp = 0.0, n = 1, k = 1})
		k.turn(iron, [Vector2(0, -1.6), Vector2(0.8, -1.6), Vector2(0.8, 1.6), Vector2(0, 1.6)], Vector3(s * 18.4, 0, 0.1), Joiner.facing(X), 10, true)
		k.timber(iron, Vector3(3.2, 2.0, 3.6), Vector3(s * 23, 0, -59.6), {r = 0.3, amp = 0.0, n = 1})
		k.turn(iron, [Vector2(0, -1.8), Vector2(0.65, -1.8), Vector2(0.65, 1.8), Vector2(0, 1.8)], Vector3(s * 14, -0.5, -61.4), Joiner.facing(X), 8, true)
		for z in [-1.4, -3.2]: k.nail(iron, Vector3(s * 18.4, 1.1, z), Vector3.UP, 0.35)
		for z in [-15.0, -46.0]: k.timber(iron, Vector3(2.8, 0.3, 4.4), Vector3(s * 23, 1.0, z), {r = 0.1, amp = 0.0, n = 1, k = 1}); k.eared(iron, Vector3(s * 23, 1.1, z), Vector3.UP, Vector3(0, 0, 1), 0.55)   # winged nuts, that hold the inner tympan in the outer
	k.timber(f, Vector3(43.6, 1.6, 2.6), Vector3(0, 0, -2), {r = 0.3, amp = 0.05}); k.timber(iron, Vector3(48, 1.2, 1.4), Vector3(0, 0, -61), {r = 0.3, amp = 0.0, n = 1})
	k.done()
	Wood.box(tympan, 45, 0.5, 58, vellum, 0, 0.2, -31)
	k = Joiner.new(tympan)   # the skin is lapped over the frame and tacked; the blankets show at the open edge
	for s in [-1.0, 1.0]:
		k.timber(vellum, Vector3(2.0, 0.25, 55), Vector3(s * 22.7, 0.95, -31), {r = 0.08, amp = 0.08, n = 8, k = 1, along = 2})
		for i in 9: k.nail(iron, Vector3(s * 23.1, 1.05, -6.0 - i * 6.2), Vector3.UP, 0.32)
	k.done()
	# the tympan sheet: a creased sheet pasted down to show where the paper goes
	var t := Wood.box(tympan, SHEET.x, 0.12, SHEET.y, Wood.mat({tone = 0.32, ang = 0.2, wob = 0.2, stuff = 32.0}), 0, -0.2, -33)
	t.name = "Standing"
	k = Joiner.new(tympan)   # the points that hold the paper: a spur on a thin plate, screwed to the frame
	for s in [-1.0, 1.0]:
		k.timber(iron, Vector3(8.0, 0.2, 1.3), Vector3(s * 19.4, -0.5, -33), {r = 0.06, amp = 0.0, n = 1, k = 1}); k.turn(iron, [Vector2(0.36, 0), Vector2(0.2, 0.5), Vector2(0, 1.3)], Vector3(s * 16.2, -0.4, -33), Joiner.facing(-Vector3.UP), 8); k.eared(iron, Vector3(s * 23, -0.8, -33), -Vector3.UP, X, 0.32)
	k.done()
	frisket = Wood.group(tympan, 0, -0.9, -61); k = Joiner.new(frisket)
	for s in [-1.0, 1.0]:
		k.timber(iron, Vector3(1.2, 0.6, 58), Vector3(s * 22, 0, 29), {r = 0.2, amp = 0.04, n = 3, along = 2})
		k.turn(iron, [Vector2(0, -1.4), Vector2(0.75, -1.4), Vector2(0.75, 1.4), Vector2(0, 1.4)], Vector3(s * 18, 0, 0.2), Joiner.facing(X), 8, true)
	k.timber(iron, Vector3(45, 0.6, 1.2), Vector3(0, 0, 58), {r = 0.2, amp = 0.04, n = 3}); k.timber(iron, Vector3(45, 0.6, 1.2), Vector3(0, 0, 0.6), {r = 0.2, amp = 0.04, n = 3})
	k.turn(iron, [Vector2(0, 0), Vector2(1.4, 0.1), Vector2(1.5, 0.5), Vector2(0, 0.7)], Vector3(12, 0, 59.6), Basis(), 10, true)   # the thumb-piece it is thrown up by
	# parchment with the page cut out of it, so that only the type can touch the sheet
	var pch := vellum.duplicate(); pch.set_shader_parameter("seed", 1.0)
	var m := (PAGE + Vector2(2, 2)); var hd := 28 - m.y / 2
	for s in [-1, 1]: Wood.box(frisket, 22 - m.x / 2, 0.2, 57, pch, s * (m.x / 2 + (22 - m.x / 2) / 2), 0, 29)
	Wood.box(frisket, m.x, 0.2, hd, pch, 0, 0, hd / 2)
	Wood.box(frisket, m.x, 0.2, 57 - hd - m.y, pch, 0, 0, hd + m.y + (57 - hd - m.y) / 2)
	k.done()

func open_tympan(t: float) -> void: tympan.rotation.x = lerpf(0.0, deg_to_rad(112), t)
## It turns on the side of the press-man, over the sheet. Turned the other way it went through the tympan, and blinked as it settled.
func open_frisket(t: float) -> void: frisket.rotation.x = lerpf(0.0, deg_to_rad(192), t)

func sort(p: Node3D, ch: String, m_body: Material, m_face: Material) -> Node3D:
	var g := Wood.group(p)
	Wood.box(g, 4.6, 3.0, 6.4, m_body, 0, 1.5, 0)
	var f := Wood.glyph(g, ch, 6.0, 0.5, m_face, roman)
	f.rotation.x = -PI / 2
	f.position = Vector3(0, 3.2, 0) * Wood.CM
	return g

func case_cell(i: int) -> Vector3: return Cases.cell(i)

func make_lines() -> void:
	line_g = Wood.group(self)
	for z in [-70, 190]:
		Wood.tube(line_g, [Vector3(-196 if z < 0 else -230, 213, z), Vector3(50, 208, z), Vector3(338, 214, z)], 0.45, pale, 6)

## Bends the quire: h gives the height of its underside, in cm, at each of its ribs.
func bend_quire(h: PackedFloat32Array) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := h.size() - 1; var w := SHEET.y * 0.72; var d := SHEET.x / 2.0; var th := 1.4
	var quad := func(a: Vector3, b: Vector3, c: Vector3, e: Vector3) -> void:
		var no := (c - a).cross(b - a).normalized()
		for v in [a, b, c, a, c, e]: st.set_normal(no); st.add_vertex(v * Wood.CM)
	for i in n:
		var x0 := -w / 2 + w * i / n; var x1 := -w / 2 + w * (i + 1) / n
		var a := h[i]; var b := h[i + 1]
		quad.call(Vector3(x0, a + th, -d), Vector3(x1, b + th, -d), Vector3(x1, b + th, d), Vector3(x0, a + th, d))
		quad.call(Vector3(x0, a, d), Vector3(x0, a + th, d), Vector3(x1, b + th, d), Vector3(x1, b, d))
		quad.call(Vector3(x0, a, -d), Vector3(x0, a + th, -d), Vector3(x1, b + th, -d), Vector3(x1, b, -d))
	for e in [[-w / 2, h[0]], [w / 2, h[n]]]:
		quad.call(Vector3(e[0], e[1], -d), Vector3(e[0], e[1] + th, -d), Vector3(e[0], e[1] + th, d), Vector3(e[0], e[1], d))
	var m := st.commit()
	quire_m.mesh = m; (quire_m.get_child(0) as MeshInstance3D).mesh = m

## Where the brush lies when nobody holds it.
func lay_brush() -> void: brush.position = Vector3(30, 65.2, 10) * Wood.CM; brush.rotation = Vector3(0, 0.12, 0)

## A ball has been set down in the ink and lifted: its print stands there, and slowly runs together again.
var pool_m: ShaderMaterial; var prints: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]; var next_print := 0
func print_ink(x: float, z: float) -> void:
	var i := next_print; next_print = (next_print + 1) % 6
	create_tween().tween_method(func(f: float): prints[i] = Vector3(x, z, f); pool_m.set_shader_parameter("prints", prints), 1.0, 0.0, 7.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

## Something goes through the water of one trough, which then slowly comes to rest.
func stir(which: String) -> void:
	if stirs.has(which): stirs[which].kill()
	var m: ShaderMaterial = waters[which]; m.set_shader_parameter("stirred", 1.0)
	stirs[which] = create_tween(); stirs[which].tween_method(func(v: float): m.set_shader_parameter("stirred", v), 1.0, 0.0, 2.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)

## A ring spreading on the water, or a drop falling into it.
func ripple(x: float, z: float) -> void:
	stir("wet")
	var pts := []
	for i in 25: pts.append(Vector3(cos(i / 24.0 * TAU), 0, sin(i / 24.0 * TAU)) * 10)
	var r := Wood.tube(water, pts, 0.22, Wood.mat({tone = 0.0}), 5)
	r.position = Vector3(clampf(x, -18, 18), 0, clampf(z, -9, 9)) * Wood.CM
	r.scale = Vector3(0.15, 1, 0.15)
	var tw := create_tween()
	tw.tween_property(r, "scale", Vector3(1, 0.3, 1), 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(r.queue_free)
func drip(x: float, y: float) -> void:
	var d := Wood.cyl(water, 0.1, 0.5, 1.6, Wood.mat({tone = 0.0}), x, y - 81.3, randf_range(-14, 14), 6)
	var tw := create_tween()
	tw.tween_property(d, "position:y", 0.0, 0.16).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(d.queue_free)
	if absf(x) < 28: tw.tween_callback(ripple.bind(x, 0.0))
static func cask(p: Node3D, x: float, y: float, z: float, r: float, h: float) -> void:
	var g := Wood.group(p, x, y, z)
	var pr := []
	for i in 13: var t := i / 12.0; pr.append(Vector2(r * (0.82 + 0.18 * sin(t * PI)), h * t))
	pr.append(Vector2(r * 0.76, h)); pr.append(Vector2(r * 0.76, h - 3)); pr.append(Vector2(0, h - 3))
	Wood.lathe(g, pr, Wood.mat({tone = 0.85, wob = 0.15, grain = 5, axial = true, pieces = 16.0, lo = 0.06, side = 0.56, cross_from = 0.66}), 0, 0, 0, 56)
	var hoop := Wood.mat({tone = 0.5, wob = 0.05, lo = 0.12, side = 0.70})
	for t in [0.1, 0.26, 0.74, 0.9]:
		var rr: float = r * (0.82 + 0.18 * sin(t * PI)) + 0.8
		Wood.cyl(g, rr, rr, 3.2, hoop, 0, h * t, 0, 56)

func surf(f: Callable, nu: int, nv: int, m: Material, x: float, y: float, z: float, cm := Vector2(34, 45), page := false) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in nu:
		for j in nv:
			for q in [[0,0],[1,0],[1,1],[0,0],[1,1],[0,1]]:
				var a := float(i + q[0]) / nu; var b := float(j + q[1]) / nv
				var p: Vector3 = f.call(a, b)
				var n: Vector3 = (f.call(a, b + 0.01) - p).cross(f.call(a + 0.01, b) - p).normalized()
				st.set_normal(n); st.set_uv(Vector2(a, b) if page else Vector2(b * cm.y, a * cm.x)); st.add_vertex(p * Wood.CM)
	return Wood.add(self, st.commit(), m, Vector3(x, y, z))

func sheet_over(on: Node3D, x: float, y: float, z: float, i: int, m: Material) -> void:
	var f := func(a: float, b: float) -> Vector3:
		var t := (b - 0.44) * 45.0
		var side := 1.0 if t > 0 else -1.0
		var d := absf(t)
		return Vector3((a - 0.5) * 34 + sin(i * 2.1) * d * 0.05, -d, side * (0.8 + sqrt(d) * 0.7 + 1.6 * sin(a * 5.0 + i) * d / 25.0))
	surf(f, 8, 12, m, x, y, z, SHEET, true).reparent(on)
