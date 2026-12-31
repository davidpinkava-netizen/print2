class_name DevilSuite
extends CanvasLayer
## A bare room lit like the shop at night, the Devil in it, and a panel of sliders to shape him by. Drag to walk round him, turn the
## wheel to come nearer. The scan of the woodcut can be laid over him. "Copy the settings" gives the text that is kept in data/devil.json.

const PAGES := ["Head", "Body", "Limbs", "Hide", "Pose", "Walk", "Light"]
const LIGHT := [["Light", "round", "The candle, round him", -180.0, 180.0, -38.0], ["Light", "high", "The candle, height", 20.0, 330.0, 175.0], ["Light", "near", "The candle, distance", 120.0, 420.0, 250.0], ["Light", "least", "Light in the shadows", 0.0, 1.0, 0.45]]
const GAIT := [["Walk", "pace", "How fast, here", 0.0, 1.8, 0.62], ["Walk", "haste", "From walk to run", 0.0, 1.0, 0.0]]   # only here: in the dream the lane decides it
const POSES := [["as in the cut", "cut"], ["stand", "stand"], ["walk", "walk"], ["on all fours", "fours"], ["reared", "rear"]]
const SCAN := Vector2(654, 880)   # dots of art/dream/devil_scan.png; 3.55 of them to 1 cm of him, the ground at 845, his middle at 425
const DOTS := 3.55
const AWAY := Vector3(1000, 0, 60)   # far from the shop, whose fire and candles would otherwise glow on these walls
const FILE := "user://type-high-devil.json"
var g; var s: Suite          # the game, and the other suite, whose buttons and lettering serve here too
var d: Devil; var stage := Node3D.new(); var panel: Panel; var body: VBoxContainer; var told: Label; var code: LineEdit; var scan: TextureRect; var beside: TextureRect
var gait := {pace = 0.62, haste = 0.0}; var went := 0.0; var gone := 0.0; var floor_: Node3D
var page := "Head"; var stance := "cut"; var clock := 0.0; var clay := false; var turning := false; var laid := false
var light := {round = -38.0, high = 175.0, near = 250.0, least = 0.45}
var way := Vector2(-90.0, 4.0); var far := 470.0; var mid := Vector3(0, 115, 12); var to_way := way; var to_far := far; var to_mid := mid
var drag := 0; var undo := []; var touched := 0; var put_by := 0; var was := {}

func _ready() -> void:
	layer = 61; s = g.suite; s.shut(); add_child(stage); stage.position = AWAY
	was = {hud = g.hud.visible, shop = g.shop.visible, flame = g.plate.flame.position, dusk = g.dusk, cam = g.cam.global_transform, fov = g.cam.fov, lights = [], motes = g.plate.motes.visible, marks = g.marks.visible}
	g.set_process(false); g.set_process_unhandled_input(false); g.set_process_input(false); g.hud.visible = false; g.shop.visible = false; g.plate.motes.visible = false
	g.plate.dusk_was = -1.0; g.plate.dusk(1.0); Looks.apply(1.0)
	for l in g.plate.get_children(): if l is Light3D and l != g.plate.flame: was.lights.append([l, l.visible]); l.visible = false
	see(40.0)   # the shop is small enough for 12 m; here one stands far back, and the corners of the room must not drop out of sight
	g.plate.flame.omni_range = 9.0; g.plate.air(0.0, Vector3.ZERO, false)
	floor_ = Node3D.new(); stage.add_child(floor_); var j := Joiner.new(floor_); var planks := Wood.mat({tone = 0.7, wob = 0.5, lo = 0.2, side = 0.2, deep = 0.7, wood = true}); var lime := Wood.mat({tone = 0.9, wob = 0.22, lo = 0.0, side = 0.16, deep = 0.46, cracks = 0.2, loose = 1.5, smoke = 0.26})
	for i in 48: j.timber(planks, Vector3(900, 3, 27.5), Vector3(0, -1.6, -658 + i * 28), {seed = (i % 8) * 3.0})   # every eighth board is the same, so that the floor can go by under him without end
	j.done()
	for i in 4:   # four walls, of which the near one is left out as one walks round
		var b := BoxMesh.new(); b.size = Vector3(9.0, 5.0, 0.1); var h := Node3D.new(); stage.add_child(h); h.rotation.y = i * PI / 2; Wood.add(h, b, lime, Vector3(0, 250, -430)); walls.append(h)
	d = Devil.new(); stage.add_child(d); recall()
	scan = TextureRect.new(); scan.texture = preload("res://art/dream/devil_scan.png"); scan.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; scan.mouse_filter = Control.MOUSE_FILTER_IGNORE; scan.modulate = Color(1, 1, 1, 0.55); scan.visible = false; add_child(scan)
	beside = TextureRect.new(); beside.texture = scan.texture; beside.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; beside.mouse_filter = Control.MOUSE_FILTER_IGNORE; beside.visible = false; add_child(beside); beside.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); beside.offset_top = -352; beside.offset_right = 262; beside.offset_left = 12; beside.offset_bottom = -12
	panel = Panel.new(); panel.add_theme_stylebox_override("panel", s.flat(Suite.DARK)); add_child(panel); panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE); panel.offset_left = -Suite.WIDE; build()
