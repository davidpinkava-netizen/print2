extends "res://scripts/main.gd"
## The day's work: three orders come in, you take one, choose its words and its page, cut the block, and the shop prints it.
## The hand-played printing is retired to main.gd, whose camera and machinery this uses.

const ODDS := {clean = 0.80, pale = 0.17, spoiled = 0.03}
const TIERS := {plain = "Plain", sensational = "Sensational", inflammatory = "Inflammatory"}
const CUTS := 5
const MAP := 128

var book: Dictionary          # orders, people, blocks
var led: Ledger               # the books of the shop
var news := []
var borders: Dictionary
var page: Page
var day: int:
	get: return led.day
var offers := []
var order := {}
var text := {}
var way := "under"
var border := ""
var shelf: Dictionary:        # blocks already cut
	get: return led.shelf
var quality := "clean"
var fault := ""
var rng := RandomNumberGenerator.new()
var front: Control            # the cards over the room
var setting_out := 0
var block: Node3D
var block_m: ShaderMaterial
var block_size := Vector2.ZERO
var cut_img: Image
var cut_tex: ImageTexture
var spots := []
var cuts := 0
var next_cut := false
var knife: Node3D
var marks: Control
var skip: Button
var want_ink := PackedFloat32Array()
var want_press := PackedFloat32Array()
var last_hung: Node3D
var lesson := false           # the first job, with the apprentice at your elbow
var learnt := 0               # how much of the page he has shown you
var hand: Label               # points at the button he means
var hand_at: Control
var dream: Dream
var candle := 1.0
var room_lights := []
var night: String:
	get: return led.night
	set(x): led.night = x              # how the night went, told in the morning

func _ready() -> void:
	rng.randomize(); Engine.time_scale = 1.0
	book = JSON.parse_string(FileAccess.get_file_as_string("res://data/orders.json"))
	led = Ledger.new(book); led.rng.randomize()
	borders = JSON.parse_string(FileAccess.get_file_as_string("res://data/borders.json"))
	VIEWS.order = VIEWS.room; VIEWS.inking = VIEWS.ink; VIEWS.pulling = VIEWS.pull; VIEWS.reading = VIEWS.peel; VIEWS.hanging = VIEWS.wait
	VIEWS.compose = [Vector3(196, 176, 214), Vector3(226, 84, 96), 56.0, Vector3(188, 118, 106)]
	VIEWS.cut = VIEWS.lock
	plate = Plate.new(); add_child(plate)
	cam = plate.cam; cam.make_current(); light = plate.lights()
	shop = Shop.new(); add_child(shop)
	hud = Hud.new(); hud.STEPS = ["Order", "Set out", "Cut", "Print", "Hang up"]; add_child(hud)
	hud.copy_card.visible = false
	snd = Sounds.new(); add_child(snd); snd.recordings()
	page = Page.new(); add_child(page)
	ink.resize(GW * GH); pressure.resize(GW * GH); want_ink.resize(GW * GH); want_press.resize(GW * GH)
	ink_tex = map_tex(ink); press_tex = map_tex(pressure)
	shop.forme_m.set_shader_parameter("ink_map", ink_tex)
	var m2 := ShaderMaterial.new(); m2.shader = preload("res://shaders/sheet2d.gdshader")
	m2.set_shader_parameter("paper_tex", preload("res://art/paper.png"))
	hud.sheet_rect.material = m2; hud.sheet_rect.texture = press_tex
	shop.open_tympan(1); shop.open_frisket(1); seat_bar(); seat_carriage()
	shop.forme.visible = false; shop.tub.visible = false
	make_knife()
	marks = Control.new(); marks.set_anchors_preset(Control.PRESET_FULL_RECT); marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marks.draw.connect(draw_marks); hud.root.add_child(marks)
	front = Control.new(); front.set_anchors_preset(Control.PRESET_FULL_RECT); front.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.root.add_child(front)
	for k in ["news", "over", "reckoning"]: VIEWS[k] = VIEWS.room
	VIEWS.start = VIEWS.room; view = "start"; eye = VIEWS.start[0]; facing = aim(VIEWS.start); from_eye = eye; from_facing = facing
	place_camera(0.0, true)
	hand = hud.label("☞", 46, hud.roman); hand.add_theme_color_override("font_outline_color", Hud.INK); hand.add_theme_constant_override("outline_size", 12)
	hand.visible = false; hud.root.add_child(hand)
	go("start")
	if "to-bed" in OS.get_cmdline_user_args(): straight_to_bed()

# ---------- 0. the first morning ----------

func enter_start() -> void:
	hud.step(-1)
	var old := Ledger.new(book); var kept := old.unpack(Shelf.take())
	hud.hung.text = "" if kept else today()
	if kept:
		hud.words("The shop is yours", "It is %s of week %d, and there is %s in the purse." % [Ledger.day_name(old.day), old.week_no() + 1, Ledger.money(old.purse) if old.purse > 0 else "nothing"], "The game keeps your place every morning. Beginning again gives it up.")
		hud.set_buttons([["Begin again", begin_again], ["Carry on", func(): led = old; led.rng.randomize(); hud.status(led); go("order")]])
	else: begin_again()

func begin_again() -> void:
	hud.words("The shop is yours", "London, 1647. A press, a case of type, and an apprentice who knows the trade. The rent is 24s, every Saturday.", "Your first job can be a lesson, a few minutes long. Only the witchfinder’s Devil sheet brings a dream so far.")
	hud.set_buttons([["I know the work", begin.bind(false)], ["Show me the work", begin.bind(true)]])

func begin(learn: bool) -> void:
	lesson = learn; learnt = 0
	led = Ledger.new(book); led.rng.randomize()
	if learn: led.offers = [{id = "love-ballad", until = 0}]; led.seen["love-ballad"] = 0
	else: led.fill()
	hud.status(led); go("order")

func teach(what: String) -> void:
	if lesson: hud.words("The apprentice", "“%s”" % Talk.LESSON[what])

## The hand stands before the last button in the bar, the one to press.
func point_at_button() -> void:
	hand_at = null
	for b in hud.buttons.get_children(): if not b.is_queued_for_deletion(): hand_at = b

func clear_front() -> void:
	for c in front.get_children(): front.remove_child(c); c.queue_free()

func point() -> void:
	var on := false
	if stage == "cut" and not busy: on = near_px(spot_at(cuts)) < 44 if cuts < spots.size() else false
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if on else Input.CURSOR_ARROW)

func person(id: String) -> Dictionary: return book.people[id]
func today() -> String: return Ledger.day_name(day)

func face(id: String, size: float) -> Control:
	var t := TextureRect.new()
	t.custom_minimum_size = Vector2(size, size); t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; t.clip_contents = true
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if person(id).face:
		t.texture = load("res://art/faces/%s.png" % id)
		t.material = in_ink()
	return t

