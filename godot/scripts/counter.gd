extends "res://scripts/main.gd"
## Everything that happens over the counter: orders, promises, purchases, the hands, the books, news, stories, Saturday, the end.
## The rules are in ledger.gd; the printing in day.gd, which builds on this.

const WHO := {you = "You", boy = "The apprentice", jm = "The journeyman"}
const TABS := [["orders", "New orders"], ["book", "Order book"], ["box", "The box"], ["shop", "The shop"], ["pell", "Paper and ink"], ["books", "The books"]]
const HIGH := 498.0            # the room there is for a card between the tabs and the bar
const WANTS := {witchcraft = "witch news", wonder = "wonders and strange sights", political = "news of the army and Parliament", scandal = "murders and scandal", pious = "godly reading", zealous = "hot sermons"}

var book: Dictionary           # orders, books, people, blocks
var tales: Dictionary          # stories, fortunes, what sheets do in the world, the week’s colours, gear
var led: Ledger
var news := []
var order := {}
var rng := RandomNumberGenerator.new()
var front: Control             # the cards over the room
var tab := "orders"
var lesson := false            # the first job, with the apprentice at your elbow
var later := []                # what is still to be shown tonight, one after another
var day: int:
	get: return led.day
var night: String:
	get: return led.night
	set(x): led.night = x      # how the night went, told in the morning

func take(_o: Dictionary) -> void: pass
func teach(_what: String) -> void: pass
func to_bed() -> void: pass
func the_box() -> void: pass          # these are in brandt.gd
func bag(_pick: Array, _report: Dictionary) -> String: return ""
func picture_rows(_row: Callable, _f: Dictionary) -> void: pass

func clear_front() -> void:
	for c in front.get_children(): front.remove_child(c); c.queue_free()

func person(id: String) -> Dictionary: return book.people[id]
func today() -> String: return Ledger.day_name(day)

func face(id: String, size: float) -> Control:
	var t := TextureRect.new()
	t.custom_minimum_size = Vector2(size, size); t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.clip_contents = true
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if person(id).face:
		t.texture = Bench.tex("res://art/faces/%s.png" % id)
		t.material = in_ink()
	return t

func in_ink() -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/face.gdshader")
	m.set_shader_parameter("paper_tex", preload("res://art/paper.png")); return m

func wrapped(l: Label, w := 0.0) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if w > 0: l.custom_minimum_size.x = w
	return l

func dress(b: Button, on: bool, size: int, f: Font, pad := 8) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", f); b.add_theme_font_size_override("font_size", size)
	for st in ["normal", "hover", "pressed"]:
		var dark := on   # dark is chosen and nothing else is; under the mouse the edge thickens
		b.add_theme_stylebox_override(st, hud.style(Hud.BTN if dark else Hud.PAPER, 4 if st == "hover" else 2, pad))
		b.add_theme_color_override("font_color" if st == "normal" else "font_%s_color" % st, Hud.PAPER if dark else Hud.INK)
	if not on: b.tree_entered.connect(on_paper.bind(b))

## On a card an open button shows the paper beneath it; over the room it has to bring its own.
func on_paper(b: Button) -> void:
	var n: Node = b.get_parent()
	while n and not n is PanelContainer: n = n.get_parent()
	for st in ["normal", "hover", "pressed", "disabled"]: if b.has_theme_stylebox_override(st): var s := b.get_theme_stylebox(st); if s is StyleBoxFlat and s.bg_color.is_equal_approx(Color(Hud.PAPER, s.bg_color.a)): s.bg_color.a = 0.0 if n else 1.0

func chip(t: String, on: bool, f: Callable) -> Button:
	var b := Button.new(); b.text = t; dress(b, on, 19, hud.roman, 6)
	b.pressed.connect(func(): snd.play("tick", 1.0, -8); f.call()); return b

## A button that can’t be pressed. It must say why.
func grey(b: Button) -> void:
	b.disabled = true; b.add_theme_color_override("font_disabled_color", Hud.INK if b.get_theme_color("font_color") == Hud.INK else Hud.PAPER)
	var s: StyleBoxFlat = b.get_theme_stylebox("normal").duplicate(); s.set_border_width_all(0); b.add_theme_stylebox_override("disabled", s)