var walls := []

func see(m: float) -> void:
	for c in [g.cam, g.plate.cam, g.plate.lit_cam]: c.far = m

func close() -> void:
	see(12.0)
	put_away(); g.plate.flame.position = was.flame
	for q in was.lights: q[0].visible = q[1]
	g.plate.dusk_was = -1.0; g.plate.motes.visible = was.motes; g.shop.visible = was.shop; g.hud.visible = was.hud; g.cam.global_transform = was.cam; g.cam.fov = was.fov
	g.set_process(true); g.set_process_unhandled_input(true); g.set_process_input(true); g.studio = null; queue_free()

func _process(dt: float) -> void:
	clock += dt; var k := 1.0 - exp(-dt * 9.0)
	if turning and drag == 0: to_way.x += dt * 14.0
	way = way.lerp(to_way, k); far = lerpf(far, to_far, k); mid = mid.lerp(to_mid, k)
	if stance == "going":
		went += dt * gait.pace; gone = fposmod(gone + dt * gait.pace * Devil.stride(Devil.HIGH, gait.haste, d.shape), 224.0); d.pose(Devil.step(went, gait.haste, d.shape))
		floor_.position.z = -gone * Wood.CM
	elif stance == "stand": d.pose(Devil.still(clock))
	d.smear(dt, gait.pace * Devil.stride(2.3, gait.haste, d.shape) if stance == "going" else 0.0)
	var b := Basis(Vector3.UP, deg_to_rad(-way.x)) * Basis(Vector3.RIGHT, deg_to_rad(-way.y)); var c: Camera3D = g.cam; c.fov = 28.0
	var shift := b.x * far * tan(deg_to_rad(14.0)) * 0.5   # he stands in the middle of what the panel leaves free
	c.global_transform = Transform3D(b, AWAY + (mid + b.z * far + shift) * Wood.CM); g.plate.follow()
	for i in 4: walls[i].visible = (walls[i].basis.z as Vector3).dot(b.z) > -0.25
	var a := deg_to_rad(light.round - way.x); g.plate.flame.position = AWAY + Vector3(sin(a) * light.near, light.high, cos(a) * light.near) * Wood.CM; d.mat.set_shader_parameter("least", light.least)   # it goes round with the one who looks
	if put_by and Time.get_ticks_msec() > put_by: put_away()
	scan.visible = laid and absf(wrapf(way.x + 90.0, -180, 180)) < 3.0
	if scan.visible:   # laid over him by the ground under him and his height
		var foot: Vector2 = c.unproject_position(AWAY); var top: Vector2 = c.unproject_position(AWAY + Vector3(0, 2.0, 0)); var one := (foot.y - top.y) / 200.0 / DOTS; scan.size = SCAN * one; scan.position = foot - Vector2(425, 845) * one

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_F2, KEY_ESCAPE]: get_viewport().set_input_as_handled(); close(); return
	if e is InputEventMouseButton:
		if e.pressed and panel.get_global_rect().has_point(e.position): return
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: to_far = clampf(to_far * (0.92 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.08), 90.0, 760.0)
		elif e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]: drag = (1 if e.button_index == MOUSE_BUTTON_LEFT and not e.shift_pressed else 2) if e.pressed else 0
	elif e is InputEventMouseMotion and drag == 1: to_way = Vector2(to_way.x - e.relative.x * 0.4, clampf(to_way.y + e.relative.y * 0.3, -14.0, 75.0))
	elif e is InputEventMouseMotion and drag == 2: var b: Basis = g.cam.global_basis; to_mid += (-b.x * e.relative.x + b.y * e.relative.y) * far * 0.0007; to_mid = to_mid.clamp(Vector3(-120, 5, -140), Vector3(120, 240, 140))