func in_ink() -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/face.gdshader")
	m.set_shader_parameter("paper_tex", preload("res://art/paper.png")); return m

func wrapped(l: Label, w := 0.0) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if w > 0: l.custom_minimum_size.x = w
	return l

# ---------- 1. the orders ----------

func enter_order() -> void:
	hud.step(0); clear_front(); hud.hide_reading(); hud.status(led)
	offers = led.offers.map(func(q): return led.order(q.id))
	if not lesson: Shelf.put(led.pack())
	show_offers()

func show_offers() -> void:
	clear_front()
	hud.words("%s morning" % today(), (Talk.MORNING[night] + " " if night != "" else "") + "There is time for one sheet today.", "Click the order you want to take.")
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 22)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.set_anchors_preset(Control.PRESET_FULL_RECT); row.offset_top = 64; row.offset_bottom = -114
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE; front.add_child(row)
	for o in offers: row.add_child(order_card(o))
	if lesson: teach("order")
	else: hud.set_buttons([["Print nothing", lie_low], ["The books", the_books], ["Paper and ink", pell.bind(show_offers)]], false)

## A card in the middle of the room, with a heading. Returns the box its words go in.
func big_card(head: String, wide := 640.0, who := "") -> VBoxContainer:
	clear_front()
	var mid := CenterContainer.new(); mid.set_anchors_preset(Control.PRESET_FULL_RECT); mid.offset_top = 60; mid.offset_bottom = -112; mid.mouse_filter = Control.MOUSE_FILTER_IGNORE; front.add_child(mid)
	var c := hud.panel(Hud.PAPER); mid.add_child(c)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 20); c.add_child(row)
	if who != "" and person(who).face: row.add_child(face(who, 150))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); v.custom_minimum_size.x = wide; row.add_child(v)
	v.add_child(hud.label(head, 30, hud.sc, Hud.INK))
	return v

func line(v: Control, t: String, f: Font = null, size := 22, wide := 640.0) -> void: v.add_child(wrapped(hud.label(t, size, f if f else hud.roman, Hud.INK), wide))

## One line of an account: what it was on the left, the money on the right.
func entry(v: Control, what: String, d: String, f: Font = null) -> void:
	var r := HBoxContainer.new(); v.add_child(r)
	var a := hud.label(what, 22, f if f else hud.roman, Hud.INK); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(a)
	r.add_child(hud.label(d, 22, f if f else hud.roman, Hud.INK))

func pell(back: Callable) -> void:
	var v := big_card("Ezra Pell, paper merchant", 640, "pell")
	line(v, "“Paper from Normandy, and ink from my own boiling-house.”", hud.ital)
	line(v, "Every sheet you print takes a ream of paper and a pot of ink.")
	for i in Ledger.GOODS.size():
		var g: Array = Ledger.GOODS[i]; var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 14); v.add_child(r)
		var b := chip("%s, %s" % [g[3], Ledger.money(g[2])], false, func(): led.buy(i); snd.play("wood", 1.4, -8); hud.status(led); if not lesson: Shelf.put(led.pack()); pell(back))
		b.disabled = not led.can_buy(i); r.add_child(b)
		if b.disabled: b.add_theme_color_override("font_disabled_color", Hud.INK); b.add_theme_stylebox_override("disabled", StyleBoxEmpty.new()); r.add_child(hud.label("Your purse can’t cover it" if g[1] > 1 else "He won’t trust you for more", 19, hud.ital, Hud.INK))
	if led.purse < 12: line(v, "He will trust you for up to 3s, until your next sheet is paid for.", hud.ital, 19)
	var s := led.short_of()
	hud.words("Paper and ink", "You have %s of paper and %s of ink." % [count(led.paper, "ream"), count(led.ink, "pot")], "You can’t print without %s." % s if s != "" else "")
	hud.set_buttons([["Done", back]])

func count(n: int, what: String) -> String: return "no %ss" % what if n < 1 else ("one " + what if n == 1 else "%d %ss" % [n, what])

func the_books() -> void:
	var v := big_card("The books", 880)
	var cols := HBoxContainer.new(); cols.add_theme_constant_override("separation", 44); v.add_child(cols)
	var a := VBoxContainer.new(); a.custom_minimum_size.x = 410; cols.add_child(a); var b := VBoxContainer.new(); b.custom_minimum_size.x = 426; cols.add_child(b)
	a.add_child(hud.label("This week", 23, hud.sc, Hud.INK))
	entry(a, "Sheets sold", Ledger.money(led.week.sheets)); entry(a, "Paper and ink", Ledger.money(-int(led.week.stock)))
	if led.week.fines: entry(a, "Fines", Ledger.money(-int(led.week.fines)))
	if led.week.burned: entry(a, "Sheets burned", Ledger.money(-int(led.week.burned)))
	entry(a, "Rent, due Saturday night", Ledger.money(-Ledger.RENT - led.arrears)); entry(a, "In the purse now", Ledger.money(led.purse), hud.sc)
	b.add_child(hud.label("The town", 23, hud.sc, Hud.INK))
	entry(b, "The talk about you", "%d of 100" % led.talk); entry(b, "Your name", led.name_word())
	line(b, "The talk falls by %d each morning, and by %d after a day of sober work or none. At 60 Mr Hale can trace your sheets, at 80 there is a warrant, at 100 you are taken." % [Ledger.TALK.cool, Ledger.TALK.cool + Ledger.TALK.still], hud.ital, 18, 426)
	line(b, "Sober customers pay more to a good name, and stay away from a bad one.", hud.ital, 18, 426)
	v.add_child(hud.label("What your customers think of you", 23, hud.sc, Hud.INK))
	var by := {}
	for k in book.people: if not k in ["hale", "pell"]: var m: String = "Gone for good" if k in led.gone else led.mood(k); by[m] = by.get(m, []) + [person(k).name]
	for m in ["Loyal", "Friendly", "Content", "Cool", "Angry", "Gone for good"]: if by.has(m): line(v, "%s: %s." % [m, ", ".join(by[m])], null, 19, 880)
	var bs := [["Back to the orders", show_offers]]
	if led.talk >= Ledger.TALK.stages[0]:
		var why := "" if led.can_burn() else ("You burned what you had this morning." if led.burned == led.day else "You can’t burn 4s of stock with less than 4s in the purse.")
		hud.words("The books", "Unsold copies can go on the kitchen fire: 4s of sales lost, and the talk falls by 15.", why if why != "" else "Once a day.")
		if led.can_burn(): bs.push_front(["Burn them", func(): led.burn(); snd.play("paper", 0.6); hud.status(led); Shelf.put(led.pack()); the_books()])
	else: hud.words("The books", "How the shop stands.")
	hud.set_buttons(bs)

