class_name Suite
extends CanvasLayer
## The design suite: a panel of sliders and colours beside the room, which changes as they are moved. F2, or the button at the counter.
## Its own colours never change, so that no choice can make it unreadable.

const DARK := Color("1c1c1e"); const FAINT := Color("37373b"); const LIGHT := Color("f1efea"); const SOFT := Color("a9a7a2")
const WIDE := 372.0
const PAGES := ["Colours", "Light", "Lines", "Texture", "Tints", "Air", "Flames", "Film"]
const CARD_PAGES := ["Colours", "Paper", "Edges", "Shadow", "Print"]
const STYLES := [["oak", "oak"], ["yours", "yours"], ["plain", "plain"], ["worn", "worn"], ["red", "redletter"], ["candle", "candlelit"]]
const HANG := ["weymouth-whale", "comet", "goat-ride", "dog-fight", "ages-of-man", "love-ballad", "comet"]
const SHOWN := {paper_a = "sheets", paper_b = "sheets", paper_c = "sheets", paper_d = "sheets", metal = "forme", metal_dim = "forme", box = "forme", brick = "hearth", brick_dark = "hearth", mortar = "hearth", fire = "hearth", fire_deep = "hearth"}   # where a colour is best seen
const FILE := "user://type-high-looks.json"
var g
var film: CanvasLayer
var panel: Panel
var opener: Button
var cutter: Button     # to the block-cutter's bench, where there is one (on the web)
var body: VBoxContainer
var page := "Colours"
var at_night := false
var of_cards := false   # the half shown: the shop, or the cards
var left := false       # which side of the window the panel stands
var place := "room"
var sample := false     # a forme set out only to be looked at
var hung := []
var hanging := false
var was_border := ""
var was_designs := {}
var shield: Control     # while the panel is open at the counter nothing behind it can be pressed, so nothing is bought or printed
var over: CanvasLayer
var panes := []
var undo := []
var touched := 0
var told: Label
var code: LineEdit
var kept := {}          # {"1": settings, ...}
var from := {day = Looks.FIRST, night = Looks.FIRST, card_day = Looks.FIRST, card_night = Looks.FIRST}
var put_by := 0         # when to put the settings away, after the last touch

func _ready() -> void:
	layer = 60
	film = CanvasLayer.new(); film.layer = 0; add_child(film)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; film.add_child(r)
	Looks.film = ShaderMaterial.new(); Looks.film.shader = preload("res://shaders/film.gdshader"); r.material = Looks.film; Looks.last = {}; DreamLook.hang_trail(self)
	over = CanvasLayer.new(); over.layer = 2; add_child(over); Looks.over = ShaderMaterial.new(); Looks.over.shader = preload("res://shaders/over.gdshader")
	recall(); DreamLook.start()
	opener = button("Change the look (F2)", open_up); add_child(opener); opener.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE); opener.position += Vector2(-16, 62)
	cutter = button("Change the woodcuts", func(): g.to_bench()); add_child(cutter); cutter.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE); cutter.position += Vector2(-16, 96); cutter.visible = false
	shield = Control.new(); shield.set_anchors_preset(Control.PRESET_FULL_RECT); shield.visible = false; add_child(shield)
	panel = Panel.new(); stand(false); panel.visible = false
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

func stand(on_left: bool) -> void:
	left = on_left; panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE if left else Control.PRESET_RIGHT_WIDE)
	if left: panel.offset_right = WIDE
	else: panel.offset_left = -WIDE
	make_room()
## The cards stand clear of the panel while it is open.
func make_room() -> void:
	if not is_instance_valid(g.front): return
	var w: float = WIDE / g.hud.scale.x if panel.visible and home() else 0.0; g.front.offset_left = w if left else 0.0; g.front.offset_right = 0.0 if left else -w
func home() -> bool: return g.stage == "order" or sample

func open_up() -> void:
	if g.dream or is_instance_valid(g.studio): return
	panel.visible = true; build()
	if g.stage == "order": shield.visible = true; see("orders" if of_cards else "room"); hang()
func shut() -> void:
	if not panel.visible: return
	var here := home(); panel.visible = false; shield.visible = false; show_sheet(false); off_table()
	for n in hung: n.queue_free()
	hung = []
	if here:
		if g.dusk > 0.0: g.dusk = 0.0
		g.front.visible = true; g.open("orders")
		if g.view != "order": g.set_view("order")
	put_away()

