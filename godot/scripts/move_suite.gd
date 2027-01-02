class_name MoveSuite
extends DreamSuite
## Where his coming out from behind the press is made. The scene runs beside the panel; a line of moments lies under it. At each moment it is
## told where he stands and what his hands do, and the game finds the way from one to the next. His hands and his body are taken hold of in
## the picture itself and drawn where they should be; his feet find their own steps.
const SHEETS := ["Left hand", "Right hand", "Body", "Face"]
const ROWS := {   # the number, its name, least, most
	"Left hand": [["left", "Held where I put it", 0.0, 1.0], ["lx", "To the side", -40.0, 150.0], ["ly", "Up and down", 40.0, 210.0], ["lz", "Away or near", -130.0, 110.0], ["lh", "Fingers up or down", -90.0, 90.0], ["lw", "Fingers turned", -180.0, 180.0], ["lr", "Palm turned", -180.0, 180.0], ["le", "Elbow drawn back", 0.0, 1.0]],
	"Right hand": [["right", "Held where I put it", 0.0, 1.0], ["rx", "To the side", -40.0, 150.0], ["ry", "Up and down", 40.0, 210.0], ["rz", "Away or near", -130.0, 110.0], ["rh", "Fingers up or down", -90.0, 90.0], ["rw", "Fingers turned", -180.0, 180.0], ["rr", "Palm turned", -180.0, 180.0], ["re", "Elbow drawn back", 0.0, 1.0]],
	"Body": [["x", "To the side", -40.0, 130.0], ["z", "Away or near", -110.0, 75.0], ["way", "Turned", -40.0, 130.0], ["out", "Leans over", -30.0, 40.0], ["bow", "Bowed", -10.0, 45.0], ["low", "Crouched", 0.0, 45.0], ["grasp", "Both arms to you", 0.0, 1.0]],
	"Face": [["tilt", "Head on one side", -45.0, 45.0], ["mouth", "Mouth open", 0.0, 1.0], ["look", "Eyes on you", 0.0, 1.0]]}
const FROM := Refuge.STIR
var pick := 3; var slow := false; var walk := false; var clear_ := false; var held := ""; var hover := ""
var dots := Control.new(); var line: Control; var tells: Label; var way := Vector2(20, 14); var far := 2.9; var scrub := false

func _ready() -> void:
	scene = "press"; page = "Left hand"; Moves.start(); still = true
	dots.set_anchors_preset(Control.PRESET_FULL_RECT); dots.mouse_filter = Control.MOUSE_FILTER_IGNORE; dots.draw.connect(draw_dots); dots.visible = false; add_child(dots)
	super()
func go(to: String) -> void:
	super(to); dots.visible = true; move_child(dots, 0); choose(pick) if still else build()
func close() -> void:
	if ready_:
		s.film.visible = true; for c in [d.plate.cam, d.plate.lit_cam]: c.near = 0.05
	super()

# ---------- time ----------

func t_of(when: float) -> float: return when if when <= Refuge.CLOSE else Refuge.CLOSE + (when - Refuge.CLOSE) * (Refuge.ends() - Refuge.CLOSE) / (Refuge.beat(Refuge.ends()) - Refuge.CLOSE)
func last() -> float: return Refuge.ends() - 0.08
func seek(t: float) -> void: d.refuge.t = clampf(t, FROM, last())
func choose(i: int) -> void: pick = clampi(i, 0, Moves.keys.size() - 1); still = true; seek(t_of(Moves.keys[pick][0])); build()
func when() -> float: return Refuge.beat(d.refuge.t)
## The moment that is to be altered: the one we stand at, or a new one.
func here_() -> Array:
	still = true
	for i in Moves.keys.size(): if absf(Moves.keys[i][0] - when()) < 0.06 or i == pick and d.refuge.t >= last() - 0.001 and Moves.keys[i][0] >= when(): pick = i; return Moves.keys[i]
	var r := []; for k in Refuge.HOW: r.append(snappedf(when(), 0.01) if k == "when" else Refuge.told(k, when()))
	pick = 0; while pick < Moves.keys.size() and Moves.keys[pick][0] < r[0]: pick += 1
	Moves.keys.insert(pick, r); return r