func lie_low() -> void:
	clear_front()
	hud.words("Print nothing today?", "Nothing comes in, no paper is used, and the talk falls by %d in the morning." % (Ledger.TALK.cool + (Ledger.TALK.still if led.last_hot < led.day else 0)), "Orders that run out today go elsewhere, and their customers mind.")
	hud.set_buttons([["Back to the orders", show_offers], ["Shut the shop", func(): order = {}; close_up()]])

func wait_words(o: Dictionary) -> String:
	var left: int = led.offers.filter(func(q): return q.id == o.id)[0].until - led.day
	if left < 1: return "Today only"
	return "Waits until %s%s" % ["" if (led.day + left) / 6 == led.week_no() else "next ", Ledger.day_name(led.day + left)]

func pays(o: Dictionary) -> String:
	var ps: Array = o.texts.map(func(t): return led.forecast(o, t).pay); var lo: int = ps.min(); var hi: int = ps.max()
	return "Pays %s" % Ledger.money(lo) if lo == hi else "Pays %s to %s" % [Ledger.money(lo), Ledger.money(hi)]

func order_card(o: Dictionary) -> Control:
	var p := person(o.from)
	var c := hud.panel(Hud.PAPER); c.custom_minimum_size = Vector2(372, 0); c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_STOP; c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(v)
	var top := HBoxContainer.new(); top.add_theme_constant_override("separation", 14); top.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(top)
	if p.face: top.add_child(face(o.from, 84))
	var nm := VBoxContainer.new(); nm.add_theme_constant_override("separation", 0); nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL; nm.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.add_child(nm)
	nm.add_child(wrapped(hud.label(p.name, 23, hud.sc, Hud.INK), 200)); nm.add_child(wrapped(hud.label(p.trade, 17, hud.ital, Hud.INK), 200))
	v.add_child(wrapped(hud.label("“%s”" % o.line, 18, hud.ital, Hud.INK), 332))
	var pic := TextureRect.new(); pic.texture = load("res://art/blocks/%s.png" % o.block); pic.material = in_ink()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var ratio := float(pic.texture.get_width()) / pic.texture.get_height()
	pic.custom_minimum_size = Vector2(136 * ratio, 136) if ratio < 2.4 else Vector2(332, 332 / ratio); pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(pic)
	v.add_child(wrapped(hud.label("%s: %s%s" % [o.kind, book.blocks[o.block].name, ". The block is on your shelf" if shelf.has(o.block) else ""], 18, hud.sc, Hud.INK), 332))
	v.add_child(wrapped(hud.label("%s. %s." % [pays(o), wait_words(o)], 19, hud.roman, Hud.INK), 332))
	c.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and stage == "order": take(o))
	c.mouse_entered.connect(func(): c.add_theme_stylebox_override("panel", hud.style(Hud.PAPER, 3)); c.material = null)
	c.mouse_exited.connect(func(): c.add_theme_stylebox_override("panel", hud.style(Hud.PAPER)); c.material = hud.card())
	return c

func take(o: Dictionary) -> void:
	order = o; text = o.texts[0]; way = "under"; border = ""
	snd.play("paper")
	go("compose")

# ---------- 2. setting out the sheet ----------

func enter_compose() -> void:
	hud.step(1); clear_front(); hud.hide_reading()
	if lesson: teach("words")
	else: compose_buttons()
	for m in ["ink_map", "press_map"]: hud.sheet_rect.material.set_shader_parameter(m, even_map())
	hud.sheet_rect.material.set_shader_parameter("wet", 0.5); hud.sheet_rect.material.set_shader_parameter("shift", Vector2.ZERO)
	hud.sheet_rect.anchor_left = 0.76; hud.sheet_rect.anchor_right = 0.76
	choices(); redo()

func compose_buttons() -> void:
	var s := led.short_of()
	if s != "": hud.set_buttons([["Other orders", back_to_orders], ["Buy %s" % s, pell.bind(func(): go("compose"))]])
	else: hud.set_buttons([["Other orders", back_to_orders], ["Print it" if shelf.has(order.block) else "Cut the block", begin_cut]])
	weigh()

## What these words will do, said before you choose them.
func weigh() -> void:
	if lesson: return
	var f := led.forecast(order, text); var s := led.short_of(); var p := person(order.from)
	var after := led.talk + int(f.talk)
	var law := "" if f.talk <= 0 else (" That is past bearing: Mr Hale will come for you." if after >= Ledger.TALK.arrest else (" That is enough for a warrant." if after - Ledger.TALK.cool >= Ledger.TALK.stages[2] else (" That is enough for Mr Hale to ask questions." if after - Ledger.TALK.cool >= Ledger.TALK.stages[1] and led.stage() < 2 else "")))
	var a := "%s %s these words. " % ["She" if p.she else "He", "will like" if f.liked else ("won’t like" if f.disliked else "will take")]
	a += "The talk stays at %d." % led.talk if f.talk == 0 else "The talk goes from %d to %d." % [led.talk, clampi(after, 0, 100)]
	var n := "Your name %s." % ("suffers" if f.name >= 10 else ("suffers a little" if f.name > 0 else ("mends a little" if f.name < 0 else "stays as it is")))
	hud.words("Set out the sheet", a, "You have no %s left to print it with." % s.replace(" or ", " and no ") if s != "" else n + law)

func back_to_orders() -> void:   # the same three people are still waiting
	stage = "order"; hud.hide_reading(); clear_front(); hud.set_buttons([]); hud.step(0)
	set_view("order"); show_offers()

func even_map() -> ImageTexture:
	var a := PackedFloat32Array(); a.resize(GW * GH); a.fill(1.0); return map_tex(a)

func choices() -> void:
	clear_front()
	var c := hud.panel(Hud.PAPER); c.position = Vector2(36, 74); c.custom_minimum_size = Vector2(660, 0); front.add_child(c)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); c.add_child(v)
	v.add_child(hud.label("The words", 24, hud.sc, Hud.INK))
	for t in order.texts: v.add_child(text_row(t))
	if lesson and learnt < 1: return
	v.add_child(hud.label("The page", 24, hud.sc, Hud.INK))
	var row := HFlowContainer.new(); v.add_child(row)
	for w in Page.WAYS: row.add_child(chip(w[1], way == w[0], func(): way = w[0]; shown(2); choices(); redo()))
	if lesson and learnt < 2: return
	v.add_child(hud.label("Round it", 24, hud.sc, Hud.INK))
	row = HFlowContainer.new(); v.add_child(row)
	row.add_child(chip("Nothing", border == "", func(): border = ""; shown(3); choices(); redo()))
	for b in borders: row.add_child(chip(borders[b].name, border == b, func(): border = b; shown(3); choices(); redo()))

