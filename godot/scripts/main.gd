extends Node3D
## The first workshop. The stages follow Joseph Moxon, Mechanick Exercises (1683), sections 22 to 24.

const WORD := "NEWES"
const GW := 24
const GH := 32
const VIEWS := {   # eye, look, field of view, lamp
	"room": [Vector3(300, 170, 246), Vector3(40, 88, 30), 62.0, Vector3(110, 170, 150)],
	"set": [Vector3(234, 167, 22), Vector3(234, 89, -41), 54.0, Vector3(200, 160, -14)],
	"back": [Vector3(234, 167, 22), Vector3(234, 89, -41), 54.0, Vector3(200, 160, -14)],
	"lock": [Vector3(240, 152, 170), Vector3(240, 78, 126), 46.0, Vector3(188, 108, 106)],
	"wet": [Vector3(-138, 164, 262), Vector3(-138, 82, 170), 50.0, Vector3(-84, 130, 206)],
	"ink": [Vector3(64, 166, 90), Vector3(-26, 66, 72), 54.0, Vector3(30, 146, 100)],
	"lay": [Vector3(30, 146, 44), Vector3(-2, 109, 116), 50.0, Vector3(50, 150, 50)],
	"pull": [Vector3(104, 162, 172), Vector3(6, 89, 26), 53.0, Vector3(34, 150, 112)],
	"bite": [Vector3(96, 156, 154), Vector3(8, 94, 22), 47.0, Vector3(34, 150, 112)],
	"peel": [Vector3(50, 134, 34), Vector3(0, 104, 100), 56.0, Vector3(50, 134, 46)],
	"read": [Vector3(50, 134, 34), Vector3(0, 104, 100), 56.0, Vector3(50, 134, 46)],
	"wait": [Vector3(58, 150, 62), Vector3(170, 173, 190), 60.0, Vector3(104, 172, 84)],
	"wash": [Vector3(110, 154, 282), Vector3(110, 66, 238), 48.0, Vector3(66, 112, 252)],
}
var shop: Shop
var hud: Hud
var snd: Sounds
var copy: Copy
var cam: Camera3D
var lit_vp: SubViewport
var lit_cam: Camera3D
var light: OmniLight3D
var view := "room"
var eye := Vector3.ZERO
var facing := Quaternion.IDENTITY
var fov := 50.0
var lamp := Vector3.ZERO
var from_eye := Vector3.ZERO
var from_facing := Quaternion.IDENTITY
var from_fov := 50.0
var from_lamp := Vector3.ZERO
var trip := 1.0           # how far along the way to the next bench, 0 to 1
var trip_time := 1.0
var push := 0.0           # leaning in as the press bites
var sway_on := true
var gap_at := -1          # where in the line a letter was taken out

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
var kick := 0.0            # the camera's knock, in degrees, and its speed
var kick_v := 0.0
var want := 0.0           # where the hand would have the bar
var hold_off := 0.0
var knocked := false
var crank_v := 0.0
var mixed := 0.0          # how evenly the ink lies on the balls
var dab_hit := false
var sway := Vector2.ZERO
var quire_x := -50.0
var quire_y := 84.0
var lag := PackedFloat32Array()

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
	env.ambient_light_energy = 0.09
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
	light.omni_range = 7.0; light.light_energy = 1.0; light.omni_attenuation = 1.35
	light.shadow_enabled = true; light.shadow_bias = 0.03; light.light_cull_mask = 1
	add_child(light)
	var day := OmniLight3D.new()
	day.position = Vector3(0.4, 2.2, 1.4); day.omni_range = 8.0; day.light_energy = 0.09; day.light_cull_mask = 1
	add_child(day)
	# first light through the leaded window, over the press and on to the floor
	var sun := SpotLight3D.new()
	sun.spot_range = 11.0; sun.spot_angle = 24.0; sun.spot_attenuation = 0.4
	sun.light_energy = 1.6; sun.spot_angle_attenuation = 0.2; sun.shadow_enabled = true; sun.shadow_bias = 0.02; sun.light_cull_mask = 1
	add_child(sun); sun.look_at_from_position(Vector3(-1.75, 3.35, -4.1), Vector3(0.9, 0.0, 1.2))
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
	pull = 0.0; seat_bar(); seat_carriage()
	view = "room"; eye = VIEWS.room[0]; facing = aim(VIEWS.room); from_eye = eye; from_facing = facing
	place_camera(0.0, true)
	hud.words("Type High", "London, 1647. One sheet to print: strange news from Islington.")
	stage = "open"
	hud.copy_card.visible = false
	await get_tree().create_timer(2.2).timeout
	if stage == "open": go("set")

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

func aim(v: Array) -> Quaternion:
	return Basis.looking_at((v[1] - v[0]).normalized(), Vector3.UP).get_rotation_quaternion()

func set_view(name: String) -> void:
	from_eye = eye; from_facing = facing; from_fov = fov; from_lamp = lamp
	view = name
	trip = 0.0
	trip_time = clampf(0.7 + from_eye.distance_to(VIEWS[name][0]) / 260.0 + from_facing.angle_to(aim(VIEWS[name])) * 0.22, 0.6, 1.8)

func moving() -> bool: return trip < 0.8

