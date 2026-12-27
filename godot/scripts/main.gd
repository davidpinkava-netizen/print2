extends Node3D
## The first workshop. The stages follow Joseph Moxon, Mechanick Exercises (1683), sections 22 to 24.

const WORD := "NEWES"
const GW := 24
const GH := 32
const VIEWS := {
	"set": [Vector3(240, 186, 22), Vector3(240, 86, -44), 54.0, Vector3(212, 172, 6)],
	"lock": [Vector3(240, 160, 178), Vector3(240, 72, 122), 44.0, Vector3(190, 128, 96)],
	"wet": [Vector3(-142, 172, 272), Vector3(-142, 66, 172), 50.0, Vector3(-84, 140, 200)],
	"ink": [Vector3(70, 176, 80), Vector3(-26, 64, 72), 52.0, Vector3(30, 150, 104)],
	"lay": [Vector3(62, 172, 48), Vector3(-2, 98, 124), 56.0, Vector3(52, 172, 62)],
	"pull": [Vector3(98, 178, 172), Vector3(12, 66, 34), 50.0, Vector3(34, 168, 112)],
	"read": [Vector3(62, 172, 48), Vector3(-2, 98, 124), 56.0, Vector3(52, 172, 62)],
	"wait": [Vector3(170, 148, 40), Vector3(170, 160, 190), 62.0, Vector3(140, 172, 100)],
	"wash": [Vector3(110, 164, 290), Vector3(110, 56, 234), 50.0, Vector3(66, 122, 250)],
	"back": [Vector3(240, 186, 22), Vector3(240, 86, -44), 54.0, Vector3(212, 172, 6)],
}
var shop: Shop
var hud: Hud
var snd: Sounds
var copy: Copy
var cam: Camera3D
var lit_vp: SubViewport
var lit_cam: Camera3D
var light: OmniLight3D
var eye := Vector3(240, 176, 12)
var look := Vector3(240, 95, -52)
var fov := 50.0
var lamp := Vector3(196, 150, -20)

var stage := ""
var busy := false
var held := false
var mouse := Vector2.ZERO
var clock := 0.0

var set_word: Array[String] = []
var set_nodes: Array[Node3D] = []
var foul := {}          # box letter -> wrong letters lying in it
var tight := [0, 0, 0, 0]
var wetness := 0.0
var dip := 0.0
var dipped := false
var ink := PackedFloat32Array()
var pressure := PackedFloat32Array()
var ink_tex: ImageTexture
var press_tex: ImageTexture
var art_tex: ImageTexture
var ball_ink := 0.0
var last_dab := Vector2(-99, -99)
var dab_t := 0.0
var bob := 0.0
var sheet: MeshInstance3D
var sheet_m: ShaderMaterial
var sheet_off := Vector2.ZERO
var run := 70.0           # how far out the carriage stands
var crank := 0.0
var grab := ""
var pull := 0.0           # 0 at rest, 1 full over
var peak := 0.0
var pulls := 0
var good := 0
var hung := 0
var back_i := 0
var shake := 0.0