## A picture from the box, in ink on paper.
func picture(path: String, w: float, h: float) -> TextureRect:
	var t := TextureRect.new(); t.texture = Bench.tex(path); t.material = in_ink(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var k := minf(w / t.texture.get_width(), h / t.texture.get_height()); t.custom_minimum_size = Vector2(t.texture.get_width(), t.texture.get_height()) * k
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; return t

func column(p: Node, wide := 0.0, gap := 6) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", gap); v.custom_minimum_size.x = wide; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(v); return v
func along(p: Node, gap := 12) -> HBoxContainer:
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", gap); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(r); return r

## A card in the middle of the room, with a heading and perhaps a face or a picture. Returns the box its words go in.
func big_card(head: String, wide := 640.0, who := "", art := "", tabs := false) -> VBoxContainer:
	clear_front()
	if tabs: tab_row()
	if art.begins_with("face:"): who = art.substr(5); art = ""
	var mid := CenterContainer.new(); mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mid.offset_top = 106 if tabs else 60; mid.offset_bottom = -112; mid.offset_left = clampf(hud.root.size.x - wide - 260.0, 0.0, hud.root.size.x * 0.34) if tabs and tab in ["shop", "pell", "books", "book"] else 0.0; mid.mouse_filter = Control.MOUSE_FILTER_IGNORE; front.add_child(mid)
	var c := hud.panel(Hud.PAPER); mid.add_child(c)
	var row := along(c, 24)
	if art != "": row.add_child(picture("res://art/pops/%s.png" % art, 420, 440))
	elif who != "" and person(who).face: row.add_child(face(who, 150))
	var v := column(row, wide, 7)
	if head != "": v.add_child(wrapped(hud.label(head, 30, hud.sc, Hud.INK), wide))
	return v

func line(v: Control, t: String, f: Font = null, size := 22, wide := 640.0) -> void: v.add_child(wrapped(hud.label(t, size, f if f else hud.roman, Hud.INK), wide))
func head(v: Control, t: String) -> void: v.add_child(hud.label(t, 23, hud.sc, Hud.INK))

## One line of an account: what it was on the left, the money on the right.
func entry(v: Control, what: String, d: String, f: Font = null, size := 20) -> void:
	var r := along(v)
	var a := hud.label(what, size, f if f else hud.roman, Hud.INK); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(a)
	r.add_child(hud.label(d, size, f if f else hud.roman, Hud.INK))

## Something to be bought or done, and, if it can’t be, why.
func deal(v: Control, t: String, why: String, f: Callable) -> void:
	var r := along(v); var b := chip(t, false, func(): f.call(); snd.play("wood", 1.4, -8); after_deal()); r.add_child(b)
	if why != "": grey(b); var l := hud.label(why, 18, hud.ital, Hud.INK); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(l)
func after_deal() -> void: hud.status(led); keep(); open(tab)
func keep() -> void: if not lesson and led.over == "": Shelf.put(led.pack())
func credit(c: int) -> String: return "" if led.can_pay(c) else "nobody will lend you that"

# ---------- the first morning ----------

func enter_start() -> void:
	hud.step(-1); clear_front(); hud.hide_reading()
	var old := Ledger.new(book, tales); var kept := old.unpack(Shelf.take())
	hud.hung.text = "" if kept else today()
	if kept:
		hud.words("The shop is yours", "It is %s of week %d, and there is %s in the purse." % [Ledger.day_name(old.day), old.week_no() + 1, Ledger.money(old.purse) if old.purse > 0 else "nothing"], "The game keeps your place at the counter. Beginning again gives it up.")
		hud.set_buttons([["Begin again", begin_again], ["Carry on", func(): led = old; led.rng.randomize(); hud.status(led); go("order")]])
	else: begin_again()

func begin_again() -> void:
	hud.words("The shop is yours", "London, 1647. A press, a case of type, and an apprentice who knows the trade. The rent is 24s, every Saturday, for six weeks.", "Your first job can be a lesson, a few minutes long. Only the witchfinder’s Devil sheet brings a dream so far.")
	hud.set_buttons([["I know the work", begin.bind(false)], ["Show me the work", begin.bind(true)]])

func begin(learn: bool) -> void:
	lesson = learn; tab = "orders"; news = []
	led = Ledger.new(book, tales); led.rng.randomize(); hud.status(led)
	if learn: led.offers = [{id = "love-ballad", until = 0}]; go("order"); return
	led.fill()
	for t in Talk.INTRO: news.append({who = "", title = t[0], text = t[2], art = t[1], tally = [], tale = {}})
	go("news")

# ---------- the counter ----------

func enter_order() -> void:
	hud.step(0); clear_front(); hud.hide_reading(); hud.status(led); keep(); open("orders")

func open(t: String) -> void:
	tab = t; clear_front(); hud.set_buttons([] if lesson and led.offers.size() else [["Shut the shop", shut]], false)   # in the first lesson the order comes first
	var gone := turn_to(t)
	match t:
		"orders": show_offers()
		"book": order_book()
		"box": the_box()
		"shop": the_shop()
		"pell": pell()
		"books": the_books()
	if gone: for c in front.get_children(): if not c.is_in_group("tabs"): c.modulate.a = 0.0; create_tween().tween_property(c, "modulate:a", 1.0, 0.45).set_delay(trip_time * 0.8 if t == "box" else 0.30)

## Each page of the counter has its place in the shop, and the eye goes there when it is opened (D): the orders at the counter, the order book
## where it lies open on the table under the window of the hearth room, the box at the rack of blocks in the hearth room (its card fills the window, and waits until the rack has been seen), the improvements at the press, the paper and ink at the ink table, the books at
## the reading table in the hearth room. Says whether it has to go.
const PLACES := {orders = "order", book = "by_book", box = "by_blocks", shop = "by_press", pell = "by_ink", books = "by_books"}
func turn_to(t: String) -> bool:
	if stage != "order" or not VIEWS.has(PLACES[t]) or view == PLACES[t] or (lesson and t == "orders"): return false
	set_view(PLACES[t]); trip_time = clampf(trip_time * 0.85, 0.6, 1.4); return true

func tab_row() -> void:
	var r := along(front, 8); r.position = Vector2(36, 62); r.add_to_group("tabs")
	for t in TABS:
		var n: int = led.offers.size() if t[0] == "orders" else (led.promised.size() + led.running.size() + (0 if led.on_book.is_empty() else 1) + led.reprints().size() if t[0] == "book" else 0)
		r.add_child(chip(t[1] + (", %d" % n if n else ""), tab == t[0], open.bind(t[0])))

## Who is free and who is not.
func hands_line() -> String:
	var free: Array = led.hands().filter(func(h): return led.busy(h) == ""); var said: Array = led.hands().filter(func(h): return led.busy(h) != "").map(func(h): return "%s: %s." % [WHO[h], led.busy(h)])
	var a: Array = free.map(func(h): return Ledger.HAND[h])
	if a.size(): var t: String = ", ".join(a.slice(0, -1)) + (" and " if a.size() > 1 else "") + a[-1]; said.push_front("%s %s free to print a sheet." % [t[0].to_upper() + t.substr(1), "is" if a.size() == 1 and a[0] != "you" else "are"])
	return " ".join(said)

func show_offers() -> void:
	clear_front()
	if lesson: hud.words("", ""); teach("order")
	else: tab_row(); offers_words()
	if led.offers.is_empty(): var v := big_card("Nobody has left an order", 560, "", "", true); line(v, "With a name like yours the sober customers stay away, or you have printed all they had. Someone may come tomorrow.", null, 22, 560); return
	var os: Array = led.offers.map(func(q): return led.order(q.id))
	if os.size() <= 3:
		var row := along(front, 22); row.alignment = BoxContainer.ALIGNMENT_CENTER; row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); row.offset_top = 104; row.offset_bottom = -114
		for o in os: row.add_child(order_card(o))
	else: slips(os.map(func(o): return slip(o, "new")))