## A few sheets hung on the line, for as long as the panel is open, so that their colours can be seen.
func hang() -> void:
	if hung.size() or hanging: return
	hanging = true
	for i in HANG.size():
		var a: Texture2D = await g.traces.art_of(g.led, {id = HANG[i], tier = "plain"})
		if not panel.visible: break
		hung.append(g.pin(Traces.material(a, "clean"), 226 - i * 36, -70))
	hanging = false
	if not panel.visible: for n in hung: n.queue_free()
	if not panel.visible: hung = []

## To see something: a part of the room, the forme set out, or one of the cards.
func see(what: String) -> void:
	if not home() or g.busy: return
	place = what; var on_table := what in ["forme", "setting"]
	if on_table and not sample:
		while hanging: await get_tree().process_frame
		if place != what or sample or not home() or not panel.visible: return
		sample = true; was_border = g.border; was_designs = g.led.designs.duplicate(true); var o: Dictionary = g.led.order("n-seaman"); g.take(o); g.text = o.texts[1]; g.border = "scrolls"; g.changed()
	elif not on_table: off_table()
	g.front.visible = of_cards and what != "sheet"; show_sheet(what == "sheet")
	match what:
		"orders": g.open("orders")
		"box": g.open("box")
		"day’s end": g.clear_front(); g.day_done()
		"story": var t: Array = Talk.INTRO[0]; var v: VBoxContainer = g.big_card(t[0], 620, "", t[1]); g.line(v, t[2], null, 21, 620); var r: HBoxContainer = g.along(v, 14); r.add_child(g.chip("One answer", false, func(): pass)); r.add_child(g.chip("Another", true, func(): pass))
	if not on_table: var to: String = {press = "pull", letters = "set", sheets = "sheets", hearth = "hearth"}.get(what, "order"); if g.view != to: g.set_view(to)
	mark()
## A finished sheet held up, so that its size and its paper can be judged.
var sheet_up := false
func show_sheet(yes: bool) -> void:
	if yes == sheet_up: return
	sheet_up = yes
	if not yes: g.hud.hide_reading(); return
	var a: Texture2D = await g.traces.art_of(g.led, {id = HANG[0], tier = "plain"})
	if not sheet_up or not panel.visible: return
	var m: ShaderMaterial = g.hud.sheet_rect.material; m.set_shader_parameter("art", a); m.set_shader_parameter("shift", Vector2.ZERO); m.set_shader_parameter("wet", 0.5)
	for k in ["ink_map", "press_map"]: m.set_shader_parameter(k, g.even_map())
	g.hud.stand_sheet(0.66 if left else 0.34); g.hud.hold_up(true); g.hud.sheet_rect.visible = true
func off_table() -> void:
	if not sample: return
	sample = false; g.led.designs = was_designs; g.back_to_orders(); g.border = was_border
func mark() -> void:
	for b in panel.find_children("*", "Button", true, false): if b.has_meta("place"): b.button_pressed = b.get_meta("place") == place

## The film over the cards: one pane for each that is in sight.
func glaze() -> void:
	var u := Looks.in_use; var on: bool = Looks.CARD_FILM.any(func(k): return u[k] > 0.004) and g.dream == null; over.visible = on
	if not on: return
	var i := 0   # every pane reads the picture as it was before any of them, so where two overlap nothing is done twice
	for c in [g.large.get_child(0)] if is_instance_valid(g.large) else get_tree().get_nodes_in_group("filmed"):
		if not c.is_visible_in_tree() or c.is_queued_for_deletion(): continue
		var r: Rect2 = c.get_global_rect()
		if i == panes.size(): var p := ColorRect.new(); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.material = Looks.over; over.add_child(p); panes.append(p)
		var k: float = g.hud.scale.x; panes[i].visible = true; panes[i].position = r.position * k; panes[i].size = r.size * k; i += 1
	for n in range(i, panes.size()): panes[n].visible = false