func _ready() -> void:
	lit_vp = SubViewport.new()
	lit_vp.size = Vector2i(1280, 720)
	lit_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	lit_vp.positional_shadow_atlas_size = 4096
	add_child(lit_vp)
	Wood.lit = lit_vp.get_texture()
	lit_cam = Camera3D.new(); lit_cam.cull_mask = 1; lit_cam.near = 0.05; lit_cam.far = 12
	lit_vp.add_child(lit_cam)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.11
	lit_cam.environment = env
	cam = Camera3D.new(); cam.cull_mask = 2; cam.near = 0.05; cam.far = 12
	var env2 := Environment.new()
	env2.background_mode = Environment.BG_COLOR
	env2.background_color = Hud.INK
	cam.environment = env2
	add_child(cam)
	cam.make_current()
	var edge := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	edge.mesh = q
	var em := ShaderMaterial.new(); em.shader = preload("res://shaders/edge.gdshader")
	em.set_shader_parameter("lit_tex", Wood.lit)
	em.render_priority = 100
	edge.material_override = em; edge.layers = 2; edge.extra_cull_margin = 16000
	edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(edge); edge.position.z = -1
	light = OmniLight3D.new()
	light.omni_range = 7.0; light.light_energy = 1.0; light.omni_attenuation = 1.0
	light.shadow_enabled = true; light.shadow_bias = 0.03; light.light_cull_mask = 1
	add_child(light)
	var day := OmniLight3D.new()
	day.position = Vector3(0.4, 2.2, 1.4); day.omni_range = 8.0; day.light_energy = 0.16; day.light_cull_mask = 1
	add_child(day)
	shop = Shop.new(); add_child(shop)
	hud = Hud.new(); add_child(hud)
	snd = Sounds.new(); add_child(snd)
	copy = Copy.new(); add_child(copy)
	copy.ready_art.connect(func(t):
		art_tex = t
		shop.forme_m.set_shader_parameter("art", t)
		if sheet_m: sheet_m.set_shader_parameter("art", t)
		(hud.sheet_rect.material as ShaderMaterial).set_shader_parameter("art", t))
	ink.resize(GW * GH); pressure.resize(GW * GH)
	ink_tex = map_tex(ink); press_tex = map_tex(pressure)
	shop.forme_m.set_shader_parameter("ink_map", ink_tex)
	var m2 := ShaderMaterial.new(); m2.shader = preload("res://shaders/sheet2d.gdshader")
	hud.sheet_rect.material = m2
	hud.sheet_rect.texture = map_tex(pressure)
	m2.set_shader_parameter("ink_map", ink_tex); m2.set_shader_parameter("press_map", press_tex)
	shop.open_tympan(1); shop.open_frisket(1)
	go("set")
	place_camera(1.0)

# ---------- small tools ----------

func map_image(a: PackedFloat32Array) -> Image:
	var b := PackedByteArray(); b.resize(GW * GH)
	for i in b.size(): b[i] = int(clampf(a[i] * 0.5, 0, 1) * 255)
	return Image.create_from_data(GW, GH, false, Image.FORMAT_L8, b)
func map_tex(a: PackedFloat32Array) -> ImageTexture: return ImageTexture.create_from_image(map_image(a))
func refresh_maps() -> void:
	ink_tex.update(map_image(ink)); press_tex.update(map_image(pressure))

func on_plane(p: Vector3, n := Vector3.UP) -> Vector3:
	var hit = Plane(n, p * Wood.CM).intersects_ray(cam.project_ray_origin(mouse), cam.project_ray_normal(mouse))
	return Vector3(INF, INF, INF) if hit == null else hit / Wood.CM
func near_px(world_cm: Vector3) -> float: return cam.unproject_position(world_cm * Wood.CM).distance_to(mouse)
func at(n: Node3D) -> Vector3: return n.global_position / Wood.CM

func fly(n: Node3D, to: Vector3, t := 0.3) -> Tween:
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "position", to * Wood.CM, t)
	return tw

func swing(f: Callable, a: float, b: float, t: float) -> Tween:
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(f, a, b, t)
	return tw

func place_camera(k: float) -> void:
	var v = VIEWS[stage]
	eye = eye.lerp(v[0], k); look = look.lerp(v[1], k); fov = lerpf(fov, v[2], k); lamp = lamp.lerp(v[3], k)
	var vs := get_viewport().get_visible_rect().size
	var m := (mouse / vs - Vector2(0.5, 0.5)).clampf(-0.5, 0.5)
	var side := (look - eye).cross(Vector3.UP).normalized()
	cam.position = (eye + side * m.x * 9.0 + Vector3(0, -m.y * 5.0, 0)) * Wood.CM
	cam.position += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.004
	cam.look_at(look * Wood.CM)
	cam.fov = fov
	lit_cam.global_transform = cam.global_transform
	lit_cam.fov = fov
	light.position = lamp * Wood.CM
	light.light_energy = 0.85 + sin(clock * 9.0) * 0.03 + sin(clock * 23.0) * 0.03

func go(s: String) -> void:
	stage = s
	busy = false; held = false; grab = ""
	hud.copy_card.visible = s == "set"
	hud.set_buttons([])
	call("enter_" + s)

