extends Node3D
## The line trial: move the camera about a wall, a barrel and a floor, and change the cut.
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
var gap := 2.2
var note: Label
var bar: HBoxContainer

func _ready() -> void:
	plate = Plate.new(); add_child(plate); plate.cam.make_current(); plate.cam.fov = 50.0
	lamp = plate.lights(); lamp.position = Vector3(0.6, 1.65, 1.2); lamp.light_energy = 1.15
	add_child(Shop.new())
	var d := (Vector3(10, 95, 0) - eye).normalized()
	yaw = atan2(-d.x, -d.z); pitch = asin(d.y); aim_yaw = yaw; aim_pitch = pitch
	var ui := CanvasLayer.new(); add_child(ui)
	var back := ColorRect.new(); back.color = Hud.INK; ui.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); back.offset_top = -64
	bar = HBoxContainer.new(); back.add_child(bar); bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar.offset_left = 20; bar.offset_right = -20; bar.offset_top = 10; bar.offset_bottom = -10; bar.add_theme_constant_override("separation", 10)
	put_buttons()

func put_buttons() -> void:
	for c in bar.get_children(): c.queue_free()
	for b in [["Bare", wall == 0.60, func(): walls(0.60)], ["Shaded", wall == 0.72, func(): walls(0.72)], ["Dark", wall == 0.92, func(): walls(0.92)], [],
			["Warm ink", inks == 0, func(): inked(0)], ["Old ink", inks == 1, func(): inked(1)], ["No paper", inks == 2, func(): inked(2)], [],
			["Fine", gap == 2.2, func(): cut(Wood.crossed, 2.2)], ["Finest of all", gap == 1.6, func(): cut(Wood.crossed, 1.6)], [],
			["Drift", glide, func(): glide = not glide; put_buttons()]]:
		if b.is_empty():
			var s := Control.new(); s.custom_minimum_size.x = 14; bar.add_child(s); continue
		var u := Button.new(); u.text = b[0]; u.focus_mode = Control.FOCUS_NONE
		u.add_theme_font_override("font", preload("res://fonts/IMFellEnglishSC.ttf")); u.add_theme_font_size_override("font_size", 19)
		for st in ["normal", "hover", "pressed"]:
			var x := StyleBoxFlat.new(); var on: bool = b[1] or st == "hover"
			x.bg_color = Hud.PAPER if on else Hud.INK; x.border_color = Hud.PAPER; x.set_border_width_all(1)
			x.content_margin_left = 12; x.content_margin_right = 12; u.add_theme_stylebox_override(st, x)
		for st in ["font_color", "font_hover_color", "font_pressed_color"]: u.add_theme_color_override(st, Hud.INK if (b[1] or st != "font_color") else Hud.PAPER)
		u.pressed.connect(b[2]); bar.add_child(u)
	note = Label.new(); note.add_theme_font_override("font", preload("res://fonts/IMFellEnglish.ttf")); note.add_theme_font_size_override("font_size", 15); note.add_theme_color_override("font_color", Hud.PAPER)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL; note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; note.size_flags_vertical = Control.SIZE_EXPAND_FILL; note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(note)

func by(h: float) -> void:
	hand = h
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.layers != 1: m.material_override.set_shader_parameter("hand", h)
	put_buttons()

func inked(i: int) -> void:
	inks = i
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.layers != 1:
			m.material_override.set_shader_parameter("ink", Color("2c251d") if i == 0 else Color("33302c")); m.material_override.set_shader_parameter("laid", 0.0 if i == 2 else 1.0)
	put_buttons()

func walls(o: float) -> void:
	wall = o
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.material_override.get_shader_parameter("cracks") != null: m.material_override.set_shader_parameter("open_at", o)
	put_buttons()

func cut(x: bool, g: float) -> void:
	Wood.crossed = x; gap = g
	for m in find_children("*", "MeshInstance3D", true, false):
		if m.material_override is ShaderMaterial and m.layers != 1:
			m.material_override.set_shader_parameter("crossed", x); m.material_override.set_shader_parameter("gap", g)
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
	if note: note.text = "Drag, wheel, W A S D.  %d frames a second" % Engine.get_frames_per_second()
