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
var lead: ShaderMaterial; var lead_face: ShaderMaterial
var forme_m: ShaderMaterial

var case_g: Node3D; var stick: Node3D
var stone_g: Node3D; var forme: Node3D; var quoins := []
var wet_g: Node3D; var quire: Node3D; var quire_m: MeshInstance3D; var quire_ink: ShaderMaterial; var heap: Node3D
var press: Node3D; var coffin: Node3D; var tympan: Node3D; var frisket: Node3D
var platen: Node3D; var bar: Node3D; var rounce: Node3D; var balls: Node3D
var inkblock := Vector3(-78, 80, 72)
var wash_g: Node3D; var brush: Node3D
var line_g: Node3D
var drum: Node3D; var girths := []; var mallet: Node3D; var water: Node3D; var ball := []; var page_g: Node3D; var tub: Node3D
var flames := []

func _ready() -> void:
	oak = Wood.mat({wood = true, tone = 0.8, wob = 0.5})
	oak_v = Wood.mat({wood = true, tone = 0.8, wob = 0.5, seed = 3.0})
	oak_d = Wood.mat({wood = true, tone = 0.5, lo = 0.36, wob = 0.5, seed = 5.0})
	iron = Wood.mat({square = true, tone = 0.62, lo = 0.02, side = 0.75, turn = 1.57, wob = 0.05})
	pale = Wood.mat({tone = 1.7, ang = 0.9, lo = -0.2, side = 0.0, turn = 0.6, wob = 0.1})
	leather = Wood.mat({tone = 0.6, ang = 0.8, lo = -0.08, side = 0.95, turn = 0.5, wob = 0.1})
	stone_m = Wood.mat({tone = 0.42, ang = 0.0, lo = 0.12, wob = 0.05})
	lead = Wood.mat({tone = 0.35, ang = 1.2, wob = 0.05})
	lead_face = Wood.mat({tone = 3.0, ang = 1.2, glow = 0.75})
	forme_m = Wood.mat({shader = preload("res://shaders/forme.gdshader"), tone = 0.8, ang = 0.0, lo = 0.25, turn = 1.57, deep = 0.88, wob = 0.05})
	room(); make_press(); make_case(); make_stone(); make_wet(); make_wash(); make_lines(); life()

static func plaster() -> ShaderMaterial: return Wood.mat({tone = 0.9, wob = 0.22, lo = -0.12, side = 0.18, deep = 0.80, open_at = 0.72, loose = 1.2, turn = 1.57, cracks = 0.08, smoke = 0.26})

func room() -> void:
	var wall := plaster()
	floor_boards(self, 580, 480, 54, 60)
	Wood.box(self, 4, 270, 480, wall, -232, 130, 60)
	Wood.box(self, 4, 270, 480, wall, 340, 130, 60)
	Wood.box(self, 158, 270, 4, wall, -157, 130, -150); Wood.box(self, 342, 270, 4, wall, 173, 130, -150)
	Wood.box(self, 80, 130, 4, wall, -38, 60, -150); Wood.box(self, 80, 60, 4, wall, -38, 236, -150)
	Wood.box(self, 580, 270, 4, wall, 54, 130, 300)
	for i in 5:
		Wood.box(self, 12, 262, 8, oak_v, -200 + i * 125, 130, -145)
		Wood.box(self, 12, 262, 8, oak_v, -200 + i * 125, 130, 295)
	for i in 4:
		Wood.box(self, 8, 262, 12, oak_v, -226, 130, -90 + i * 105)
		Wood.box(self, 8, 262, 12, oak_v, 334, 130, -90 + i * 105)
	Wood.box(self, 580, 12, 8, oak, 54, 122, -144)
	Wood.box(self, 580, 12, 8, oak, 54, 122, 294)
	for i in 8: Wood.box(self, 16, 16, 480, oak_d, -200 + i * 74, 236, 60, false)
	Wood.box(self, 580, 4, 480, oak_d, 54, 247, 60, false)
	# a leaded window behind the press
	var g := Wood.group(self, -40, 168, -142)
	Wood.box(g, 76, 74, 1, Wood.mat({glow = 3.0}), 0, 0, -8, false)
	var fr := Wood.mat({square = true, tone = 1.4})
	for s in [-1, 1]:
		Wood.box(g, 84, 6, 9, fr, 0, s * 39, 2); Wood.box(g, 6, 84, 9, fr, s * 40, 0, 2)
	Wood.box(g, 5, 76, 7, fr, 0, 0, 2)
	for k in range(-4, 5):
		for s in [-1, 1]:
			if absi(k) > 2: continue
			var b := Wood.box(g, 1.1, 92, 1.1, Wood.mat({tone = 0.0}), k * 13, 0, 0, true)
			b.rotation.z = s * 0.62