func place_camera(dt: float, jump := false) -> void:
	var v = VIEWS[view]
	trip = 1.0 if jump else minf(1.0, trip + dt / trip_time)
	var t := trip * trip * (3.0 - 2.0 * trip)
	var to := aim(v)
	eye = from_eye.lerp(v[0], t); fov = lerpf(from_fov, v[2], t); lamp = from_lamp.lerp(v[3], t)
	var far := clampf(from_eye.distance_to(v[0]) / 200.0 - 0.3, 0.0, 1.0)
	eye.y += sin(t * PI) * 14.0 * far
	facing = from_facing.slerp(to, t)
	if far > 0.0:   # on a long way across the shop, look up and see the room
		var f := (from_facing.slerp(to, 0.5) * Vector3.FORWARD) * Vector3(1, 0, 1)
		if f.length() > 0.05:
			var mid := Basis.looking_at((f.normalized() + Vector3(0, -0.25, 0)).normalized(), Vector3.UP).get_rotation_quaternion()
			facing = facing.slerp(from_facing.slerp(mid, t).slerp(mid.slerp(to, t), t), far)
	push = lerpf(push, clampf(force(), 0, 1) if stage == "pull" else 0.0, 1.0 - exp(-dt * 7.0))
	var e2 := eye.lerp(VIEWS["bite"][0], push); var f2 := facing.slerp(aim(VIEWS["bite"]), push)
	var vs := get_viewport().get_visible_rect().size
	var m := (mouse / vs - Vector2(0.5, 0.5)).clampf(-0.5, 0.5)
	if not sway_on: m = Vector2.ZERO
	elif stage in ["lock", "ink", "lay"]: m *= 0.5
	if not held: sway = sway.lerp(m, 1.0 - exp(-dt * 4.0))   # keep the head still while the hands work
	var b := Basis(f2)
	cam.basis = b
	cam.position = (e2 + b.x * sway.x * 9.0 + Vector3(0, -sway.y * 5.0, 0)) * Wood.CM
	cam.rotate_object_local(Vector3.UP, sway.x * 0.07)
	cam.rotate_object_local(Vector3.RIGHT, deg_to_rad(-kick))
	cam.position.y -= kick * 0.016
	cam.fov = lerpf(fov, VIEWS["bite"][2], push)
	lit_cam.global_transform = cam.global_transform
	lit_cam.fov = cam.fov
	light.position = lamp * Wood.CM
	light.light_energy = 1.15 + sin(clock * 9.0) * 0.03 + sin(clock * 23.0) * 0.03

func go(s: String) -> void:
	stage = s
	if view != s: set_view(s)
	busy = false; held = false; grab = ""
	hud.copy_card.visible = s == "set"
	hud.set_buttons([])
	call("enter_" + s)

func _process(dt: float) -> void:
	clock += dt
	var left := dt
	while left > 0.0:   # a spring: nine beats a second, soon still
		var h := minf(left, 1.0 / 240.0); left -= h
		kick_v += (-kick * 3200.0 - kick_v * 56.0) * h
		kick += kick_v * h
	var vs := Vector2i(get_window().size)
	if lit_vp.size != vs: lit_vp.size = vs
	place_camera(dt)
	point()
	for i in shop.flames.size():
		var f: Node3D = shop.flames[i]
		f.scale = Vector3(1, 1.0 + sin(clock * 7.0 + i * 2.0) * 0.08, 1)
	if has_method("tick_" + stage): call("tick_" + stage, dt)

## The hand shows over whatever can be used.
func point() -> void:
	var on := false
	if held: Input.set_default_cursor_shape(Input.CURSOR_DRAG); return
	if not busy and not moving():
		match stage:
			"set": on = letter_at() >= 0 or (box_at() >= 0 and set_word.size() < WORD.length())
			"lock":
				for i in 4: on = on or near_px(at(shop.quoins[i])) < 46
			"wet": on = near_px(Vector3(-150 + quire_x, quire_y, 170)) < 170
			"pull": on = near_px(handle_at()) < 95 or near_px(crank_at()) < 120
			"back": on = box_at() >= 0
			"ink", "lay", "wash": on = true
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if on else Input.CURSOR_ARROW)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE: hud.pause(self); return
	if stage == "pull" and not busy and grab == "" and pull < 0.1:
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			roll(-1.6 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.6); return
		if e is InputEventKey and e.pressed and e.keycode in [KEY_A, KEY_D]:
			roll(-1.6 if e.keycode == KEY_D else 1.6); return
	if e is InputEventMouseMotion:
		mouse = e.position
		if has_method("move_" + stage): call("move_" + stage, e.relative)
	elif e is InputEventMouseButton and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		mouse = e.position
		if e.button_index == MOUSE_BUTTON_LEFT: held = e.pressed
		if e.pressed and not busy and not moving() and has_method("press_" + stage): call("press_" + stage, e.button_index == MOUSE_BUTTON_RIGHT)
		elif not e.pressed and has_method("release_" + stage): call("release_" + stage)

func jolt(deg: float) -> void: kick_v += deg * 95.0

## Up and over, for things carried in the hand.
func arc(n: Node3D, to: Vector3, high: float, t: float, tilt := 0.0) -> Tween:
	var a := n.position; var b := to * Wood.CM; var r := n.rotation
	var tw := create_tween()
	tw.tween_method(func(v: float):
		var e := v * v * (3.0 - 2.0 * v)
		n.position = a.lerp(b, e) + Vector3(0, 4.0 * e * (1.0 - e) * high * Wood.CM, 0)
		n.rotation = r + Vector3(0, 0, sin(v * PI) * tilt), 0.0, 1.0, t)
	return tw

## A hinged thing that falls, slaps down and settles.
func fall(f: Callable, t: float, sound: String, pitch: float, bounce := 0.03) -> void:
	var tw := create_tween()
	tw.tween_method(f, 1.0, 0.0, t).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): snd.play(sound, pitch); jolt(0.12))
	tw.tween_method(f, 0.0, bounce, 0.07).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_method(f, bounce, 0.0, 0.07).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await tw.finished

# ---------- 1. setting ----------

func enter_set() -> void:
	hud.step(0)
	for n in set_nodes: n.queue_free()
	set_nodes.clear(); set_word.clear(); gap_at = -1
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
	var wrong := left == 0 and "".join(set_word) != WORD
	if wrong: hud.say.text = "You have set %s. The copy says %s. Throw back the wrong letter, and the next one goes in its place." % ["".join(set_word), WORD]
	hud.set_buttons([] if left > 0 else [["Print it anyway" if wrong else "Slide it into the page", done_set]])

func box_at() -> int:
	var inv := shop.case_g.global_transform.affine_inverse()
	var o := inv * cam.project_ray_origin(mouse)
	var d := inv.basis * cam.project_ray_normal(mouse)
	if absf(d.y) < 0.001: return -1
	var h := (o + d * ((0.035 - o.y) / d.y)) / Wood.CM
	var c := int(floor(h.x / 12.6 + 3.5)); var r := int(floor(h.z / 10.6 + 2.0))
	if c < 0 or c > 6 or r < 0 or r > 3: return -1
	return r * 7 + c