func put(k: String, x: float) -> void: here_()[Refuge.HOW.find(k)] = x

func drive(dt: float) -> void:
	if not ready_: return
	if put_by and Time.get_ticks_msec() > put_by: put_away()
	var r := d.refuge; if not still and r.t >= last(): go(scene); r = d.refuge; seek(FROM)
	d.plate.held_still = false; d.tick(0.0 if still else dt * (0.35 if slow else 1.0), Vector2.ZERO, Vector2(1280, 720), false, 0.0)
	if still: d.him.smear(0.1, 0.0); r.sharp_at = d.face(); r.soft = 0.34; d.devil.visible = r.t >= Refuge.STEP_OUT
	s.film.visible = not clear_
	if clear_: r.near.light_energy = 1.3; d.plate.air(0.0, Vector3.ZERO, false); d.dark.modulate.a = 0.0
	if walk:   # round him, as one likes
		var mid := d.devil.position + Vector3(0, 1.25, 0); var b := Basis(Vector3.UP, deg_to_rad(way.x)) * Basis(Vector3.RIGHT, deg_to_rad(-way.y)); var c := d.plate.cam; c.fov = 38.0
		c.global_transform = Transform3D(b, mid + b.z * far + b.x * (0.0 if hidden_ else -0.13 if at_left else 0.13) * far); d.plate.follow(); d.plate.sweep(0.0, 0.0); d.plate.air(0.0, Vector3.ZERO, false)
	for c in [d.plate.cam, d.plate.lit_cam]: c.near = maxf(0.05, far - 0.72) if walk else 0.05   # what stands before him is cut away
	dots.queue_redraw()
	if is_instance_valid(line): line.queue_redraw(); tells.text = "%.1f s" % (r.t - FROM)

# ---------- in the picture ----------

func hand(k: String) -> Vector3: return d.him.skel.global_transform * d.him.skel.get_bone_pose_position(d.him.bone["handL" if k == "l" else "handR"])
func places() -> Dictionary: return {l = hand("l"), r = hand("r"), body = d.devil.global_position + Vector3(0, 1.0, 0)}
func draw_dots() -> void:
	if not ready_ or not still or hidden_ or not d.devil.visible: return
	var c := d.plate.cam; var q := places()
	for k in q:
		if c.is_position_behind(q[k]): continue
		var p := c.unproject_position(q[k]); var on: bool = k in [held, hover]; var col: Color = Suite.LIGHT
		dots.draw_arc(p, 15.0 if on else 12.0, 0, TAU, 40, Color.BLACK, 5.0, true); dots.draw_arc(p, 15.0 if on else 12.0, 0, TAU, 40, col, 2.0, true)
		var n: String = {l = "L", r = "R", body = ""}[k]; if n: dots.draw_string_outline(g.hud.roman, p + Vector2(-5, 5), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color.BLACK); dots.draw_string(g.hud.roman, p + Vector2(-5, 5), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, col)
func dot_at(p: Vector2) -> String:
	if not still or not d.devil.visible: return ""
	var c := d.plate.cam; var q := places(); var best := ""; var near := 22.0
	for k in q: if not c.is_position_behind(q[k]): var a := c.unproject_position(q[k]).distance_to(p); if a < near: near = a; best = k
	return best