static func floor_boards(p: Node3D, w: float, d: float, x: float, z: float) -> void:
	Wood.box(p, w, 3, d, Wood.mat({tone = 0.62, wob = 0.2, grain = 6, pieces = 26.0, lo = 0.28, side = 0.10, turn = -1.3}), x, -1.5, z, false)

func candle(p: Node3D, x: float, y: float, z: float) -> void:
	var g := Wood.group(p, x, y, z)
	Wood.cyl(g, 6, 7, 1.6, iron, 0, 0.8, 0)
	Wood.cyl(g, 1.8, 2, 11, Wood.mat({tone = 1.5, lo = -0.05, side = 0.30}), 0, 7, 0)
	var f := Wood.lathe(g, [Vector2(0, 0), Vector2(1.2, 1.4), Vector2(0.9, 3.2), Vector2(0, 6.4)], Wood.mat({glow = 4.0}), 0, 13, 0, 12)
	(f.get_child(0) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flames.append(f)

func peg(p: Node3D, x: float, y: float, z: float, along := 0) -> void:
	var c := Wood.cyl(p, 1.3, 1.3, 1.6, Wood.mat({tone = 0.45, wob = 0.05}), x, y, z, 10)
	if along == 0: c.rotation.z = PI / 2
	else: c.rotation.x = PI / 2

func make_press() -> void:
	press = Wood.group(self)
	for s in [-1, 1]:
		# the cheeks: a square foot, a chamfered shaft and a square head, all of one timber
		Wood.box(press, 13, 34, 24, oak_v, s * 41, 25, 0)
		Wood.add(press, Wood.worn(Vector3(12.6, 122, 23.4), 2.4), Wood.grained(oak_v, 1), Vector3(s * 41, 102, 0))
		Wood.box(press, 13, 42, 24, oak_v, s * 41, 183, 0)
		for y in [43.0, 161.0]: Wood.box(press, 14.6, 2.2, 25.6, oak, s * 41, y, 0)
		# the feet, shaped with an ogee at each end
		var foot := [Vector2(-48, 0), Vector2(48, 0), Vector2(48, 4), Vector2(45, 5), Vector2(42, 8), Vector2(37, 9), Vector2(33, 9.6), Vector2(29, 12.5), Vector2(-29, 12.5), Vector2(-33, 9.6), Vector2(-37, 9), Vector2(-42, 8), Vector2(-45, 5), Vector2(-48, 4)]
		Wood.moulding(press, foot, 18, oak, s * 41, 0, 0, 0).rotation.y = PI / 2
		for y in [54.0, 168.0]:
			for z in [-5.0, 5.0]: peg(press, s * 47.9, y, z)
		# a brace from foot to cheek, behind
		var br := Wood.box(press, 6, 40, 6, oak_v, s * 41, 26, -24); br.rotation.x = 0.62
	# the cap: a bold moulding right round the top
	var cap := [Vector2(-15, 0), Vector2(15, 0), Vector2(15, 2), Vector2(16.6, 3), Vector2(17.4, 5), Vector2(17, 7), Vector2(18.6, 8), Vector2(20.6, 10), Vector2(21.4, 12.6), Vector2(21.4, 15), Vector2(-21.4, 15), Vector2(-21.4, 12.6), Vector2(-20.6, 10), Vector2(-18.6, 8), Vector2(-17, 7), Vector2(-17.4, 5), Vector2(-16.6, 3), Vector2(-15, 2)]
	Wood.moulding(press, cap, 122, oak, 0, 203, 0, 0)
	Wood.box(press, 128, 3, 46, oak, 0, 219.5, 0)
	# the head, that takes the thrust of the screw, hung on two iron bolts
	Wood.box(press, 70, 20, 23, oak, 0, 168, 0)
	Wood.moulding(press, [Vector2(-13.5, 0), Vector2(13.5, 0), Vector2(13.5, 1.6), Vector2(12, 3), Vector2(-12, 3), Vector2(-13.5, 1.6)], 70, oak, 0, 178, 0, 0)
	for s in [-1, 1]:
		Wood.cyl(press, 1.4, 1.4, 32, iron, s * 24, 190, 0, 12)
		Wood.box(press, 6, 1.2, 6, iron, s * 24, 157.4, 0); Wood.cyl(press, 2.2, 2.2, 2.4, iron, s * 24, 155.8, 0, 6)
	# the winter, that carries the carriage
	Wood.box(press, 70, 17, 24, oak, 0, 53, 0)
	# the till: a shelf in two halves, with the hose running through it
	for t in [-1, 1]: Wood.box(press, 70, 7, 5, oak, 0, 122, t * 10.4)
	for t in [-1, 1]: Wood.box(press, 27, 7, 16, oak, t * 21.5, 122, 0)
	# the plank and rails the carriage runs on
	for s in [-1, 1]: Wood.box(press, 6, 5, 200, oak, s * 16, 68, 40)
	Wood.box(press, 7, 64, 7, oak_v, -16, 32, 132); Wood.box(press, 7, 64, 7, oak_v, 16, 32, 132)
	Wood.box(press, 40, 6, 6, oak, 0, 30, 132)
	# gallows that hold the open tympan
	# platen, hose, screw: these go down together
	platen = Wood.group(press)
	Wood.box(platen, 38, 7, 22, oak, 0, 85.7, 0)
	Wood.moulding(platen, [Vector2(-11, 0), Vector2(11, 0), Vector2(10.4, 1.2), Vector2(8.6, 2), Vector2(8, 3.4), Vector2(-8, 3.4), Vector2(-8.6, 2), Vector2(-10.4, 1.2)], 32, oak, 0, 89.2, 0, 0)
	Wood.box(platen, 13, 2.2, 13, iron, 0, 93.7, 0)
	# the hose: a square box of oak round the spindle, bound with iron
	Wood.add(platen, Wood.worn(Vector3(14.6, 43, 14.6), 1.1), Wood.grained(oak_v, 1), Vector3(0, 116.4, 0))
	for y in [98.5, 113.0, 135.0]: Wood.box(platen, 15.6, 2.0, 15.6, iron, 0, y, 0)
	# the four corners of the platen hang from hooks on the hose, tied with whipcord
	for s in [-1, 1]:
		for t in [-1, 1]:
			Wood.tube(platen, [Vector3(s * 7.4, 101, t * 7.4), Vector3(s * 9.6, 101.6, t * 8), Vector3(s * 10.4, 100, t * 8.2)], 0.55, iron, 6)
			Wood.tube(platen, [Vector3(s * 16.6, 89, t * 9), Vector3(s * 16.6, 91.6, t * 9), Vector3(s * 15.6, 92.4, t * 9)], 0.55, iron, 6)
			for k in 3: Wood.tube(platen, [Vector3(s * (10.0 + k * 0.3), 100, t * (8.0 + k * 0.4)), Vector3(s * 16.0, 91.6, t * (8.6 + k * 0.4))], 0.2, pale, 5)
	bar = Wood.group(press, 0, 143, 0)
	Wood.cyl(bar, 4.2, 4.2, 30, iron, 0, 9, 0)
	var thread := []
	for i in 121: thread.append(Vector3(cos(i / 120.0 * TAU * 5) * 4.4, i / 120.0 * 20 + 3, sin(i / 120.0 * TAU * 5) * 4.4))
	Wood.tube(bar, thread, 0.9, Wood.mat({tone = 1.2}), 6)
	Wood.add(bar, Wood.worn(Vector3(11, 11, 11), 1.6), iron, Vector3.ZERO)
	for y in [-6.4, 6.4]: Wood.cyl(bar, 6.4, 6.4, 1.8, iron, 0, y, 0, 20)
	# the bar: forged iron, thicker at the eye, bent to come to the hand, with a nut behind
	Wood.tube(bar, [Vector3(0, 0, -9), Vector3(0, 0, 10)], 2.5, iron, 8)
	Wood.tube(bar, [Vector3(0, 0, 9), Vector3(0, -0.4, 18), Vector3(0.4, -1.6, 26), Vector3(1.2, -4.4, 34), Vector3(1.8, -7.8, 42), Vector3(2, -9.4, 49), Vector3(2, -10, 58)], 1.55, iron, 10)
	Wood.cyl(bar, 3.4, 3.4, 3, iron, 0, 0, -9, 6).rotation.x = PI / 2
	Wood.cyl(bar, 2.9, 2.9, 1.4, iron, 2, -10, 53.6, 14).rotation.x = PI / 2
	var h := Wood.lathe(bar, [Vector2(0, 0), Vector2(2.4, 0), Vector2(3.4, 4), Vector2(3.7, 12), Vector2(3, 22), Vector2(3.6, 27), Vector2(2, 30), Vector2(0, 30)], Wood.mat({tone = 0.7, wob = 0.1, lo = -0.03, side = 0.75}), 2, -10, 54)
	h.rotation.x = PI / 2
	# coffin
	coffin = Wood.group(press, 0, 71, 70)
	Wood.box(coffin, 56, 4, 66, oak, 0, 2, 0)
	Wood.box(coffin, 50, 1.6, 60, stone_m, 0, 4.6, 0)
	for s in [-1, 1]:
		Wood.box(coffin, 3, 8, 66, oak, s * 28, 5, 0); Wood.box(coffin, 56, 8, 3, oak, 0, 5, s * 33)
	# two black marks on the near side: bring each to the white pointer under the platen's front edge
	for z in [1.0, 21.0]:
		Wood.box(coffin, 4.4, 1.0, 3.2, Wood.mat({tone = 0.0}), 28.2, 9.3, z, false)
	Wood.box(press, 1.2, 0.8, 26, iron, 33.4, 80.6, 0)
	Wood.box(press, 5, 1.0, 1.6, Wood.mat({glow = 3.0}), 31.4, 80.6, 11.0, false)
	# the gallows, that the open tympan leans on
	for q in [-1, 1]:
		Wood.box(coffin, 2.6, 34, 2.6, oak_v, q * 20, 17, 45.4)
		Wood.box(coffin, 2.6, 3, 16, oak, q * 20, 3, 39)
	Wood.box(coffin, 46, 2.6, 2.6, oak, 0, 33, 45.4)
	make_tympan()
	# the girths: straps from the drum under the rails to both ends of the carriage
	drum = Wood.group(press, 0, 62, 46)
	var dr := Wood.cyl(drum, 5.0, 5.0, 14, Wood.mat({tone = 0.9, lo = 0.02, side = 0.7}), 0, 0, 0); dr.rotation.z = PI / 2
	for q in [-1, 1]: Wood.box(drum, 14.2, 1.0, 1.4, iron, 0, q * 4.9, 0)
	girths = [Wood.box(press, 5, 0.5, 100, leather, -3, 66.5, 0), Wood.box(press, 5, 0.5, 100, leather, 3, 66.5, 0)]
	rounce = Wood.group(press, 30, 62, 46)
	var ax := Wood.cyl(rounce, 1.4, 1.4, 60, iron, -26, 0, 0); ax.rotation.z = PI / 2
	Wood.box(rounce, 2.4, 20, 3, iron, 5, -8, 0)
	var k := Wood.lathe(rounce, [Vector2(0, 0), Vector2(1.6, 0), Vector2(2.6, 4), Vector2(2.2, 9), Vector2(2.7, 12), Vector2(0, 13)], Wood.mat({tone = 1.7}), 6, -17, 0); k.rotation.z = -PI / 2
	# ink block with its rail, on the far side
	var ib := Wood.group(press, inkblock.x, 0, inkblock.z)
	Wood.box(ib, 44, 5, 40, oak, 0, 77, 0)
	for s in [-1, 1]:
		for t in [-1, 1]: Wood.box(ib, 5, 75, 5, oak_v, s * 18, 37, t * 16)
	Wood.box(ib, 34, 0.6, 30, stone_m, 0, 79.8, 0)
	for a in [[17.0, 0.0, 1.5, 32.0], [0.0, -16.0, 36.0, 1.5]]: pass
	Wood.box(ib, 1.6, 7, 34, oak, -18, 82, 0); Wood.box(ib, 36, 7, 1.6, oak, 0, 82, -16.5); Wood.box(ib, 36, 7, 1.6, oak, 0, 82, 16.5)
	var inky := Wood.mat({tone = 0.1, lo = 0.8, deep = 0.88})
	Wood.cyl(ib, 11, 12, 0.5, inky, -1, 80.3, 0); Wood.cyl(ib, 5, 7, 0.5, inky, 8, 80.3, 7)
	balls = Wood.group(self, -78, 81, 72)
	for s in [-1, 1]:
		var b := Wood.group(balls, 0, 0, s * 6.6)
		Wood.lathe(b, [Vector2(0, 0), Vector2(3.6, 0.4), Vector2(6, 2.4), Vector2(6.6, 5), Vector2(5.4, 8), Vector2(2.6, 10), Vector2(1.8, 11)], leather)
		Wood.lathe(b, [Vector2(2.2, 10), Vector2(2.4, 11.6), Vector2(1.4, 13), Vector2(1.5, 18), Vector2(2.2, 21), Vector2(1.2, 23), Vector2(0, 23)], Wood.mat({tone = 0.7, wob = 0.05, lo = -0.05, side = 0.75}))
		b.rotation.x = s * 0.16
		ball.append(b)
	var arm := Wood.group(press, -41, 138, 13)   # an iron arm on the cheek holds the pressman's candle
	Wood.box(arm, 6, 9, 1, iron, 0, 0, -0.8); Wood.tube(arm, [Vector3(0, 0, 0), Vector3(-2, -2, 6), Vector3(-6, -2, 10), Vector3(-8, 0, 11)], 0.7, iron, 7)
	candle(arm, -8, 0, 11)

func make_tympan() -> void:
	tympan = Wood.group(coffin, 0, 9.4, 33)
	var f := Wood.mat({wood = true, tone = 0.8})
	for s in [-1, 1]:
		Wood.box(tympan, 2.6, 1.6, 60, f, s * 23, 0, -31)
	Wood.box(tympan, 48, 1.6, 2.6, f, 0, 0, -2); Wood.box(tympan, 48, 1.2, 1.4, iron, 0, 0, -61)
	Wood.box(tympan, 45, 0.5, 58, Wood.mat({tone = 1.35, ang = 0.0, lo = 0.08, side = 0.1, wob = 0.0, turn = 0.6}), 0, 0.2, -31)
	# the tympan sheet: a creased sheet pasted down to show where the paper goes
	var t := Wood.box(tympan, SHEET.x, 0.12, SHEET.y, Wood.mat({tone = 0.32, ang = 0.2, wob = 0.2}), 0, -0.2, -33)
	t.name = "Standing"
	for s in [-1, 1]: Wood.box(tympan, 0.5, 1.4, 0.5, iron, s * 16.2, -0.6, -33)
	frisket = Wood.group(tympan, 0, -0.9, -61)
	for s in [-1, 1]: Wood.box(frisket, 1.2, 0.6, 58, iron, s * 22, 0, 29)
	Wood.box(frisket, 45, 0.6, 1.2, iron, 0, 0, 58)
	# parchment with the page cut out of it, so that only the type can touch the sheet
	var pch := Wood.mat({tone = 1.15, ang = 0.0, lo = 0.0, side = 0.1, wob = 0.1, turn = 0.6})
	var m := (PAGE + Vector2(2, 2))
	for s in [-1, 1]: Wood.box(frisket, 22 - m.x / 2, 0.2, 57, pch, s * (m.x / 2 + (22 - m.x / 2) / 2), 0, 29)
	var hd := 28 - m.y / 2
	Wood.box(frisket, m.x, 0.2, hd, pch, 0, 0, hd / 2)
	Wood.box(frisket, m.x, 0.2, 57 - hd - m.y, pch, 0, 0, hd + m.y + (57 - hd - m.y) / 2)

func open_tympan(t: float) -> void: tympan.rotation.x = lerpf(0.0, deg_to_rad(112), t)
func open_frisket(t: float) -> void: frisket.rotation.x = lerpf(0.0, deg_to_rad(-168), t)

func sort(p: Node3D, ch: String, m_body: Material, m_face: Material) -> Node3D:
	var g := Wood.group(p)
	Wood.box(g, 4.6, 3.0, 6.4, m_body, 0, 1.5, 0)
	var f := Wood.glyph(g, ch, 6.0, 0.5, m_face, roman)
	f.rotation.x = -PI / 2
	f.position = Vector3(0, 3.2, 0) * Wood.CM
	return g

func case_cell(i: int) -> Vector3: return Vector3((i % 7 - 3) * 12.6, 0, (floori(i / 7.0) - 1.5) * 10.6)

func make_case() -> void:
	case_g = Wood.group(self, 240, 96, -60)
	for s in [-1, 1]:
		Wood.box(self, 6, 88, 6, oak_v, 240 + s * 44, 44, -80); Wood.box(self, 6, 70, 6, oak_v, 240 + s * 44, 35, -34)
	case_g.rotation.x = deg_to_rad(18)
	Wood.box(case_g, 92, 2, 46, oak, 0, -1, 0)
	for i in 8: Wood.box(case_g, 1.0, 6, 44, oak, (i - 3.5) * 12.6, 3, 0)
	for i in 5: Wood.box(case_g, 90, 6, 1.0, oak, 0, 3, (i - 2) * 10.6)
	Wood.box(case_g, 92, 8, 1.6, oak, 0, 3, 22.4); Wood.box(case_g, 92, 8, 1.6, oak, 0, 3, -22.4)
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for i in CASE.size():
		for n in 4:
			var s := sort(case_g, CASE[i], lead, lead_face)
			s.scale = Vector3(-0.8, 0.8, 0.8) if n < 3 else Vector3(-1.05, 1.05, 1.05)
			s.position = (case_cell(i) + (Vector3(rng.randf_range(-3, 3), 0.2 + n * 1.0, rng.randf_range(-2, 2)) if n < 3 else Vector3(0, 3.2, 0))) * Wood.CM
			s.rotation = Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.9, 0.9), rng.randf_range(-0.3, 0.3)) if n < 3 else Vector3(0, rng.randf_range(-0.16, 0.16), 0)
	stick = Wood.group(self, 240, 92, -18)
	stick.rotation.x = deg_to_rad(18)
	Wood.box(stick, 64, 1, 11, iron, 0, 0, 0); Wood.box(stick, 64, 5, 1, iron, 0, 2, 5.4)
	Wood.box(stick, 3, 6, 11, iron, -31, 2.5, 0); Wood.box(stick, 6, 4, 9, iron, 27, 2.2, -0.6)
	candle(self, 180, 98, -72)
	Wood.box(self, 26, 4, 26, oak, 180, 95, -72); Wood.box(self, 5, 94, 5, oak_v, 180, 47, -72)