func letter_at() -> int:
	var best := -1; var d := 26.0
	for i in set_nodes.size():
		var x := near_px(at(set_nodes[i]) + Vector3(0, 3, 0))
		if x < d: d = x; best = i
	return best

func press_set(_r: bool) -> void:
	var i := letter_at()
	if i >= 0:
			gap_at = i
			var out: Node3D = set_nodes[i]; var home := Shop.CASE.find(set_word[i])
			arc(out, shop.stick.to_local(shop.case_g.to_global(shop.case_cell(home) * Wood.CM)) / Wood.CM, 9, 0.32, 0.4).tween_callback(func(): snd.play("tick", 0.8); out.queue_free())
			set_nodes.remove_at(i); set_word.remove_at(i)
			for k in set_nodes.size(): fly(set_nodes[k], stick_pos(k), 0.15)
			say_set(); return
	var b := box_at()
	if b < 0 or set_word.size() >= WORD.length(): return
	var ch: String = Shop.CASE[b]
	if foul.has(ch) and foul[ch].size(): ch = foul[ch].pop_back()
	var n := shop.sort(shop.stick, ch, shop.lead, shop.lead_face)
	n.scale = Vector3(1, 1, -1)   # upside down in the stick, as a compositor sees it
	n.position = shop.stick.to_local(shop.case_g.to_global(shop.case_cell(b) * Wood.CM))
	snd.play("tick", 1.5, -14)
	var place := gap_at if gap_at >= 0 and gap_at <= set_word.size() else set_word.size()
	gap_at = -1
	for k in range(place, set_nodes.size()): fly(set_nodes[k], stick_pos(k + 1), 0.15)
	arc(n, stick_pos(place), 9, 0.32, 0.4).tween_callback(func(): snd.play("tick", 1.0 + randf() * 0.2))
	set_nodes.insert(place, n); set_word.insert(place, ch)
	say_set()

func stick_pos(i: int) -> Vector3: return Vector3(-26.5 + i * 5.0, 0.6, 1.2)

func move_set(_rel: Vector2) -> void:
	var b := box_at()
	hud.note.text = "The box of %s." % Shop.CASE[b] if b >= 0 else "Letters stand mirrored, so that they print the right way round."
	hud.note.visible = true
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
	say_lock("The forme is your page: loose letters held in an iron frame. Knock the four wedges until each one rings.")

func say_lock(s: String, n := "Left click knocks a wedge up. Right click eases it.") -> void:
	hud.words("Lock up the forme", s, n)
	hud.set_buttons([["Lift a corner and try it", try_lift]] if tight.min() > 0 else [])

func seat_quoin(i: int) -> void:
	var g: Node3D = shop.quoins[i]
	var home: Vector3 = [Vector3(19.2, 1.1, -11), Vector3(19.2, 1.1, 11), Vector3(-9, 1.1, 24.8), Vector3(9, 1.1, 24.8)][i]
	var along := Vector3(0, 0, -1) if i < 2 else Vector3(-1, 0, 0)
	# each knock moves it less: 9, 7, 4, 2, 1 and 1 mm
	fly(g, home - along * (2.4 - [0.0, 0.9, 1.6, 2.0, 2.2, 2.3, 2.4][tight[i]]), 0.05)

func press_lock(right: bool) -> void:
	for i in 4:
		if near_px(at(shop.quoins[i])) < 46:
			busy = true
			tight[i] = clampi(tight[i] + (-1 if right else 1), 0, 6)
			var q := at(shop.quoins[i])
			var back := Vector3(0, 0, 9) if i < 2 else Vector3(9, 0, 0)
			if right: back = -back
			shop.mallet.rotation = Vector3(0, PI / 2 if i < 2 else 0.0, 0)
			var tw := create_tween()
			tw.tween_property(shop.mallet, "position", (q + back * 1.6 + Vector3(0, 5, 0)) * Wood.CM, 0.08)
			tw.tween_property(shop.mallet, "position", (q + back + Vector3(0, 1.5, 0)) * Wood.CM, 0.05).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			await tw.finished
			seat_quoin(i)
			snd.play("wood", 1.0 + tight[i] * 0.08)
			if tight[i] >= 3: snd.play("ring", 0.85 + tight[i] * 0.1)
			jolt(0.10 + tight[i] * 0.03)
			busy = false
			fly(shop.mallet, Vector3(272, 84, 142), 0.35)
			say_lock(["It slides about.", "It bites a little. Still loose.", "Nearly. It gives a dull knock.", "It rings. That one is tight.", "It rings hard. Tight enough.", "Too tight: the page is starting to bow.", "Far too tight: the page is bowing."][tight[i]])
			return

