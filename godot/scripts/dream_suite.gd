class_name DreamSuite
extends CanvasLayer
## Where the looks of the dreams are made: a real dream runs beside the panel, one scene of it over and over, and changes as the sliders
## are moved. Every scene of every dream has its own set, see dream_look.gd. "Copy the settings" gives the text that is kept in data/dream.json.

const PAGES := ["Film", "Eye", "Light", "Colours"]
const SAID := {street = "He runs after you. ", face = "The eye rushes in upon him. ", last = "The street shrinks and the door draws off. ", shop = "You run in; he beats upon the door. ", press = "Trip and Dark: how it ends. "}
var g; var s: Suite
var d: Dream; var panel: Panel; var body: VBoxContainer; var told: Label; var code: LineEdit; var wait_: Label
var which := "devil"; var scene := "street"; var page := "Film"; var at_left := false
var still := false; var behind := false; var loud := false; var hidden_ := false; var ready_ := false
var run_yaw := 0.0; var look := Vector2.ZERO; var drag := false
var undo := []; var touched := 0; var put_by := 0; var aside := {}; var was := {}; var later: Texture2D

func _ready() -> void:
	layer = 61; s = g.suite; s.shut(); DreamLook.start()
	was = {dusk = g.dusk, candle = g.candle, mute = AudioServer.is_bus_mute(0), order = g.order, text = g.text, art = g.art_tex, stage = g.stage, motes = g.plate.motes.visible}
	wait_ = s.words("The dream is being made ready …", Suite.LIGHT, 20); wait_.set_anchors_preset(Control.PRESET_FULL_RECT); wait_.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; wait_.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var bg := ColorRect.new(); bg.color = Suite.DARK; bg.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(bg); bg.add_child(wait_)
	g.busy = true; g.clear_front()
	var o: Dictionary = g.book.orders.filter(func(q): return q.id == "wf-devils")[0]; var arts := []
	for w in [Threshold.LATER, Threshold.WORDS]: arts.append((await g.page.set_out(o, {headline = w, gist = "", verse = []}, "under", "") as ImageTexture).duplicate())
	if not is_inside_tree(): return
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.6, ang = 0.9, wob = 0.1, lo = -0.25, side = 0.0, turn = 0.6})
	for k in ["ink_map", "press_map"]: m.set_shader_parameter(k, g.even_map())
	m.set_shader_parameter("art", arts[1]); m.set_shader_parameter("wet", 0.0); m.set_shader_parameter("is_printed", 1.0); m.set_shader_parameter("shift", Vector2.ZERO)
	AudioServer.set_bus_mute(0, true); g.set_process_input(false); g.set_process_unhandled_input(false)
	g.dusk = 1.0; g.candle = 0.0; g.place_camera(0.0, true); g.lie_down("inflammatory", m, 0.0, 5); d = g.dream; d.write_on_walls(arts[1], arts[0]); d.driver = drive_on; d.free_mouse = true; d.ui.visible = false
	d.over.disconnect(g.wake_from); bg.queue_free()
	panel = Panel.new(); panel.add_theme_stylebox_override("panel", s.flat(Suite.DARK)); add_child(panel); ready_ = true; stand(false); go(scene)

func stand(on_left: bool) -> void:
	at_left = on_left; panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE if at_left else Control.PRESET_RIGHT_WIDE)
	if at_left: panel.offset_right = Suite.WIDE
	else: panel.offset_left = -Suite.WIDE

func close() -> void:
	if not ready_: return
	ready_ = false; put_away(); d.plate.held_still = false; AudioServer.set_bus_mute(0, was.mute); g.leave_dream(); g.studio = null
	g.order = was.order; g.text = was.text; g.art_tex = was.art; g.stage = was.stage; g.dusk = was.dusk; g.candle = was.candle; g.plate.motes.visible = was.motes; g.busy = false
	g.set_process_input(true); g.set_process_unhandled_input(true); g.open("orders"); g.set_view("order"); g.trip = 1.0; g.place_camera(0.0, true); queue_free()

# ---------- the dream ----------