func make_stone() -> void:
	stone_g = Wood.group(self, 240, 0, 120)
	Wood.box(stone_g, 104, 9, 80, stone_m, 0, 75.5, 0)
	Wood.box(stone_g, 96, 8, 72, oak, 0, 67, 0)
	for s in [-1, 1]:
		for t in [-1, 1]: Wood.box(stone_g, 8, 64, 8, oak_v, s * 42, 32, t * 30)
	candle(stone_g, -44, 80, -30)
	forme = Wood.group(self, 240, 80, 120)
	for s in [-1, 1]:
		Wood.box(forme, 2, 2, 57, iron, s * 21.5, 1, 0); Wood.box(forme, 45, 2, 2, iron, 0, 1, s * 27.5)
	var fw := Wood.mat({wood = true, tone = 0.5, wob = 0.4})
	Wood.box(forme, 3, 1.6, 40, fw, -17, 0.8, 0); Wood.box(forme, 3, 1.6, 40, fw, 16.6, 0.8, 0)
	Wood.box(forme, 40, 1.6, 4, fw, 0, 0.8, -23); Wood.box(forme, 40, 1.6, 2.6, fw, 0, 0.8, 21.6)
	page_g = Wood.group(forme)
	Wood.box(page_g, PAGE.x, 2.2, PAGE.y, lead, 0, 1.1, 0)
	Wood.plane(page_g, PAGE.x, PAGE.y, forme_m, 0, FORME_TOP, 0)
	for q in [Vector3(19.2, 1.1, -11), Vector3(19.2, 1.1, 11), Vector3(-9, 1.1, 24.8), Vector3(9, 1.1, 24.8)]:
		var g := Wood.group(forme, q.x, q.y, q.z)
		var b := Wood.box(g, 2.0 if q.x > 15 else 7.0, 2.0, 7.0 if q.x > 15 else 2.6, Wood.mat({square = true, tone = 2.0, lo = 0.0, glow = 0.1}))
		b.rotation.y = 0.07
		quoins.append(g)
	mallet = Wood.group(self, 272, 84, 142)
	var hd := Wood.cyl(mallet, 4.2, 4.2, 11, Wood.mat({tone = 1.2, ang = 0.1, wob = 0.7}), 0, 0, 0); hd.rotation.z = PI / 2
	var hn := Wood.cyl(mallet, 1.2, 1.5, 24, Wood.mat({tone = 1.5, ang = 0.1}), 0, 0, 14); hn.rotation.x = PI / 2

