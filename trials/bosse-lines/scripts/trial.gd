extends Node3D
## The line trial: move the camera about a wall, a barrel and a floor, and change the cut.
var plate: Plate
var eye := Vector3(70, 130, 150)
var yaw := 0.0
var pitch := 0.0
var aim_yaw := 0.0
var aim_pitch := 0.0
var goal := Vector3(70, 130, 150)
var glide := false
var clock := 0.0
var gap := 5.0
var note: Label
var bar: HBoxContainer

func _ready() -> void:
	plate = Plate.new(); add_child(plate); plate.cam.make_current(); plate.cam.fov = 50.0
	plate.lights().position = Vector3(1.45, 1.5, 0.2)
	Shop.floor_boards(self, 580, 480, 54, 60)
	Wood.box(self, 580, 270, 4, Shop.plaster(), 54, 130, -150)
	Shop.cask(self, 0, 0, -60, 24, 66)
	var d := (Vector3(10, 45, -70) - eye).normalized()
	yaw = atan2(-d.x, -d.z); pitch = asin(d.y); aim_yaw = yaw; aim_pitch = pitch
	var ui := CanvasLayer.new(); add_child(ui)
	var back := ColorRect.new(); back.color = Hud.INK; ui.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); back.offset_top = -64
	bar = HBoxContainer.new(); back.add_child(bar); bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar.offset_left = 20; bar.offset_right = -20; bar.offset_top = 10; bar.offset_bottom = -10; bar.add_theme_constant_override("separation", 10)
	put_buttons()

func put_buttons() -> void:
	for c in bar.get_children(): c.queue_free()
	for b in [["Swelling lines", not Wood.crossed, func(): cut(false, gap)], ["Crossed lines", Wood.crossed, func(): cut(true, gap)], [],
			["Coarse", gap == 6.5, func(): cut(Wood.crossed, 6.5)], ["Middle", gap == 5.0, func(): cut(Wood.crossed, 5.0)], ["Fine", gap == 3.8, func(): cut(Wood.crossed, 3.8)], ["Finest", gap == 3.0, func(): cut(Wood.crossed, 3.0)], [],
			["Move by itself", glide, func(): glide = not glide; put_buttons()]]:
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
	goal = goal.clamp(Vector3(-190, 14, -95), Vector3(290, 200, 270))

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
		var r := 175.0 + 75.0 * cos(clock * 0.35); var a := 0.35 + 0.5 * sin(clock * 0.23)
		var p := Vector3(sin(a) * r, 85 + 40 * sin(clock * 0.17), -60 + cos(a) * r)
		at = Transform3D(Basis(), p * Wood.CM).looking_at(Vector3(5, 45, -65) * Wood.CM)
	plate.cam.global_transform = at
	plate.follow()
	if note: note.text = "Drag to look, wheel or W A S D to move. %d frames a second" % Engine.get_frames_per_second()