## To the beginning of a scene.
func go(to: String) -> void:
	scene = to; look = Vector2.ZERO; DreamLook.trip(0.0, 0.0, 0.0, 0.0)
	if scene != "press" and page in DreamLook.ENDING: page = "Film"
	d.dark.color = Hud.INK; d.plate.held_still = false
	if to in DreamLook.INDOORS: indoors()
	else:
		if d.refuge: d.back_to_street(); g.outdoors()
		d.devil_aside = 0.0; d.eye_in = 0.0; d.tip = 0.0; d.gape = 0.0; d.x = 0.0; d.devil_x = 0.0; d.pitch = 0.0; d.devil.visible = true; d.cast_new = true; d.speed = Vector2.ZERO
		if to == "face": d.state = "film"; d.film = Dream.RUSH + 0.05; d.eye_in = 0.03; d.s = 2.0; d.devil_s = 2.0 - Dream.AHEAD; d.devil_v = 0.0; d.stride = 0.0; d.rouse = 0.0
		else:
			d.state = "run"; d.rouse = 1.0; d.s = 20.0 if to == "street" else 128.0; d.devil_s = d.s - 6.0; d.devil_v = Dream.RUN; d.speed = Vector2(0, Dream.RUN)
		run_yaw = d.onward(d.s); d.yaw = run_yaw + (PI if behind else 0.0); d.seat_eye(0.0); d.seat_devil(0.0); d.turn_moon(0.0)
	DreamLook.step(which, scene, -1.0); build()
func indoors() -> void:
	if d.refuge: d.refuge.leave(); d.refuge = null
	else: d.leave_street()
	d.dark.modulate.a = 0.0; var r := Refuge.new(); d.refuge = r; d.add_child(r); g.indoors(r); r.begin(d); d.state = "shop"
	if scene == "press": r.t = Refuge.trip_at() - 1.0 if page in DreamLook.ENDING else Refuge.STIR - 0.35; r.barring = true; r.bar_ = 1.0; d.devil.visible = false; r.place(0.0)
## Called by the game for every picture, in place of the dream's own clock.
func drive(dt: float) -> void:
	if not ready_: return
	if put_by and Time.get_ticks_msec() > put_by: put_away()
	if ended(): go(scene)
	d.plate.held_still = still; d.tick(0.0 if still else dt, Vector2.ZERO, Vector2(1280, 720), false, 0.0 if still else g.kick)
func ended() -> bool:
	match scene:
		"street": return d.s > 84.0
		"face": return d.film > Dream.BACK_ - 0.1
		"last": return d.s > Dream.LONG - 6.0
		"shop": return d.refuge.t > Refuge.STIR - 0.5
	return d.refuge.t > Refuge.ends() - 0.05
## The one who runs: round what stands in the way, and he may look about him meanwhile.
func drive_on(dt: float) -> void:
	var aim_ := 0.0
	for t in d.things: if t.s > d.s - 0.5 and t.s < d.s + 9.0: aim_ = t.x - signf(t.x) * (t.half + 0.9); break
	var to := d.spot(d.s + 4.0, aim_) - d.spot(d.s, d.x); run_yaw = lerp_angle(run_yaw, atan2(-to.x, -to.z), 1.0 - exp(-dt * 7.0))
	d.yaw = run_yaw; if dt > 0.0: d.go_on(dt, Vector2(0, 1))
	d.yaw = run_yaw + look.x + (PI if behind else 0.0); d.pitch = look.y

func _input(e: InputEvent) -> void:
	if not ready_: return
	if e is InputEventKey and e.pressed and not e.echo and not code.has_focus():
		if e.keycode in [KEY_F2, KEY_ESCAPE]: get_viewport().set_input_as_handled(); close()
		elif e.keycode == KEY_H: hidden_ = not hidden_; panel.visible = not hidden_
		elif e.keycode == KEY_SPACE: still = not still; build()
	elif e is InputEventMouseButton: drag = e.pressed and not (panel.visible and panel.get_global_rect().has_point(e.position))
	elif e is InputEventMouseMotion and drag:
		if scene in DreamLook.INDOORS: d.refuge.look(e.relative)
		else: look = Vector2(wrapf(look.x - e.relative.x * 0.004, -PI, PI), clampf(look.y - e.relative.y * 0.003, -0.9, 0.9))

# ---------- the panel ----------

