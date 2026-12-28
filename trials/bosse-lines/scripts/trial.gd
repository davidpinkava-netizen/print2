extends Node3D
## The line trial: move the camera about a wall, a barrel and a floor, and change the cut.
## The web game's six weeks (ECONOMY.colours in data/type-high-content.js), after the warm black of the trial.
const COLOURS := [["Warm black", "2c251d", "f0ebe1", "Warm black upon old paper"], ["Week 1", "33302c", "f0ebe1", "Lampe-Blacke upon Creame paper"],
	["Week 2", "9a1020", "b5a572", "Cochineal Redde upon Vinegar Buff paper"], ["Week 3", "4f3917", "7cb0bc", "Burnt Umbre upon Suspicious Verditer paper"],
	["Week 4", "352f54", "8bd389", "Acidick Archil upon Purest Sap Greene paper"], ["Week 5", "424159", "f4c38a", "Grave Woad upon a Most Curiose Oranj paper"],
	["Week 6", "2015ff", "cdc4c4", "Deepe Blewe upon Pewter Gray paper"]]
var plate: Plate
var lamp: OmniLight3D
var hand := 0.55
var eye := Vector3(120, 165, 215)
var yaw := 0.0
var pitch := 0.0
var aim_yaw := 0.0
var aim_pitch := 0.0
var goal := Vector3(120, 165, 215)
var glide := false
var clock := 0.0
var inks := 0
var wall := 0.72
var cure := 0
var gap := 1.0
var note: Label
var back: ColorRect
var rows: Array[HBoxContainer]
var named: Label

func _ready() -> void:
	plate = Plate.new(); add_child(plate); plate.cam.make_current(); plate.cam.fov = 50.0
	get_viewport().msaa_3d = Viewport.MSAA_4X   # smooth rims
	lamp = plate.lights(); lamp.position = Vector3(0.6, 1.65, 1.2); lamp.light_energy = 1.15
	add_child(Shop.new())
	var d := (Vector3(10, 95, 0) - eye).normalized()
	yaw = atan2(-d.x, -d.z); pitch = asin(d.y); aim_yaw = yaw; aim_pitch = pitch
	var ui := CanvasLayer.new(); add_child(ui)
	back = ColorRect.new(); ui.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); back.offset_top = -112
	var v := VBoxContainer.new(); back.add_child(v); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 20; v.offset_right = -20; v.offset_top = 8; v.offset_bottom = -8; v.add_theme_constant_override("separation", 8)
	for i in 2:
		var h := HBoxContainer.new(); h.size_flags_vertical = Control.SIZE_EXPAND_FILL; h.add_theme_constant_override("separation", 10); v.add_child(h); rows.append(h)
	inked(0)

func ink_c() -> Color: return Color(COLOURS[inks][1])
func paper_c() -> Color: return Color(COLOURS[inks][2])

func put_buttons() -> void:
	back.color = ink_c()
	for r in rows:
		for c in r.get_children(): c.queue_free()
	for i in COLOURS.size(): button(rows[0], COLOURS[i][0], inks == i, inked.bind(i))
	named = words(rows[0]); named.text = "Drag, wheel, W A S D.  " + COLOURS[inks][3]
	for b in [["As is", cure == 0, cured.bind(0)], ["A soft", cure == 1, cured.bind(1)], ["B uneven", cure == 2, cured.bind(2)], ["C wide", cure == 3, cured.bind(3)], ["All", cure == 4, cured.bind(4)], [],
			["Fine", gap == 2.2, cut.bind(2.2)], ["Finer", gap == 1.6, cut.bind(1.6)], ["Finest", gap == 1.0, cut.bind(1.0)], [],
			["Drift", glide, func(): glide = not glide; put_buttons()]]:
		if b.is_empty():
			var s := Control.new(); s.custom_minimum_size.x = 14; rows[1].add_child(s); continue
		button(rows[1], b[0], b[1], b[2])
	note = words(rows[1])