func _process(dt: float) -> void:
	clock += dt
	shake = maxf(0.0, shake - dt * 4.0)
	var vs := Vector2i(get_window().size)
	if lit_vp.size != vs: lit_vp.size = vs
	place_camera(1.0 - exp(-dt * 4.5))
	for i in shop.flames.size():
		var f: Node3D = shop.flames[i]
		f.scale = Vector3(1, 1.0 + sin(clock * 7.0 + i * 2.0) * 0.08, 1)
	if has_method("tick_" + stage): call("tick_" + stage, dt)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		mouse = e.position
		if has_method("move_" + stage): call("move_" + stage, e.relative)
	elif e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		mouse = e.position
		if e.button_index == MOUSE_BUTTON_LEFT: held = e.pressed
		if e.pressed and not busy and has_method("press_" + stage): call("press_" + stage, e.button_index == MOUSE_BUTTON_RIGHT)
		elif not e.pressed and has_method("release_" + stage): call("release_" + stage)

# ---------- 1. setting ----------

func enter_set() -> void:
	hud.step(0)
	for n in set_nodes: n.queue_free()
	set_nodes.clear(); set_word.clear()
	shop.forme.reparent(shop)
	shop.forme.rotation = Vector3.ZERO
	shop.forme.position = Vector3(240, 80, 120) * Wood.CM
	ink.fill(0); pressure.fill(0); refresh_maps()
	tight = [0, 0, 0, 0]
	for i in 4: seat_quoin(i)
	say_set()

func say_set() -> void:
	var left := WORD.length() - set_word.size()
	hud.words("Set the big line", "Take each letter from its box and it goes into your stick, upside down. The apprentice has set the rest.", "Click a letter in the stick to throw it back." if set_word.size() else "J and U live at the end, after Z.")
	hud.set_buttons([] if left > 0 else [["Slide it into the page", done_set]])

func box_at() -> int:
	var inv := shop.case_g.global_transform.affine_inverse()
	var o := inv * cam.project_ray_origin(mouse)
	var d := inv.basis * cam.project_ray_normal(mouse)
	if absf(d.y) < 0.001: return -1
	var h := (o + d * ((0.035 - o.y) / d.y)) / Wood.CM
	var c := int(floor(h.x / 12.6 + 3.5)); var r := int(floor(h.z / 10.6 + 2.0))
	if c < 0 or c > 6 or r < 0 or r > 3: return -1
	return r * 7 + c

func press_set(_r: bool) -> void:
	for i in set_nodes.size():
		if near_px(at(set_nodes[i]) + Vector3(0, 3, 0)) < 26:
			set_nodes[i].queue_free(); set_nodes.remove_at(i); set_word.remove_at(i)
			for k in set_nodes.size(): fly(set_nodes[k], stick_pos(k), 0.15)
			snd.play("tick", 0.7); say_set(); return
	var b := box_at()
	if b < 0 or set_word.size() >= WORD.length(): return
	var ch: String = Shop.CASE[b]
	if foul.has(ch) and foul[ch].size(): ch = foul[ch].pop_back()
	var n := shop.sort(shop.stick, ch, shop.lead, shop.lead_face)
	n.scale = Vector3(1, 1, -1)   # upside down in the stick, as a compositor sees it
	n.position = shop.stick.to_local(shop.case_g.to_global(shop.case_cell(b) * Wood.CM))
	fly(n, stick_pos(set_word.size()), 0.28)
	set_nodes.append(n); set_word.append(ch)
	snd.play("tick", 1.0 + randf() * 0.2)
	say_set()

func stick_pos(i: int) -> Vector3: return Vector3(-26.5 + i * 5.0, 0.6, 1.2)

func move_set(_rel: Vector2) -> void:
	var b := box_at()
	if b >= 0: hud.note.text = "The box of %s." % Shop.CASE[b]; hud.note.visible = true
func move_back(rel: Vector2) -> void: move_set(rel)

func done_set() -> void:
	busy = true
	copy.set_line("".join(set_word))
	snd.play("wood")
	go("lock")

# ---------- 2. locking up ----------

func enter_lock() -> void:
	hud.step(1)
	for n in set_nodes: n.queue_free()
	set_nodes.clear()
	say_lock("The page is loose letters in an iron frame. Knock the four pale wedges until the page rings.")

func say_lock(s: String, n := "Left click knocks a wedge up. Right click eases it.") -> void:
	hud.words("Lock up the forme", s, n)
	hud.set_buttons([["Lift a corner and try it", try_lift]] if tight.min() > 0 else [])

