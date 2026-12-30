class_name Traces
extends Node
## The paper that gathers in the shop: nothing is there on the first morning, and every job leaves its own sheets behind.
## A clean sheet of a title not yet on the walls is nailed up; one copy hangs over the line; the first pull is let fall on
## the floor. A pale one leaves a crushed sheet besides, a spoiled one two, and nothing of it is hung. When a kind of
## place is full, the newest takes the place of the oldest. All of it is read from the ledger, so a kept game shows its own.

const FLOOR := [[70, 90, 0.5, 5.0, 0], [84, 124, 2.0, 7.0, 1], [42, 114, 2.9, 4.0, 2], [124, 66, 0.4, 5.0, 0], [166, 96, 1.2, 4.0, 2], [186, 40, 3.9, 5.0, 2], [-122, 34, 2.6, 5.0, 0]]   # x, z, turn, curl, kind: first where the counter sees them
const WALL := [[70, 88, 0.03, 0], [109, 92, -0.06, 1], [236, 176, 0.04, 1], [274, 177, -0.05, 0], [255, 128, 0.02, 1]]     # the first two on the back wall, at x and height; the rest on the shaded wall, at z and height
const LINE := [[-83, 190, 0], [-79, -70, 0], [-122, 190, 0], [-119, -70, 0], [-152, 190, 1], [-110, -70, 1], [-161, 190, 0], [-159, -70, 0], [-190, 190, 0], [-190, -70, 0]]   # x, z, hung over another
const WADS := [[52, 84, 4.2], [172, 134, 3.6], [150, -40, 4.0], [134, 104, 3.8], [196, 70, 4.1], [90, 60, 3.7]]
const BASKET := 7
var shop: Shop
var page: Page                # sets out the old sheets anew, apart from the page on the bench
var up := {}                  # place -> [number in the ledger, node]
var shown := -1               # how many jobs of the ledger are to be seen
var of: Ledger
var arts := {}
var busy := false
var wads: Clutter

func _ready() -> void:
	page = Page.new(); add_child(page); page.vp.size = Vector2i(512, 700)

## Which sheet lies where, after these jobs: place -> number in the ledger; wads -> how many have been crushed.
static func plan(log_: Array) -> Dictionary:
	var p := {wads = 0}; var f := 0; var l := 0; var w := 0; var titles := []
	for i in log_.size():
		var j: Dictionary = log_[i]
		p["floor%d" % (f % FLOOR.size())] = i; f += 1
		p.wads += {clean = 0, pale = 1, spoiled = 2}[j.quality]
		if j.quality == "spoiled": continue
		p["line%d" % (l % LINE.size())] = i; l += 1
		if j.quality == "clean" and not j.id in titles: titles.append(j.id); p["wall%d" % (w % WALL.size())] = i; w += 1
	return p

func follow(led: Ledger) -> void:
	if busy or (led == of and led.log.size() == shown): return
	busy = true
	var fresh := led == of and led.log.size() > shown
	if led != of: for k in up: up[k][1].queue_free()
	if led != of: up = {}; arts = {}
	of = led; shown = led.log.size()
	var p := plan(led.log.slice(0, shown))
	for k in p:
		if k == "wads" or (up.has(k) and up[k][0] == p[k]): continue
		var j: Dictionary = led.log[p[k]]; var art: Texture2D = await art_of(led, j)
		if led != of or not is_inside_tree(): break
		if up.has(k): up[k][1].queue_free()
		up[k] = [p[k], place(k, material(art, j.quality), fresh)]
	var bits: int = p.wads
	if not up.has("wads") or up.wads[0] != bits:
		if up.has("wads"): up.wads[1].queue_free()
		up.wads = [bits, crush(bits)]
	busy = false

func art_of(led: Ledger, j: Dictionary) -> Texture2D:
	var key := str([j.id, j.tier, j.get("way", "under"), j.get("border", ""), j.get("pic", {})])
	if not arts.has(key): var o := led.order(j.id); arts[key] = await page.set_out(o, led.text_of(o, j.tier), j.get("way", "under"), j.get("border", ""), led.box.cut_picture(o, j.get("pic", {})))
	return arts[key]

static func material(art: Texture2D, quality: String) -> ShaderMaterial:
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.2, ang = 0.9, wob = 0.1, lo = -0.2, side = 0.0, turn = 0.6})
	var one := Image.create(1, 1, false, Image.FORMAT_L8); one.fill(Color.from_hsv(0, 0, {clean = 0.52, pale = 0.33, spoiled = 0.86}[quality])); var t := ImageTexture.create_from_image(one)
	m.set_shader_parameter("art", art); m.set_shader_parameter("ink_map", t); m.set_shader_parameter("press_map", t); m.set_shader_parameter("is_printed", 1.0)
	return m

func place(k: String, m: ShaderMaterial, fresh: bool) -> Node3D:
	m.set_shader_parameter("lot", fposmod(hash(k) * 0.0618034, 1.0))
	var i := int(k.right(-4 if k[0] != "f" else -5)); var g := Node3D.new(); shop.add_child(g)
	match k[0]:
		"f": var a: Array = FLOOR[i]; Clutter.sheet(g, Vector3(a[0], 0.1 + i * 0.12, a[1]), a[2], m, a[3], a[4])
		"l": shop.sheet_over(g, LINE[i][0], 209.0 + 1.2 * LINE[i][2], LINE[i][1], i, m)
		"w":
			var a: Array = WALL[i]; var back: bool = i < 2
			var at := Vector3(a[0], a[1], -147) if back else Vector3(-229.4, a[1], a[0])
			var o := Clutter.sheet(g, at, 0.0, m, 4.0, a[3])
			o.basis = (Basis() if back else Basis(Vector3.UP, PI / 2)) * Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.UP, a[2])
			var nk := Joiner.new(g); var out := Vector3.BACK if back else Vector3.RIGHT
			for q in [-1.0, 1.0]: nk.nail(shop.iron, at + out * 0.6 + Vector3.UP * 20.5 + (Vector3(q * 15, 0, 0) if back else Vector3(0, 0, q * 15)), out, 0.6)
			nk.done()
	if fresh: m.set_shader_parameter("there", 0.0); create_tween().tween_method(func(v: float): m.set_shader_parameter("there", v), 0.0, 1.0, 0.8)
	return g

## Paper crushed in the fist: some lies about, the rest finds the basket.
func crush(n: int) -> Node3D:
	var g := Node3D.new(); shop.add_child(g); var k := Joiner.new(g); var r := RandomNumberGenerator.new(); r.seed = 5
	for i in mini(n, WADS.size() + BASKET):
		if i % 2 == 0 and i / 2 < WADS.size(): var w: Array = WADS[i / 2]; Clutter.ball_of(k, Vector3(w[0], 0, w[1]), w[2], r)
		else: var q := (i - 1) / 2 if i / 2 < WADS.size() else i - WADS.size(); Clutter.ball_of(k, Vector3(166 + cos(q * 1.05) * 8, 21 + (q % 3) * 3, -6 + sin(q * 1.05) * 8), 4.6, r)
	k.done(); return g