## A choice made in the lesson brings the next one.
func shown(n: int) -> void:
	if not lesson or n != learnt + 1: return
	learnt = n; teach(["words", "page", "round", "set"][n])
	if n == 3: hud.set_buttons([["Cut the block", begin_cut]]); point_at_button()

func dress(b: Button, on: bool, size: int, f: Font, pad := 8) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", f); b.add_theme_font_size_override("font_size", size)
	for st in ["normal", "hover", "pressed"]:
		var dark := on   # dark is chosen and nothing else is; under the mouse the edge thickens
		b.add_theme_stylebox_override(st, hud.style(Hud.INK if dark else Hud.PAPER, 4 if st == "hover" else 2, pad))
		b.add_theme_color_override("font_color" if st == "normal" else "font_%s_color" % st, Hud.PAPER if dark else Hud.INK)

func chip(t: String, on: bool, f: Callable) -> Button:
	var b := Button.new(); b.text = t; dress(b, on, 19, hud.roman, 6)
	b.pressed.connect(func(): snd.play("tick", 1.0, -8); f.call()); return b

func text_row(t: Dictionary) -> Control:
	var on: bool = t.tier == text.tier
	var b := Button.new(); dress(b, on, 19, hud.sc); b.custom_minimum_size = Vector2(620, 86)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -2); v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 14; v.offset_right = -140; v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v)
	var ls := [hud.label("%s: %s" % [TIERS[t.tier], Page.title(t.headline)], 20, hud.sc), wrapped(hud.label(t.gist, 18, hud.ital), 470)]
	var f := led.forecast(order, t)
	var m := VBoxContainer.new(); m.mouse_filter = Control.MOUSE_FILTER_IGNORE; m.add_theme_constant_override("separation", -2); m.set_anchors_preset(Control.PRESET_FULL_RECT); m.offset_left = 490; m.offset_right = -12; m.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(m)
	var money := [hud.label("Pays %s" % Ledger.money(f.pay), 20, hud.roman), hud.label("Talk +%d" % f.talk if f.talk > 0 else ("Talk −%d" % -f.talk if f.talk < 0 else "No talk"), 18, hud.ital)]
	for l in money: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; m.add_child(l)
	ls.append_array(money)
	var tint := func(dark: bool): for l in ls: l.add_theme_color_override("font_color", Hud.PAPER if dark else Hud.INK)
	for l in ls.slice(0, 2): v.add_child(l)
	tint.call(on)
	b.pressed.connect(func(): text = t; shown(1); snd.play("tick", 1.0, -8); choices(); redo(); weigh())
	return b

func redo() -> void:
	setting_out += 1; var mine := setting_out
	var t: ImageTexture = await page.set_out(order, text, way, border)
	if mine != setting_out: return
	art_tex = t
	shop.forme_m.set_shader_parameter("art", t); hud.sheet_rect.material.set_shader_parameter("art", t)
	hud.sheet_rect.visible = stage == "compose"

func begin_cut() -> void:
	if busy or led.short_of() != "": return
	busy = true; hud.set_buttons([]); led.use_stock(); hud.status(led)
	while art_tex == null: await get_tree().process_frame
	clear_front(); hud.hide_reading()
	setting_out += 1
	art_tex = await page.set_out(order, text, way, border)   # what you saw last is what is printed
	shop.forme_m.set_shader_parameter("art", art_tex); hud.sheet_rect.material.set_shader_parameter("art", art_tex)
	lay_block()
	go("cut")

# ---------- 3. cutting ----------

func make_knife() -> void:
	knife = Wood.group(shop, 262, 82, 150)
	var steel := Wood.mat({square = true, tone = 0.7, lo = 0.05})
	var h := Wood.cyl(knife, 0.75, 0.5, 9, Wood.mat({wood = true, tone = 1.1}), 0, 8.5, 0, 14); h.name = "handle"
	Wood.cyl(knife, 0.55, 0.55, 0.8, steel, 0, 4.1, 0, 14)
	Wood.cyl(knife, 0.42, 0.05, 4.0, steel, 0, 2.0, 0, 8)
	knife.rotation = Vector3(PI / 2, 0.7, 0)

func lay_block() -> void:
	if block: block.queue_free()
	var r := page.pic_rect
	block_size = Vector2(r.size.x * Shop.PAGE.x, r.size.y * Shop.PAGE.y)
	block = Wood.group(shop, 240, 80, 122)
	Wood.box(block, block_size.x, 2.3, block_size.y, shop.oak, 0, 1.15, 0)
	block_m = Wood.mat({shader = preload("res://shaders/block.gdshader"), wood = true, tone = 0.8, ang = 0.0, wob = 0.3})
	block_m.set_shader_parameter("art", load("res://art/blocks/%s.png" % order.block))
	block_m.set_shader_parameter("relief", load("res://art/relief/%s.png" % order.block)); block_m.set_shader_parameter("size_cm", block_size)
	cut_img = Image.create(MAP, MAP, false, Image.FORMAT_L8)
	if shelf.has(order.block): cut_img.fill(Color.WHITE)
	cut_tex = ImageTexture.create_from_image(cut_img)
	block_m.set_shader_parameter("cut_map", cut_tex)
	Wood.plane(block, block_size.x, block_size.y, block_m, 0, 2.36, 0)
	shop.forme.visible = false; shop.mallet.position = Vector3(284, 84, 142) * Wood.CM
	# the camera comes as near as the block is small
	var big := maxf(block_size.x / 1.55, block_size.y)
	var off := Vector3(-3, 34, 26).normalized() * (big * 1.17 + 12.0)
	VIEWS.cut = [Vector3(240, 82, 122) + off, Vector3(240, 80, 122.6), 46.0, Vector3(214, 108, 108)]

func enter_cut() -> void:
	hud.step(2); cuts = 0; next_cut = false
	spots = [Vector2(0.20, 0.27), Vector2(0.80, 0.24), Vector2(0.50, 0.50), Vector2(0.19, 0.76), Vector2(0.80, 0.77)]
	if shelf.has(order.block):
		busy = true
		hud.words("The block", "You cut this one before: %s. It comes down from the shelf." % book.blocks[order.block].name)
		show_skip()
		await get_tree().create_timer(1.6).timeout
		into_forme(); return
	say_cut()

func say_cut() -> void:
	hud.words("Cut the block", "Cut away the wood at each mark. What you leave standing takes the ink." if cuts == 0 else "Cut %d of %d. On to the next mark." % [cuts, CUTS], "The picture is drawn on the wood the wrong way round, so that it prints the right way.")
	if cuts < 2: teach("cut" if cuts == 0 else "cut1")

func spot_at(i: int) -> Vector3:
	return Vector3(240, 82.4, 122) + Vector3((spots[i].x - 0.5) * block_size.x, 0, (spots[i].y - 0.5) * block_size.y) if i < spots.size() else Vector3(0, -999, 0)