func try_lift() -> void:
	if busy: return
	busy = true
	hud.set_buttons([])
	var tilt := func(v: float):   # it turns on its far edge, which stays on the stone
		shop.forme.rotation.z = v
		shop.forme.position = (Vector3(240, 80, 120) + Vector3(-22.5 + cos(v) * 22.5, sin(v) * 22.5, 0)) * Wood.CM
	await swing(tilt, 0.0, 0.12, 0.45).finished
	var ok := true
	var msg := ""
	if tight.min() < 3: ok = false; msg = "Letters drop out of the loose side. Knock the dull wedges up until they ring."
	elif tight.max() > 4: ok = false; msg = "The page springs up in the middle. Ease the wedge you knocked too hard."
	var spilt := []
	if tight.min() < 3:
		for k in 5:
			var c := shop.sort(shop, "AEORT"[k], shop.lead, shop.lead_face)
			c.scale = Vector3(-0.3, 0.3, 0.3)
			c.position = Vector3(246 + k * 3.0, 84, 108 + k * 5.0) * Wood.CM
			spilt.append(c)
			var d := create_tween()
			d.tween_interval(k * 0.05)
			d.tween_property(c, "position:y", 0.801, 0.12).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			d.tween_callback(func(): snd.play("tick", 0.7 + randf() * 0.5); c.rotation = Vector3(randf_range(-1.4, 1.4), randf() * 3, 0))
		await get_tree().create_timer(0.8).timeout
	elif not ok:
		fly(shop.page_g, Vector3(0, 0.9, 0), 0.08); snd.play("crack", 0.8)
		await get_tree().create_timer(0.6).timeout
		fly(shop.page_g, Vector3.ZERO, 0.2)
	else: snd.play("ring", 0.6)
	await swing(tilt, 0.12, 0.0, 0.3).finished
	snd.play("thud", 1.6, -6)
	for c in spilt: c.queue_free()
	if not ok:
		busy = false
		say_lock(msg)
		return
	hud.words("Lock up the forme", "Not a letter stirs. It goes to the press.")
	await get_tree().create_timer(0.5).timeout
	arc(shop.forme, Vector3(120, 128, 84), 10, 1.0)
	set_view("ink")
	await get_tree().create_timer(1.0).timeout
	shop.forme.reparent(shop.coffin)
	shop.forme.rotation = Vector3.ZERO
	await arc(shop.forme, Vector3(0, 5.4, 0), 8, 0.8).finished
	snd.play("thud"); jolt(0.3)
	await get_tree().create_timer(0.6).timeout
	go("wet")

# ---------- 3. wetting ----------

func enter_wet() -> void:
	hud.step(2)
	dip = 0.0; dipped = false; quire_x = -50.0; quire_y = 84.0; lag.resize(0)
	say_wet("Hold the paper and draw it through the water to the right. Slow makes it wetter.")

func say_wet(s: String) -> void: hud.words("Wet the paper", s, "Dry paper won’t take the ink. Soaked paper lets it spread.")

func press_wet(_r: bool) -> void:
	if near_px(Vector3(-150 + quire_x, quire_y, 170)) < 170: grab = "quire"; snd.play("paper")
func release_wet() -> void:
	if grab != "quire": return
	grab = ""
	if dipped and quire_x > 40: finish_wet()
	elif dipped: say_wet("It is lying in the water and getting wetter. Take hold and draw it out to the right.")

## What lies under the paper at this place along the bench.
func floor_at(x: float) -> float:
	if absf(x) < 30: return 79.6
	if absf(x) < 33: return 84.0
	return 81.8 if x < 0 else 73.2

func tick_wet(dt: float) -> void:
	var holding := grab == "quire"
	if busy and not holding: return
	var was := quire_x
	if holding:
		var p := on_plane(Vector3(at(shop.quire).x, 86, 170))
		if p.is_finite(): quire_x = move_toward(quire_x, clampf(p.x + 150, -50, 64), minf(130.0, absf(p.x + 150 - quire_x) * 14.0) * dt)
	var over := 1.0 - smoothstep(18, 32, absf(quire_x))   # over the water the hand goes down
	quire_y = lerpf(quire_y, (90.0 - over * 8.5) if holding else 74.0, 1.0 - exp(-dt * (12.0 if holding else 7.0)))
	if lag.size() == 0: lag.resize(13); lag.fill(84.0)
	var sag := 6.0 + 5.0 * clampf(dip, 0, 1)
	var low := 0
	for i in 13:
		var u := i / 6.0 - 1.0
		var x := quire_x + u * 16.2
		var goal := maxf(quire_y - sag * u * u, floor_at(x))
		lag[i] = maxf(lerpf(lag[i], goal, 1.0 - exp(-dt * 16.0)), floor_at(x))
		if lag[i] < 81.0 and absf(x) < 30: low += 1
	shop.quire.position = Vector3(quire_x, 0, 0) * Wood.CM
	shop.bend_quire(lag)
	shop.quire_ink.set_shader_parameter("tone", lerpf(1.9, 0.42, clampf(dip / 2.0, 0, 1)))
	if low > 4:
		if not dipped: snd.play("water"); shop.ripple(quire_x, 0)
		dipped = true
		dip += dt * low / 13.0
		if fmod(clock, 0.5) < dt: shop.ripple(quire_x + randf_range(-10, 10), randf_range(-9, 9)); snd.play("water", 0.8 + randf() * 0.4, -8)
	elif dipped and quire_x > 14 and fmod(clock, 0.14) < dt and absf(quire_x - was) > 0.02: shop.drip(quire_x - 14, lag[2])

