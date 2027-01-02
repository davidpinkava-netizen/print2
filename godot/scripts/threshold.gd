class_name Threshold
extends CanvasLayer
## The way into every dream: "You dream", the candle comes back by itself, the sheet you printed flies up out of the shop until it fills
## the screen, its words melt into others, the shop goes dark behind it, it is torn in half, and the dream lies beyond the tear. See docs/dream/entering.md.

const FILE := "user://type-high-dreamt.txt"
## What the sheet turns into: everything else on it melts away, but for the picture.
## The words are St Peter’s, in King James’s Bible: “your adversary the devil, as a roaring lion, walketh about, seeking whom he may devour.”
const WORDS := "HE WALKETH ABOUT"; const LATER := "SEEKING WHOM HE MAY DEVOUR"
var later: Texture2D       # what the sheets on the walls say towards the end

signal clicked
var g                       # the game
var m := ShaderMaterial.new()
var over := ColorRect.new()
var word: Label
var full := Rect2()
var hurry := false         # it has been dreamt before, and the dreamer clicked
var known := false

func setup(game, sheet: ShaderMaterial) -> void:
	g = game; layer = -1;   # under the film, as the dream itself is: the same grain, the same dark, the same slow waves
	var top := CanvasLayer.new(); top.layer = 101; add_child(top); known = FileAccess.file_exists(FILE)
	m.shader = preload("res://shaders/threshold.gdshader"); m.set_shader_parameter("paper_tex", preload("res://art/paper.png"))
	for k in ["art", "ink_map", "press_map", "wet", "shift"]: m.set_shader_parameter(k, sheet.get_shader_parameter(k))
	over.material = m; over.set_anchors_preset(Control.PRESET_FULL_RECT); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(over)
	word = g.hud.label("You dream.", 44, g.hud.ital); word.set_anchors_preset(Control.PRESET_FULL_RECT); word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; word.mouse_filter = Control.MOUSE_FILTER_IGNORE; word.modulate.a = 0.0; var ink_ := Looks.filmed(Hud.PAPER); word.add_theme_color_override("font_color", Color(ink_.x, ink_.y, ink_.z)); top.add_child(word)
	var s := get_viewport().get_visible_rect().size; var h := s.y * 1.0; full = Rect2((s - Vector2(h * 0.7548, h)) / 2, Vector2(h * 0.7548, h)); m.set_shader_parameter("screen", s)

func _input(e: InputEvent) -> void:   # nothing of the shop can be touched meanwhile
	if e is InputEventMouseButton:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT: clicked.emit(); if known: hurry = true
		get_viewport().set_input_as_handled()

var building := 0.0        # how long the street took to build, in seconds
var dreaming := false
func _process(dt: float) -> void: if dreaming and g.dream == null: DreamLook.step("devil", "street", dt)   # the waves and the grain go on
func put(r: Rect2, much: float) -> void: m.set_shader_parameter("rect", Vector4(r.position.x, r.position.y, r.size.x, r.size.y)); m.set_shader_parameter("there", much)
func slide(k: String, a: float, b: float, t: float) -> Tween:
	var tw := create_tween(); tw.tween_method(func(v: float): m.set_shader_parameter(k, v); if k == "melt" and drops: drops.material.set_shader_parameter("melt", v), a, b, t * (0.25 if hurry else 1.0)); return tw
func wait(t: float) -> Signal: return get_tree().create_timer(t * (0.2 if hurry else 1.0)).timeout

## The sheet as it stands in the shop, before the eye, to be seen at `r`.
func before_eye(r: Rect2) -> Transform3D:
	var cam: Camera3D = g.cam; var tall := get_viewport().get_visible_rect().size.y; var far := Shop.SHEET.y * Wood.CM * tall / (2.0 * tan(deg_to_rad(cam.fov) / 2.0) * r.size.y)
	var b := cam.global_basis.orthonormalized(); return Transform3D(Basis(b.x, b.z, -b.y), cam.project_position(r.get_center(), far))