func make_wet() -> void:
	wet_g = Wood.group(self, -150, 0, 170)
	Wood.box(wet_g, 170, 5, 52, oak, 10, 70, 0)
	for s in [-1, 1]:
		for t in [-1, 1]: Wood.box(wet_g, 6, 68, 6, oak_v, 10 + s * 78, 34, t * 20)
	# the trough
	Wood.box(wet_g, 62, 1, 40, oak, 0, 73, 0)
	for s in [-1, 1]:
		Wood.box(wet_g, 62, 11, 2, oak, 0, 78, s * 21); Wood.box(wet_g, 2, 11, 44, oak, s * 31, 78, 0)
	Wood.box(wet_g, 59, 0.4, 40, Wood.mat({tone = 0.9, wob = 2.6, grain = 0}), 0, 81, 0, false)
	for i in 9: Wood.box(wet_g, SHEET.y * 0.72, 0.8, SHEET.x, pale, -50, 73.2 + i * 0.9, fmod(i * 0.7, 1.0)).rotation.y = fmod(i * 0.013, 0.03)
	heap = Wood.group(wet_g, 62, 73, 0)
	quire = Wood.group(wet_g, -50, 84, 0)
	quire_ink = Wood.mat({tone = 1.9, ang = 0.8, wob = 0.1, lo = -0.15, side = 0.2, turn = 0.6})
	quire_m = Wood.box(quire, SHEET.y * 0.72, 1.4, SHEET.x, quire_ink)
	water = Wood.group(wet_g, 0, 81.3, 0)
	candle(wet_g, 88, 72.5, -18)