func look_at_part(what: String) -> void:
	match what:
		"face": to_mid = d.skel.get_bone_pose_position(d.bone.snout); to_far = 190.0
		"hands": to_mid = d.skel.get_bone_pose_position(d.bone.handL); to_far = 190.0
		"feet": to_mid = Vector3(0, 28, 0); to_far = 230.0
		"all of him": to_mid = Vector3(0, 115, 12); to_far = 470.0
		"the side, as in the cut": to_mid = Vector3(0, 115, 12); to_far = 700.0; to_way = Vector2(-90, 0)

func build() -> void:
	for c in panel.get_children(): panel.remove_child(c); c.queue_free()
	var m := MarginContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); panel.add_child(m)
	for q in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + q, 12)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 5); m.add_child(v)
	var top := s.row(v); top.add_child(s.stretch(s.words("The Devil"))); top.add_child(s.button("Close", close))
	var p1 := s.row(v, 3); var p2 := s.row(v, 3)
	for q in POSES: (p1 if q[1] in ["cut", "stand", "walk"] else p2).add_child(s.stretch(s.button(q[0], strike.bind(q[1]), stance == q[1])))
	p2.add_child(s.stretch(s.button("walking", strike.bind("going"), stance == "going")))
	var w1 := s.row(v, 3); for q in ["face", "hands", "feet", "all of him"]: w1.add_child(s.stretch(s.button(q, look_at_part.bind(q))))
	var w2 := s.row(v, 3)
	w2.add_child(s.stretch(s.button("Lay the cut over him", lay, laid)))
	w2.add_child(s.button("Cut beside", func(): beside.visible = not beside.visible; build(), beside.visible))
	var w3 := s.row(v, 3); w3.add_child(s.stretch(s.button("Plain clay", func(): clay = not clay; d.mat.set_shader_parameter("clay", 1.0 if clay else 0.0); build(), clay))); w3.add_child(s.stretch(s.button("Turn him slowly", func(): turning = not turning; build(), turning)))
	if page == "Walk": w3.add_child(s.stretch(s.button("Moon behind", moonlit, light.near > 390.0)))
	var tabs := s.row(v, 1)
	for n in PAGES:
		var t := s.button(n, func(): page = n; build(), page == n); tabs.add_child(s.stretch(t))
		for st in ["normal", "hover", "pressed"]: var f := t.get_theme_stylebox(st).duplicate() as StyleBoxFlat; f.content_margin_left = 5; f.content_margin_right = 5; t.add_theme_stylebox_override(st, f)
	body = VBoxContainer.new(); body.size_flags_vertical = Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 0 if page == "Walk" else 2); v.add_child(body)
	for q in Devil.DIALS: if q[0] == page: dial(q, d.shape)
	if page == "Light": for q in LIGHT: dial(q, light)
	if page == "Walk": for q in GAIT: dial(q, gait)
	told = s.words("Drag to walk round him; the right button moves him; the wheel comes nearer.", Suite.SOFT, 14); told.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(told)
	var hist := s.row(v); var ub := s.button("Undo", back); ub.disabled = undo.is_empty(); ub.name = "undo"; hist.add_child(ub)
	hist.add_child(s.stretch(s.button("This page as it began", page_back))); hist.add_child(s.button("All", func(): remember(true); d.shape = Devil.made(); build()))
	var give := s.row(v); give.add_child(s.button("Copy the settings", copy))
	code = LineEdit.new(); code.placeholder_text = "or paste settings here"; code.add_theme_font_override("font", g.hud.roman); code.add_theme_font_size_override("font_size", 14); code.add_theme_stylebox_override("normal", s.flat(Suite.FAINT, 8)); code.add_theme_color_override("font_color", Suite.LIGHT); give.add_child(s.stretch(code))
	code.text_changed.connect(func(t: String): if t.length() > 40: paste(t))

func lay() -> void:
	laid = not laid
	if laid: look_at_part("the side, as in the cut"); strike("cut")
	else: build()