func mine() -> Dictionary: return DreamLook.sets[which][scene]
func build() -> void:
	for c in panel.get_children(): panel.remove_child(c); c.queue_free()
	var m := MarginContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); panel.add_child(m)
	for q in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + q, 12)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); m.add_child(v)
	s.tabs(v, "Dreams", close, func(): stand(not at_left))
	for q in DreamLook.DREAMS:
		v.add_child(s.button(q[1], func(): which = q[0]; go(q[2][0][0]), which == q[0]))
		if which != q[0]: continue
		var r := s.row(v, 3); var n := 0
		for z in q[2]:
			if n == 3: r = s.row(v, 3)
			n += 1; r.add_child(s.stretch(s.button(z[1], go.bind(z[0]), scene == z[0])))
	var p := s.row(v, 3); p.add_child(s.stretch(s.button("Hold still", func(): still = not still; build(), still))); p.add_child(s.stretch(s.button("From the start", go.bind(scene)))); p.add_child(s.stretch(s.button("Sound", func(): loud = not loud; AudioServer.set_bus_mute(0, not loud); build(), loud)))
	var lb := s.button("Look behind", func(): behind = not behind; build(), behind); lb.disabled = not scene in ["street", "last"]; lb.tooltip_text = "Only while you run" if lb.disabled else ""; p.add_child(s.stretch(lb))
	var t := s.row(v, 1); for n in pages():
		var b_ := s.button(n, turn_page.bind(n), page == n); t.add_child(s.stretch(b_))
		for st in ["normal", "hover", "pressed"]: var x: StyleBoxFlat = b_.get_theme_stylebox(st); x.content_margin_left = 4; x.content_margin_right = 4
	body = VBoxContainer.new(); body.size_flags_vertical = Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 3); v.add_child(body)
	if page == "Colours":
		for c in DreamLook.COLOURS: if here(c[3]): colour(c)
	for q in DreamLook.DIALS: if q[0] == page and here(q[6]): dial(q)
	told = s.words(SAID.get(scene, "") + "Drag in the picture to look about. H hides this panel, the space bar holds the dream still.", Suite.SOFT, 14); told.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(told)
	var every := s.row(v); every.add_child(s.stretch(s.button("This page to every scene", to_all.bind(true)))); every.add_child(s.stretch(s.button("All pages to every scene", to_all.bind(false))))
	var h := s.row(v); var ub := s.button("Undo", back); ub.disabled = undo.is_empty(); ub.name = "undo"; h.add_child(ub); h.add_child(s.stretch(s.button("As it began", begin_again)))
	var b := s.button("Hold to compare", Callable()); h.add_child(s.stretch(b)); b.button_down.connect(compare.bind(true)); b.button_up.connect(compare.bind(false))
	var w := s.row(v, 3); w.add_child(s.stretch(s.words("Dream it all", Suite.SOFT)))
	for i in 3: w.add_child(s.button(["plain", "sensational", "inflammatory"][i], func(): close(); g.straight_to_bed(i)))
	var give := s.row(v); give.add_child(s.button("Copy the settings", copy))
	code = LineEdit.new(); code.placeholder_text = "or paste settings here"; code.add_theme_font_override("font", g.hud.roman); code.add_theme_font_size_override("font_size", 14); code.add_theme_stylebox_override("normal", s.flat(Suite.FAINT, 8)); code.add_theme_color_override("font_color", Suite.LIGHT); give.add_child(s.stretch(code))
	code.text_changed.connect(func(x: String): if x.length() > 40: paste(x))
func pages() -> Array: return PAGES + (DreamLook.ENDING if scene == "press" else [])
## The pages of the ending play only the ending, over and over.
func turn_page(n: String) -> void:
	var was_end := page in DreamLook.ENDING; page = n
	if (n in DreamLook.ENDING) != was_end: go(scene)
	else: build()
func here(where: String) -> bool: return where == "end" or where == "" or (where == "in") == (scene in DreamLook.INDOORS)