func make_wash() -> void:
	wash_g = Wood.group(self, 110, 0, 240)
	Wood.box(wash_g, 86, 6, 70, oak, 0, 62, 0)
	for s in [-1, 1]:
		for t in [-1, 1]: Wood.box(wash_g, 6, 60, 6, oak_v, s * 38, 30, t * 30)
		Wood.box(wash_g, 86, 16, 2, oak, 0, 72, s * 35); Wood.box(wash_g, 2, 16, 70, oak, s * 43, 72, 0)
	tub = Wood.box(wash_g, 84, 0.4, 68, Wood.mat({tone = 0.9, wob = 2.6, grain = 0}), 0, 65.2, 0, false)
	tub.visible = false
	brush = Wood.group(wash_g, 30, 72, 10)
	Wood.box(brush, 7, 3, 16, oak, 0, 4, 0); Wood.box(brush, 6, 3, 15, Wood.mat({tone = 1.4, ang = 1.5, wob = 1.2}), 0, 1.5, 0)
	candle(self, 60, 82, 262); Wood.box(self, 20, 3, 20, oak, 60, 80, 262); Wood.box(self, 5, 78, 5, oak_v, 60, 39, 262)

func make_lines() -> void:
	line_g = Wood.group(self)
	for z in [-70, 190]:
		Wood.tube(line_g, [Vector3(-230, 214, z), Vector3(50, 208, z), Vector3(338, 214, z)], 0.45, pale, 6)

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