func seat_quoin(i: int) -> void:
	var g: Node3D = shop.quoins[i]
	var home: Vector3 = [Vector3(19.2, 1.1, -11), Vector3(19.2, 1.1, 11), Vector3(-9, 1.1, 24.8), Vector3(9, 1.1, 24.8)][i]
	var along := Vector3(0, 0, -1) if i < 2 else Vector3(-1, 0, 0)
	fly(g, home - along * (2.6 - tight[i] * 0.7), 0.06)

func press_lock(right: bool) -> void:
	for i in 4:
		if near_px(at(shop.quoins[i])) < 46:
			tight[i] = clampi(tight[i] + (-1 if right else 1), 0, 6)
			seat_quoin(i)
			snd.play("wood", 1.2)
			if tight[i] >= 3: snd.play("ring", 0.8 + tight[i] * 0.09)
			shake = 0.4
			say_lock(["It slides about.", "It bites a little. Still loose.", "Nearly. It gives a dull knock.", "It rings. That one is tight.", "It rings hard. Tight enough.", "Too tight: the page is starting to bow.", "Far too tight: the page is bowing."][tight[i]])
			return

func try_lift() -> void:
	if busy: return
	busy = true
	hud.set_buttons([])
	var tw := swing(func(v): shop.forme.rotation.z = v, 0.0, 0.10, 0.4)
	await tw.finished
	var ok := true
	var msg := ""
	if tight.min() < 3: ok = false; msg = "Letters drop out of the loose side. Knock the dull wedges up until they ring."
	elif tight.max() > 4: ok = false; msg = "The page springs up in the middle. Ease the wedge you knocked too hard."
	snd.play("tick" if not ok else "ring", 0.6)
	await swing(func(v): shop.forme.rotation.z = v, 0.10, 0.0, 0.3).finished
	if not ok:
		busy = false
		say_lock(msg)
		return
	hud.words("Lock up the forme", "Not a letter stirs. It goes to the press.")
	await get_tree().create_timer(0.5).timeout
	await fly(shop.forme, Vector3(240, 125, 110), 0.5).finished
	shop.forme.reparent(shop.coffin)
	shop.forme.position = Vector3(0, 5.4, 0) * Wood.CM
	snd.play("thud")
	go("wet" if wetness == 0.0 else "ink")

# ---------- 3. wetting ----------

func enter_wet() -> void:
	hud.step(2)
	dip = 0.0; dipped = false
	shop.quire.position = Vector3(-50, 84, 0) * Wood.CM
	say_wet("Hold the paper and draw it through the water to the right. Slow makes it wetter.")

func say_wet(s: String) -> void: hud.words("Wet the paper", s, "Dry paper won’t take the ink. Soaked paper lets it spread.")

func press_wet(_r: bool) -> void:
	if near_px(at(shop.quire)) < 150: grab = "quire"; snd.play("paper")
func release_wet() -> void:
	if grab == "quire": grab = ""
	if dipped and at(shop.quire).x > -112: finish_wet()

func tick_wet(dt: float) -> void:
	if grab != "quire": return
	var p := on_plane(at(shop.quire))
	if not p.is_finite(): return
	var x := clampf(p.x + 150, -50, 62)
	var cur := shop.quire.position / Wood.CM
	var nx := move_toward(cur.x, x, 130 * dt)
	var depth := smoothstep(-34, -16, nx) * (1.0 - smoothstep(16, 38, nx))
	if depth > 0.4:
		dip += dt
		if not dipped: snd.play("water")
		elif fmod(clock, 0.6) < dt: snd.play("water", 0.8 + randf() * 0.4, -6)
		dipped = true
	shop.quire.position = Vector3(nx, 87 - depth * 7, 0) * Wood.CM
	shop.quire.rotation.z = -0.12 * depth

func finish_wet() -> void:
	busy = true
	wetness = clampf(dip / 2.0, 0.05, 1.0)
	fly(shop.quire, Vector3(62, 75, 0), 0.4)
	snd.play("paper", 0.7)
	var how := "It is hardly damp. The ink may not take." if wetness < 0.3 else ("It drips. The ink may spread." if wetness > 0.72 else "Limp and cool, not wet. That is right.")
	say_wet(how)
	hud.note.text = "It stands overnight under a weight, so that the damp goes through."
	hud.set_buttons([["Wet it again", func(): wetness = 0.0; go("wet")], ["Morning: go to the press", func(): go("ink")]])