func finish_wet() -> void:
	busy = true
	wetness = clampf(dip / 2.0, 0.05, 1.0)
	var from := lag.duplicate()
	create_tween().tween_method(func(v: float):
		var h := from.duplicate()
		for i in h.size(): h[i] = maxf(lerpf(from[i], 73.2, v), floor_at(lerpf(quire_x, 64.0, v) + (i / 6.0 - 1.0) * 16.2) if v < 0.9 else 73.2)
		shop.quire.position.x = lerpf(quire_x, 64.0, v) * Wood.CM
		shop.bend_quire(h), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	snd.play("paper", 0.7)
	var how := "It is hardly damp. The ink may not take." if wetness < 0.3 else ("It drips. The ink may spread." if wetness > 0.72 else "Limp and cool, not wet. That is right.")
	say_wet(how)
	hud.note.text = "It stands overnight under a weight, so that the damp goes through."
	hud.set_buttons([["Wet it again", func(): wetness = 0.0; go("wet")], ["Morning: go to the press", func(): hud.set_buttons([]); go("ink")]])

# ---------- 4. inking ----------

func enter_ink() -> void:
	hud.step(3)
	pressure.fill(0); refresh_maps(); pulls = 0
	run = 70; seat_carriage()
	shop.open_tympan(1); shop.open_frisket(1)
	shop.balls.visible = true
	pull = 0.0; seat_bar()
	say_ink()
	hud.set_buttons([["Lay the paper", func(): shop.balls.position = Vector3(-78, 81, 72) * Wood.CM; go("lay")]])

func say_ink() -> void:
	var s := "The balls are dry. Dab them on the black ink block."
	if ball_ink > 0.12 and mixed < 0.7: s = "The ink sits in lumps. Work the balls on each other: hold them between the block and the type, and shake."
	elif ball_ink > 0.5: s = "The balls are well charged and even. Beat the type all over, lightly."
	elif ball_ink > 0.12: s = "The balls are getting dry. Beat on, or go back to the block."
	hud.words("Beat the forme", s, "Hold the button and move. Miss a corner and it prints pale. Too much, and the letters fill.")

func tick_ink(dt: float) -> void:
	if busy: return
	var p := on_plane(Vector3(-78, 81, 72))
	var over_block := p.is_finite() and absf(p.x + 78) < 22 and absf(p.z - 72) < 21
	if not over_block: p = on_plane(Vector3(0, 79, 70))
	if not p.is_finite(): return
	p.x = clampf(p.x, -100, 34); p.z = clampf(p.z, 40, 104)
	var over_type := absf(p.x) < 23 and absf(p.z - 70) < 28
	var b := shop.balls.position / Wood.CM
	if held and not over_block and not over_type:
		# one ball worked on the other, handles turning against each other
		var moved := Vector2(p.x - b.x, p.z - b.z).length()
		dab_t = 0.0; bob = lerpf(bob, 12.0, 1.0 - exp(-dt * 12))
		var was := mixed
		if ball_ink > 0.05: mixed = minf(1.0, mixed + (dt * 0.55 + minf(moved, 6.0) * 0.012))
		var t := clock * 9.0
		shop.ball[0].position = Vector3(0, 5.5, -1.5) * Wood.CM; shop.ball[1].position = Vector3(0, -5.5, 1.5) * Wood.CM
		shop.ball[0].rotation = Vector3(sin(t) * 0.35, t * 0.6, 0); shop.ball[1].rotation = Vector3(PI + sin(t) * 0.35, -t * 0.6, 0)
		if fmod(clock, 0.22) < dt: snd.play("tack", 0.7 + randf() * 0.3, -6)
		if was < 0.7 and mixed >= 0.7: snd.play("dab", 1.4); say_ink()
	else:
		for i in 2:
			var s := -1.0 if i == 0 else 1.0
			shop.ball[i].position = shop.ball[i].position.lerp(Vector3(0, 0, s * 6.6) * Wood.CM, 1.0 - exp(-dt * 20))
			shop.ball[i].rotation = Vector3(s * 0.16, 0, 0)
		if held:
			# down 0.07 s, on the type 0.05 s, up 0.12 s: the ink passes at the touch, not after it
			dab_t += dt
			if dab_t >= 0.07 and not dab_hit:
				dab_hit = true
				snd.play("dab", 0.9 + randf() * 0.3, -3)
				if over_block: ball_ink = minf(1.0, ball_ink + 0.3); mixed *= 0.55
				elif over_type and ball_ink > 0.02: beat(b.x, b.z - 70)
				if over_block or over_type: jolt(0.03)
				say_ink()
			if dab_t >= 0.24:
				dab_t = fmod(dab_t, 0.24); dab_hit = false
				if ball_ink > 0.1: snd.play("tack", 1.1, -16 + ball_ink * 8)
			bob = 5.0 * (1.0 - pow(dab_t / 0.07, 2.0)) if dab_t < 0.07 else (0.0 if dab_t < 0.12 else 5.0 * sin((dab_t - 0.12) / 0.12 * PI / 2))
		else:
			dab_t = 0.0; dab_hit = false
			bob = lerpf(bob, 6.0, 1.0 - exp(-dt * 12))
	var flat := clampf(1.0 - bob / 1.2, 0.0, 1.0)
	for k in shop.ball: k.scale = Vector3(1.0 + flat * 0.08, 1.0 - flat * 0.18, 1.0 + flat * 0.08)
	var follow := 1.0 - exp(-dt * (5.0 if held and bob < 0.6 else 25.0))
	b.x = lerpf(b.x, p.x, follow); b.z = lerpf(b.z, p.z, follow)
	shop.balls.position = Vector3(b.x, (80.6 if over_block else 78.8) + bob, b.z) * Wood.CM

## Ink that was not worked even goes on in lumps.
func lumps(i: int, j: int) -> float:
	var n := fposmod(sin(floorf(i / 3.0) * 12.9898 + floorf(j / 3.0) * 78.233) * 43758.5453, 1.0)
	return lerpf(2.6 if n > 0.62 else 0.25, 1.0, smoothstep(0.1, 0.7, mixed))

## Two balls, side by side along the page.
func beat(x: float, z: float) -> void:
	for s in [-6.6, 6.6]:
		for j in GH:
			for i in GW:
				# the map is kept the way the sheet reads, so left and right change places
				var cx := (0.5 - (i + 0.5) / GW) * Shop.PAGE.x
				var cz := ((j + 0.5) / GH - 0.5) * Shop.PAGE.y
				var d := Vector2(cx - x, cz - (z + s)).length()
				if d < 8.5: ink[j * GW + i] = minf(2.0, ink[j * GW + i] + ball_ink * 0.34 * (1.0 - smoothstep(4.5, 8.5, d)) * lumps(i, j))
	ball_ink *= 0.955
	ink_tex.update(map_image(ink))

# ---------- 5. laying on ----------

func enter_lay() -> void:
	hud.step(4)
	sheet_m = Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.4, ang = 0.9, wob = 0.1, open_at = 0.5, cross_at = 0.2})
	sheet_m.set_shader_parameter("art", art_tex)
	sheet_m.set_shader_parameter("ink_map", ink_tex); sheet_m.set_shader_parameter("press_map", press_tex)
	sheet = Wood.plane(shop.tympan, Shop.SHEET.x, Shop.SHEET.y, sheet_m, 0, -1.4, -33, 6, true)
	sheet.rotation.z = PI
	hud.words("Lay the paper", "Line it up with the darker sheet pasted on the frame, then click.", "If the paper lies off the middle, the page prints off the middle.")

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
	if sheet_off.length() < 0.6: sheet_off = Vector2.ZERO
	sheet.position = Vector3(sheet_off.x, -0.5, -33 + sheet_off.y) * Wood.CM
	snd.play("paper", 1.2)
	hud.words("Lay the paper", "It lies square on the pasted sheet." if sheet_off.length() < 1.6 else "It lies off the pasted sheet, so the page will print off the middle.")
	hud.set_buttons([["Shift it", func(): busy = false; hud.set_buttons([]); hud.words("Lay the paper", "Line it up with the darker sheet pasted on the frame, then click.")], ["Fold it down", fold]])

