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
var wet_g: Node3D; var quire: Node3D; var heap: Node3D
var press: Node3D; var coffin: Node3D; var tympan: Node3D; var frisket: Node3D
var platen: Node3D; var bar: Node3D; var rounce: Node3D; var balls: Node3D
var inkblock := Vector3(-78, 80, 72)
var wash_g: Node3D; var brush: Node3D
var line_g: Node3D
var flames := []

func _ready() -> void:
	oak = Wood.mat({tone = 0.8, ang = 0.08, wob = 0.9, gap = 6.0})
	oak_v = Wood.mat({tone = 0.8, ang = 1.5, wob = 0.8, gap = 6.0})
	oak_d = Wood.mat({tone = 0.5, ang = 0.05, wob = 0.9})
	iron = Wood.mat({tone = 0.62, ang = 0.4})
	pale = Wood.mat({tone = 1.7, ang = 0.9, wob = 0.3})
	leather = Wood.mat({tone = 0.42, ang = 0.8})
	stone_m = Wood.mat({tone = 0.42, ang = 0.3, wob = 0.15})
	lead = Wood.mat({tone = 0.35, ang = 1.2, gap = 4.0})
	lead_face = Wood.mat({tone = 3.0, ang = 1.2, glow = 0.75})
	forme_m = Wood.mat({shader = preload("res://shaders/forme.gdshader"), tone = 1.0, ang = 0.5})
	room(); make_press(); make_case(); make_stone(); make_wet(); make_wash(); make_lines()

func room() -> void:
	var wall := Wood.mat({tone = 0.55, ang = 0.0, gap = 6.5, wob = 0.5})
	for i in 22:
		Wood.box(self, 26, 3, 480, Wood.mat({tone = 0.5, ang = 1.45, wob = 1.0}), -230 + i * 26.4, -1.5 - fmod(i * 0.37, 0.5), 60, false)
	Wood.box(self, 4, 270, 480, wall, -232, 130, 60)
	Wood.box(self, 4, 270, 480, wall, 340, 130, 60)
	Wood.box(self, 580, 270, 4, wall, 54, 130, -150)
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
	Wood.box(g, 76, 74, 2, Wood.mat({tone = 0.0}), 0, 0, 0, false)
	var fr := Wood.mat({tone = 1.4, ang = 1.5})
	for s in [-1, 1]:
		Wood.box(g, 84, 6, 9, fr, 0, s * 39, 2); Wood.box(g, 6, 84, 9, fr, s * 40, 0, 2)
	Wood.box(g, 5, 76, 7, fr, 0, 0, 2)
	for k in range(-4, 5):
		for s in [-1, 1]:
			var b := Wood.box(g, 0.8, 44, 0.8, Wood.mat({tone = 1.0, glow = 0.7}), k * 9, 0, 1.6, false)
			b.rotation.z = s * 0.62