# ---------- 4. inking ----------

func enter_ink() -> void:
	hud.step(3)
	pressure.fill(0); refresh_maps(); pulls = 0
	run = 70; seat_carriage()
	shop.open_tympan(1); shop.open_frisket(1)
	shop.balls.visible = true
	say_ink()
	hud.set_buttons([["Lay the paper", func(): shop.balls.position = Vector3(-78, 81, 72) * Wood.CM; go("lay")]])

func say_ink() -> void:
	var s := "The balls are dry. Dab them on the black ink block."
	if ball_ink > 0.5: s = "The balls are well charged. Beat the type all over, lightly and evenly."
	elif ball_ink > 0.12: s = "The balls are getting dry. Beat on, or go back to the block."
	hud.words("Beat the forme", s, "Hold the button and move. Miss a corner and it prints pale. Too much, and the letters fill.")

func tick_ink(dt: float) -> void:
	if busy: return
	var over_block := false
	var p := on_plane(Vector3(-78, 81, 72))
	if p.is_finite() and absf(p.x + 78) < 24 and absf(p.z - 72) < 22: over_block = true
	else: p = on_plane(Vector3(0, 79, 70))
	if not p.is_finite(): return
	p.x = clampf(p.x, -100, 34); p.z = clampf(p.z, 40, 104)
	dab_t += dt
	var down := held
	bob = move_toward(bob, (0.5 + 0.5 * cos(dab_t * TAU / 0.24)) * 4.0 if down else 6.0, dt * 60)
	shop.balls.position = shop.balls.position.lerp(Vector3(p.x, (81 if over_block else 79.4) + bob, p.z) * Wood.CM, 1.0 - exp(-dt * 25))
	if down and dab_t >= 0.24:
		dab_t = 0.0
		snd.play("dab", 0.9 + randf() * 0.3, -3)
		if over_block: ball_ink = minf(1.0, ball_ink + 0.3)
		elif absf(p.x) < 22 and absf(p.z - 70) < 26: beat(p.x, p.z - 70)
		say_ink()

## Two balls, side by side along the page.
func beat(x: float, z: float) -> void:
	for s in [-6.6, 6.6]:
		for j in GH:
			for i in GW:
				# the map is kept the way the sheet reads, so left and right change places
				var cx := (0.5 - (i + 0.5) / GW) * Shop.PAGE.x
				var cz := ((j + 0.5) / GH - 0.5) * Shop.PAGE.y
				var d := Vector2(cx - x, cz - (z + s)).length()
				if d < 8.5: ink[j * GW + i] = minf(2.0, ink[j * GW + i] + ball_ink * 0.34 * (1.0 - smoothstep(4.5, 8.5, d)))
	ball_ink *= 0.955
	ink_tex.update(map_image(ink))

# ---------- 5. laying on ----------

func enter_lay() -> void:
	hud.step(4)
	sheet_m = Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.4, ang = 0.9, wob = 0.3})
	sheet_m.set_shader_parameter("art", art_tex)
	sheet_m.set_shader_parameter("ink_map", ink_tex); sheet_m.set_shader_parameter("press_map", press_tex)
	sheet = Wood.plane(shop.tympan, Shop.SHEET.x, Shop.SHEET.y, sheet_m, 0, -1.4, -33, 6, true)
	sheet.rotation.z = PI
	hud.words("Lay the paper", "Line it up with the darker sheet pasted on the frame, then click.", "Crooked paper prints crooked.")

func tick_lay(_dt: float) -> void:
	if busy: return
	var n := shop.tympan.global_transform.basis.y
	var p := on_plane(at(shop.tympan), n)
	if not p.is_finite(): return
	var l := shop.tympan.to_local(p * Wood.CM) / Wood.CM
	sheet_off = Vector2(clampf(l.x, -8, 8), clampf(l.z + 33, -9, 9))
	sheet.position = Vector3(sheet_off.x, -2.2, -33 + sheet_off.y) * Wood.CM