func _process(_dt: float) -> void:
	opener.visible = g.stage == "order" and not is_instance_valid(g.studio) and not panel.visible and g.dream == null and not g.lesson; cutter.visible = opener.visible and g.suite_on(); make_room(); glaze()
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
	tabs(v, "Cards" if of_cards else "Shop", shut, func(): stand(not left))
	var room := home()
	var which := row(v)
	for n in [false, true]:
		var b: Button = stretch(button("The night’s look" if n else "The day’s look", time.bind(n), at_night == n)); which.add_child(b)
	var begin := row(v, 3); begin.add_child(stretch(words("" if of_cards else "Start", SOFT)))
	if of_cards: for n in STYLES: begin.add_child(button(n[0], start.bind(n[1])))
	else: for n in ["oak", "yours", "saved", "1647", "red", "blue"]: begin.add_child(button(n, start.bind(n)))
	which.add_child(button("copy the other", swap))
	var views := row(v, 3); views.add_child(stretch(words("", SOFT)))
	for q in ["orders", "setting", "sheet", "box", "day’s end", "story"] if of_cards else ["room", "press", "forme", "letters", "sheets", "hearth"]:
		var b := button(q, see.bind(q)); b.toggle_mode = true; b.add_theme_color_override("font_hover_pressed_color", DARK); b.add_theme_stylebox_override("hover_pressed", flat(LIGHT, 8)); b.set_meta("place", q); b.disabled = not room; b.button_pressed = place == q; b.pressed.connect(mark, CONNECT_DEFERRED); views.add_child(b)
	if of_cards: body = v; dial(Looks.CARD_DIALS[0]); dial(Looks.CARD_DIALS[1])
	var leaves := row(v, 1)
	for n in pages():
		var b := button(n, func(): page = n; build(), page == n); leaves.add_child(stretch(b))
		for st in ["normal", "hover", "pressed", "disabled"]: var x: StyleBoxFlat = b.get_theme_stylebox(st); x.content_margin_left = 2; x.content_margin_right = 2   # eight of them stand abreast
	body = VBoxContainer.new(); body.size_flags_vertical = Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 2); v.add_child(body)
	if page == "Colours": colours()
	else:
		if page == "Tints": tinted()
		for q in Looks.CARD_DIALS if of_cards else Looks.DIALS: if q[0] == page: dial(q)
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

## The same row at the head of every panel: what can be altered, and where one is. All of it is hidden before the game is given to anyone.
func tabs(v: Node, here: String, leave: Callable, across := Callable()) -> void:
	var r := row(v, 2)
	for n in ["Shop", "Cards", "Dreams", "Devil", "Moves"]:
		var b := button(n, turn_to.bind(n, here, leave), here == n); r.add_child(stretch(b)); b.name = "tab" + n
		if n in ["Dreams", "Devil", "Moves"] and here in ["Shop", "Cards"] and not home(): b.disabled = true; b.tooltip_text = "Go back to the counter first"
	r.add_child(words(" ")); if across.is_valid(): r.add_child(button("Side", across)); r.get_child(-1).tooltip_text = "To the other side of the window"
	r.add_child(button("Close", leave))
	for b in r.get_children(): if b is Button: for st in ["normal", "hover", "pressed", "disabled"]: var x: StyleBoxFlat = b.get_theme_stylebox(st); x.content_margin_left = 4; x.content_margin_right = 4
func turn_to(n: String, here: String, leave: Callable) -> void:
	if n == here: return
	if here in ["Shop", "Cards"] and n in ["Shop", "Cards"]: half(n == "Cards"); return
	leave.call()
	match n:
		"Dreams": g.shape_dreams()
		"Devil": g.shape_devil()
		"Moves": g.shape_moves()
		_: of_cards = n == "Cards"; page = "Colours"; open_up()

## The light may colour what it falls on, or not: one press for the whole of it, and the sliders for the rest.
func tinted() -> void:
	var on: bool = mine().cast > 0.004; var h := row(body, 4); h.add_child(stretch(words("Light colours things", LIGHT, 14)))
	for n in [true, false]: h.add_child(button("On" if n else "Off", func(): if (mine().cast > 0.004) != n: remember(true); mine().cast = (begun().cast if begun().cast > 0.004 else 1.0) if n else 0.0; build(), on == n))

