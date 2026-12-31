class_name Hud
extends CanvasLayer

# The colours of the cards' look in use. Each is a hair off what was chosen, too little to see, so that two alike can still be told apart when one is changed.
const ROLES := ["card_ink", "card", "card_head", "card_btn", "bar", "bar_words"]
static func role(d: Dictionary, i: int) -> Color: var c: Color = d[ROLES[i]]; return Color(c.r + 0.0002 * i, c.g, c.b)
static var INK := role(Looks.day, 0)
static var PAPER := role(Looks.day, 1)
static var HEAD := role(Looks.day, 2)
static var BTN := role(Looks.day, 3)
static var BAR := role(Looks.day, 4)
static var BARWORD := role(Looks.day, 5)
var STEPS := ["Set", "Lock up", "Wet", "Ink", "Lay", "Pull", "Read", "Wash", "Put back"]
var roman: Font = preload("res://fonts/IMFellEnglish.ttf")
var ital: Font = preload("res://fonts/IMFellEnglish-Italic.ttf")
var sc: Font = preload("res://fonts/IMFellEnglishSC.ttf")
var frak: Font = preload("res://fonts/UnifrakturCook.ttf")
var root: Control
var step_l := []
var title: Label
var say: Label
var note: Label
var buttons: HBoxContainer
var read_panel: PanelContainer
var sheet_rect: TextureRect
var top_bar: PanelContainer
var purse_l: Label
var stock_l: Label
var talk_l: Label
var meter: Control
var rent_l: Label; var talk_n: Label
var talk := 0
var read_box: VBoxContainer
var copy_card: PanelContainer
var hung: Label
var of_week := -1