func fold() -> void:
	hud.set_buttons([])
	snd.play("paper")
	hud.words("Lay the paper", "The parchment frame folds over it, and both fold down on the type.")
	await fall(shop.open_frisket, 0.55, "paper", 1.5, 0.02)
	snd.play("creak", 1.6, -10)
	await fall(shop.open_tympan, 0.75, "thud", 1.4, 0.02)
	go("pull")

# ---------- 6. running in and pulling ----------

func enter_pull() -> void:
	hud.step(5)
	peak = 0; pull = 0; want = 0; crank_v = 0
	seat_bar()
	say_pull()

const REST := -62.0       # degrees: the bar on its catch, and pulled right over
const OVER := 38.0
const DROP := 1.55        # cm: Moxon gives "half an Inch and half a quarter"
func bite() -> float: return 0.56
## How far the type is under the platen: 0 when the platen would come down on nothing.
func under() -> bool: return absf(run) < 29.0
func force() -> float: return clampf((pull - bite()) / 0.25, 0, 2) if under() else 0.0
func covered() -> float:
	var n := 0
	for j in GH: n += 1 if pressure[j * GW] > 0.2 else 0
	return float(n) / GH

func say_pull() -> void:
	var c := covered()
	var s := ""
	if c > 0.9: s = "The whole page is printed. Turn the crank back and run the carriage out."
	elif c > 0.0: s = "Part of the page is printed. Turn on to the second mark, and pull again."
	elif under(): s = "Pull the bar towards you. It bites, then it knocks: that is enough. Let it back."
	else: s = "Turn the crank by its handle, round and round, until the first black mark meets the white pointer."
	hud.words("Run in and pull", s, "The platen, the flat block under the screw, covers half the page, so every sheet takes two pulls. The mouse wheel turns the crank too.")
	hud.set_buttons([["Lift the paper", peel]] if run > 62 and c > 0.0 else [])

func crank_at() -> Vector3: return at(shop.rounce) + Vector3(8, 0, 0)
func handle_at() -> Vector3: return shop.bar.to_global(Vector3(2, -10, 72) * Wood.CM) / Wood.CM
## Where on its swing the bar would be if the hand were here.
func hand_on_bar() -> float:
	var p := on_plane(Vector3(0, handle_at().y, 0))
	if not p.is_finite() or Vector2(p.x, p.z).length() < 8: return want
	return (rad_to_deg(atan2(p.x, p.z)) - REST) / (OVER - REST)

func press_pull(_r: bool) -> void:
	if near_px(handle_at()) < 95:
		grab = "bar"; peak = 0; knocked = false; hold_off = pull - hand_on_bar(); want = pull
		snd.play("creak", 1.2, -8)
	elif near_px(crank_at()) < 120 and pull < 0.1: grab = "crank"

func move_pull(rel: Vector2) -> void:
	if grab == "crank":
		var c := cam.unproject_position(crank_at() * Wood.CM)
		if (mouse - c).length() < 8: return
		var a := (mouse - rel - c).angle_to(mouse - c)
		roll(-a * 9.5)
		crank_v = lerpf(crank_v, -a * 9.5 / maxf(get_process_delta_time(), 0.008), 0.3)
	elif grab == "bar": want = clampf(hand_on_bar() + hold_off, 0, 1)

func roll(d: float) -> void:
	var before := run
	run = clampf(run + d, -14, 70)
	if run == before: crank_v = 0.0; return
	if int(before / 7) != int(run / 7): snd.play("wood", 0.5 + randf() * 0.1, -10)
	for m in [10.0, -10.0]:
		if (before - m) * (run - m) <= 0 and before != m: snd.play("tick", 0.5); jolt(0.05)
	if run == 70 or run == -14: snd.play("thud", 1.3); jolt(0.2)
	seat_carriage()
	if grab == "crank" or run > 60 or absf(run) < 30: say_pull()

func tick_pull(dt: float) -> void:
	if grab == "crank": crank_v = move_toward(crank_v, 0.0, dt * 300.0)
	elif absf(crank_v) > 1.0:   # the carriage is heavy and runs on a little
		crank_v *= exp(-dt * 9.0); roll(crank_v * dt)
	if grab != "bar": return
	var left := minf(dt, 0.1)
	while left > 0.0:
		var h := minf(left, 1.0 / 120.0); left -= h
		var was := pull
		if under():
			var goal := want if want < bite() else bite() + (want - bite()) * 0.92
			var over := maxf(0.0, pull - bite())
			var rate := 18.0 / (1.0 + 9.0 * over + 25.0 * over * over)
			var step := (goal - pull) * (1.0 - exp(-rate * h))
			if pull >= bite(): step = minf(step, 1.0 * h)
			pull += step
			if was < bite() and pull >= bite(): snd.play("thud", 0.8); jolt(0.25)
			elif over > 0 and int(was * 30) != int(pull * 30): snd.play("creak", 0.7 + over, -4)
			if not knocked and force() >= 1.0: knocked = true; snd.play("knock"); jolt(0.6)
			if (was - bite()) / 0.25 < 1.45 and force() >= 1.45: snd.play("crack"); jolt(0.4)
			if force() > peak: peak = force(); stamp()
		else:
			pull += (want - pull) * (1.0 - exp(-18.0 * h))
			if was < 0.97 and pull >= 0.97: snd.play("wood", 0.5); jolt(0.1)
	seat_bar()