func press_lay(_r: bool) -> void:
	busy = true
	snd.play("paper")
	sheet.position.y = -0.005
	hud.words("Lay the paper", "The parchment frame folds over it, and both fold down on the type.")
	await swing(shop.open_frisket, 1.0, 0.0, 0.7).finished
	snd.play("tick", 0.6)
	await swing(shop.open_tympan, 1.0, 0.0, 0.8).finished
	snd.play("wood", 0.7)
	go("pull")

# ---------- 6. running in and pulling ----------

func enter_pull() -> void:
	hud.step(5)
	peak = 0; pull = 0
	say_pull()

func bite() -> float: return 0.56
func force() -> float: return clampf((pull - bite()) / 0.25, 0, 2)

func say_pull() -> void:
	var s := ""
	if run > 40: s = "Turn the crank to run the carriage in, until the first white mark is under the front of the platen."
	elif pulls == 0: s = "Pull the bar towards you until it bites, then let go."
	elif pulls == 1: s = "Half the page is printed. Run in to the second mark, and pull again."
	else: s = "Turn the crank back to run the carriage out."
	hud.words("Run in and pull", s, "The platen covers half the page, so every sheet takes two pulls.")
	hud.set_buttons([["Lift the paper", peel]] if run > 62 and pulls > 0 else [])

func crank_at() -> Vector3: return at(shop.rounce) + Vector3(8, 0, 0)
func handle_at() -> Vector3: return shop.bar.to_global(Vector3(2, -1, 74) * Wood.CM) / Wood.CM

func press_pull(_r: bool) -> void:
	if near_px(handle_at()) < 95: grab = "bar"; peak = 0; snd.play("creak", 1.2, -8)
	elif near_px(crank_at()) < 120 and pull < 0.1: grab = "crank"

func move_pull(rel: Vector2) -> void:
	if grab == "crank":
		var c := cam.unproject_position(crank_at() * Wood.CM)
		var a := (mouse - rel - c).angle_to(mouse - c)
		if (mouse - c).length() < 8: return
		var before := run
		run = clampf(run - a * 9.5, -14, 70)
		crank += a
		if int(before / 7) != int(run / 7): snd.play("wood", 0.5 + randf() * 0.1, -10)
		seat_carriage(); say_pull()
	elif grab == "bar":
		# towards you is down and to the right on screen
		var d := rel.dot(Vector2(0.8, 0.6)) / 420.0
		var over := maxf(0, pull - bite())
		var was := pull
		pull = clampf(pull + d / (1.0 + over * 9.0 if d > 0 else 1.0), 0, 1)
		if was < bite() and pull >= bite(): snd.play("thud", 0.9); shake = 0.6
		elif over > 0 and int(was * 30) != int(pull * 30): snd.play("creak", 0.7 + over, -4)
		peak = maxf(peak, force())
		seat_bar()

func release_pull() -> void:
	if grab == "bar":
		if peak > 0.02: stamp()
		busy = true
		var back := swing(func(v): pull = v; seat_bar(), pull, 0.0, 0.35)
		await back.finished
		snd.play("wood", 0.6)
		busy = false
		say_pull()
	grab = ""

func seat_bar() -> void:
	shop.bar.rotation.y = lerpf(deg_to_rad(-68), deg_to_rad(46), pull)
	shop.platen.position.y = -minf(pull / bite(), 1.0) * 7.4 * Wood.CM

func seat_carriage() -> void:
	shop.coffin.position.z = run * Wood.CM
	shop.rounce.rotation.x = -(70.0 - run) / 9.5

## Records where the platen came down, and how hard.
func stamp() -> void:
	for j in GH:
		var z := ((j + 0.5) / GH - 0.5) * Shop.PAGE.y + run
		if absf(z) > 11.6: continue
		var edge := 1.0 - smoothstep(10.4, 11.6, absf(z))
		for i in GW: pressure[j * GW + i] = maxf(pressure[j * GW + i], peak * edge)
	pulls += 1
	refresh_maps()
	shake = 0.8 * peak

func peel() -> void:
	if busy: return
	busy = true
	hud.set_buttons([])
	sheet_m.set_shader_parameter("is_printed", 1.0)
	for m in [sheet_m, hud.sheet_rect.material]:
		m.set_shader_parameter("wet", wetness)
		m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	stage = "read"
	hud.step(6)
	hud.words("Lift the paper", "The ink holds on to it a little.")
	await swing(shop.open_tympan, 0.0, 1.0, 0.9).finished
	snd.play("paper", 0.8)
	await swing(shop.open_frisket, 0.0, 1.0, 0.7).finished
	snd.play("paper", 1.2)
	await get_tree().create_timer(0.7).timeout
	go("read")