func dial(q: Array) -> void:
	var h := s.row(body, 6); h.custom_minimum_size.y = 26; var l := s.words(q[2], Suite.LIGHT, 14); l.custom_minimum_size.x = 150; h.add_child(l)
	var e := HSlider.new(); e.min_value = q[3]; e.max_value = q[4]; e.step = (q[4] - q[3]) / 200.0; e.focus_mode = Control.FOCUS_NONE; e.scrollable = false; e.set_value_no_signal(mine()[q[1]]); e.size_flags_vertical = Control.SIZE_SHRINK_CENTER; e.set_meta("key", q[1]); h.add_child(s.stretch(e))
	var n := s.button("", func(): change(q[1], DreamLook.made()[which][scene][q[1]]); build())
	for st in ["normal", "hover", "pressed"]: n.add_theme_stylebox_override(st, s.flat(Suite.SOFT if st == "hover" else Suite.FAINT, 2))
	n.custom_minimum_size.x = 48; n.tooltip_text = "Click to put it back as it began"; h.add_child(n)
	var tell := func(x: float): n.text = str(roundi(inverse_lerp(q[3], q[4], x) * 100.0))
	tell.call(e.value); e.value_changed.connect(func(x: float): change(q[1], x); tell.call(x))
func colour(c: Array) -> void:
	var h := s.row(body, 6); var p := ColorPickerButton.new(); p.custom_minimum_size = Vector2(44, 24); p.focus_mode = Control.FOCUS_NONE; p.edit_alpha = false; p.color = mine()[c[0]]; p.set_meta("key", c[0]); h.add_child(p); h.add_child(s.words(c[1], Suite.LIGHT, 14))
	for q in ["normal", "hover", "pressed"]: p.add_theme_stylebox_override(q, s.flat(Suite.SOFT, 2))
	var pk := p.get_picker(); pk.presets_visible = false; pk.color_modes_visible = false; pk.sampler_visible = false; pk.can_add_swatches = false; pk.edit_intensity = false; p.get_popup().add_theme_stylebox_override("panel", s.flat(Suite.DARK, 10))
	# a colour does nothing until it is let in, so the first touch lets it in
	p.color_changed.connect(func(k: Color): change(c[0], k); var by: String = "mist" if c[0] == "mist_" else "tint"; if mine()[by] < 0.02: change(by, 0.6); show_value(by, 0.6))
func show_value(k: String, x: float) -> void: for e in body.find_children("*", "HSlider", true, false): if e.get_meta("key") == k: e.set_value_no_signal(x); e.value_changed.emit(x)

func change(k: String, v) -> void: remember(); mine()[k] = v; DreamLook.now[k] = v
func at_once() -> void: DreamLook.now = mine().duplicate()
func remember(always := false) -> void:
	var now := Time.get_ticks_msec()
	if always or now - touched > 700: undo.append(DreamLook.sets.duplicate(true)); if undo.size() > 60: undo.pop_front()
	touched = now; put_by = now + 800; var b := panel.find_child("undo", true, false); if b: b.disabled = false
func back() -> void:
	if undo.is_empty(): return
	DreamLook.sets = undo.pop_back(); touched = 0; put_by = Time.get_ticks_msec() + 800; at_once(); build()
func begin_again() -> void: remember(true); DreamLook.sets[which][scene] = DreamLook.made()[which][scene]; at_once(); build()
func compare(on: bool) -> void:
	if on: aside = mine(); DreamLook.sets[which][scene] = DreamLook.made()[which][scene]
	elif aside: DreamLook.sets[which][scene] = aside; aside = {}
	at_once()
func to_all(only_page: bool) -> void:
	remember(true); var keys := []
	for q in DreamLook.DIALS: if not only_page or q[0] == page: keys.append(q[1])
	if not only_page or page == "Colours": for c in DreamLook.COLOURS: keys.append(c[0])
	for z in DreamLook.sets[which]: for k in keys: DreamLook.sets[which][z][k] = mine()[k]
	build(); told.text = "Every scene of this dream has them now."
func paste(t: String) -> void:
	remember(true)
	if DreamLook.read(JSON.parse_string(t), DreamLook.sets): at_once(); build(); told.text = "These settings are now in use."
	else: undo.pop_back(); told.text = "That is not a set of settings for the dreams."
func copy() -> void:
	var t := DreamLook.pack(); code.text = t; code.select_all(); var ok := true
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighLooks"); ok = bool(w.copy(t)) if w else false
	else: DisplayServer.clipboard_set(t)
	told.text = "Copied. Paste it into the chat, and the dreams can be made so for good." if ok else "This page may not copy by itself: click the settings beside the button and press Ctrl+C."
func put_away() -> void: put_by = 0; DreamLook.keep()