func draw_marks() -> void:
	if stage != "cut" or shelf.has(order.block) or moving(): return
	for i in range(cuts + (1 if busy else 0), spots.size()):
		var p := cam.unproject_position(spot_at(i) * Wood.CM); var now := i == cuts
		marks.draw_circle(p, 21, Hud.PAPER, true, -1, true)
		marks.draw_circle(p, 18, Hud.INK if now else Hud.PAPER, true, -1, true)
		if not now: marks.draw_arc(p, 18, 0, TAU, 40, Hud.INK, 2, true)
		var s := str(i + 1); var w := hud.sc.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
		marks.draw_string(hud.sc, p + Vector2(-w.x / 2, 8), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Hud.PAPER if now else Hud.INK)

func _process(dt: float) -> void:
	super(dt)
	marks.queue_redraw()
	hand.visible = is_instance_valid(hand_at) and not hand_at.is_queued_for_deletion()
	if hand.visible: hand.position = hand_at.global_position + Vector2(-hand.size.x - 12 + sin(clock * 4.0) * 5.0, hand_at.size.y / 2 - hand.size.y / 2)

func press_cut(_r: bool) -> void:
	if cuts < CUTS and near_px(spot_at(cuts)) < 44: carve()

func _unhandled_input(e: InputEvent) -> void:
	# a quick hand may click the next mark while the knife is still at work
	if stage == "cut" and busy and e is InputEventMouseButton and e.pressed and cuts + 1 < CUTS and cam.unproject_position(spot_at(cuts + 1) * Wood.CM).distance_to(e.position) < 44: next_cut = true
	super(e)

## The knife goes to and fro over one part of the block, and the waste comes away under it.
func carve() -> void:
	busy = true; next_cut = false
	var mine := []      # this mark's part of the block: [place in the map, when it goes]
	for y in MAP:
		for x in MAP:
			var u := Vector2((x + 0.5) / MAP, (y + 0.5) / MAP); var best := 0; var d := INF
			for k in CUTS:
				var e: float = ((u - spots[k]) * block_size).length()
				if e < d: d = e; best = k
			if best == cuts: mine.append(Vector2i(x, y))
	var x0 := MAP; var x1 := 0; var y0 := MAP; var y1 := 0
	for q in mine: x0 = mini(x0, q.x); x1 = maxi(x1, q.x); y0 = mini(y0, q.y); y1 = maxi(y1, q.y)
	var on_map := func(x: float, y: float) -> Vector3: return Vector3(240 + (x / MAP - 0.5) * block_size.x, 82.4, 122 + (y / MAP - 0.5) * block_size.y)
	knife.rotation = Vector3(-0.5, 0, -0.55)
	await fly(knife, on_map.call(x0, (y0 + y1) / 2.0), 0.16).finished
	var bands := {}
	for q in mine:
		var b := int(clampf((q.x - x0) / float(maxi(1, x1 - x0)) * 24.0, 0, 23)); if not bands.has(b): bands[b] = []
		bands[b].append(q)
	var done := [0]; var t := 0.0; var long := 0.95; var chipped := 0.0
	while t < long:
		await get_tree().process_frame
		var h := get_process_delta_time(); t += h; chipped += h
		var u := minf(t / long, 1.0)
		var to := int(u * 24.0)
		while done[0] < to:
			for q in bands.get(done[0], []): cut_img.set_pixel(q.x, q.y, Color.WHITE)
			done[0] += 1
		cut_tex.update(cut_img)
		var z := 0.5 + 0.42 * sin(u * TAU * 3.5)
		knife.position = on_map.call(lerpf(x0, x1, u), lerpf(y0, y1, z)) * Wood.CM
		if chipped > 0.09: chipped = 0.0; chip_off(knife.position); snd.play("cut", 0.8 + rng.randf() * 0.5, -5)
	cuts += 1
	busy = false
	if cuts >= CUTS: cut_done(); return
	say_cut()
	if next_cut: carve()

func chip_off(from: Vector3) -> void:
	for i in 2:
		var c := Wood.box(shop, rng.randf_range(0.6, 1.5), 0.14, rng.randf_range(0.25, 0.5), shop.pale)
		var a := from; var b := from + Vector3(rng.randf_range(-11, 11), 0, rng.randf_range(-9, 9)) * Wood.CM
		b.y = 0.803 if absf(b.x - 2.4) > block_size.x * 0.005 or absf(b.z - 1.22) > block_size.y * 0.005 else 0.827
		var spin := Vector3(rng.randf() * 9, rng.randf() * 9, 0); var lies := rng.randf() * PI
		var tw := create_tween()
		tw.tween_method(func(v: float): c.position = a.lerp(b, v) + Vector3(0, 4.0 * v * (1.0 - v) * 0.07, 0); c.rotation = spin * (1.0 - v) + Vector3(0, lies, 0), 0.0, 1.0, 0.32)
		tw.tween_interval(1.6)
		tw.tween_property(c, "scale", Vector3.ONE * 0.01, 0.2)
		tw.tween_callback(c.queue_free)

func cut_done() -> void:
	busy = true
	led.shelf[order.block] = true
	arc(knife, Vector3(262, 82, 150), 6, 0.4)
	create_tween().tween_property(knife, "rotation", Vector3(PI / 2, 0.7, 0), 0.4)
	hud.words("Cut the block", "Cut clean: %s. It goes in with the type." % book.blocks[order.block].name)
	teach("kept"); show_skip()
	await get_tree().create_timer(5.0 if lesson else 1.3).timeout
	into_forme()