func come(p: MeshInstance3D) -> void:
	var snd: Sounds = g.snd; var o: Dictionary = g.order.duplicate(); o.bare = true
	word.create_tween().tween_property(word, "modulate:a", 1.0, 0.9); snd.play("bell", 0.35, -8)
	var await_page: Texture2D = await g.page.set_out(o, {headline = WORDS, gist = "", verse = []}, "under", ""); m.set_shader_parameter("art2", await_page)
	later = await g.page.set_out(o, {headline = LATER, gist = "", verse = []}, "under", ""); await g.page.set_out(o, {headline = WORDS, gist = "", verse = []}, "under", "")
	var box := func(k: String): var r: Rect2 = g.page.pic_rect; m.set_shader_parameter(k, Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
	box.call("pic_new"); await g.page.set_out(g.order, g.text, g.laid[0], g.laid[1], null, true); box.call("pic_old")
	gather(await_page)
	# the street is built now, while there is nothing to be seen but two words, so that nothing has to be waited for later
	await wait(1.0); var t0 := Time.get_ticks_msec(); await g.make_ready(); building = (Time.get_ticks_msec() - t0) / 1000.0; await wait(maxf(0.9 - building, 0.1))
	# the words go, and the last candle, that you put out, is alight again
	word.create_tween().tween_property(word, "modulate:a", 0.0, 1.3); snd.play("puff", 0.55, -12); g.darken(0.0, 1.5)
	var c := create_tween(); for q in [[0.35, 0.25], [0.15, 0.2], [0.6, 0.35], [0.42, 0.2], [1.0, 0.7]]: c.tween_property(g, "candle", q[0], q[1]).set_trans(Tween.TRANS_SINE)
	await wait(1.5)
	# one sheet stirs on the line, though there is no wind, and lets go of it
	var a := p.global_transform; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; snd.play("paper", 0.7, -12)
	var stirs := create_tween(); stirs.tween_method(func(v: float): p.global_transform = Transform3D(a.basis * Basis(Vector3.RIGHT, 0.10 * sin(v * 9.0) * v), a.origin); Motion.bend(p, Shop.SHEET.x, Shop.SHEET.y, 0.0, 0.0, 2.2 * v, v * 12.0, 1.0), 0.0, 1.0, 1.1 if not hurry else 0.2); await stirs.finished
	snd.play("peel", 0.8, -6); DreamLook.step("devil", "street", -1.0); dreaming = true
	if Looks.film: create_tween().tween_method(func(v: float): Looks.film.set_shader_parameter("dreaming", v), 0.0, 1.0, 3.6 if not hurry else 0.8).set_trans(Tween.TRANS_SINE)   # as it flies the dream comes over everything
	var seen := func(v: float):
		p.material_override.set_shader_parameter("glow", 0.38 * smoothstep(0.02, 0.45, v))   # it comes with a light of its own
		if v < 0.72: return
		var cam: Camera3D = g.cam; var up := p.global_basis.z.normalized() * Shop.SHEET.y / 2 * Wood.CM; var mid := cam.unproject_position(p.global_position); var h := cam.unproject_position(p.global_position - up).distance_to(cam.unproject_position(p.global_position + up))
		put(Rect2(mid - Vector2(h * 0.7548, h) / 2, Vector2(h * 0.7548, h)), smoothstep(0.76, 0.96, v))
	var via := a.origin.lerp(g.cam.global_position, 0.42) + Vector3(0, -0.10, 0)
	await Motion.leaf(p, Shop.SHEET, a, func(): return before_eye(full), via, 4.2 if not hurry else 0.9, 0.80, seen).finished
	put(full, 1.0); p.visible = false; p.material_override.set_shader_parameter("glow", 0.0); slide("dreamt", 0.0, 1.0, 1.8)
	# the shop goes dark behind it, and its words run
	slide("gloom", 0.0, 1.0, 2.6); create_tween().tween_property(g, "candle", 0.0, 2.6); await wait(0.9)
	snd.play("water", 0.35, -8); wait(1.5).connect(func(): if is_instance_valid(snd): snd.play("water", 0.28, -10))
	if drops: drops.get_parent().render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await slide("melt", 0.0, 1.0, 4.6).finished
	if drops: drops.get_parent().queue_free(); drops = null

## The ink of the old words, as DROPS drops; each knows where it lies, the bead its neighbours draw it into, the bead's place under the new
## words, and where it lies in them. Both pages are divided the same way, by halves of equal ink, so every bead has near to go and none is over.
const DROPS := 6144; const BEADS := 64; const PAGE := Vector2(34.0 / 29.0, 45.0 / 39.6)
var drops: MultiMeshInstance2D
func gather(new_page: Texture2D) -> void:
	var shift: Vector2 = m.get_shader_parameter("shift") if m.get_shader_parameter("shift") != null else Vector2.ZERO
	var a := ink_of(m.get_shader_parameter("art"), m.get_shader_parameter("pic_old"), shift); var b := ink_of(new_page, m.get_shader_parameter("pic_new"), Vector2.ZERO)
	if a.is_empty() or b.is_empty(): return
	var each := DROPS / BEADS; var r := RandomNumberGenerator.new(); r.seed = 5
	var q := QuadMesh.new(); q.size = Vector2.ONE; var mm := MultiMesh.new(); mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = DROPS
	var k := 0
	while k < BEADS:
		var run: int = [1, 2, 4][r.randi() % 3] if k % 4 == 0 else 1; var many := run * each; var mid := [Vector2.ZERO, Vector2.ZERO]   # some beads run together into a larger pool
		for e in 2: for i in many: mid[e] += [a, b][e][0][k * each + i] / many
		for i in many:
			var n := k * each + i; var out := Vector2.from_angle(i * 2.39996) * sqrt((i + 0.5) / many); var o: Array = []   # round, and as large as the ink that ran into it
			for e in 2: var w: float = sqrt([a, b][e][1] * many / PI); o.append(mid[e] + out * Vector2(w / 0.7548, w))
			var from: Vector2 = a[0][n]; var to: Vector2 = b[0][n]; mm.set_instance_transform_2d(n, Transform2D(float(k) / BEADS, Vector2(float(i) / many, 0.0)))
			mm.set_instance_color(n, Color(from.x, from.y, o[0].x, o[0].y)); mm.set_instance_custom_data(n, Color(o[1].x, o[1].y, to.x, to.y))
		k += run
	var v := SubViewport.new(); v.size = Vector2i((Vector2(0.7548, 1.0) * clampf(get_viewport().get_visible_rect().size.y, 540.0, 1080.0)).round()); v.disable_3d = true; v.transparent_bg = false; v.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(v)
	var black := ColorRect.new(); black.color = Color.BLACK; black.size = v.size; v.add_child(black)
	drops = MultiMeshInstance2D.new(); drops.multimesh = mm; var dm := ShaderMaterial.new(); dm.shader = preload("res://shaders/drops.gdshader"); drops.material = dm; dm.set_shader_parameter("size", Vector2(v.size)); dm.set_shader_parameter("spread", Vector2(sqrt(a[1]), sqrt(b[1]))); v.add_child(drops)
	m.set_shader_parameter("pool", v.get_texture()); m.set_shader_parameter("liquid", 1.0)

## [where the drops lie on the sheet, in the order of their beads; how much of the sheet's height squared each covers]
func ink_of(t: Texture2D, pic: Vector4, shift: Vector2) -> Array:
	var im: Image = t.get_image() if t else null
	if im == null or im.is_empty(): return []
	im = im.duplicate(); if im.is_compressed(): im.decompress()
	im.clear_mipmaps(); im.convert(Image.FORMAT_L8); im.resize(400, 540, Image.INTERPOLATE_BILINEAR); var d := im.get_data(); var p := PackedVector2Array(); var skip := Rect2(pic.x, pic.y, pic.z, pic.w)
	for y in 540: for x in 400:
		if d[y * 400 + x] < 128:
			var at_ := Vector2((x + 0.5) / 400.0, (y + 0.5) / 540.0)
			if not skip.has_point(at_): p.append((at_ + shift - Vector2(0.5, 0.5)) / PAGE + Vector2(0.5, 0.5))
	if p.size() < BEADS * 2: return []
	var one := 0.7548 / (400.0 * 540.0 * PAGE.x * PAGE.y); var parts := [p]
	for step in 6:   # halved and halved again, across and along by turns
		var next := []
		for part: PackedVector2Array in parts:
			var lo := part[0]; var hi := part[0]
			for v in part: lo = lo.min(v); hi = hi.max(v)
			var along := 0 if (hi.x - lo.x) * 0.7548 > (hi.y - lo.y) else 1; var keys := PackedInt64Array(); keys.resize(part.size())
			for i in part.size(): keys[i] = int(part[i][along] * 1e6) << 20 | i
			keys.sort(); var half := part.size() / 2; var u := PackedVector2Array(); var w := PackedVector2Array()
			for i in keys.size(): (u if i < half else w).append(part[keys[i] & 0xFFFFF])
			next.append(u); next.append(w)
		parts = next
	var o := PackedVector2Array(); var each := DROPS / BEADS
	for part: PackedVector2Array in parts: for i in each: o.append(part[int((i + 0.5) * part.size() / each)])
	return [o, one * p.size() / DROPS]

## Time to read two words: a click, or a moment, and it is torn.
func read() -> void:
	var t := get_tree().create_timer(READ); t.timeout.connect(func(): if is_instance_valid(self): clicked.emit()); await clicked

const READ := 1.5; const RIPS := 2.9
func rip(through: Callable) -> void:
	var snd: Sounds = g.snd; snd.play("rip", 0.9, 0); var tw := create_tween(); hurry = false
	tw.tween_method(func(u: float): var v := lerpf(u, u * u, 0.6); m.set_shader_parameter("tear", v); put(full.grow_individual(full.size.x * 0.10 * v, full.size.y * 0.10 * v, full.size.x * 0.10 * v, full.size.y * 0.10 * v), 1.0), 0.0, 1.0, RIPS)
	through.call(); await wait(0.9); slide("gloom", 1.0, 0.0, 2.0)
	await wait(3.0)
	var f := FileAccess.open(FILE, FileAccess.WRITE); if f: f.store_string("1")
	queue_free()