func style(bg: Color, border := 0, pad := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = PAPER if bg in [INK, BTN] else BARWORD if bg == BAR else BAR if bg == BARWORD else INK
	s.set_border_width_all(border)
	s.content_margin_left = pad + 6; s.content_margin_right = pad + 6
	s.content_margin_top = pad * 0.6; s.content_margin_bottom = pad * 0.6
	return s

func label(t: String, size: int, f: Font, col := BARWORD) -> Label:
	var l := Label.new()
	if col == INK and f == sc and size >= 20: col = HEAD
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func card() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/card.gdshader")
	m.set_shader_parameter("paper_tex", preload("res://art/paper.png")); m.set_shader_parameter("seed", Vector2(randi() % 900, randi() % 900))
	return m

## Words on a chosen button are the colour of the paper, and otherwise their own.
func tint(ls: Array, dark: bool) -> void:
	for l in ls: l.add_theme_color_override("font_color", PAPER if dark else HEAD if l.get_theme_font("font") == sc and l.get_theme_font_size("font_size") >= 19 else INK)

## A card lies a little off the picture behind it: a short shadow to the right and below, cut in fine slanting strokes that end in points.
func shade_under(p: Control) -> void:
	var s := Control.new(); s.show_behind_parent = true; s.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(s, false, Node.INTERNAL_MODE_BACK)
	p.resized.connect(s.queue_redraw)
	s.draw.connect(func():
		var u := Looks.in_use; var o := -s.position; var z := p.size; var thick := PackedVector2Array(); var thin := PackedVector2Array(); var d: Vector2 = Vector2.ONE * u.c_drop; var gap: float = u.c_hatch
		for i in 7: if u.c_soft > 0.01: s.draw_rect(Rect2(o + d * 0.5 + Vector2.ONE * (i * 2.2 - 6.0), z + Vector2.ONE * (12.0 - i * 4.4)), Color(u.card_shade, u.c_soft * 0.13))
		if d.x < 0.5: return
		var x := gap; var inside: float = 1.0 + u.c_ragged * 5.0
		while x < z.x + z.y - gap:
			var a := o + (Vector2(x, z.y) if x < z.x else Vector2(z.x, z.y - (x - z.x)))
			thick.append_array([a - Vector2.ONE * inside, a + d * 0.55]); thin.append_array([a + d * 0.55, a + d]); x += gap
		s.draw_multiline(thick, u.card_shade, u.c_stroke, true); s.draw_multiline(thin, u.card_shade, u.c_stroke * 0.54, true))

func panel(bg: Color, border := 0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style(bg, border))
	if bg == PAPER: p.material = card(); shade_under(p)
	elif bg == BAR: p.material = ShaderMaterial.new(); p.material.shader = preload("res://shaders/bar.gdshader")
	else: return p
	p.add_to_group("filmed"); p.resized.connect(func(): p.material.set_shader_parameter("size", p.size))   # see over.gdshader
	return p

func _ready() -> void:
	var signs: Font = preload("res://fonts/signs.ttf")   # the Fell types have no plus or minus, and a browser lends none
	for f in [roman, ital, sc, frak]: f.fallbacks = [signs, roman] if f in [sc, frak] else [signs]
	root = Control.new()
	fit(); get_viewport().size_changed.connect(fit)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var top := panel(BAR); top.material.set_shader_parameter("side", 1.0)
	top.set_anchors_preset(Control.PRESET_TOP_WIDE); top_bar = top
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 17)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(row)
	row.add_child(label("Type High", 30, frak))
	for s in STEPS:
		var l := label(s, 20, sc)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(l)
		step_l.append(l)
	hung = label("", 20, ital)
	hung.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hung.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hung.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(hung)
	purse_l = label("", 21, sc); stock_l = label("", 19, sc); talk_l = label("", 19, sc)
	rent_l = label("", 19, sc); talk_n = label("Talk", 19, sc)
	meter = Control.new(); meter.custom_minimum_size = Vector2(92, 14); meter.mouse_filter = Control.MOUSE_FILTER_IGNORE; meter.draw.connect(draw_meter)
	for l in [purse_l, rent_l, stock_l, talk_n, meter, talk_l]: l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(l); l.visible = false
	var bot := panel(BAR); bot.material.set_shader_parameter("side", -1.0)
	bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bot)
	var br := HBoxContainer.new()
	br.add_theme_constant_override("separation", 24)
	br.mouse_filter = Control.MOUSE_FILTER_IGNORE
	br.custom_minimum_size.y = 92
	bot.add_child(br)
	var tx := VBoxContainer.new()
	tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tx.add_theme_constant_override("separation", 0)
	br.add_child(tx)
	title = label("", 28, sc); tx.add_child(title)
	say = label("", 22, roman); say.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tx.add_child(say)
	note = label("", 20, ital); note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tx.add_child(note)
	buttons = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	buttons.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	br.add_child(buttons)
	# the copy to follow while setting
	copy_card = panel(PAPER)
	copy_card.position = Vector2(40, 84)
	copy_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(copy_card)
	var cb := VBoxContainer.new(); copy_card.add_child(cb)
	cb.add_child(label("The copy", 20, sc, INK))
	cb.add_child(label("Strange", 28, ital, INK))
	cb.add_child(label("NEWES", 46, roman, INK))
	# the sheet, held up to be read
	read_panel = panel(PAPER)
	read_panel.visible = false
	read_panel.anchor_left = 0.56; read_panel.anchor_right = 0.97
	read_panel.anchor_top = 0.0; read_panel.anchor_bottom = 0.0
	read_panel.offset_top = 80
	root.add_child(read_panel)
	read_box = VBoxContainer.new()
	read_box.add_theme_constant_override("separation", 10)
	read_panel.add_child(read_box)
	sheet_rect = TextureRect.new()
	sheet_rect.visible = false
	sheet_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sheet_rect.stretch_mode = TextureRect.STRETCH_SCALE
	sheet_rect.anchor_left = 0.30; sheet_rect.anchor_right = 0.30
	sheet_rect.anchor_top = 0.5; sheet_rect.anchor_bottom = 0.5
	sheet_rect.offset_left = -200; sheet_rect.offset_right = 200
	sheet_rect.offset_top = -294; sheet_rect.offset_bottom = 236
	root.add_child(sheet_rect); sheet_rect.add_to_group("filmed"); lay_sheet()

## Every week the shop is printed in other inks: the room, and with it the cards and bars, those already on the table too.
func week(n: int) -> void:
	if n == of_week: return
	of_week = n; var p := Inks.of_week(n); Inks.fill(p)

## The cards and bars put on the look of the hour, those already on the table too.
func dress() -> void:
	var d := Looks.in_use; var was := colours(); INK = role(d, 0); PAPER = role(d, 1); HEAD = role(d, 2); BTN = role(d, 3); BAR = role(d, 4); BARWORD = role(d, 5); if scale.x != d.c_size or sheet_was != d.c_sheet: fit()
	Inks.give("ui_ink", Vector3(INK.r, INK.g, INK.b)); Inks.give("ui_paper", Vector3(PAPER.r, PAPER.g, PAPER.b))
	again_in(self, was)

## All that is drawn flat is one size, chosen with the look: smaller cards leave more of the shop in sight.
func fit() -> void: var k: float = Looks.in_use.c_size; scale = Vector2(k, k); root.size = get_viewport().get_visible_rect().size / k; lay_sheet()
static func colours() -> Array: return [INK, PAPER, HEAD, BTN, BAR, BARWORD]
func again_in(n: Node, was: Array) -> void:
	var now := colours()
	var turned := func(c: Color) -> Color:
		for i in now.size(): if absf(c.r - was[i].r) + absf(c.g - was[i].g) + absf(c.b - was[i].b) < 0.00008: return Color(now[i], c.a)
		return c
	if n is Control:
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color", "font_focus_color", "font_hover_pressed_color"]:
			if n.has_theme_color_override(k): n.add_theme_color_override(k, turned.call(n.get_theme_color(k)))
		for k in ["panel", "normal", "hover", "pressed", "disabled", "focus"]:
			if n.has_theme_stylebox_override(k): var b = n.get_theme_stylebox(k); if b is StyleBoxFlat: b.bg_color = turned.call(b.bg_color); b.border_color = turned.call(b.border_color)
		if n is ColorRect: n.color = turned.call(n.color)
		n.queue_redraw()
	for c in n.get_children(true): again_in(c, was)