## The block takes its place in the page, the wedges are knocked up, and the forme goes to the press.
func into_forme() -> void:
	busy = true; ink.fill(0); pressure.fill(0); refresh_maps()
	shop.forme.reparent(shop); shop.forme.rotation = Vector3.ZERO; shop.forme.position = Vector3(240, 80, 120) * Wood.CM
	for i in 4: tight[i] = 0; seat_quoin(i)
	await arc(block, Vector3(240 - 48, 80, 130), 10, 0.45).finished
	set_view("lock")
	shop.forme.visible = true
	await get_tree().create_timer(0.7).timeout
	var c := page.pic_rect.get_center()
	var home := Vector3(240 + (0.5 - c.x) * Shop.PAGE.x, 80.1, 120 + (c.y - 0.5) * Shop.PAGE.y)
	await arc(block, home + Vector3(0, 5, 0), 9, 0.8).finished
	await fly(block, home + Vector3(0, 1.0, 0), 0.4).finished
	snd.play("thud", 1.7, -8)
	shop.mallet.rotation = Vector3.ZERO
	hud.words("Lock up", "Two taps bed the block down level with the type.")
	for i in 2:
		await blow(home + Vector3(0, 7.5, 0), Vector3(0, 9, 3))
		block.position.y = (home.y + 0.5 * (1 - i)) * Wood.CM; snd.play("thud", 1.5, -3); jolt(0.10)
	await pause_for(0.35)
	block.queue_free(); block = null
	hud.words("Lock up", "Block and type are wedged tight in the iron frame.")
	for i in 4:
		var q := at(shop.quoins[i]); var back := Vector3(0, 0, 9) if i < 2 else Vector3(9, 0, 0)
		shop.mallet.rotation = Vector3(0, PI / 2 if i < 2 else 0.0, 0)
		for k in 2:
			await blow(q + back + Vector3(0, 1.5, 0), back * 1.1 + Vector3(0, 6, 0))
			tight[i] = 1 + 2 * k; seat_quoin(i); snd.play("wedge", 0.86 + 0.14 * k, -3 + 3 * k); jolt(0.08 + 0.06 * k)
		await pause_for(0.12)
	fly(shop.mallet, Vector3(284, 84, 142), 0.35)
	await get_tree().create_timer(0.3).timeout
	arc(shop.forme, Vector3(120, 128, 84), 10, 0.9)
	set_view("inking")
	await get_tree().create_timer(0.9).timeout
	shop.forme.reparent(shop.coffin); shop.forme.rotation = Vector3.ZERO
	await arc(shop.forme, Vector3(0, 5.4, 0), 8, 0.7).finished
	snd.play("thud"); jolt(0.3)
	go("inking")

# ---------- 4. the printing: three buttons ----------

func pause_for(t: float) -> Signal: return get_tree().create_timer(t).timeout

## One blow of the mallet: lifted without haste, held a moment, brought down fast.
func blow(on: Vector3, lift_: Vector3) -> void:
	await fly(shop.mallet, on + lift_, 0.34).finished
	await pause_for(0.06)
	await create_tween().tween_property(shop.mallet, "position", on * Wood.CM, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).finished

## Pressing this only hurries what is on its way; nothing about the print changes.
func show_skip() -> void:
	hud.set_buttons([["Skip", func(): Engine.time_scale = 10.0; hud.set_buttons([])]])
func slow() -> void: Engine.time_scale = 1.0

func enter_inking() -> void:
	slow(); hud.step(3)
	run = 70; pull = 0; peak = 0; seat_bar(); seat_carriage(); shop.balls.visible = true
	draw_lots()
	hud.words("Ink", "The forme lies on the press, ready for the ink.")
	teach("ink"); hud.set_buttons([["Ink it", ink_up]])
	if lesson: point_at_button()

## The luck of the pull. In a hundred: 80 clean, 17 pale, 3 spoiled, whatever the player does. Only the lesson is always clean.
func draw_lots() -> void:
	var r := rng.randf()
	quality = "clean" if r < ODDS.clean or lesson else ("pale" if r < ODDS.clean + ODDS.pale else "spoiled")
	set_quality(quality, rng.randi())

func set_quality(q: String, seed_: int) -> void:
	quality = q
	var r := RandomNumberGenerator.new(); r.seed = seed_
	var n := FastNoiseLite.new(); n.seed = seed_; n.frequency = 0.07
	wetness = 0.5; sheet_off = Vector2(r.randf_range(-0.4, 0.4), r.randf_range(-0.4, 0.4)); fault = ""
	want_ink.fill(1.0); want_press.fill(1.0)
	var how := r.randi() % 3
	if q == "spoiled": fault = ["flooded", "slipped", "missed"][how]
	for j in GH:
		for i in GW:
			var k := j * GW + i; var v := n.get_noise_2d(i, j)
			match q:
				"clean": want_ink[k] = 1.02 + v * 0.10
				"pale": want_ink[k] = 0.60 + v * 0.34
				_:
					if fault == "flooded": want_ink[k] = 1.75 + v * 0.5
					elif fault == "missed" and j > GH * 0.52: want_press[k] = 0.30 + v * 0.25
	if fault == "flooded": wetness = 0.95
	if fault == "slipped": sheet_off = Vector2(2.15 if r.randf() < 0.5 else -2.15, 2.2)   # hard against the edge, but no word leaves the paper (margins 2.5 and 2.7)

func ink_up() -> void:
	if busy: return
	busy = true; show_skip()
	hud.words("Ink", "Two leather balls, stuffed with wool, carry the ink from the block to the type.")
	var b := shop.balls
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		shop.ball[i].position = Vector3(0, 0, s * 6.6) * Wood.CM; shop.ball[i].rotation = Vector3(s * 0.16, 0, 0)
	for i in 3: await dab(Vector3(-78 + [-6, 6, 0][i], 80.6, 72 + [-4, 3, 0][i]), 0.13 if i else 0.4)
	for z in [-13, 0, 13]:
		for x in ([-9, 0, 9] if z != 0 else [9, 0, -9]):
			await dab(Vector3(x, 78.8, 70 + z), 0.15 if x != -9 or z != -13 else 0.35)
			for k in ink.size():
				var cx := (0.5 - (k % GW + 0.5) / GW) * Shop.PAGE.x; var cz := ((k / GW + 0.5) / GH - 0.5) * Shop.PAGE.y
				var d := minf(Vector2(cx - x, cz - z + 6.6).length(), Vector2(cx - x, cz - z - 6.6).length())
				ink[k] = maxf(ink[k], want_ink[k] * (1.0 - smoothstep(6.0, 9.5, d)))
			ink_tex.update(map_image(ink))
	ink = want_ink.duplicate(); ink_tex.update(map_image(ink))
	await arc(b, Vector3(-78, 81, 72), 10, 0.5).finished
	# the paper goes on, and both frames fold down over it
	hud.words("Ink", "A damp sheet goes on, and the frames fold down over the type.")
	sheet_m = Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.4, ang = 0.9, wob = 0.1, lo = -0.25, side = 0.0, turn = 0.6})
	sheet_m.set_shader_parameter("art", art_tex); sheet_m.set_shader_parameter("ink_map", ink_tex); sheet_m.set_shader_parameter("press_map", press_tex)
	if sheet: sheet.queue_free()
	sheet = Wood.plane(shop.tympan, Shop.SHEET.x, Shop.SHEET.y, sheet_m, 26, -16, -40, 6, true); sheet.rotation.z = PI
	set_view("lay")
	snd.play("paper")
	await fly(sheet, Vector3(sheet_off.x, -0.5, -33 + sheet_off.y), 0.8).finished
	snd.play("paper", 1.2)
	await get_tree().create_timer(0.25).timeout
	await fall(shop.open_frisket, 0.5, "paper", 1.5, 0.02)
	set_view("pulling")
	await fall(shop.open_tympan, 0.7, "thud", 1.4, 0.02)
	await get_tree().create_timer(0.5).timeout
	go("pulling")

