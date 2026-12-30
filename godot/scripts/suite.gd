class_name Suite
extends CanvasLayer
## The design suite: a panel of sliders and colours beside the room, which changes as they are moved. F2, or the button at the counter.
## Its own colours never change, so that no choice can make it unreadable.

const DARK := Color("1c1c1e"); const FAINT := Color("37373b"); const LIGHT := Color("f1efea"); const SOFT := Color("a9a7a2")
const WIDE := 372.0
const PAGES := ["Colours", "Light", "Lines", "Texture", "Film"]
const FILE := "user://type-high-looks.json"
var g
var film: CanvasLayer
var panel: Panel
var opener: Button
var body: VBoxContainer
var page := "Colours"
var at_night := false
var undo := []
var touched := 0
var told: Label
var code: LineEdit
var kept := {}          # {"1": settings, ...}
var from := {day = "yours", night = "yours"}
var put_by := 0         # when to put the settings away, after the last touch

func _ready() -> void:
	layer = 60
	film = CanvasLayer.new(); film.layer = 0; add_child(film)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; film.add_child(r)
	Looks.film = ShaderMaterial.new(); Looks.film.shader = preload("res://shaders/film.gdshader"); r.material = Looks.film; Looks.last = {}
	recall()
	opener = button("Change the look (F2)", open_up); add_child(opener); opener.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE); opener.position += Vector2(-16, 62)
	panel = Panel.new(); panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE); panel.offset_left = -WIDE; panel.visible = false
	panel.add_theme_stylebox_override("panel", flat(DARK)); add_child(panel); build()

func flat(c: Color, pad := 0) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_content_margin_all(pad * 0.5); s.content_margin_left = pad; s.content_margin_right = pad; return s
func words(t: String, c := LIGHT, size := 15) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", g.hud.roman); l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", c); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l
func button(t: String, f: Callable, on := false) -> Button:
	var b := Button.new(); b.text = t; b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_override("font", g.hud.roman); b.add_theme_font_size_override("font_size", 15)
	for s in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(s, flat(LIGHT if on or s == "pressed" else SOFT if s == "hover" else FAINT, 8))
	for s in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(s, DARK if on or s != "font_color" else LIGHT)
	b.add_theme_color_override("font_disabled_color", Color(SOFT, 0.55))
	if f.is_valid(): b.pressed.connect(f)
	return b
func row(on: Node, gap := 5) -> HBoxContainer: var h := HBoxContainer.new(); h.add_theme_constant_override("separation", gap); on.add_child(h); return h
func stretch(c: Control) -> Control: c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; return c

func mine() -> Dictionary: return Looks.night if at_night else Looks.day

func open_up() -> void:
	if g.dream: return
	panel.visible = true
	if g.stage == "order": g.front.visible = false      # so that the room can be seen
	build()
func shut() -> void:
	if not panel.visible: return
	panel.visible = false
	if g.stage == "order":
		if g.dusk > 0.0: g.dusk = 0.0
		g.front.visible = true; if g.view != "order": g.set_view("order")
	put_away()

func _process(_dt: float) -> void:
	opener.visible = g.stage == "order" and not panel.visible and g.dream == null and not g.lesson
	if put_by and Time.get_ticks_msec() > put_by: put_away()

func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F2:
		if panel.visible: shut()
		else: open_up()
		get_viewport().set_input_as_handled()