func offers_words() -> void:
	var first := "You owe Mother Gilby %s. Past £1 on a Saturday night, the bailiffs come." % Ledger.money(-led.purse) if led.purse < 0 else ""
	hud.words("%s, at the counter" % today(), hands_line(), (led.brought + " " if led.brought != "" else "") + (first if first != "" else "A broken promise costs you their goodwill, and refusing costs a little of it."))

## Smaller cards, three to a row.
func slips(cs: Array) -> void:
	var mid := CenterContainer.new(); mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mid.offset_top = 104; mid.offset_bottom = -114; mid.mouse_filter = Control.MOUSE_FILTER_IGNORE; front.add_child(mid)
	var many := clampi(ceili(mini(cs.size(), 6) / 3.0), 1, 2) if tab == "book" else 3   # the book itself lies open to the left of them
	if tab == "book": mid.offset_left = hud.root.size.x * (0.40 if many == 1 else 0.20)
	var g := GridContainer.new(); g.columns = many; g.add_theme_constant_override("h_separation", 16); g.add_theme_constant_override("v_separation", 14); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; mid.add_child(g)
	for c in cs.slice(0, 6): g.add_child(c)

func until_words(id: String) -> String:
	var q: Array = led.offers.filter(func(x): return x.id == id)
	return "Wants an answer today" if q[0].until <= led.day else "Will wait until %s" % led.when(q[0].until)

func pays(o: Dictionary) -> String:
	var ps: Array = o.texts.map(func(t): return led.forecast(o, t).pay); var lo: int = ps.min(); var hi: int = ps.max()
	return ("Pays %s" % Ledger.money(lo) if lo == hi else "Pays %s to %s" % [Ledger.money(lo), Ledger.money(hi)]) + (" for a true picture" if o.ask.size() else "")

## What the picture is to be: a block to cut, or what they ask you to show.
func wants(o: Dictionary) -> String: return book.blocks[o.block].name if o.block != "" else (Box.list(o.ask.map(led.box.tag_name)) if o.ask.size() else "for the second press")

func takes(o: Dictionary) -> String: return "%s, %s, worth %s%s" % [Ledger.count(int(o.paper), "ream"), Ledger.count(int(o.ink), "pot"), Ledger.money(Ledger.worth(o)), "; %d days at the press" % o.days if o.days > 1 else ""]

func pressable(c: PanelContainer, f: Callable) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_STOP; c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	c.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and stage == "order": f.call())
	c.mouse_entered.connect(func(): c.material.set_shader_parameter("hover", 1.0))
	c.mouse_exited.connect(func(): c.material.set_shader_parameter("hover", 0.0))

## The button that takes an order up: the one filled button on its card.
func set_chip(o: Dictionary) -> Button: return chip("Set it out", true, func(): if stage == "order": take(o))
func answer_row(v: Control, o: Dictionary) -> void:
	var bs := [set_chip(o)]; var r := along(v, 5)
	if not lesson: bs.append_array([chip("Refuse", false, func(): led.refuse(o.id); after_deal()), chip("Promise for %s" % led.when(led.due_of(o)), false, func(): led.promise(o.id); after_deal())])
	for b in bs: b.add_theme_font_size_override("font_size", 16); r.add_child(b)