func release_pull() -> void:
	if grab == "bar":
		grab = ""
		busy = true
		var top := pull
		var air := not under() and pull > bite()
		var weak := under() and peak > 0.0 and peak < 0.6
		await get_tree().create_timer(0.04).timeout
		if peak > 0.2: snd.play("tack", 0.6)
		var tw := create_tween()
		tw.tween_method(func(v): pull = v; seat_bar(), top, 0.0, 0.10 + 0.22 * top).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(func(): snd.play("wood", 0.6); jolt(0.12))
		tw.tween_method(func(v): pull = v; seat_bar(), 0.0, 0.035, 0.06)
		tw.tween_method(func(v): pull = v; seat_bar(), 0.035, 0.0, 0.08)
		await tw.finished
		busy = false
		if peak > 0.35: pulls += 1
		say_pull()
		if air: hud.say.text = "The platen came down on nothing. Run the carriage in under it first."
		elif weak: hud.say.text = "It barely bit. Pull again here, until it knocks."
	grab = ""

func seat_bar() -> void:
	var d := minf(pull / bite(), 1.0)
	d = 0.8 * minf(d / 0.6, 1.0) + 0.2 * maxf(0.0, (d - 0.6) / 0.4)
	var y := -(d * DROP + minf(force(), 1.6) * 0.15) * Wood.CM
	shop.bar.rotation = Vector3(0, deg_to_rad(lerpf(REST, OVER, pull)), 0)
	shop.bar.position.y = 143 * Wood.CM + y
	shop.platen.position.y = y
	shop.tympan.position.y = (9.4 - minf(force(), 1.6) * 0.15) * Wood.CM

func seat_carriage() -> void:
	shop.coffin.position.z = run * Wood.CM
	shop.rounce.rotation.x = -(70.0 - run) / 9.5
	shop.drum.rotation.x = shop.rounce.rotation.x
	# the straps run from the drum to the two ends of the carriage
	for i in 2:
		var e := run + (33.0 if i == 0 else -33.0)
		var g: Node3D = shop.girths[i]
		g.position.z = (e + 46.0) / 2 * Wood.CM
		g.scale.z = maxf(absf(e - 46.0), 1.0) / 100.0

## Records where the platen presses, and how hard, while it presses.
func stamp() -> void:
	for j in GH:
		var z := ((j + 0.5) / GH - 0.5) * Shop.PAGE.y + run
		if absf(z) > 11.6: continue
		var edge := 1.0 - smoothstep(10.4, 11.6, absf(z))
		for i in GW: pressure[j * GW + i] = maxf(pressure[j * GW + i], peak * edge)
	press_tex.update(map_image(pressure))

func peel() -> void:
	if busy: return
	busy = true
	hud.set_buttons([])
	sheet_m.set_shader_parameter("is_printed", 1.0)
	for m in [sheet_m, hud.sheet_rect.material]:
		m.set_shader_parameter("wet", wetness)
		m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	stage = "peel"
	hud.step(6)
	set_view("peel")
	hud.words("Lift the paper", "The ink holds on to it a little.")
	await get_tree().create_timer(trip_time).timeout
	# the sheet sticks, crackles, and comes free all at once
	snd.play("tack", 0.5)
	await swing(shop.open_tympan, 0.0, 0.07, 0.4).finished
	snd.play("paper", 0.7); jolt(0.08)
	await create_tween().tween_method(shop.open_tympan, 0.07, 1.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).finished
	snd.play("wood", 0.8, -4)
	await swing(shop.open_frisket, 0.0, 1.0, 0.7).finished
	snd.play("paper", 1.2)
	await get_tree().create_timer(1.4).timeout
	go("read")

# ---------- 7. reading ----------

func enter_read() -> void:
	hud.step(6)
	var r := read_sheet()
	hud.show_reading(r)
	sheet.visible = false   # it is in your hands now
	hud.words("Read the sheet", "Hold it to the light. Every mark on it came from something you did.")
	hud.set_buttons([["Throw it away", func(): after_read(false)], ["Hang it up to dry", func(): after_read(true)]])

## The same sum the paper does: how much ink came off here.
func took(i: int) -> float:
	return ink[i] * smoothstep(0.15, 0.85, pressure[i]) * lerpf(0.55, 1.0, smoothstep(0.1, 0.4, wetness))

## The nine parts of the page; for each, how much of it (0 to 1) has each fault.
func zone() -> Array:
	var out := []
	for r in 3:
		for c in 3:
			var q := {bare = 0.0, ink = 0.0, soft = 0.0, fat = 0.0, hard = 0.0}
			var n := 0
			for j in range(r * GH / 3, (r + 1) * GH / 3):
				for i in range(c * GW / 3, (c + 1) * GW / 3):
					var k := j * GW + i
					n += 1
					if pressure[k] < 0.3: q.bare += 1
					elif took(k) < 0.5:
						if ink[k] < 0.6: q.ink += 1
						else: q.soft += 1
					if ink[k] > 1.5 and pressure[k] > 0.3: q.fat += 1
					if pressure[k] > 1.45: q.hard += 1
			for f in q: q[f] /= n
			q.where = ["at the top", "in the middle", "at the foot"][r] + [" on the left", "", " on the right"][c]
			out.append(q)
	return out

func worst(z: Array, f: String, much := 0.18) -> Array:
	var a := z.filter(func(q): return q[f] > much)
	a.sort_custom(func(x, y): return x[f] > y[f])
	return a.map(func(q): return q.where)

func list_places(a: Array) -> String:
	if a.size() >= 7: return "nearly everywhere"
	if a.size() > 3: return "in %d places, worst %s" % [a.size(), a[0]]
	if a.size() == 1: return a[0]
	return ", ".join(a.slice(0, a.size() - 1)) + " and " + a[-1]