# ---------- 7. reading ----------

func enter_read() -> void:
	hud.step(6)
	var r := read_sheet()
	hud.show_reading(r)
	hud.words("Read the sheet", "Hold it to the light. Every mark on it came from something you did.")
	hud.set_buttons([["Throw it away", func(): after_read(false)], ["Hang it up to dry", func(): after_read(true)]])

func zone(name_only := false) -> Array:
	var out := []
	for r in 3:
		for c in 3:
			var ik := 0.0; var pr := 0.0; var n := 0
			for j in range(r * GH / 3, (r + 1) * GH / 3):
				for i in range(c * GW / 3, (c + 1) * GW / 3):
					ik += ink[j * GW + i]; pr += pressure[j * GW + i]; n += 1
			var where: String = ["top", "middle", "foot"][r] + ["  left", "", " right"][c].replace("  ", " ")
			out.append({where = "the " + where, ink = ik / n, press = pr / n})
	return out

func list_places(a: Array) -> String:
	if a.size() >= 7: return "nearly everywhere"
	if a.size() > 3: return "in %d places, worst at %s" % [a.size(), a[0]]
	if a.size() == 1: return "at " + a[0]
	return "at " + ", ".join(a.slice(0, a.size() - 1)) + " and " + a[-1]

func read_sheet() -> Array:
	var z := zone()
	var pale_ink := []; var fat := []; var soft := []; var hard := []
	for q in z:
		if q.press < 0.25: continue
		if q.ink < 0.62: pale_ink.append(q.where)
		if q.ink > 1.45: fat.append(q.where)
		if q.press < 0.62: soft.append(q.where)
		if q.press > 1.45: hard.append(q.where)
	var bare := 0; var twice := 0
	for j in GH:
		if pressure[j * GW] < 0.2: bare += 1
	var o := []
	if bare == GH: o.append(["Nothing printed.", "The platen never bit. Pull the bar further."])
	elif bare >= 3: o.append(["A blank band across the page.", "The platen missed it. Stop the carriage at both marks."])
	if pale_ink.size(): o.append(["Pale %s." % list_places(pale_ink), "The type was short of ink there. Beat it again."])
	if fat.size(): o.append(["Black and filled in %s." % list_places(fat), "Too much ink. Print a sheet or two to clear it."])
	if soft.size() and bare < GH: o.append(["Weak and broken %s." % list_places(soft), "Not enough pull. Let it bite harder."])
	if hard.size(): o.append(["Heavy %s." % list_places(hard), "Too much pull. It is bruising your letters."])
	if wetness < 0.3: o.append(["Speckled all over.", "The paper is too dry. Wet more, and slower."])
	elif wetness > 0.72: o.append(["The lines have spread.", "The paper is too wet. Draw it through faster."])
	if sheet_off.length() > 1.6: o.append(["The page sits crooked on the paper.", "Line the sheet up with the pasted one."])
	var w := "".join(set_word)
	if w != WORD: o.append(["It says “%s”." % w, "The copy says %s. Only the case can mend that." % WORD])
	if o.is_empty(): o.append(["Black, sharp and even.", "Tobias Ward will want more of these."]); return o
	return o.slice(0, 4)

func after_read(keep: bool) -> void:
	if busy: return
	var clean: bool = read_sheet()[0][0].begins_with("Black, sharp")
	hud.hide_reading()
	# the paper carries ink away
	for i in ink.size(): ink[i] *= 0.45
	if keep:
		hung += 1
		if clean: good += 1
		hang()
		hud.hung.text = "%d hung up, %d of them clean" % [hung, good]
		snd.play("paper")
	sheet.queue_free(); sheet = null
	refresh_maps()
	hud.set_buttons([["Break up the page", func(): go("wash")], ["Print another", func(): go("ink")]])
	hud.words("Another?", "The type still has some ink on it, so beat it more lightly this time.", "A pair of men printed about 250 sheets an hour.")
	busy = false
	hud.step(3)
	stage = "wait"