func order_card(o: Dictionary) -> Control:
	var p := person(o.from); var c := hud.panel(Hud.PAPER); c.custom_minimum_size = Vector2(392, 0); c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var long: bool = o.line.length() > 165; var v := column(c, 0, 4); var top := along(v, 14)
	if p.face: top.add_child(face(o.from, 60 if long else 76))
	var nm := column(top, 0, 0); nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.add_child(wrapped(hud.label(p.name, 22, hud.sc, Hud.INK), 220)); nm.add_child(wrapped(hud.label(p.trade, 17, hud.ital, Hud.INK), 220))
	v.add_child(wrapped(hud.label("“%s”" % o.line, 17 if long else 18, hud.ital, Hud.INK), 352))
	if o.block != "": v.add_child(picture("res://art/blocks/%s.png" % o.block, 352, 80 if long else 104))
	line(v, "%s: %s%s" % [o.kind, wants(o), ". The block is on your shelf" if led.shelf.has(o.block) else ""], hud.sc, 18, 352)
	if o.ask.size(): line(v, "You put the picture together from your box.", hud.ital, 17, 352)
	line(v, "%s. Takes %s. %s." % [pays(o), takes(o), until_words(o.id)], null, 18, 352)
	answer_row(v, o); pressable(c, func(): take(o))
	if folding and not lesson:   # at rest it says who, what and how much; the rest is there when you point at it
		var short := hud.label("%s: %s. %s." % [o.kind, wants(o), pays(o)], 18, hud.roman, Hud.INK); v.add_child(wrapped(short, 352)); v.move_child(short, 1)
		c.size_flags_vertical = Control.SIZE_SHRINK_END; c.set_meta("short", short); c.add_to_group("folding"); unfold(c, false)
	return c
static var folding := true
var at_mouse := Vector2(-1, -1)
func _input(e: InputEvent) -> void: if e is InputEventMouse: at_mouse = e.position
func unfold(c: Control, on: bool) -> void:
	if c.has_meta("on") and c.get_meta("on") == on: return
	c.set_meta("on", on); var s: Control = c.get_meta("short"); var i := 0
	for k in s.get_parent().get_children():
		if i > 0: k.visible = on != (k == s)
		i += 1
	if on: c.z_index = 1
	else: c.z_index = 0; c.reset_size()
func folds() -> void:
	for c in get_tree().get_nodes_in_group("folding"): unfold(c, c.is_visible_in_tree() and c.get_global_rect().has_point(at_mouse / hud.scale.x))

## A small card: new (still to be answered), promised, press (being printed) or again (a reprint).
func slip(o: Dictionary, kind: String, j := {}) -> Control:
	var p := person(o.from); var c := hud.panel(Hud.PAPER); c.custom_minimum_size = Vector2(392, 232); var v := column(c, 352, 3); var top := along(v, 12)
	if o.block != "": top.add_child(picture("res://art/blocks/%s.png" % o.block, 120, 92))
	var nm := column(top, 0, 0); nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line(nm, p.name, hud.sc, 21, 210); line(nm, "%s: %s" % [o.kind, wants(o) if o.block != "" or o.ask.size() else Page.title(o.texts[0].headline)], hud.ital, 17, 210)
	match kind:
		"new": line(v, "%s. %s." % [pays(o), until_words(o.id)], null, 18, 352); line(v, "Takes %s." % takes(o), null, 18, 352); answer_row(v, o)
		"promised": line(v, "%s. Due %s." % [pays(o), led.when(j.due)], null, 18, 352); line(v, "Takes %s." % takes(o), null, 18, 352); line(v, "A broken promise costs you their goodwill.", hud.ital, 17, 352); along(v, 8).add_child(set_chip(o))
		"press": line(v, "“%s,” in the hands of %s." % [Page.title(led.text_of(o, j.tier).headline), Ledger.HAND[j.hand]], null, 18, 352); line(v, "The last sheets dry on %s night%s. You are paid then." % [Ledger.day_name(j.done), ", which is late" if j.done > j.due else ""], hud.ital, 18, 352)
		"again":
			line(v, "“%s” again: the town wants %s. For the hawkers, %s, with nothing to cut." % [Page.title(led.text_of(o, j.tier).headline), WANTS.get(led.text_of(o, j.tier).tone, "it"), Ledger.money(int(j.pay * Ledger.AGAIN.pay))], null, 18, 352)
			var h := led.free_hand(); var why := "nobody is free" if h == "" else ("short of " + led.lacks(o) if led.lacks(o) != "" else ""); var b := chip("%s prints it" % WHO[h] if h != "" and h != "you" else "Print it again", false, func(): led.reprint(j, h); after_deal(); if led.over != "": go("over")); v.add_child(b)
			if why != "": b.text += ": " + why; grey(b)
	if kind in ["new", "promised"]: pressable(c, func(): take(o)); c.mouse_entered.connect(func(): hud.words(p.name, "“%s”" % o.line, "Click to set it out.")); c.mouse_exited.connect(func(): if stage == "order": tab_words())
	return c

func tab_words() -> void:
	if tab == "orders": offers_words()
	else: hud.words("The order book", hands_line(), "Click a promised order to set it out.")

func order_book() -> void:
	tab_row(); tab_words(); var cs := []
	for q in led.promised: cs.append(slip(led.order(q.id), "promised", q))
	for j in ([] if led.on_book.is_empty() else [led.on_book]) + led.running: cs.append(slip(led.order(j.id), "press", j))
	for l in led.reprints(): cs.append(slip(led.order(l.id), "again", l))
	if cs.is_empty(): var v := big_card("The order book", 560, "", "", true); line(v, "Nothing promised and nothing on the press. An order you promise is kept here until the day it is due.", null, 22, 560)
	else: slips(cs)