func button(to: Control, t: String, chosen: bool, does: Callable) -> void:
	var u := Button.new(); u.text = t; u.focus_mode = Control.FOCUS_NONE
	u.add_theme_font_override("font", preload("res://fonts/IMFellEnglishSC.ttf")); u.add_theme_font_size_override("font_size", 19)
	for st in ["normal", "hover", "pressed"]:
		var x := StyleBoxFlat.new(); var on: bool = chosen or st == "hover"
		x.bg_color = paper_c() if on else ink_c(); x.border_color = paper_c(); x.set_border_width_all(1)
		x.content_margin_left = 12; x.content_margin_right = 12; u.add_theme_stylebox_override(st, x)
	for st in ["font_color", "font_hover_color", "font_pressed_color"]: u.add_theme_color_override(st, ink_c() if (chosen or st == "font_hover_color") else paper_c())
	u.pressed.connect(does); to.add_child(u)

func words(to: Control) -> Label:
	var l := Label.new(); l.add_theme_font_override("font", preload("res://fonts/IMFellEnglish.ttf")); l.add_theme_font_size_override("font_size", 17); l.add_theme_color_override("font_color", paper_c())
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; l.size_flags_vertical = Control.SIZE_EXPAND_FILL; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	to.add_child(l); return l

func by(h: float) -> void:
	hand = h
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.layers != 1: m.material_override.set_shader_parameter("hand", h)
	put_buttons()

func inked(i: int) -> void:
	inks = i
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.layers != 1:
			var x: ShaderMaterial = m.material_override
			x.set_shader_parameter("ink", ink_c()); x.set_shader_parameter("paper", paper_c()); x.set_shader_parameter("aged", 1.0 if i == 0 else 0.0)
	plate.cam.environment.background_color = ink_c()
	put_buttons()

func is_plaster(m: ShaderMaterial) -> bool:
	var c = m.get_shader_parameter("cracks")
	return c != null and c > 0.0

## Four tries at the moire on the walls, for the designer's own screen to judge.
func cured(i: int) -> void:
	cure = i
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.layers != 1:
			var x: ShaderMaterial = m.material_override
			x.set_shader_parameter("gentle", i == 1 or i == 4); x.set_shader_parameter("uneven", 1.0 if i == 2 or i == 4 else 0.0)
			if is_plaster(x): x.set_shader_parameter("loose", 2.0 if i >= 3 else 1.2)
	put_buttons()

func walls(o: float) -> void:
	wall = o
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and is_plaster(m.material_override): m.material_override.set_shader_parameter("open_at", o)
	put_buttons()

func cut(g: float) -> void:
	gap = g
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.layers != 1:
			m.material_override.set_shader_parameter("gap", g)
	put_buttons()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		aim_yaw += e.relative.x * 0.0022; aim_pitch = clampf(aim_pitch + e.relative.y * 0.0022, -1.2, 0.6)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: walk(Vector3(0, 0, -7))
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: walk(Vector3(0, 0, 7))

func walk(v: Vector3) -> void:
	goal += Basis.from_euler(Vector3(aim_pitch, aim_yaw, 0)) * v
	goal = goal.clamp(Vector3(-210, 14, -110), Vector3(315, 225, 275))

func _process(dt: float) -> void:
	dt = minf(dt, 0.1)
	var v := Vector3(Input.get_axis("ui_left", "ui_right"), 0, Input.get_axis("ui_up", "ui_down"))
	v.x += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	v.z += float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	if v != Vector3.ZERO: walk(v.limit_length() * 90 * dt)
	var k := 1.0 - exp(-dt * 9)
	eye = eye.lerp(goal, k); yaw = lerpf(yaw, aim_yaw, k); pitch = lerpf(pitch, aim_pitch, k)
	var at := Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0)), eye * Wood.CM)
	if glide:   # slowly in, round and back out
		clock += dt
		var r := 205.0 + 60.0 * cos(clock * 0.35); var a := 0.35 + 0.35 * sin(clock * 0.23)
		var p := Vector3(sin(a) * r, 145 + 30 * sin(clock * 0.17), cos(a) * r)
		at = Transform3D(Basis(), p * Wood.CM).looking_at(Vector3(5, 95, 0) * Wood.CM)
	plate.cam.global_transform = at
	plate.follow()
	if note: note.text = "%d by %d, enlarged %.2f.  %d frames a second" % [get_window().size.x, get_window().size.y, DisplayServer.screen_get_scale(), Engine.get_frames_per_second()]