## A ring spreading on the water, or a drop falling into it.
func ripple(x: float, z: float) -> void:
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
## Traces of the people who work here.
func life() -> void:
	var cloth := Wood.mat({tone = 0.8, grain = 7, turn = 0.5, lo = 0.05, side = 0.6})
	var clay := Wood.mat({tone = 0.7, lo = -0.03, side = 0.75, wob = 0.05})
	var felt := Wood.mat({tone = 0.45, lo = 0.2, side = 0.6, turn = 0.5, wob = 0.05})
	var book := Wood.mat({square = true, tone = 0.5, lo = 0.3, wob = 0.1})
	# old work left on both lines, sagging over the cord
	for i in 7: sheet_over(-190 + i * 40 + (i * 7) % 11, 209, -70, i)
	for i in 5: sheet_over(-205 + i * 39 + (i * 5) % 9, 209, 190, i + 3)
	# pegs by the far wall: apron, sugar-loaf hat
	for x in [174, 206]: Wood.box(self, 2.5, 2.5, 12, oak, x, 168, 288)
	apron(174, 166, 284, cloth)
	var hat := Wood.group(self, 206, 160, 281)
	Wood.lathe(hat, [Vector2(17, 0), Vector2(17.4, 1.0), Vector2(9.6, 1.6), Vector2(9.2, 5), Vector2(6.6, 19), Vector2(0, 20)], felt); hat.rotation.x = -1.25
	# shelf with jugs, a varnish pot, books
	Wood.box(self, 92, 3, 20, oak, 266, 150, 284)
	for x in [228, 304]: Wood.box(self, 3, 14, 16, oak_v, x, 142, 285)
	Wood.lathe(self, [Vector2(5, 0), Vector2(9, 6), Vector2(9.5, 12), Vector2(5, 20), Vector2(4, 24), Vector2(5, 27)], clay, 236, 151.5, 283)
	Wood.lathe(self, [Vector2(6, 0), Vector2(7, 9), Vector2(5, 13), Vector2(6, 14)], clay, 254, 151.5, 283)
	for i in 5: Wood.box(self, 4.5 + i % 2, 20 + (i * 5) % 7, 14, book, 270 + i * 6.2, 161.5 + ((i * 5) % 7) * 0.5, 283).rotation.z = 0.0 if i < 4 else -0.2
	# casks of varnish and lamp black, a stool, a broom, spoilt sheets on the floor
	for c in [[-150, -95, 24, 66], [-100, -112, 19, 50], [304, 30, 22, 60], [-30, 268, 23, 64]]: cask(self, c[0], 0, c[1], c[2], c[3])
	var st := Wood.group(self, 92, 0, 176)
	Wood.cyl(st, 17, 17, 4, oak, 0, 46, 0)
	for k in 3:
		var l := Wood.cyl(st, 1.6, 2.2, 48, oak, cos(k * TAU / 3) * 12, 23, sin(k * TAU / 3) * 12)
		l.rotation = Vector3(-sin(k * TAU / 3) * 0.16, 0, cos(k * TAU / 3) * 0.16)
	var br := Wood.group(self, 140, 0, -128); br.rotation = Vector3(-0.12, 0, 0.1)
	Wood.cyl(br, 1.4, 1.4, 130, oak, 0, 85, 0); Wood.lathe(br, [Vector2(13, 0), Vector2(8, 14), Vector2(3, 28), Vector2(1.6, 32)], Wood.mat({tone = 0.7, lo = 0.12, side = 0.6, axial = true}))   # bristles
	for i in 7:
		var w := Wood.plane(self, 34, 45, pale, [120, 86, 160, -120, 20, 176, -60][i], 0.6 + i * 0.1, [60, 118, 90, 30, 196, 176, 214][i], 0, false)
		w.rotation.y = i * 1.3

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