## A book for the second press.
func show_book(o: Dictionary) -> void:
	var t: Dictionary = o.texts[0]; var v := big_card(Page.title(t.headline), 640, o.from); line(v, t.gist, hud.ital)
	line(v, "“%s”" % o.line, hud.ital); line(v, "%s. Takes %s." % [pays(o), takes(o)])
	line(v, "It ties up one pair of hands until it is done. A late book pays 80 in the hundred, and is minded.", null, 19)
	var bs := [["The counter", func(): open("orders")]]; var why := "You have no second press." if not "bookpress" in led.gear else ("There is a book on the second press already." if not led.on_book.is_empty() else "")
	var s := led.lacks(o); var c := led.fetch_cost(int(o.paper), int(o.ink))
	if why == "" and s != "":
		why = "You are short of %s: %s from Ezra Pell%s." % [s, Ledger.money(c), "" if led.can_pay(c) else ", and nobody will lend you that"]
		if led.can_pay(c): bs.append(["Send for %s" % s, func(): led.fetch(int(o.paper), int(o.ink)); hud.status(led); show_book(o)])
	elif why == "":
		for h in ["jm", "you"]: if led.busy(h) == "": bs.append(["Set it yourself" if h == "you" else "Give it to the journeyman", func(): led.start(o, t, h, "clean"); hud.status(led); keep(); open("book")])
		if bs.size() == 1: why = "Neither you nor a journeyman is free, and it is beyond the apprentice."
	hud.words("A book", why if why != "" else "Who shall set it?"); hud.set_buttons(bs, bs.size() > 1)

# ---------- the shop, the merchant, the books ----------

func the_shop() -> void:
	var v := big_card("", 1130, "", "", true); var cols := along(v, 40); var a := column(cols, 500, 5); var b := column(cols, 590, 7)
	head(a, "The hands")
	for h in led.hands(): var w := led.busy(h); line(a, "%s: %s." % [WHO[h], w if w != "" else "free"], null, 19, 500)
	if led.jm: line(a, "The journeyman’s wages are 2s a day, settled on Saturday: %s so far." % Ledger.money(led.wages) if led.wages else "The journeyman’s wages are 2s a day, settled on Saturday.", hud.ital, 18, 500)
	else: line(a, "A journeyman prints a sheet a day nearly as well as you, for 2s a day, work or no work, and the shop can take one more order.", hud.ital, 18, 500)
	if led.jm_leaving: line(a, "He goes when his work on the press is done.", null, 19, 500)
	elif led.jm: deal(a, "Let the journeyman go", "", led.let_go)
	else: deal(a, "Hire a journeyman", "", led.hire)
	head(a, "The bench"); line(a, "You have cut your block for today." if not led.can_cut() else "Your bench is free: one block a day.", null, 19, 500)
	line(a, "Hans Brandt has your two orders for today." if led.brandt_left() <= 0 else "Hans Brandt will cut two a day to order, for %s each." % Ledger.money(int(Ledger.BLOCK.cost)) if not led.brandt_first else "Hans Brandt will cut two a day to order, the first for %s." % Ledger.money(led.block_price()), null, 19, 500)
	head(a, "Blocks on the shelf"); var sh := HFlowContainer.new(); sh.add_theme_constant_override("h_separation", 8); a.add_child(sh)
	for k in led.shelf.keys().slice(-10): if book.blocks.has(k): sh.add_child(picture("res://art/blocks/%s.png" % k, 88, 62))
	if led.shelf.is_empty(): line(a, "None yet.", null, 19, 500)
	head(b, "Improvements")
	for g in tales.gear:
		var x: Dictionary = tales.gear[g]; var r := along(b, 14); r.add_child(picture("res://art/pops/gear%s.png" % g, 92, 88)); var t := column(r, 480, 1)
		line(t, x.name, hud.sc, 20, 480); line(t, x.note, hud.ital, 17, 480)
		if g in led.gear: line(t, "Yours.", null, 18, 480)
		else: deal(t, "Buy it from %s, %s" % [x.who, Ledger.money(x.cost)], credit(x.cost), led.get_gear.bind(g))
	hud.words("The shop", hands_line())

func pell() -> void:
	var v := big_card("Ezra Pell, paper merchant", 640, "pell", "", true)
	line(v, "“Paper from Normandy, and ink from my own boiling-house.”", hud.ital, 20)
	for i in Ledger.GOODS.size(): var g: Array = Ledger.GOODS[i]; deal(v, "%s, %s" % [g[3], Ledger.money(g[2])], credit(g[2]), led.buy.bind(i))
	head(v, "Standing order"); var so: Dictionary = led.standing
	line(v, "Each morning he brings you up to these, at 1s a ream and 8d a pot, never on credit:" if so.on else "Off. You buy it all yourself.", null, 19)
	if so.on:
		for k in [["paper", "ream"], ["ink", "pot"]]:
			var r := along(v); var less := chip("One fewer", false, func(): so[k[0]] -= 1; after_deal()); var more := chip("One more", false, func(): so[k[0]] += 1; after_deal())
			var l := hud.label(Ledger.count(int(so[k[0]]), k[1]), 20, hud.roman, Hud.INK); l.custom_minimum_size.x = 120; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(l); r.add_child(less); r.add_child(more)
			if so[k[0]] <= 0: less.text = "None already"; grey(less)
			if so[k[0]] >= Ledger.STANDING_MAX: more.text = "He carries no more"; grey(more)
	deal(v, "Stop the standing order" if so.on else "Start a standing order", "", func(): so.on = not so.on)
	hud.words("Paper and ink", "You have %s of paper and %s of ink." % [Ledger.count(led.paper, "ream"), Ledger.count(led.ink, "pot")], led.brought)