## The whole panel is made anew whenever its page, its look or its values are changed from outside; never while a slider is held.
func build() -> void:
	for c in panel.get_children(): panel.remove_child(c); c.queue_free()
	var m := MarginContainer.new(); m.set_anchors_preset(Control.PRESET_FULL_RECT); panel.add_child(m)
	for s in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + s, 12)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); m.add_child(v)
	var top := row(v); top.add_child(stretch(words("The look of the shop", LIGHT, 20))); top.add_child(button("Close", shut))
	var room: bool = g.stage == "order"
	var which := row(v)
	for n in [false, true]:
		var b: Button = stretch(button("The night’s look" if n else "The day’s look", time.bind(n), at_night == n)); which.add_child(b)
	var begin := row(v); begin.add_child(stretch(words("Start from", SOFT)))
	for n in ["yours", "red", "blue"]: begin.add_child(button(n if n == "yours" else "the " + n, start.bind(n)))
	begin.add_child(button("the other", swap))
	var see := row(v, 4); see.add_child(stretch(words("See", SOFT)))
	for q in [["room", "order"], ["press", "pull"], ["stone", "lock"], ["letters", "set"], ["line", "hanging"]]:
		var b := button(q[0], func(): g.front.visible = false; g.set_view(q[1]); build(), room and g.view == q[1]); b.disabled = not room; see.add_child(b)
	var cb := button("cards", func(): g.front.visible = not g.front.visible; build(), room and g.front.visible); cb.disabled = not room; see.add_child(cb)
	var tabs := row(v, 3)
	for n in PAGES: tabs.add_child(stretch(button(n, func(): page = n; build(), page == n)))
	body = VBoxContainer.new(); body.size_flags_vertical = Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 3); v.add_child(body)
	if page == "Colours": colours()
	else: for q in Looks.DIALS: if q[0] == page: dial(q)
	told = words("" if room else "To see other places in the shop, go back to the counter.", SOFT, 14); told.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(told)
	var hist := row(v); var ub := button("Undo", back); ub.disabled = undo.is_empty(); ub.name = "undo"; hist.add_child(ub)
	var before := button("Hold to see it as it began", Callable()); hist.add_child(stretch(before)); before.button_down.connect(compare.bind(true)); before.button_up.connect(compare.bind(false))
	var keep := row(v, 4); keep.add_child(stretch(words("Keep it as", SOFT)))
	for i in 4: keep.add_child(button(str(i + 1), keep_as.bind(str(i + 1)), kept.has(str(i + 1))))
	var fetch := row(v, 4); fetch.add_child(stretch(words("Bring back", SOFT)))
	for i in 4: var b := button(str(i + 1), bring.bind(str(i + 1))); b.disabled = not kept.has(str(i + 1)); fetch.add_child(b)
	var give := row(v); give.add_child(button("Copy the settings", copy))
	code = LineEdit.new(); code.placeholder_text = "or paste settings here"; code.add_theme_font_override("font", g.hud.roman); code.add_theme_font_size_override("font_size", 14); code.add_theme_stylebox_override("normal", flat(FAINT, 8)); code.add_theme_color_override("font_color", LIGHT); give.add_child(stretch(code))
	code.text_changed.connect(func(t: String): if t.length() > 40: paste(t))

func colours() -> void:
	var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 8); gr.add_theme_constant_override("v_separation", 4); body.add_child(gr)
	for c in Looks.COLOURS:
		var h := row(gr, 6); stretch(h)
		var p := ColorPickerButton.new(); p.custom_minimum_size = Vector2(34, 22); p.focus_mode = Control.FOCUS_NONE; p.edit_alpha = false; p.color = mine()[c[0]]; h.add_child(p); p.set_meta("key", c[0])
		for s in ["normal", "hover", "pressed"]: p.add_theme_stylebox_override(s, flat(SOFT, 2))
		var pk := p.get_picker(); pk.presets_visible = false; pk.color_modes_visible = false; pk.sampler_visible = false; pk.can_add_swatches = false; pk.edit_intensity = false; p.get_popup().add_theme_stylebox_override("panel", flat(DARK, 10))
		p.color_changed.connect(func(k: Color): change(c[0], k))
		h.add_child(words(c[1], LIGHT, 14))