func read_sheet() -> Array:
	var z := zone()
	var bare := []
	for j in GH:
		if pressure[j * GW + GW / 2] < 0.3: bare.append(j)
	if bare.size() == GH: return [["Nothing printed.", "The platen never pressed hard enough on the type."]]
	var o := []
	var w := "".join(set_word)
	if w != WORD: o.append(["It says %s." % w, "The copy says %s. Break up the page and set it again." % WORD])
	if bare.size():
		var mid: float = bare[bare.size() / 2] / float(GH)
		var where := "across the top" if mid < 0.28 else ("across the middle" if mid < 0.7 else "across the foot")
		o.append(["%s %s." % ["A blank band" if bare.size() > 2 else "A thin blank line", where], "The platen missed it. Pull once at each black mark."])
	var a := worst(z, "ink")
	if a.size(): o.append(["Pale %s." % list_places(a), "The type was short of ink there. Beat it again."])
	a = worst(z, "fat", 0.3)
	if a.size(): o.append(["Black and filled in %s." % list_places(a), "Too much ink. Beat less for the next sheet or two."])
	a = worst(z, "soft")
	if a.size(): o.append(["Weak and broken %s." % list_places(a), "Not enough pull. Go on until it knocks."])
	a = worst(z, "hard", 0.3)
	if a.size(): o.append(["Heavy %s." % list_places(a), "Too much pull. Stop when it knocks."])
	if wetness < 0.3: o.append(["Speckled all over.", "The paper is too dry. Wet more, and slower."])
	elif wetness > 0.72: o.append(["The lines have spread.", "The paper is too wet. Wet more, and draw it through faster."])
	if sheet_off.length() > 1.6: o.append(["The page sits off the middle of the paper.", "Line the paper up with the pasted sheet."])
	if o.is_empty(): o.append(["Black, sharp and even.", "Tobias Ward will want more of these."])
	return o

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
	hud.set_buttons([["Break up the page", func(): go("wash")], ["Wet more paper", func(): go("wet")], ["Print another", func(): go("ink")]])
	hud.words("Another?", "The type still has some ink on it, so beat it more lightly this time.", "A pair of men printed about 250 sheets an hour.")
	busy = false
	stage = "wait"
	set_view("wait")

func tick_wait(_dt: float) -> void: pass

func hang() -> void:
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.6, ang = 0.9, wob = 0.1, open_at = 0.5, cross_at = 0.2})
	m.set_shader_parameter("art", art_tex)
	m.set_shader_parameter("ink_map", map_tex(ink_before())); m.set_shader_parameter("press_map", map_tex(pressure))
	m.set_shader_parameter("wet", wetness); m.set_shader_parameter("is_printed", 1.0)
	m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	var k := (hung - 1) % 12
	var p := Wood.plane(shop.line_g, Shop.SHEET.x, Shop.SHEET.y, m, 76 + (k % 6) * 38, 187, 190 + (k / 6) * 6, 4, true)
	p.rotation = Vector3(PI / 2 + 0.05, PI + randf_range(-0.08, 0.08), 0)
	var y := p.position.y
	p.position.y = y - 0.5
	create_tween().tween_property(p, "position:y", y, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

func ink_before() -> PackedFloat32Array:
	var a := ink.duplicate()
	for i in a.size(): a[i] /= 0.45
	return a

# ---------- 8. washing ----------

func enter_wash() -> void:
	hud.step(7)
	shop.open_tympan(1); shop.open_frisket(1)
	shop.forme.reparent(shop)
	shop.tub.visible = false
	arc(shop.forme, Vector3(110, 65.2, 238), 34, 0.9).tween_callback(func(): snd.play("thud"); snd.play("water"); shop.tub.visible = true; jolt(0.2))
	hud.words("Wash the forme", "Hold the button and brush the lye gently over the letters, to and fro.", "Ink left to dry will spoil the letters.")

func tick_wash(dt: float) -> void:
	if busy: return
	var p := on_plane(Vector3(110, 69, 238))
	if not p.is_finite(): return
	var l := Vector3(clampf(p.x - 110, -34, 34), 5.6 if held else 10.0, clampf(p.z - 240, -28, 28))
	var old := shop.brush.position
	shop.brush.position = shop.brush.position.lerp((l + Vector3(0, 62, 0)) * Wood.CM, 1.0 - exp(-dt * 20))
	if not held: return
	var went := Vector2(shop.brush.position.x - old.x, shop.brush.position.z - old.z).length() / Wood.CM
	shop.brush.rotation.z = clampf((old.x - shop.brush.position.x) * 6.0, -0.2, 0.2)
	if went > 0.1 and fmod(clock, 0.3) < dt: snd.play("water", 1.4 + randf() * 0.4, -5)
	var left := 0.0
	for j in GH:
		for i in GW:
			var cx := (0.5 - (i + 0.5) / GW) * Shop.PAGE.x
			var cz := ((j + 0.5) / GH - 0.5) * Shop.PAGE.y - 2.0
			if absf(cx - l.x) < 5 and absf(cz - l.z) < 9: ink[j * GW + i] = maxf(0, ink[j * GW + i] - went * 0.055)
			left += ink[j * GW + i] / ink.size()
	ink_tex.update(map_image(ink))
	if left < 0.05:
		busy = true
		ink.fill(0); refresh_maps()
		hud.words("Wash the forme", "Clean, every letter. It can go back to the case.")
		held = false
		await get_tree().create_timer(0.3).timeout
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

var from_stick := false
func press_back(_r: bool) -> void:
	from_stick = letter_at() >= 0
	if not from_stick: put_back()
func release_back() -> void:   # carrying a letter to its box works as well as clicking the box
	if from_stick: from_stick = false; put_back()

func put_back() -> void:
	var b := box_at()
	if b < 0 or set_nodes.is_empty(): return
	var n: Node3D = set_nodes.pop_back()
	var ch: String = set_word[set_nodes.size()]
	var box_ch: String = Shop.CASE[b]
	if box_ch != ch:
		if not foul.has(box_ch): foul[box_ch] = []
		foul[box_ch].append(ch)
		say_back("That letter went in the box of %s." % box_ch)
	else: say_back("Now the next letter, from the end of the stick.")
	arc(n, shop.stick.to_local(shop.case_g.to_global(shop.case_cell(b) * Wood.CM)) / Wood.CM, 9, 0.30, 0.4).tween_callback(func(): snd.play("tick", 0.8); n.queue_free())
	if set_nodes.is_empty():
		var wrong := 0
		for k in foul: wrong += foul[k].size()
		say_back("The case is full again." if wrong == 0 else "The case is full again. %d %s not where it should be." % [wrong, "letter is" if wrong == 1 else "letters are"])
		hud.set_buttons([["Set the next sheet", func(): go("set")]])