func surf(f: Callable, nu: int, nv: int, m: Material, x: float, y: float, z: float, cm := Vector2(34, 45)) -> MeshInstance3D:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in nu:
		for j in nv:
			for q in [[0,0],[1,0],[1,1],[0,0],[1,1],[0,1]]:
				var a := float(i + q[0]) / nu; var b := float(j + q[1]) / nv
				var p: Vector3 = f.call(a, b)
				var n: Vector3 = (f.call(a, b + 0.01) - p).cross(f.call(a + 0.01, b) - p).normalized()
				st.set_normal(n); st.set_uv(Vector2(b * cm.y, a * cm.x)); st.add_vertex(p * Wood.CM)
	return Wood.add(self, st.commit(), m, Vector3(x, y, z))

func sheet_over(x: float, y: float, z: float, i: int) -> void:
	var f := func(a: float, b: float) -> Vector3:
		var t := (b - 0.44) * 45.0
		var side := 1.0 if t > 0 else -1.0
		var d := absf(t)
		return Vector3((a - 0.5) * 34 + sin(i * 2.1) * d * 0.05, -d, side * (0.8 + sqrt(d) * 0.7 + 1.6 * sin(a * 5.0 + i) * d / 25.0))
	surf(f, 8, 12, Wood.grained(pale, 7), x, y, z)

func apron(x: float, y: float, z: float, m: Material) -> void:
	var f := func(a: float, b: float) -> Vector3:
		var w := lerpf(4.0, 30.0, sqrt(b))
		return Vector3((a - 0.5) * w * 2.0, -b * 88.0 + 6.0 * absf(a - 0.5) * (1.0 - b), -3.0 - 5.0 * b * (0.5 + 0.5 * sin(a * 24.0)))
	surf(f, 40, 10, m, x, y, z, Vector2(44, 88))