func the_books() -> void:
	var v := big_card("", 1100, "", "", true); var cols := along(v, 44); var a := column(cols, 500, 3); var b := column(cols, 540, 4)
	head(a, "This week"); began(a, led.week, led.purse); account(a, led.week)
	entry(a, "In the purse now" if led.purse >= 0 else "Owed to Mother Gilby now", Ledger.money(absi(led.purse)), hud.sc)
	entry(a, "Rent, due Saturday night", Ledger.money(-Ledger.RENT)); if led.wages: entry(a, "Wages, due Saturday night", Ledger.money(-led.wages))
	var left := led.purse - Ledger.RENT - led.wages; entry(a, "Left after that" if left >= 0 else "Still to find by then", Ledger.money(absi(left)), hud.sc)
	line(a, "Old Mother Gilby lends what the purse can’t cover, at 10 in the hundred a week. Owe her more than £1 on a Saturday night, and the bailiffs come.", hud.ital, 18, 500)
	head(b, "The town"); entry(b, "The talk about you", "%d of 100" % led.talk); entry(b, "Your name", led.name_word())
	line(b, "The talk falls by %d each morning, and by %d after a quiet day or two. At 60 Mr Hale can trace your sheets, at 80 there is a warrant, at 100 you are taken." % [Ledger.TALK.cool, Ledger.TALK.cool + Ledger.TALK.still], hud.ital, 18, 540)
	for k in led.wanted: if led.wanted[k] >= led.day: line(b, "The town is hungry for %s." % WANTS[k], null, 19, 540)
	if led.shield: line(b, "Mr Sparrow owes you a favour.", null, 19, 540)
	if led.has_flag("cursed"): line(b, "The house is cursed, or so the apprentice says.", null, 19, 540)
	head(b, "Your customers"); var by := {}
	for k in book.people:
		if not book.orders.any(func(o): return o.from == k) or (person(k).story and not k in led.met): continue
		var m: String = "Gone for good" if k in led.gone else led.mood(k); by[m] = by.get(m, []) + [person(k).name + (", who stays away because of your name" if led.pull(k) == 0.0 and not k in led.gone else "")]
	for m in ["Loyal", "Friendly", "Content", "Cool", "Angry", "Gone for good"]: if by.has(m): line(b, "%s: %s." % [m, "; ".join(by[m])], null, 18, 540)
	if led.talk >= Ledger.TALK.stages[0]: deal(b, "Burn the unsold sheets: 4s of sales lost, the talk down 15", "" if led.can_burn() else ("once a day" if led.burned == led.day else "nobody will lend you 4s"), led.burn)
	hud.words("The books", "How the shop stands.")

## What the week began with, so that the lines below it add up.
func began(v: Control, m: Dictionary, now: int) -> void:
	var s: int = now - m["in"].values().reduce(func(x, y): return x + int(y), 0) + m["out"].values().reduce(func(x, y): return x + absi(int(y)), 0)
	entry(v, "In the purse on Monday" if s >= 0 else "Owed to Mother Gilby on Monday", Ledger.money(s), null, 19)

## Money in and money out, line by line.
func account(v: Control, m: Dictionary) -> void:
	for way in ["in", "out"]: for k in m[way]: entry(v, Ledger.HEADS.get(k, k), Ledger.money(int(m[way][k]) if way == "in" else -absi(int(m[way][k]))), null, 19)

# ---------- delivery ----------