func candle(p: Node3D, x: float, y: float, z: float) -> void:
	var g := Wood.group(p, x, y, z)
	Wood.cyl(g, 6, 7, 1.6, iron, 0, 0.8, 0)
	Wood.cyl(g, 1.8, 2, 11, Wood.mat({tone = 1.5, glow = 0.5}), 0, 7, 0)
	var f := Wood.lathe(g, [Vector2(0, 0), Vector2(1.2, 1.4), Vector2(0.9, 3.2), Vector2(0, 6.4)], Wood.mat({glow = 4.0}), 0, 13, 0, 12)
	(f.get_child(0) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flames.append(f)

func make_press() -> void:
	press = Wood.group(self)
	for s in [-1, 1]:
		Wood.box(press, 13, 205, 24, oak_v, s * 41, 102, 0)
		Wood.box(press, 17, 9, 86, oak, s * 41, 4.5, 0)
	Wood.box(press, 108, 15, 28, oak, 0, 206, 0)
	Wood.box(press, 114, 5, 32, oak, 0, 216, 0)
	Wood.box(press, 70, 22, 22, oak, 0, 166, 0)
	Wood.box(press, 70, 7, 24, oak, 0, 127, 0)
	Wood.box(press, 70, 15, 22, oak, 0, 54, 0)
	# the plank and rails the carriage runs on
	for s in [-1, 1]: Wood.box(press, 6, 5, 200, oak, s * 16, 68, 40)
	Wood.box(press, 7, 64, 7, oak_v, -16, 32, 132); Wood.box(press, 7, 64, 7, oak_v, 16, 32, 132)
	Wood.box(press, 40, 6, 6, oak, 0, 30, 132)
	# gallows that hold the open tympan
	# platen, hose, screw: these go down together
	platen = Wood.group(press)
	Wood.box(platen, 38, 8, 22, Wood.mat({tone = 0.95, ang = 0.1, wob = 0.8}), 0, 92, 0)
	Wood.box(platen, 24, 2.5, 16, iron, 0, 97.2, 0)
	Wood.box(platen, 15, 22, 15, oak_v, 0, 113, 0)
	for s in [-1, 1]:
		for t in [-1, 1]: Wood.tube(platen, [Vector3(s * 7.5, 104, t * 7.5), Vector3(s * 17, 97, t * 9)], 0.5, pale, 6)
	bar = Wood.group(press, 0, 133, 0)
	Wood.cyl(bar, 4.2, 4.2, 30, iron, 0, 9, 0)
	var thread := []
	for i in 121: thread.append(Vector3(cos(i / 120.0 * TAU * 5) * 4.4, i / 120.0 * 20 + 3, sin(i / 120.0 * TAU * 5) * 4.4))
	Wood.tube(bar, thread, 0.9, Wood.mat({tone = 1.2}), 6)
	Wood.box(bar, 12, 12, 12, iron)
	Wood.tube(bar, [Vector3(0, 0, 0), Vector3(0, 0, 24), Vector3(2, -1, 44), Vector3(2, -1, 58)], 1.7, Wood.mat({tone = 1.15, ang = 0.1}), 12)
	var h := Wood.lathe(bar, [Vector2(0, 0), Vector2(2.4, 0), Vector2(3.4, 4), Vector2(3.7, 12), Vector2(3, 22), Vector2(3.6, 27), Vector2(2, 30), Vector2(0, 30)], Wood.mat({tone = 1.6, ang = 0.1}), 2, -1, 54)
	h.rotation.x = PI / 2
	# coffin
	coffin = Wood.group(press, 0, 71, 70)
	Wood.box(coffin, 56, 4, 66, oak, 0, 2, 0)
	Wood.box(coffin, 50, 1.6, 60, stone_m, 0, 4.6, 0)
	for s in [-1, 1]:
		Wood.box(coffin, 3, 8, 66, oak, s * 28, 5, 0); Wood.box(coffin, 56, 8, 3, oak, 0, 5, s * 33)
	# marks on the near rail: bring each under the front edge of the platen
	for z in [-22.0 + 23, 23.0]:
		Wood.box(coffin, 3.4, 0.6, 1.4, Wood.mat({glow = 3.0}), 28, 9.2, z, false)
	make_tympan()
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
	var inky := Wood.mat({tone = 0.0})
	Wood.cyl(ib, 11, 12, 0.5, inky, -1, 80.3, 0); Wood.cyl(ib, 5, 7, 0.5, inky, 8, 80.3, 7)
	balls = Wood.group(self, -78, 81, 72)
	for s in [-1, 1]:
		var b := Wood.group(balls, 0, 0, s * 6.6)
		Wood.lathe(b, [Vector2(0, 0), Vector2(3.6, 0.4), Vector2(6, 2.4), Vector2(6.6, 5), Vector2(5.4, 8), Vector2(2.6, 10), Vector2(1.8, 11)], leather)
		Wood.lathe(b, [Vector2(2.2, 10), Vector2(2.4, 11.6), Vector2(1.4, 13), Vector2(1.5, 18), Vector2(2.2, 21), Vector2(1.2, 23), Vector2(0, 23)], Wood.mat({tone = 1.3, ang = 1.4}))
		b.rotation.x = s * 0.16
	candle(press, -46, 131, 6)

func make_tympan() -> void:
	tympan = Wood.group(coffin, 0, 9.4, 33)
	var f := Wood.mat({tone = 0.8, ang = 1.5})
	for s in [-1, 1]:
		Wood.box(tympan, 2.6, 1.6, 60, f, s * 23, 0, -31)
	Wood.box(tympan, 48, 1.6, 2.6, f, 0, 0, -2); Wood.box(tympan, 48, 1.2, 1.4, iron, 0, 0, -61)
	Wood.box(tympan, 45, 0.5, 58, Wood.mat({tone = 1.35, ang = 0.9, wob = 0.3}), 0, 0.2, -31)
	# the tympan sheet: a creased sheet pasted down to show where the paper goes
	var t := Wood.box(tympan, SHEET.x, 0.12, SHEET.y, Wood.mat({tone = 0.32, ang = 0.2, wob = 0.2}), 0, -0.2, -33)
	t.name = "Standing"
	for s in [-1, 1]: Wood.box(tympan, 0.5, 1.4, 0.5, iron, s * 17.8, -0.6, -33)
	frisket = Wood.group(tympan, 0, -0.9, -61)
	for s in [-1, 1]: Wood.box(frisket, 1.2, 0.6, 58, iron, s * 22, 0, 29)
	Wood.box(frisket, 45, 0.6, 1.2, iron, 0, 0, 58)
	# parchment with the page cut out of it, so that only the type can touch the sheet
	var pch := Wood.mat({tone = 1.15, ang = 0.7, wob = 0.4})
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
	var fw := Wood.mat({tone = 0.5, ang = 0.15, wob = 0.9})
	Wood.box(forme, 3, 1.6, 40, fw, -17, 0.8, 0); Wood.box(forme, 3, 1.6, 40, fw, 16.6, 0.8, 0)
	Wood.box(forme, 40, 1.6, 4, fw, 0, 0.8, -23); Wood.box(forme, 40, 1.6, 2.6, fw, 0, 0.8, 21.6)
	Wood.box(forme, PAGE.x, 2.2, PAGE.y, lead, 0, 1.1, 0)
	Wood.plane(forme, PAGE.x, PAGE.y, forme_m, 0, FORME_TOP, 0)
	for q in [Vector3(19.2, 1.1, -11), Vector3(19.2, 1.1, 11), Vector3(-9, 1.1, 24.8), Vector3(9, 1.1, 24.8)]:
		var g := Wood.group(forme, q.x, q.y, q.z)
		var b := Wood.box(g, 2.0 if q.x > 15 else 7.0, 2.0, 7.0 if q.x > 15 else 2.6, Wood.mat({tone = 2.0, ang = 0.4, glow = 0.35}))
		b.rotation.y = 0.07
		quoins.append(g)

func make_wet() -> void:
	wet_g = Wood.group(self, -150, 0, 170)
	Wood.box(wet_g, 170, 5, 52, oak, 10, 70, 0)
	for s in [-1, 1]:
		for t in [-1, 1]: Wood.box(wet_g, 6, 68, 6, oak_v, 10 + s * 78, 34, t * 20)
	# the trough
	Wood.box(wet_g, 62, 1, 40, oak, 0, 73, 0)
	for s in [-1, 1]:
		Wood.box(wet_g, 62, 11, 2, oak, 0, 78, s * 21); Wood.box(wet_g, 2, 11, 44, oak, s * 31, 78, 0)
	Wood.box(wet_g, 59, 0.4, 40, Wood.mat({tone = 0.5, ang = 0.0, wob = 1.6, gap = 9.0}), 0, 81, 0, false)
	for i in 9: Wood.box(wet_g, SHEET.y * 0.72, 0.8, SHEET.x, pale, -50, 73.2 + i * 0.9, fmod(i * 0.7, 1.0)).rotation.y = fmod(i * 0.013, 0.03)
	heap = Wood.group(wet_g, 62, 73, 0)
	quire = Wood.group(wet_g, -50, 84, 0)
	Wood.box(quire, SHEET.y * 0.72, 1.4, SHEET.x, Wood.mat({tone = 1.9, ang = 0.05, wob = 0.3}))
	candle(wet_g, 88, 72.5, -18)

func make_wash() -> void:
	wash_g = Wood.group(self, 110, 0, 240)
	Wood.box(wash_g, 86, 6, 70, oak, 0, 62, 0)
	for s in [-1, 1]:
		for t in [-1, 1]: Wood.box(wash_g, 6, 60, 6, oak_v, s * 38, 30, t * 30)
		Wood.box(wash_g, 86, 16, 2, oak, 0, 72, s * 35); Wood.box(wash_g, 2, 16, 70, oak, s * 43, 72, 0)
	brush = Wood.group(wash_g, 30, 72, 10)
	Wood.box(brush, 7, 3, 16, oak, 0, 4, 0); Wood.box(brush, 6, 3, 15, Wood.mat({tone = 1.4, ang = 1.5, wob = 1.2, gap = 3.0}), 0, 1.5, 0)
	candle(self, 60, 82, 262); Wood.box(self, 20, 3, 20, oak, 60, 80, 262); Wood.box(self, 5, 78, 5, oak_v, 60, 39, 262)

func make_lines() -> void:
	line_g = Wood.group(self)
	for z in [-70, 190]:
		Wood.tube(line_g, [Vector3(-230, 214, z), Vector3(50, 208, z), Vector3(338, 214, z)], 0.45, pale, 6)