func colours() -> void:
	var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 8); gr.add_theme_constant_override("v_separation", 1); body.add_child(gr)
	for c in Looks.CARD_COLOURS if of_cards else Looks.COLOURS:
		var h := row(gr, 6); stretch(h)
		var p := ColorPickerButton.new(); p.custom_minimum_size = Vector2(34, 22); p.focus_mode = Control.FOCUS_NONE; p.edit_alpha = false; p.color = mine()[c[0]]; h.add_child(p); p.set_meta("key", c[0])
		for s in ["normal", "hover", "pressed"]: p.add_theme_stylebox_override(s, flat(SOFT, 2))
		var pk := p.get_picker(); pk.presets_visible = false; pk.color_modes_visible = false; pk.sampler_visible = false; pk.can_add_swatches = false; pk.edit_intensity = false; p.get_popup().add_theme_stylebox_override("panel", flat(DARK, 10))
		p.color_changed.connect(func(k: Color): change(c[0], k))
		if SHOWN.has(c[0]): p.pressed.connect(func(): if place != SHOWN[c[0]]: see(SHOWN[c[0]]))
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

func pages() -> Array: return CARD_PAGES if of_cards else PAGES
func half(cards: bool) -> void:
	of_cards = cards
	if not page in pages(): page = "Colours"
	build(); if home(): see("orders" if cards else "room")
func slot() -> String: return ("card_" if of_cards else "") + ("night" if at_night else "day")
## Only what belongs to the half in hand: the shop's look leaves the cards alone, and the cards the shop.
func ours(d: Dictionary) -> Dictionary:
	var card := Looks.cards("plain"); var out := {}
	for k in d: if card.has(k) == of_cards and not k in Looks.ONE: out[k] = d[k]
	return out
func begun() -> Dictionary: var n: String = from.get(slot(), "worn"); return Looks.cards(n) if of_cards and not n in Looks.FILES else Looks.start(n, at_night)
## A pull of a slider is one step to undo, not a hundred.
func remember(always := false) -> void:
	var now := Time.get_ticks_msec()
	if always or now - touched > 700: undo.append([Looks.pack(), from.duplicate()]); if undo.size() > 60: undo.pop_front()
	touched = now; put_by = now + 800
	var b := panel.find_child("undo", true, false); if b: b.disabled = false
func change(k: String, v) -> void:
	remember(); mine()[k] = v
	if k in Looks.ONE: Looks.day[k] = v; Looks.night[k] = v   # one size, day and night
## A look kept as a file is the room and its cards together: begun again from the shop's half it brings its cards along. The red and the blue leave them alone.
func start(n: String) -> void:
	remember(true); from[slot()] = n; mine().merge(ours(begun()), true)
	if not of_cards and n in Looks.FILES: of_cards = true; from[slot()] = n; mine().merge(ours(begun()), true); of_cards = false
	build()
func swap() -> void:
	remember(true); var o: Dictionary = Looks.day if at_night else Looks.night; var there := ("card_" if of_cards else "") + ("day" if at_night else "night")
	from[slot()] = from.get(there, "worn"); mine().merge(ours(o), true); build()
func set_mine(d: Dictionary) -> void:
	if at_night: Looks.night = d
	else: Looks.day = d
func back() -> void:
	if undo.is_empty(): return
	var u: Array = undo.pop_back(); Looks.unpack(u[0]); from = u[1]; touched = 0; put_by = Time.get_ticks_msec() + 800; build()
var aside := {}
func compare(on: bool) -> void:
	if on: aside = mine(); var b := aside.duplicate(); b.merge(ours(begun()), true); set_mine(b)
	elif aside: set_mine(aside); aside = {}
func time(n: bool) -> void:
	at_night = n; build()
	if home() and not g.busy: g.create_tween().tween_property(g, "dusk", 1.0 if n else 0.0, 0.8).set_trans(Tween.TRANS_SINE)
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
	put_by = 0; var s := JSON.stringify({now = JSON.parse_string(Looks.pack()), kept = kept, from = from, made = made()})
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
	if d.get("from") is Dictionary: for k in from: from[k] = str(d.from.get(k, from[k]))
	if not d.get("now") is Dictionary: return
	if d.get("made", "") == made(): Looks.unpack(JSON.stringify(d.now)); return
	# the game has a newer look of its own than when these were put away: it comes first, and Undo brings these back
	var fresh := Looks.pack(); Looks.unpack(JSON.stringify(d.now)); undo.append([Looks.pack(), from.duplicate()]); Looks.unpack(fresh); from = {day = Looks.FIRST, night = Looks.FIRST, card_day = Looks.FIRST, card_night = Looks.FIRST}
func made() -> String: return FileAccess.get_file_as_string("res://data/" + Looks.FILES[Looks.FIRST]).md5_text()