## The account of a delivered sheet, as the web game gives it.
func tally(f: Dictionary) -> void:
	clear_front(); var o: Dictionary = f.order; var t: Dictionary = f.text; var p := person(o.from); var is_book: bool = o.get("book", false)
	var c := hud.panel(Hud.PAPER); c.position = Vector2(36, 66); front.add_child(c); var v := column(c, 700, 3); var top := along(v, 16)
	if p.face: top.add_child(face(o.from, 78))
	var nm := column(top, 600, 0); line(nm, p.name, hud.sc, 24, 600); line(nm, "“%s”" % Talk.verdict(p, o.from, t.tier, f.quality), hud.ital, 20, 600)
	var much: bool = f.job.pic.get("worn", []).size() + f.job.pic.get("seen", {}).get("over", []).size() + f.because.size() > 3   # with much to tell, it is told smaller
	var row := func(a: String, b: String) -> void:
		var r := along(v, 14); var l := hud.label(a, 17 if much else 19, hud.sc, Hud.INK); l.custom_minimum_size.x = 120; r.add_child(l); line(r, b, null, 17 if much else 19, 680 if much else 566)
	if f.job.done > f.job.start: row.call("On the press", "Begun on %s, dry on %s night.%s" % [Ledger.day_name(f.job.start), Ledger.day_name(f.job.done), " Late, so it pays 80 in the hundred." if f.late else ""])
	row.call("The words", "%s: %s" % [t.tier.capitalize(), Page.title(t.headline)])
	if is_book: row.call("The picture", "A book needs no woodcut.")
	elif o.ask.size(): picture_rows(row, f)
	else: row.call("The picture", "%s, and just the thing.%s" % [book.blocks[o.block].name[0].to_upper() + book.blocks[o.block].name.substr(1), (" The town has seen it too often: %d in the hundred less." % int(round(f.job.pic.get("seen", {}).get("cut", 0.0) * 100))) if f.job.pic.get("seen", {}).get("cut", 0.0) > 0 else ""])
	var how: String = {clean = "Black and even.", pale = "Pale, so it pays 85 in the hundred.", spoiled = "Spoiled, so it pays half."}[f.quality]
	row.call("Printed", {you = "By your own hand. ", boy = "By the apprentice, for 85 in the hundred. ", jm = "By the journeyman, for 95 in the hundred. "}[f.hand] + how)
	row.call("Paid", Ledger.money(f.pay))
	row.call("Talk", ("+%d. " % f.talk if f.talk > 0 else ("−%d. It quiets the town. " % -f.talk if f.talk < 0 else "Nobody will talk about it. ")) + "It stands at %d of 100: %s." % [f.talk_now, Ledger.TALK.names[led.stage()].to_lower()])
	row.call("Goodwill", "%s%s. Now %s." % ["Pleased" if f.goodwill > 0 else ("Displeased" if f.goodwill < 0 else "Satisfied"), ": " + "; ".join(f.because) if f.because.size() else "", f.mood.to_lower()])
	row.call("Your name", "%s%s." % [f.name_word, ", a little worse" if f.name > 0 else (", a little better" if f.name < 0 else (", no better: the trade remembers your last hot sheet" if f.tried < 0 else ""))])
	row.call("Purse", Ledger.money(f.purse) if f.purse >= 0 else Ledger.money(-f.purse) + " owed")
	hud.words("Delivered", Talk.thesis(t, is_book, led.over != "", led.box.body_before(f.job.pic.base, o.from) if o.ask.size() and f.job.pic.missing.is_empty() else "", f.job.pic.get("fit", 1.0) < 1.0))

func on_the_press(o: Dictionary, t: Dictionary, h: String) -> void:
	clear_front(); var c := hud.panel(Hud.PAPER); c.position = Vector2(40, 84); front.add_child(c); var v := column(c, 520); var done := led.day + int(o.days) - 1
	v.add_child(hud.label("Still on the press", 28, hud.sc, Hud.INK)); line(v, "%s pulled the first of “%s.” A picture this big is two days’ work: the last sheets will be dry on %s night." % ["You have" if h == "you" else WHO[h] + " has", Page.title(t.headline), Ledger.day_name(mini(done, Ledger.LAST))], null, 21, 520)
	line(v, "%s pays when they are, and only then will the town see it and talk." % person(o.from).name, null, 21, 520)
	hud.words("Hung up to dry", "The first sheets are on the line.")

# ---------- the end of the day ----------

func shut() -> void:
	var bs := [["The counter", open.bind("orders")], ["Shut the shop", close_up]]; var h := led.free_hand()
	if h == "" and led.promised.all(func(q): return q.due > led.day): close_up(); return
	clear_front(); var due: Array = led.promised.filter(func(q): return q.due <= led.day)
	var a := "%s has not printed today." % WHO[h] if h != "you" else "You have not printed today."; if h == "": a = "The day’s printing is done."
	if due.size(): a = "You promised %s a sheet for today, and it is not printed." % person(led.order(due[0].id).from).name
	hud.words("Shut the shop?", a, "Whoever wanted an answer today will go elsewhere, and mind it." if led.offers.any(func(q): return q.until <= led.day) else ""); hud.set_buttons(bs)

func close_up() -> void:
	if busy: return
	stage = "closing"; hud.step(-1); var c := led.close(); hud.status(led); later = []
	for f in c.done: later.append(func(): tally(f); hud.title.text = "The last sheets are dry")
	if c.report.is_empty() and not lesson: later.append(day_done)
	if not c.report.is_empty():
		var pick: Array = led.box.saturday_bag() if led.over == "" and not lesson else []
		if pick.size(): later.append(bag.bind(pick, c.report))   # he comes before the week is reckoned up
		later.append(reckoning.bind(c.report))
	set_view("order"); go_on()

func go_on() -> void:
	if later.size(): var said = later.pop_front().call(); hud.set_buttons([[said if said is String else ("Go on" if later.size() or led.over != "" else "Go to bed"), go_on]])
	elif led.over != "": go("over")
	else: to_bed()

## What the day came to, before the candle goes out.
func day_done() -> void:
	var v := big_card("%s’s work" % today(), 600); var l := led.log.filter(func(x): return x.day == led.day)
	for x in l: entry(v, "%s, %s" % [Page.title(led.text_of(led.order(x.id), x.tier).headline).left(44), Ledger.HAND[x.hand]], Ledger.money(x.pay))
	for j in led.running + ([] if led.on_book.is_empty() else [led.on_book]): entry(v, "%s, still on the press" % Page.title(led.text_of(led.order(j.id), j.tier).headline).left(40), "dry %s" % Ledger.day_name(j.done))
	if v.get_child_count() == 1: line(v, "Nothing was printed.", null, 21, 600)
	entry(v, "In the purse" if led.purse >= 0 else "Owed to Mother Gilby", Ledger.money(absi(led.purse)), hud.sc); entry(v, "The talk", "%d of 100" % led.talk, hud.sc)
	var n := Ledger.DAYS - 1 - led.day % Ledger.DAYS; hud.words("The day is done", "Rent is due in %s." % Ledger.count(n, "day"), "")