func dial(q: Array) -> void:
	var h := row(body, 6); h.custom_minimum_size.y = 23
	var l := words(q[2], LIGHT, 14); l.custom_minimum_size.x = 142; h.add_child(l)
	var s := HSlider.new(); s.min_value = q[3]; s.max_value = q[4]; s.step = (q[4] - q[3]) / 200.0; s.focus_mode = Control.FOCUS_NONE; s.scrollable = false; s.set_value_no_signal(mine()[q[1]]); s.size_flags_vertical = Control.SIZE_SHRINK_CENTER; s.set_meta("key", q[1]); h.add_child(stretch(s))
	var n := button("", func(): change(q[1], begun()[q[1]]); build())
	for st in ["normal", "hover", "pressed"]: n.add_theme_stylebox_override(st, flat(SOFT if st == "hover" else FAINT, 2))
	n.custom_minimum_size.x = 52; n.tooltip_text = "Click to put it back as it began"; h.add_child(n)
	var tell := func(x: float): n.text = str(roundi(inverse_lerp(q[3], q[4], x) * 100.0))
	tell.call(s.value); s.value_changed.connect(func(x: float): change(q[1], x); tell.call(x))

func begun() -> Dictionary: return Looks.start(from.night if at_night else from.day, at_night)
## A pull of a slider is one step to undo, not a hundred.
func remember(always := false) -> void:
	var now := Time.get_ticks_msec()
	if always or now - touched > 700: undo.append([Looks.pack(), from.duplicate()]); if undo.size() > 60: undo.pop_front()
	touched = now; put_by = now + 800
	var b := panel.find_child("undo", true, false); if b: b.disabled = false
func change(k: String, v) -> void: remember(); mine()[k] = v
func start(n: String) -> void: remember(true); set_mine(Looks.start(n, at_night)); from["night" if at_night else "day"] = n; build()
func swap() -> void: remember(true); var o: Dictionary = (Looks.day if at_night else Looks.night).duplicate(); from["night" if at_night else "day"] = from["day" if at_night else "night"]; set_mine(o); build()
func set_mine(d: Dictionary) -> void:
	if at_night: Looks.night = d
	else: Looks.day = d
func back() -> void:
	if undo.is_empty(): return
	var u: Array = undo.pop_back(); Looks.unpack(u[0]); from = u[1]; touched = 0; put_by = Time.get_ticks_msec() + 800; build()
var aside := {}
func compare(on: bool) -> void:
	if on: aside = mine(); set_mine(begun())
	elif aside: set_mine(aside); aside = {}
func time(n: bool) -> void:
	at_night = n; build()
	if g.stage == "order" and not g.busy: g.create_tween().tween_property(g, "dusk", 1.0 if n else 0.0, 0.8).set_trans(Tween.TRANS_SINE)
	else: say("You will see the night’s look when the day is done, or from the counter." if n else "")
func say(t: String) -> void: told.text = t

func keep_as(n: String) -> void: kept[n] = JSON.parse_string(Looks.pack()); put_away(); build(); say("Kept as %s, the day and the night together." % n)
func bring(n: String) -> void: remember(true); Looks.unpack(JSON.stringify(kept[n])); build(); say("%s is back." % n)
func copy() -> void:
	var s := Looks.pack(); code.text = s; code.select_all(); var ok := true
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighLooks")
		ok = bool(w.copy(s)) if w else false
	else: DisplayServer.clipboard_set(s)
	say("Copied. Paste it into the chat, and it can be made the game’s own." if ok else "This page may not copy by itself: click the settings beside the button and press Ctrl+C.")
func paste(t: String) -> void:
	remember(true)
	if Looks.unpack(t): build(); say("These settings are now in use.")
	else: undo.pop_back(); say("That is not a whole set of settings.")

func put_away() -> void:
	put_by = 0; var s := JSON.stringify({now = JSON.parse_string(Looks.pack()), kept = kept, from = from})
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighLooks")
		if w: w.put(s)
		return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f: f.store_string(s)
func recall() -> void:
	var s := ""
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighLooks")
		if w: s = str(w.take())
	elif FileAccess.file_exists(FILE): s = FileAccess.get_file_as_string(FILE)
	if s == "": return
	var d = JSON.parse_string(s)
	if not d is Dictionary: return
	if d.get("kept") is Dictionary: kept = d.kept
	if d.get("from") is Dictionary: from = {day = str(d.from.get("day", "red")), night = str(d.from.get("night", "blue"))}
	if d.get("now") is Dictionary: Looks.unpack(JSON.stringify(d.now))