## Draws a hand, or him, to where the mouse is: a hand as far from the eye as it was, he upon the floor.
func draw_to(k: String, p: Vector2) -> void:
	var c := d.plate.cam; var was_: Vector3 = places()[k]; remember()
	if k == "body":
		var a := c.project_ray_origin(p); var n := c.project_ray_normal(p); if absf(n.y) < 0.03: n = Vector3(n.x, signf(was_.y - a.y) * 0.03, n.z)
		var u := (was_.y - a.y) / n.y; var to := was_ if u < 0.2 else a + n * u; to = was_ + (to - was_).limit_length(0.12); put("x", clampf(to.x * 100.0, -40, 130)); put("z", clampf(to.z * 100.0, -110, 75))
	else: set_hand(k, c.project_position(p, -(c.global_transform.affine_inverse() * was_).z))
func set_hand(k: String, to: Vector3) -> void:
	put("left" if k == "l" else "right", 1.0); for i in 3: put(k + "xyz"[i], to[i] * 100.0)
func _input(e: InputEvent) -> void:
	if not ready_: return
	var out_: bool = e is InputEventMouse and not (panel.visible and panel.get_global_rect().has_point(e.position))
	if e is InputEventKey and e.pressed and not e.echo and not code.has_focus():
		match e.keycode:
			KEY_F2, KEY_ESCAPE: get_viewport().set_input_as_handled(); close()
			KEY_H: hidden_ = not hidden_; panel.visible = not hidden_
			KEY_SPACE: play()
			KEY_LEFT: choose(pick - 1)
			KEY_RIGHT: choose(pick + 1)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		var had := held; held = dot_at(e.position) if e.pressed and out_ else ""; drag = e.pressed and out_ and held == ""
		if held: page = {l = "Left hand", r = "Right hand", body = "Body"}[held]
		if held or had: build.call_deferred()   # never for a click on the panel: its buttons would be gone before they are let go
	elif e is InputEventMouseButton and e.pressed and out_ and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var k := held if held else dot_at(e.position); var up := 1.0 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0
		if k in ["l", "r"]: remember(); var c := d.plate.cam; var p := hand(k); set_hand(k, p + (p - c.global_position).normalized() * 0.03 * up); d.refuge.emerge(d.refuge.t)
		elif walk: far = clampf(far * (0.92 if up > 0.0 else 1.08), 1.0, 6.0)
	elif e is InputEventMouseMotion:
		hover = dot_at(e.position) if out_ and not drag else ""
		if held: draw_to(held, e.position)
		elif drag and walk: way = Vector2(way.x - e.relative.x * 0.4, clampf(way.y + e.relative.y * 0.3, -20, 80))
		elif drag: d.refuge.look(e.relative)

# ---------- the panel ----------

func play() -> void:
	still = not still
	if not still and d.refuge.t >= last() - 0.01: seek(FROM)
	build()