func tick_wait(_dt: float) -> void: pass

func hang() -> void:
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.6, ang = 0.9, wob = 0.3})
	m.set_shader_parameter("art", art_tex)
	m.set_shader_parameter("ink_map", map_tex(ink_before())); m.set_shader_parameter("press_map", map_tex(pressure))
	m.set_shader_parameter("wet", wetness); m.set_shader_parameter("is_printed", 1.0)
	m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	var k := (hung - 1) % 12
	var p := Wood.plane(shop.line_g, Shop.SHEET.x, Shop.SHEET.y, m, 76 + (k % 6) * 38, 187, 190 + (k / 6) * 6, 4, true)
	p.rotation = Vector3(PI / 2 + 0.05, PI + randf_range(-0.08, 0.08), 0)

func ink_before() -> PackedFloat32Array:
	var a := ink.duplicate()
	for i in a.size(): a[i] /= 0.45
	return a

# ---------- 8. washing ----------

func enter_wash() -> void:
	hud.step(7)
	shop.open_tympan(1); shop.open_frisket(1)
	shop.forme.reparent(shop)
	fly(shop.forme, Vector3(110, 66, 238), 0.6)
	hud.words("Wash the forme", "Scrub the ink off with lye. Hold the button and brush.", "Ink left to dry will spoil the letters.")

func tick_wash(dt: float) -> void:
	if busy: return
	var p := on_plane(Vector3(110, 69, 238))
	if not p.is_finite(): return
	var l := Vector3(clampf(p.x - 110, -34, 34), 7.5 if held else 11.0, clampf(p.z - 240, -28, 28))
	shop.brush.position = shop.brush.position.lerp((l + Vector3(0, 62, 0)) * Wood.CM, 1.0 - exp(-dt * 20))
	if not held: return
	if fmod(clock, 0.35) < dt: snd.play("water", 1.4 + randf() * 0.4, -5)
	var left := 0.0
	for j in GH:
		for i in GW:
			var cx := (0.5 - (i + 0.5) / GW) * Shop.PAGE.x
			var cz := ((j + 0.5) / GH - 0.5) * Shop.PAGE.y - 2.0
			if absf(cx - l.x) < 5 and absf(cz - l.z) < 9: ink[j * GW + i] = maxf(0, ink[j * GW + i] - dt * 2.4)
			left = maxf(left, ink[j * GW + i])
	ink_tex.update(map_image(ink))
	if left < 0.06:
		busy = true
		ink.fill(0); refresh_maps()
		hud.words("Wash the forme", "Clean. Rinse it, and it can go back to the case.")
		hud.set_buttons([["Put the letters back", func(): go("back")]])

# ---------- 9. distributing ----------

func enter_back() -> void:
	hud.step(8)
	shop.forme.position = Vector3(240, 80, 120) * Wood.CM
	back_i = 0
	for i in set_word.size():
		var n := shop.sort(shop.stick, set_word[i], shop.lead, shop.lead_face)
		n.scale = Vector3(1, 1, -1); n.position = stick_pos(i) * Wood.CM
		set_nodes.append(n)
	say_back("Read the letter at the end of the stick, and drop it in its own box.")

func say_back(s: String) -> void: hud.words("Put the letters back", s, "Put one in the wrong box, and the wrong letter will come up when you next reach for it.")

func press_back(_r: bool) -> void:
	var b := box_at()
	if b < 0 or set_nodes.is_empty(): return
	var n: Node3D = set_nodes.pop_back()
	var ch: String = set_word[set_nodes.size()]
	var box_ch: String = Shop.CASE[b]
	if box_ch != ch:
		if not foul.has(box_ch): foul[box_ch] = []
		foul[box_ch].append(ch)
	var tw := fly(n, shop.stick.to_local(shop.case_g.to_global(shop.case_cell(b) * Wood.CM)) / Wood.CM, 0.25)
	tw.tween_callback(n.queue_free)
	snd.play("tick", 0.8)
	if set_nodes.is_empty():
		var wrong := 0
		for k in foul: wrong += foul[k].size()
		say_back("The case is full again." if wrong == 0 else "The case is full again. %d %s not where it should be." % [wrong, "letter is" if wrong == 1 else "letters are"])
		hud.set_buttons([["Set the next sheet", func(): go("set")]])