## The steps of a job show while there is one in hand; at other times the rent stands in their room.
var at_work := false
func step(i: int) -> void:
	at_work = i > 0; rent_l.visible = not at_work and purse_l.visible
	for k in step_l.size():
		step_l[k].visible = at_work
		step_l[k].add_theme_color_override("font_color", BAR if k == i else BARWORD)
		step_l[k].add_theme_stylebox_override("normal", style(BARWORD, 0, 4) if k == i else StyleBoxEmpty.new())
		step_l[k].modulate.a = 1.0 if k <= i else 0.62

func words(t: String, s: String, n := "") -> void:
	title.text = t; say.text = s; note.text = n; note.visible = n != ""

## How the shop stands, always in sight: purse, paper and ink, and how much the town is talking.
func status(l: Ledger) -> void:
	hung.text = "%s, week %d" % [Ledger.day_name(l.day), l.week_no() + 1]
	purse_l.text = "Purse empty" if l.purse == 0 else (Ledger.money(l.purse) if l.purse > 0 else "Owing " + Ledger.money(-l.purse))
	stock_l.text = "Paper %d  Ink %d" % [l.paper, l.ink]
	talk = l.talk; talk_l.text = Ledger.TALK.names[l.stage()] if l.warrant < 0 else "Warrant, %s" % Ledger.day_name(l.warrant)
	var due: int = Ledger.RENT + l.wages; rent_l.text = "%s %s%s" % ["Rent" if l.wages == 0 else "Rent and wages", Ledger.money(due), " tonight" if l.saturday() else ", Saturday"]
	for x in [purse_l, stock_l, talk_n, meter, talk_l]: x.visible = true
	rent_l.visible = not at_work
	meter.queue_redraw()

func draw_meter() -> void:
	meter.draw_rect(Rect2(1, 1, 90, 12), BARWORD, false, 2)
	meter.draw_rect(Rect2(1, 1, 90 * talk / 100.0, 12), BARWORD)
	for t in Ledger.TALK.stages: meter.draw_line(Vector2(1 + 0.9 * t, 2), Vector2(1 + 0.9 * t, 12), BAR if talk >= t else BARWORD, 2)

func set_buttons(list: Array, lead := true) -> void:
	for c in buttons.get_children(): c.queue_free()
	for i in list.size():
		var b := Button.new()
		b.text = list[i][0]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", sc)
		b.add_theme_font_size_override("font_size", 23)
		var main: bool = lead and i == list.size() - 1
		for st in ["normal", "hover", "pressed"]:
			var on: bool = main != (st == "hover")
			b.add_theme_stylebox_override(st, style(BARWORD if on else BAR, 2, 16))
			b.add_theme_color_override("font_color" if st == "normal" else "font_%s_color" % st, BAR if on else BARWORD)
		b.pressed.connect(list[i][1])
		buttons.add_child(b)

func show_reading(heads: Array) -> void:
	for c in read_box.get_children(): read_box.remove_child(c); c.queue_free()
	# a wrapped label that has no width yet asks for one line a word, and the card once grew over the buttons
	var wide := root.size.x * (read_panel.anchor_right - read_panel.anchor_left) - 40.0
	read_box.add_child(label("What the sheet says", 32, sc, INK))
	var many := heads.size() > 4
	read_box.add_theme_constant_override("separation", 4 if many else 10)
	for h in heads:
		var a := label(h[0], 20 if many else 25, roman, INK)
		a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var b := label(h[1], 17 if many else 21, ital, INK)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for l in [a, b]: l.custom_minimum_size.x = wide; l.size.x = wide
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0)
		v.add_child(a); v.add_child(b); read_box.add_child(v)
	read_panel.visible = true
	sheet_rect.visible = true

## The finished sheet is held up close, as tall as the screen: the bars give up their words to make room.
func hold_up(on: bool) -> void:
	top_bar.visible = not on
	for l in [title, say, note]: l.modulate.a = 0.0 if on else 1.0
	held_up = on; lay_sheet()

