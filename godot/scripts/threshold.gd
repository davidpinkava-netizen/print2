class_name Threshold
extends CanvasLayer
## The way into every dream: "You dream", the candle comes back by itself, the sheet you printed flies up out of the shop until it fills
## the screen, its words melt into others, the shop goes dark behind it, it is torn in half, and the dream lies beyond the tear. See docs/dream/entering.md.

const FILE := "user://type-high-dreamt.txt"
## What the sheet turns into. It holds all that the dreamer has to know, since there is nothing else to read there.
const HOW := ["Hold down the button of thy mouse,", "And thou shalt look behind;", "Move it to left hand or to right", "To pass what thou shalt find.", "The door that standeth at the end", "Is thine, and thine alone:"]
const WORDS := {
	plain = {headline = "LOOK BEHIND THEE", gist = "There is no man there. Get thee home, and do not hasten.", ends = ["Walk to it, and if steps thou hear,", "Look back, and then go on."]},
	sensational = {headline = "LOOK BEHIND THEE", gist = "When thou hast seen him, away, before he catcheth thee.", ends = ["Be through it ere he come to thee,", "Or never more get home."]},
	inflammatory = {headline = "LOOK BEHIND THEE", gist = "When thou hast seen him, RUN, before he catcheth thee.", ends = ["Be through it ere he come to thee,", "Or never more get home."]}}

signal clicked
var g                       # the game
var m := ShaderMaterial.new()
var over := ColorRect.new()
var word: Label
var full := Rect2()
var hurry := false         # it has been dreamt before, and the dreamer clicked
var known := false

func setup(game, sheet: ShaderMaterial) -> void:
	g = game; layer = 101; known = FileAccess.file_exists(FILE)
	m.shader = preload("res://shaders/threshold.gdshader"); m.set_shader_parameter("paper_tex", preload("res://art/paper.png"))
	for k in ["art", "ink_map", "press_map", "wet", "shift"]: m.set_shader_parameter(k, sheet.get_shader_parameter(k))
	for k in ["saturation", "contrast", "bright", "warmth", "hue", "c_take"]: m.set_shader_parameter(k, Looks.over.get_shader_parameter(k) if Looks.over.get_shader_parameter(k) != null else {saturation = 1.0, contrast = 1.0}.get(k, 0.0))
	over.material = m; over.set_anchors_preset(Control.PRESET_FULL_RECT); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(over)
	word = g.hud.label("You dream.", 44, g.hud.ital); word.set_anchors_preset(Control.PRESET_FULL_RECT); word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; word.mouse_filter = Control.MOUSE_FILTER_IGNORE; word.modulate.a = 0.0; var ink_ := Looks.filmed(Hud.PAPER); word.add_theme_color_override("font_color", Color(ink_.x, ink_.y, ink_.z)); add_child(word)
	var s := get_viewport().get_visible_rect().size; var h := s.y * 1.0; full = Rect2((s - Vector2(h * 0.7548, h)) / 2, Vector2(h * 0.7548, h)); m.set_shader_parameter("screen", s)

func _input(e: InputEvent) -> void:   # nothing of the shop can be touched meanwhile
	if e is InputEventMouseButton:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT: clicked.emit(); if known: hurry = true
		get_viewport().set_input_as_handled()

func put(r: Rect2, much: float) -> void: m.set_shader_parameter("rect", Vector4(r.position.x, r.position.y, r.size.x, r.size.y)); m.set_shader_parameter("there", much)
func slide(k: String, a: float, b: float, t: float) -> Tween:
	var tw := create_tween(); tw.tween_method(func(v: float): m.set_shader_parameter(k, v), a, b, t * (0.25 if hurry else 1.0)); return tw
func wait(t: float) -> Signal: return get_tree().create_timer(t * (0.2 if hurry else 1.0)).timeout

## The sheet as it stands in the shop, before the eye, to be seen at `r`.
func before_eye(r: Rect2) -> Transform3D:
	var cam: Camera3D = g.cam; var tall := get_viewport().get_visible_rect().size.y; var far := Shop.SHEET.y * Wood.CM * tall / (2.0 * tan(deg_to_rad(cam.fov) / 2.0) * r.size.y)
	var b := cam.global_basis.orthonormalized(); return Transform3D(Basis(b.x, b.z, -b.y), cam.project_position(r.get_center(), far))