func build() -> void:
	if not panel or not d.refuge: return
	for c in panel.get_children(): panel.remove_child(c); c.queue_free()
	var m := MarginContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); panel.add_child(m)
	for q in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + q, 12)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); m.add_child(v)
	s.tabs(v, "Moves", close, func(): stand(not at_left)); v.add_child(s.words("He comes out from behind the press", Suite.LIGHT, 17))
	var p := s.row(v, 3); p.add_child(s.stretch(s.button("Play" if still else "Hold still", play, not still))); p.add_child(s.stretch(s.button("From the start", func(): seek(FROM); still = false; build()))); p.add_child(s.stretch(s.button("Slowly", func(): slow = not slow; build(), slow))); p.add_child(s.stretch(s.button("Sound", func(): loud = not loud; AudioServer.set_bus_mute(0, not loud); build(), loud)))
	var w := s.row(v, 3); w.add_child(s.stretch(s.button("As you dream it", func(): walk = false; build(), not walk))); w.add_child(s.stretch(s.button("Walk round him", func(): walk = true; build(), walk))); w.add_child(s.stretch(s.button("Clear view", func(): clear_ = not clear_; build(), clear_)))
	var h := s.row(v, 6); line = Control.new(); line.custom_minimum_size.y = 34; line.draw.connect(draw_line_); line.gui_input.connect(on_line); h.add_child(s.stretch(line)); tells = s.words("", Suite.LIGHT, 14); tells.custom_minimum_size.x = 42; h.add_child(tells)
	var k := s.row(v, 3); var at_one: bool = absf(Moves.keys[pick][0] - when()) < 0.06
	k.add_child(s.button("Before", func(): choose(pick - 1))); var l := s.words("Moment %d of %d" % [pick + 1, Moves.keys.size()] if at_one or not still else "Between two moments", Suite.LIGHT, 15); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; k.add_child(s.stretch(l)); k.add_child(s.button("Next", func(): choose(pick + 1)))
	var a := s.row(v, 3); var nb := s.button("New moment here", func(): remember(true); here_(); build()); nb.disabled = at_one; nb.tooltip_text = "There is one here already" if at_one else ""; a.add_child(s.stretch(nb))
	var x := s.button("Take it out", func(): remember(true); Moves.keys.remove_at(pick); choose(mini(pick, Moves.keys.size() - 1))); x.disabled = not at_one or pick == 0 or pick >= Moves.keys.size() - 2; x.tooltip_text = "The first and the last two must stay" if at_one and x.disabled else "Go to a moment first" if x.disabled else ""; a.add_child(s.stretch(x))
	for q in [["Sooner", -0.1], ["Later", 0.1]]: var b_ := s.button(q[0], shift.bind(q[1])); b_.disabled = not at_one or pick == 0 or pick >= Moves.keys.size() - 2; b_.tooltip_text = x.tooltip_text; a.add_child(b_)
	var tabs_ := s.row(v, 1); for n in SHEETS: tabs_.add_child(s.stretch(s.button(n, func(): page = n; build(), page == n)))
	body = VBoxContainer.new(); body.size_flags_vertical = Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 3); v.add_child(body)
	for q in ROWS[page]: dial_(q)
	if page in ["Left hand", "Right hand"]:
		var n: String = "l" if page == "Left hand" else "r"; var e := s.row(body, 3)
		e.add_child(s.stretch(s.button("Rest it on the knob", func(): remember(true); rest_on(n); build()))); e.add_child(s.stretch(s.button("Let it go", func(): remember(true); put("left" if n == "l" else "right", 0.0); build())))
	told = s.words("Hold still, then draw the rings in the picture: L and R are his hands, the bare ring is he himself. The wheel over a hand moves it away or nearer. Space plays, the arrows change the moment, H hides the panel.", Suite.SOFT, 14); told.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(told)
	var z := s.row(v); var ub := s.button("Undo", back); ub.disabled = undo.is_empty(); ub.name = "undo"; z.add_child(ub); z.add_child(s.stretch(s.button("This moment as it began", moment_back))); z.add_child(s.button("All", begin_again))
	var give := s.row(v); give.add_child(s.button("Copy the settings", copy))
	code = LineEdit.new(); code.placeholder_text = "or paste settings here"; code.add_theme_font_override("font", g.hud.roman); code.add_theme_font_size_override("font_size", 14); code.add_theme_stylebox_override("normal", s.flat(Suite.FAINT, 8)); code.add_theme_color_override("font_color", Suite.LIGHT); give.add_child(s.stretch(code))
	code.text_changed.connect(func(t: String): if t.length() > 40: paste(t))
func rest_on(n: String) -> void:
	for q in Refuge.ON_KNOB: put(n + q, Refuge.ON_KNOB[q])
	put("left" if n == "l" else "right", 1.0)
func shift(by: float) -> void:
	remember(true); var k: Array = Moves.keys; k[pick][0] = clampf(k[pick][0] + by, k[pick - 1][0] + 0.15, k[pick + 1][0] - 0.15); choose(pick)