## The light behind him, so that his shadow falls towards the one who looks, as in the dream.
func moonlit() -> void:
	light.merge({round = -38.0, high = 175.0, near = 250.0, least = 0.45} if light.near > 390.0 else {round = 170.0, high = 330.0, near = 400.0, least = 0.30}, true)
	var far_: bool = light.near > 390.0; g.plate.flame.omni_range = 18.0 if far_ else 9.0; g.plate.flame.omni_attenuation = 0.45 if far_ else 1.7; build()
func page_back() -> void:
	remember(true); var o := Devil.made()
	for q in Devil.DIALS: if q[0] == page: d.shape[q[1]] = o[q[1]]
	d.shape = d.shape; build()

func strike(what: String) -> void:
	stance = what
	if what == "going": page = "Walk"
	if what != "going": d.pose(Devil.POSES[what])
	build()

func dial(q: Array, of: Dictionary) -> void:
	var h := s.row(body, 6); h.custom_minimum_size.y = 25; var l := s.words(q[2], Suite.LIGHT, 14); l.custom_minimum_size.x = 158; h.add_child(l)
	var e := HSlider.new(); e.min_value = q[3]; e.max_value = q[4]; e.step = (q[4] - q[3]) / 200.0; e.focus_mode = Control.FOCUS_NONE; e.scrollable = false; e.set_value_no_signal(of[q[1]]); e.size_flags_vertical = Control.SIZE_SHRINK_CENTER; e.set_meta("key", q[1]); h.add_child(s.stretch(e))
	var began: float = Devil.made()[q[1]] if is_same(of, d.shape) else q[5]; var n := s.button("", func(): change(q, began, of); build())
	for st in ["normal", "hover", "pressed"]: n.add_theme_stylebox_override(st, s.flat(Suite.SOFT if st == "hover" else Suite.FAINT, 2))
	n.custom_minimum_size.x = 48; n.tooltip_text = "Click to put it back as it began"; h.add_child(n)
	var tell := func(x: float): n.text = str(roundi(inverse_lerp(q[3], q[4], x) * 100.0))
	tell.call(e.value); e.value_changed.connect(func(x: float): change(q, x, of); tell.call(x))

func change(q: Array, x: float, of: Dictionary) -> void:
	if not is_same(of, d.shape): of[q[1]] = x; return
	remember(); of[q[1]] = x; d.shape = of
func remember(always := false) -> void:
	var now := Time.get_ticks_msec()
	if always or now - touched > 700: undo.append(d.shape.duplicate())
	if undo.size() > 60: undo.pop_front()
	touched = now; put_by = now + 800; var b := panel.find_child("undo", true, false)
	if b: b.disabled = false
func back() -> void:
	if undo.is_empty(): return
	d.shape = undo.pop_back(); touched = 0; put_by = Time.get_ticks_msec() + 800; build()
func pack() -> String:
	var o := {}
	for k in d.shape: o[k] = snappedf(d.shape[k], 0.001)
	return JSON.stringify({devil = o})
func unpack(t: String) -> bool:
	var o = JSON.parse_string(t)
	if not o is Dictionary or not o.get("devil") is Dictionary: return false
	var n := Devil.made()
	for q in Devil.DIALS: if o.devil.get(q[1]) is float: n[q[1]] = clampf(o.devil[q[1]], q[3], q[4])
	d.shape = n; return true
func paste(t: String) -> void:
	remember(true)
	if unpack(t): build(); told.text = "These settings are now in use."
	else: undo.pop_back(); told.text = "That is not a set of settings for the Devil."
func copy() -> void:
	var t := pack(); code.text = t; code.select_all(); var ok := true
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighLooks"); ok = bool(w.copy(t)) if w else false
	else: DisplayServer.clipboard_set(t)
	told.text = "Copied. Paste it into the chat, and he can be made so for good." if ok else "This page may not copy by itself: click the settings beside the button and press Ctrl+C."
func put_away() -> void:
	put_by = 0; var t := pack()
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighDevil")
		if w: w.put(t)
		return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f: f.store_string(t)
func recall() -> void:
	var t := ""
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighDevil")
		if w: t = str(w.take())
	elif FileAccess.file_exists(FILE): t = FileAccess.get_file_as_string(FILE)
	if t != "": unpack(t)
	d.pose(Devil.POSES[stance])