func dab(to: Vector3, t: float) -> void:
	await arc(shop.balls, to, 4.5, t).finished
	snd.play("pat", 1.0, -3); jolt(0.02)
	for k in shop.ball: k.scale = Vector3(1.08, 0.84, 1.08)
	await get_tree().create_timer(0.05).timeout
	for k in shop.ball: k.scale = Vector3.ONE
	snd.play("lift", 1.0, -4)

func enter_pulling() -> void:
	slow(); pull = 0; peak = 0; seat_bar(); pressure.fill(0); press_tex.update(map_image(pressure))
	hud.words("Pull", "The carriage runs in under the press, and the bar brings the platen down on the type.", "The platen covers half the page, so a sheet this size takes two pulls.")
	teach("pull"); hud.set_buttons([["Pull", do_pull]])
	if lesson: point_at_button()

func do_pull() -> void:
	if busy: return
	busy = true; show_skip()
	await roll_to(10.0, 1.3)
	await one_pull(0)
	await roll_to(-10.0, 0.6)
	await one_pull(1)
	await roll_to(70.0, 1.3)
	pressure = want_press.duplicate(); press_tex.update(map_image(pressure))
	await lift()
	go("reading")

func roll_to(to: float, t: float) -> void:
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var was := [run]
	tw.tween_method(func(v: float):
		run = v; seat_carriage()
		if int(was[0] / 9) != int(v / 9): snd.play("wood", 0.5 + rng.randf() * 0.1, -10)
		was[0] = v, run, to, t)
	await tw.finished
	snd.play("wood", 0.8, -8); jolt(0.06)

## The bar swings, bites, stiffens and stops dead; then it is thrown back.
func one_pull(which: int) -> void:
	var set_bar := func(v: float): pull = v; seat_bar()
	var full := bite() + 0.25
	await swing(set_bar, 0.0, bite(), 0.42).finished
	snd.play("bite"); jolt(0.2)
	var groan := snd.groan(true)
	var tw := create_tween(); tw.tween_method(set_bar, bite(), full, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	if groan: groan.stop()
	snd.play("home"); jolt(0.6)
	for j in GH:   # what lies under the platen now takes the ink
		var z := ((j + 0.5) / GH - 0.5) * Shop.PAGE.y + run
		if absf(z) > 11.6: continue
		for i in GW: pressure[j * GW + i] = maxf(pressure[j * GW + i], want_press[j * GW + i])
	press_tex.update(map_image(pressure))
	await get_tree().create_timer(0.16).timeout
	tw = create_tween()
	tw.tween_method(set_bar, full, 0.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): snd.play("wood", 0.6); jolt(0.12))
	tw.tween_method(set_bar, 0.0, 0.035, 0.06); tw.tween_method(set_bar, 0.035, 0.0, 0.08)
	await tw.finished

func lift() -> void:
	for m in [sheet_m, hud.sheet_rect.material]:
		m.set_shader_parameter("wet", wetness)
		m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	hud.sheet_rect.material.set_shader_parameter("ink_map", ink_tex); hud.sheet_rect.material.set_shader_parameter("press_map", press_tex)
	sheet_m.set_shader_parameter("is_printed", 1.0)
	set_view("reading")
	await get_tree().create_timer(0.7).timeout
	snd.play("peel")
	await swing(shop.open_tympan, 0.0, 0.07, 0.4).finished
	await create_tween().tween_method(shop.open_tympan, 0.07, 1.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).finished
	await swing(shop.open_frisket, 0.0, 1.0, 0.6).finished

func what_it_is() -> Array:
	match quality:
		"clean": return ["Clean.", "Black, sharp and even."]
		"pale": return ["Pale.", "The ink went on thin, and in places it hardly took. Still, it can be read."]
	return {"flooded": ["Spoiled.", "Too much ink. The lines have run together."],
		"slipped": ["Spoiled.", "The paper slipped, and the page is jammed into one corner."],
		"missed": ["Spoiled.", "The second pull went wrong, and the foot of the page barely printed."]}[fault]

func enter_reading() -> void:
	slow(); hud.step(3)
	sheet.visible = false
	hud.sheet_rect.anchor_left = 0.30; hud.sheet_rect.anchor_right = 0.30
	hud.show_reading([what_it_is()])
	hud.words("The sheet", "It comes off the press.", "The shop’s luck, good or bad: nothing you chose made it so.")
	if lesson: teach("read")
	else: hud.hold_up(true)
	hud.set_buttons([["Hang it up", func(): go("hanging")]])

# ---------- 5. hanging up, and what the customer says ----------

func enter_hanging() -> void:
	hud.step(4); hud.hide_reading()
	if sheet: sheet.queue_free(); sheet = null
	hung += 1
	if quality == "clean": good += 1
	hang_up()
	shop.forme.reparent(shop); shop.forme.visible = false
	var got := led.deliver(order, text, quality); hud.status(led)
	var p := person(order.from)
	hud.words("Hung up to dry", "The apprentice washes the type and puts it back. The block goes on the shelf.")
	var c := hud.panel(Hud.PAPER); c.position = Vector2(40, 84); front.add_child(c)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 18); c.add_child(row)
	if p.face: row.add_child(face(order.from, 120))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); row.add_child(v)
	v.add_child(hud.label(p.name, 26, hud.sc, Hud.INK))
	v.add_child(wrapped(hud.label("“%s”" % Talk.verdict(p, order.from, text.tier, quality), 24, hud.ital, Hud.INK), 380))
	var less: String = {clean = "", pale = " Less than promised, because the print is pale.", spoiled = " Half what was promised, because the print is spoiled."}[quality]
	v.add_child(wrapped(hud.label("Pays %s.%s" % [Ledger.money(got.pay), less], 22, hud.roman, Hud.INK), 380))
	if got.talk != 0: v.add_child(wrapped(hud.label("The town talks %s: %d of 100." % ["more" if got.talk > 0 else "less", led.talk], 20, hud.roman, Hud.INK), 380))
	teach("hung"); hud.set_buttons([["Shut the shop", close_up]])

## The end of the day. On a Saturday the landlord comes first.
func close_up() -> void:
	if busy: return
	if led.saturday(): stage = "reckoning"; enter_reckoning()
	else: to_bed()