func moment_back() -> void:
	var o := Moves.made(); var best: Array = o[0]; for q in o: if absf(q[0] - Moves.keys[pick][0]) < absf(best[0] - Moves.keys[pick][0]): best = q
	remember(true); var t: float = Moves.keys[pick][0]; Moves.keys[pick] = best.duplicate(); if absf(best[0] - t) > 0.35: Moves.keys[pick][0] = t
	Moves.keys.sort_custom(func(a, b): return a[0] < b[0]); choose(pick)

func dial_(q: Array) -> void:
	var h := s.row(body, 6); h.custom_minimum_size.y = 23; var l := s.words(q[1], Suite.LIGHT, 14); l.custom_minimum_size.x = 142; h.add_child(l)
	var e := HSlider.new(); e.min_value = q[2]; e.max_value = q[3]; e.step = (q[3] - q[2]) / 200.0; e.focus_mode = Control.FOCUS_NONE; e.scrollable = false; e.set_value_no_signal(Refuge.told(q[0], when())); e.size_flags_vertical = Control.SIZE_SHRINK_CENTER; e.set_meta("key", q[0]); h.add_child(s.stretch(e))
	var n := s.words("", Suite.LIGHT, 14); n.custom_minimum_size.x = 34; n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; h.add_child(n)
	var tell := func(x: float): n.text = str(roundi(inverse_lerp(q[2], q[3], x) * 100.0))
	tell.call(e.value); e.value_changed.connect(func(x: float): remember(); put(q[0], x); tell.call(x)); e.drag_ended.connect(func(_c: bool): build.call_deferred())
func at_x(t: float) -> float: return 6.0 + (line.size.x - 12.0) * (t - FROM) / (last() - FROM)
func draw_line_() -> void:
	if not line or not d.refuge: return
	var y := 20.0; line.draw_line(Vector2(6, y), Vector2(line.size.x - 6, y), Suite.SOFT, 2.0)
	for i in Moves.keys.size():
		var t := t_of(Moves.keys[i][0]); if t > last() + 0.01: continue
		line.draw_circle(Vector2(at_x(t), y), 6.5 if i == pick else 4.0, Suite.LIGHT, true, -1, true)
	line.draw_line(Vector2(at_x(d.refuge.t), 4), Vector2(at_x(d.refuge.t), 33), Suite.LIGHT, 1.5)
func on_line(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		scrub = e.pressed
		if e.pressed:
			for i in Moves.keys.size(): if absf(at_x(t_of(Moves.keys[i][0])) - e.position.x) < 6.0: scrub = false; choose(i); return
		else: build.call_deferred()
	if scrub and e is InputEventMouse: still = true; seek(FROM + (e.position.x - 6.0) / (line.size.x - 12.0) * (last() - FROM))

func remember(always := false) -> void:
	var now := Time.get_ticks_msec()
	if always or now - touched > 700: undo.append(Moves.keys.duplicate(true)); if undo.size() > 60: undo.pop_front()
	touched = now; put_by = now + 800; var b := panel.find_child("undo", true, false); if b: b.disabled = false
func back() -> void:
	if undo.is_empty(): return
	Moves.keys = undo.pop_back(); touched = 0; put_by = Time.get_ticks_msec() + 800; pick = mini(pick, Moves.keys.size() - 1); build()
func begin_again() -> void: remember(true); Moves.keys = Moves.made(); choose(mini(pick, Moves.keys.size() - 1))
func paste(t: String) -> void:
	var got := Moves.read(JSON.parse_string(t))
	if got: remember(true); Moves.keys = got; choose(mini(pick, got.size() - 1)); told.text = "These settings are now in use."
	else: told.text = "That is not a set of settings for his movement."
func copy() -> void:
	var t := Moves.pack(); code.text = t; code.select_all(); var ok := true
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighLooks"); ok = bool(w.copy(t)) if w else false
	else: DisplayServer.clipboard_set(t)
	told.text = "Copied. Paste it into the chat, and he can be made to move so for good." if ok else "This page may not copy by itself: click the settings beside the button and press Ctrl+C."
func put_away() -> void: put_by = 0; Moves.keep()