func reckoning(r: Dictionary) -> void:
	snd.play("wood", 0.6, -4); var v := big_card("Saturday night: week %d" % r.week, 1060); var cols := along(v, 44); var a := column(cols, 500, 3); var b := column(cols, 510, 3)
	hud.rent_l.visible = false; began(a, r, r.purse); account(a, r); entry(a, "In the purse" if r.purse >= 0 else "Owed to Mother Gilby", Ledger.money(absi(r.purse)), hud.sc)
	head(b, "What you printed")
	for l in r.sheets: entry(b, "%s, %s" % [Page.title(led.text_of(led.order(l.id), l.tier).headline).left(38), Ledger.HAND[l.hand]], Ledger.money(l.pay), null, 18)
	if r.sheets.is_empty(): line(b, "Nothing.", null, 19, 510)
	entry(b, "Your name", r.name + (", worse than last week" if r.better > 0 else (", better than last week" if r.better < 0 else "")), hud.sc, 19); entry(b, "The talk", "%d of 100" % r.talk, hud.sc, 19)
	hud.words("The week’s account", "The rent is paid." if r.purse >= 0 else ("Mother Gilby lends the rest, and will want it back." if led.over == "" else "That is more than Mother Gilby will bear."), "Over £1 owed on a Saturday night brings the bailiffs. Tomorrow is the Sabbath, and the shop stays shut." if led.over == "" else "")

func enter_over() -> void:
	Shelf.put(""); hud.step(-1); hud.hide_reading(); hud.status(led)
	var e: Array = Talk.END[led.over]; var v := big_card(e[0], 640, "", e[2])
	line(v, Talk.TAKEN[led.why] if led.over == "arrested" else e[1])
	var by := func(h: String) -> int: return led.log.filter(func(l): return l.hand == h).size()
	entry(v, "Sheets and books printed", str(led.log.size())); entry(v, "By you, the apprentice, the journeyman", "%d, %d, %d" % [by.call("you"), by.call("boy"), by.call("jm")])
	var ti := func(k: String) -> int: return led.log.filter(func(l): return l.tier == k).size()
	entry(v, "Plain, sensational, inflammatory", "%d, %d, %d" % [ti.call("plain"), ti.call("sensational"), ti.call("inflammatory")])
	for k in ["in", "out"]: entry(v, "Money in, all season" if k == "in" else "Money out", Ledger.money(led.season[k].values().reduce(func(x, y): return x + absi(int(y)), 0)))
	entry(v, "In the purse" if led.purse >= 0 else "Owed to Mother Gilby", Ledger.money(absi(led.purse)), hud.sc); entry(v, "Your name", led.name_word())
	hud.words("The end", "That is as far as the game goes for now." if led.over == "season" else "The shop is shut.")
	hud.set_buttons([["Begin again", func(): go("start")]])

# ---------- the morning ----------

func morning() -> void:
	hud.week(led.week_no())
	if led.over != "": go("over")
	elif news.size(): go("news")
	else: go("order")

## Whoever has something to say to you, one after another. A story waits for your answer.
func enter_news() -> void:
	hud.step(-1); hud.hide_reading(); hud.status(led); var n: Dictionary = news.pop_front(); var tale: Dictionary = n.tale
	var v := big_card(n.title if n.title != "" else person(n.who).name if n.who != "" else "", 620 if n.art != "" else 660, n.who, n.art); line(v, n.text, null, 21, 620)
	for t in n.tally: line(v, t, hud.ital, 20, 620)
	if n.who == "hale": snd.play("knock", 1.6, -4)
	hud.words("%s morning" % today(), Talk.MORNING[night] if night != "" else ""); night = ""
	if tale.is_empty(): hud.set_buttons([["Go on", next_news]]); return
	hud.words(tale.get("thread", "The shop"), "What will you do?")
	for c in led.choices(tale):
		var why := led.cant(tale, c); var r := along(v, 14); var b := chip(c.label, false, choose.bind(tale, c)); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(b)
		var owe := led.on_credit(c); line(r, why if why != "" else (c.note + (" " + owe if owe != "" else "")).strip_edges(), hud.ital, 18, 600 - b.get_combined_minimum_size().x)
		if why != "": grey(b)

func choose(tale: Dictionary, c: Dictionary) -> void:
	var then := led.apply(c.effect, "story" if tale.has("who") else "luck"); hud.status(led)
	var v := big_card(tale.title, 620, "", tale.art); line(v, then if then != "" else "So be it.", null, 21, 620)
	for t in led.said: line(v, t, hud.ital, 20, 620)
	hud.words(tale.get("thread", "The shop"), ""); hud.set_buttons([["Go on", next_news]])

func next_news() -> void:
	if led.over != "": go("over")
	elif news.size(): go("news")
	else: hud.week(led.week_no()); go("order")