func enter_reckoning() -> void:
	var r := led.reckon(); hud.status(led); snd.play("wood", 0.6, -4)
	var v := big_card("Saturday night: the week’s account", 640)
	entry(v, "Sheets sold", Ledger.money(r.sheets)); entry(v, "Paper and ink", Ledger.money(-int(r.stock)))
	if r.fines: entry(v, "Fines", Ledger.money(-int(r.fines)))
	if r.burned: entry(v, "Sheets burned", Ledger.money(-int(r.burned)))
	entry(v, "In the purse before the rent", Ledger.money(r.before))
	entry(v, "Rent", Ledger.money(-int(r.rent)))
	if r.arrears: entry(v, "Rent owed from last week", Ledger.money(-int(r.arrears)))
	if r.short: entry(v, "Still owed to the landlord", Ledger.money(r.short), hud.sc); line(v, "He will wait one week. Next Saturday he wants that and the rent, or he sends the bailiffs." if led.over == "" else "He has waited long enough.", hud.ital)
	else: entry(v, "Left in the purse", Ledger.money(r.left), hud.sc)
	hud.words("The landlord", "He counts it twice, and goes." if not r.short else "He counts it twice, and it is not enough.", "Tomorrow is the Sabbath, and the shop stays shut.")
	hud.set_buttons([["Go to bed", func(): if led.over != "": go("over") else: to_bed()]])

func enter_over() -> void:
	Shelf.put(""); hud.step(-1); hud.hide_reading(); hud.status(led)
	var e: Array = Talk.END[led.over]; var v := big_card(e[0], 640, "hale" if led.over == "arrested" else "")
	line(v, e[1])
	entry(v, "Weeks kept", str(led.weeks.filter(func(w): return w.short == 0).size())); entry(v, "Sheets printed", str(led.printed)); entry(v, "Of them clean", str(led.clean))
	entry(v, "In the purse", Ledger.money(maxi(0, led.purse))); entry(v, "Your name", led.name_word())
	hud.words("The end", "That is as far as the game goes for now." if led.over == "season" else "The shop is shut.")
	hud.set_buttons([["Begin again", func(): go("start")]])

func hang_up() -> void:
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.6, ang = 0.9, wob = 0.1, lo = -0.25, side = 0.0, turn = 0.6})
	m.set_shader_parameter("art", art_tex)
	m.set_shader_parameter("ink_map", map_tex(ink)); m.set_shader_parameter("press_map", map_tex(pressure))
	m.set_shader_parameter("wet", wetness); m.set_shader_parameter("is_printed", 1.0)
	m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	var k := (hung - 1) % 6
	for old in shop.line_g.get_children():   # a full line makes room: the oldest sheet has dried and gone to its customer
		if old.has_meta("place") and old.get_meta("place") == k: old.queue_free()
	var p := Wood.plane(shop.line_g, Shop.SHEET.x, Shop.SHEET.y, m, [152, 190, 114, 228, 76, 266][k], 187, 190, 4, true)
	p.set_meta("place", k); last_hung = p
	p.rotation = Vector3(PI / 2 + 0.05, PI + rng.randf_range(-0.06, 0.06), 0)
	var y := p.position.y; p.position.y = y - 0.5
	snd.play("paper")
	create_tween().tween_property(p, "position:y", y, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


# ---------- 6. the night ----------

func to_bed() -> void:
	if busy: return
	busy = true; hud.set_buttons([]); clear_front()
	snd.play("wood", 0.5, -10)
	var dims := create_tween(); dims.tween_property(self, "candle", 0.0, 1.1)
	hud.words("Night", "You bank the fire, and take the last candle up.")
	await pause_for(1.5)
	if order.get("id", "") == "wf-devils": fall_asleep(); return
	night = "none"; wake()

## #dream at the end of the page's address: the Devil sheet is printed already, and it is night.
func straight_to_bed() -> void:
	order = book.orders.filter(func(o): return o.id == "wf-devils")[0]; text = order.texts[2]
	set_quality("clean", 5); ink = want_ink.duplicate(); pressure = want_press.duplicate()
	art_tex = await page.set_out(order, text, "under", ""); led.fill(); led.seen[order.id] = 0
	fall_asleep()

func fall_asleep() -> void:
	clear_front(); shop.visible = false
	for c in hud.root.get_children(): c.set_meta("was", c.visible); c.visible = false
	room_lights = [plate.flame]
	for l in plate.get_children(): if l is Light3D: l.visible = false
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.6, ang = 0.9, wob = 0.1, lo = -0.25, side = 0.0, turn = 0.6})
	m.set_shader_parameter("art", art_tex); m.set_shader_parameter("ink_map", map_tex(ink)); m.set_shader_parameter("press_map", map_tex(pressure))
	m.set_shader_parameter("wet", wetness); m.set_shader_parameter("is_printed", 1.0); m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	for c in [cam, plate.lit_cam]: c.near = 0.12; c.far = 260.0
	dream = Dream.new(); dream.jolt = jolt; add_child(dream)
	stage = "dream"; busy = false; held = false; kick = 0; kick_v = 0
	dream.setup(plate, snd, hud, text.tier, m, {clean = 0.0, pale = 0.22, spoiled = 0.34}[quality], rng.randi())
	plate.flame = null   # the graver now goes by the moon
	RenderingServer.global_shader_parameter_set("lamp", dream.moon * 900.0)
	dream.over.connect(wake_from)
	dream.begin()

func tick_dream(dt: float) -> void: dream.tick(dt, mouse, get_viewport().get_visible_rect().size, held, kick)
func move_dream(_rel: Vector2) -> void: dream.moved_mouse(mouse, get_viewport().get_visible_rect().size)

func wake_from(was_caught: bool) -> void:
	night = ("caught" if was_caught else "home") if text.tier != "plain" else "quiet"
	dream.queue_free(); dream = null
	for c in [cam, plate.lit_cam]: c.near = 0.05; c.far = 12.0
	plate.flame = room_lights[0]
	for l in plate.get_children(): if l is Light3D: l.visible = true
	shop.visible = true
	for c in hud.root.get_children(): if c.has_meta("was"): c.visible = c.get_meta("was")
	wake()

func wake() -> void:
	candle = 1.0; lesson = false; stage = "order"; order = {}
	news = led.morning()
	var st := led.stage()
	if st > led.told and Talk.HALE[st] != "": news.push_front(["hale", Talk.HALE[st]])
	led.told = st
	set_view("order"); trip = 1.0; place_camera(0.0, true); busy = false
	if led.over != "": go("over")
	elif news.size(): go("news")
	else: go("order")

## Whoever has something to say to you in the morning, one after another.
func enter_news() -> void:
	hud.step(-1); hud.hide_reading(); hud.status(led)
	var n: Array = news.pop_front(); var law: bool = n[0] == "hale"
	var v := big_card("Mr Hale, the constable" if law else person(n[0]).name, 560, n[0]); line(v, n[1], null, 23, 560)
	hud.words("%s morning" % today(), (Talk.MORNING[night] if night != "" else ""), "")
	if law: snd.play("knock", 1.6, -4)
	hud.set_buttons([["Go on", func(): if news.size(): go("news") else: go("order")]])

func place_camera(dt: float, jump := false) -> void:
	if dream: return   # the dream has its own eyes
	super(dt, jump)
	light.light_energy *= candle