## The sheets are as large as the window allows, whatever the size of the cards: held up, from edge to edge; beside other
## things, from the bar above to the bar below. The look says how much of that they take.
var held_up := false; var sheet_at := 0.30; var sheet_was := 1.0
func tallest(up: bool) -> float: return (minf(root.size.y - 20.0, root.size.x * 0.65) if up else root.size.y - 62.0 - 112.0 - 12.0) * Looks.in_use.c_sheet
func stand_sheet(x: float) -> void: sheet_at = x; lay_sheet()
func lay_sheet() -> void:
	sheet_was = Looks.in_use.c_sheet
	for t in get_tree().get_nodes_in_group("proofs") if is_inside_tree() else []: if is_ancestor_of(t): t.get_meta("fit").call()
	if sheet_rect == null: return
	var h := tallest(held_up); var w := h * 0.7548; var x := clampf(sheet_at * root.size.x, w / 2 + 14.0, root.size.x - w / 2 - 14.0); var y := 0.0 if held_up else (62.0 - 112.0) / 2
	var r := Rect2(x - w / 2, y - h / 2, w, h)
	if coming < 1.0: r = Rect2(come_from.position.lerp(r.position, coming), come_from.size.lerp(r.size, coming))
	sheet_rect.anchor_left = 0.0; sheet_rect.anchor_right = 0.0; sheet_rect.offset_left = r.position.x; sheet_rect.offset_right = r.end.x; sheet_rect.offset_top = r.position.y; sheet_rect.offset_bottom = r.end.y

## The sheet comes off the press into your hands: from where it was seen (its middle and its height on the screen) to where it is read.
var coming := 1.0; var come_from := Rect2()
func bring_sheet(mid: Vector2, high: float) -> void:
	come_from = Rect2(mid - Vector2(high * 0.7548, high) / 2 - Vector2(0, root.size.y / 2), Vector2(high * 0.7548, high)); coming = 0.0; lay_sheet()
	create_tween().tween_method(func(v: float): coming = v; lay_sheet(), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

## The sheet drawn on the glass, laid exactly over the one in the shop, so that the one can turn into the other. In the measure of `root`.
func sheet_at_now() -> Rect2: return Rect2(sheet_rect.offset_left, sheet_rect.offset_top + root.size.y / 2, sheet_rect.offset_right - sheet_rect.offset_left, sheet_rect.offset_bottom - sheet_rect.offset_top)
func put_sheet(r: Rect2, much: float) -> void:
	sheet_rect.offset_left = r.position.x; sheet_rect.offset_right = r.end.x; sheet_rect.offset_top = r.position.y - root.size.y / 2; sheet_rect.offset_bottom = r.end.y - root.size.y / 2; sheet_rect.modulate.a = much
## And back again: what was on the glass fades from before the sheet that is taken to the line.
func let_go() -> void:
	var ghost: TextureRect = sheet_rect.duplicate(); for q in ghost.get_groups(): ghost.remove_from_group(q)
	ghost.name = "Going"; root.add_child(ghost); ghost.create_tween().tween_property(ghost, "modulate:a", 0.0, 0.16); get_tree().create_timer(0.17).timeout.connect(ghost.queue_free)
func hide_reading() -> void:
	sheet_rect.modulate.a = 1.0; read_panel.modulate.a = 1.0
	hold_up(false)
	read_panel.visible = false
	sheet_rect.visible = false

var stop: Control
func pause(g) -> void:
	if stop: resume(g); return
	stop = ColorRect.new(); stop.color = Color(INK, 0.0); stop.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(stop)
	var c := CenterContainer.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); stop.add_child(c)
	var p := panel(BAR); c.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	v.add_child(label("The work stops", 34, sc))
	var quiet := AudioServer.is_bus_mute(0); var its := [["Sound: %s" % ("off" if quiet else "on"), func(): AudioServer.set_bus_mute(0, not quiet); again(g)],
			["The view follows the mouse: %s" % ("yes" if g.sway_on else "no"), func(): g.sway_on = not g.sway_on; again(g)],
			["Start again from the beginning", func(): get_tree().paused = false; get_tree().reload_current_scene()],
			["Back to work", func(): resume(g)]]
	if not OS.has_feature("web"):
		its.insert(2, ["The whole screen: %s (F11)" % ("yes" if Desk.whole() else "no"), func(): Desk.turn_whole(); again(g)])
		its.insert(4, ["Leave the game", func(): get_tree().quit()])
	for it in its:
		var keep := buttons; buttons = HBoxContainer.new(); v.add_child(buttons); set_buttons([it]); buttons = keep
	if not OS.has_feature("web"): v.add_child(label("Drawn by %s" % RenderingServer.get_video_adapter_name(), 16, ital))
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
func again(g) -> void: resume(g); pause(g)
func resume(_g) -> void:
	stop.queue_free(); stop = null
	get_tree().paused = false

func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.is_echo() and e.keycode == KEY_F11 and not OS.has_feature("web"): Desk.turn_whole(); get_viewport().set_input_as_handled(); return
	if stop and e.pressed and e.keycode == KEY_ESCAPE:
		resume(null); get_viewport().set_input_as_handled()