func come(p: MeshInstance3D, tier: String) -> void:
	var snd: Sounds = g.snd; var w: Dictionary = WORDS[tier]
	word.create_tween().tween_property(word, "modulate:a", 1.0, 0.9); snd.play("bell", 0.35, -8)
	m.set_shader_parameter("art2", await g.page.set_out(g.order, {headline = w.headline, gist = w.gist, verse = HOW + w.ends}, "under", ""))
	var box := func(k: String): var r: Rect2 = g.page.pic_rect; m.set_shader_parameter(k, Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
	box.call("pic_new"); await g.page.set_out(g.order, g.text, g.laid[0], g.laid[1], null, true); box.call("pic_old")
	await wait(1.9)
	# the words go, and the last candle, that you put out, is alight again
	word.create_tween().tween_property(word, "modulate:a", 0.0, 1.3); snd.play("puff", 0.55, -12); g.darken(0.0, 1.5)
	var c := create_tween(); for q in [[0.35, 0.25], [0.15, 0.2], [0.6, 0.35], [0.42, 0.2], [1.0, 0.7]]: c.tween_property(g, "candle", q[0], q[1]).set_trans(Tween.TRANS_SINE)
	await wait(1.5)
	# one sheet stirs on the line, though there is no wind, and lets go of it
	var a := p.global_transform; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; snd.play("paper", 0.7, -12)
	var stirs := create_tween(); stirs.tween_method(func(v: float): p.global_transform = Transform3D(a.basis * Basis(Vector3.RIGHT, 0.10 * sin(v * 9.0) * v), a.origin); Motion.bend(p, Shop.SHEET.x, Shop.SHEET.y, 0.0, 0.0, 2.2 * v, v * 12.0, 1.0), 0.0, 1.0, 1.1 if not hurry else 0.2); await stirs.finished
	snd.play("peel", 0.8, -6)
	var seen := func(v: float):
		p.material_override.set_shader_parameter("glow", 0.38 * smoothstep(0.02, 0.45, v))   # it comes with a light of its own
		if v < 0.72: return
		var cam: Camera3D = g.cam; var up := p.global_basis.z.normalized() * Shop.SHEET.y / 2 * Wood.CM; var mid := cam.unproject_position(p.global_position); var h := cam.unproject_position(p.global_position - up).distance_to(cam.unproject_position(p.global_position + up))
		put(Rect2(mid - Vector2(h * 0.7548, h) / 2, Vector2(h * 0.7548, h)), smoothstep(0.76, 0.96, v))
	var via := a.origin.lerp(g.cam.global_position, 0.42) + Vector3(0, -0.10, 0)
	await Motion.leaf(p, Shop.SHEET, a, func(): return before_eye(full), via, 4.2 if not hurry else 0.9, 0.80, seen).finished
	put(full, 1.0); p.visible = false; p.material_override.set_shader_parameter("glow", 0.0)
	# the shop goes dark behind it, and its words run
	slide("gloom", 0.0, 1.0, 2.6); create_tween().tween_property(g, "candle", 0.0, 2.6); await wait(0.9)
	snd.play("water", 0.35, -8); wait(1.5).connect(func(): if is_instance_valid(snd): snd.play("water", 0.28, -10))
	await slide("melt", 0.0, 1.0, 3.6).finished

## Time to read it: a click, or a while, and it is torn.
func read() -> void:
	var t := get_tree().create_timer(11.0); t.timeout.connect(func(): if is_instance_valid(self): clicked.emit()); await clicked

func rip(through: Callable) -> void:
	var snd: Sounds = g.snd; snd.play("rip", 0.9, 0); var tw := create_tween(); hurry = false
	tw.tween_method(func(v: float): m.set_shader_parameter("tear", v); put(full.grow_individual(full.size.x * 0.10 * v, full.size.y * 0.10 * v, full.size.x * 0.10 * v, full.size.y * 0.10 * v), 1.0), 0.0, 1.0, 3.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	through.call(); await wait(1.4); slide("gloom", 1.0, 0.0, 2.2)
	await wait(3.0)
	var f := FileAccess.open(FILE, FileAccess.WRITE); if f: f.store_string("1")
	queue_free()
