extends "res://scripts/composer.gd"
## The work at the bench and the press: the words and the page are chosen, the block cut, and the shop prints it. The counter
## and everything said across it is in counter.gd, the rules in ledger.gd.
## The hand-played printing is retired to main.gd, whose camera and machinery this uses.

const ODDS := {clean = 0.80, pale = 0.17, spoiled = 0.03}
const TIERS := {plain = "Plain", sensational = "Sensational", inflammatory = "Inflammatory"}
const CUTS := 5
## One candle stands by all the work at the press, and one by all the work at the stone, high enough to be out of the way of the
## tools. They once went along with the eye, so that every shadow slid whenever it moved, and a raised mallet darkened half the stone.
const PRESS_LAMP := Vector3(42, 152, 76)
const MAP := 128

var page: Page
var text := {}
var way := "under"
var border: String:            # round the sheet; it belongs to the design
	get: return pic.get("border", "")
	set(x): pic.border = x
var shelf: Dictionary:        # blocks already cut
	get: return led.shelf
var quality := "clean"
var fault := ""
var setting_out := 0
var block: Node3D
var block_m: ShaderMaterial
var sorts: Pieces             # the forme, sort by sort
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
var learnt := 0               # how much of the page he has shown you
var hand: Label               # points at the button he means
var hand_at: Control
var dream: Dream
var candle := 1.0
var dusk := 0.0                # how far the evening has come: at 1 a single candle is the only light
var traces: Traces; var weather := 1647; var street: Street; var quiet := false   # quiet: the pull and the peel are heard alone
var near_work := 0.0           # at 1 a pool of light may lie on the stone
var close_light := 0.0         # how strong that pool is. Put out at the designer’s wish (31 December 2026): coming close to the stone changes no light
const LAST := 2                # which of the shop’s candles that is: the one on the stone
var room_lights := []
var week_hung := 0            # sheets on the far line
var by := "you"               # who prints it
var devil := {}               # today’s Devil sheet, if there is one: it will be dreamt of

func _ready() -> void:
	rng.randomize(); Engine.time_scale = 1.0
	book = JSON.parse_string(FileAccess.get_file_as_string("res://data/orders.json"))
	Bench.start(); tales = JSON.parse_string(FileAccess.get_file_as_string("res://data/stories.json")); Bench.head(tales)
	led = Ledger.new(book, tales); led.rng.randomize()
	borders = JSON.parse_string(FileAccess.get_file_as_string("res://data/borders.json"))
	VIEWS.order = VIEWS.room; VIEWS.inking = VIEWS.ink; VIEWS.pulling = VIEWS.pull; VIEWS.reading = VIEWS.peel; VIEWS.hanging = [Vector3(193, 184, 106), Vector3(193, 184, 190), 50.0, Vector3(176, 176, 96)]   # square on to the line: the sheet hangs whole beside its account
	VIEWS.compose = [Vector3(196, 176, 214), Vector3(226, 84, 96), 56.0, STONE_LAMP]
	VIEWS.lock[3] = STONE_LAMP
	VIEWS.dip = [Vector3(-62, 115, 119), Vector3(-76, 80, 70), 46.0, PRESS_LAMP]   # with the window beyond the ink, so that it glints
	for k in ["ink", "lay", "pull", "bite", "peel"]: VIEWS[k][3] = PRESS_LAMP
	VIEWS.hearth = [Vector3(-280, 128, 110), Vector3(-455, 92, 46), 60.0, Vector3(-461, 59, 43)]   # for the look panel
	VIEWS.leaf = [House.LEAF + Vector3(39, 0.5, 1.5), House.LEAF + Vector3(0, -1.6, 0), 46.0, House.LEAF + Vector3(60, 14, 34)]
	VIEWS.cut = VIEWS.lock; VIEWS.sheets = [Vector3(196, 178, 26), Vector3(196, 178, -70), 62.0, Vector3(110, 176, 30)]   # for the look panel
	plate = Plate.new(); add_child(plate)
	cam = plate.cam; cam.make_current(); light = plate.lights()
	shop = Shop.new(); add_child(shop)
	hud = Hud.new(); hud.STEPS = ["Order", "Set out", "Cut", "Print", "Hang up"]; add_child(hud)
	hud.copy_card.visible = false; plate.get_ready(hud); pace = Pace.new(plate); add_child(pace); suite = Suite.new(); suite.g = self; add_child(suite)
	snd = Sounds.new(); add_child(snd); snd.recordings(); street = Street.new(); add_child(street)
	page = Page.new(); add_child(page); traces = Traces.new(); traces.shop = shop; add_child(traces)
	ink.resize(GW * GH); pressure.resize(GW * GH); want_ink.resize(GW * GH); want_press.resize(GW * GH)
	ink_tex = map_tex(ink); press_tex = map_tex(pressure)
	shop.forme_m.set_shader_parameter("ink_map", ink_tex)
	var m2 := ShaderMaterial.new(); m2.shader = preload("res://shaders/sheet2d.gdshader")
	m2.set_shader_parameter("paper_tex", preload("res://art/paper.png"))
	hud.sheet_rect.material = m2; hud.sheet_rect.texture = press_tex
	shop.open_tympan(1); shop.open_frisket(1); seat_bar(); seat_carriage()
	for n in [shop.tympan, shop.bar]:   # they swing close by the candle: a hard shadow of theirs went over half the shop like a black wing
		for q in n.find_children("*", "GeometryInstance3D", true, false): q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sorts = Pieces.new(); sorts.ink_map = ink_tex; sorts.touched.connect(func(how, big): snd.play(how, (1.22 - 0.34 * big) * rng.randf_range(0.96, 1.04), -7 if how == "up" else -4));  shop.page_g.add_child(sorts); shop.page_g.get_node("flat").visible = false; shop.page_g.get_node("body").visible = false
	Wood.box(shop.page_g, Shop.PAGE.x, 0.4, Shop.PAGE.y, shop.lead, 0, 0.2, 0)
	shop.forme.visible = false; shop.tub.visible = false
	make_knife(); for n in [shop.mallet, shop.planer, shop.shooter, knife, gouge]: in_hand(n)
	marks = Control.new(); marks.set_anchors_preset(Control.PRESET_FULL_RECT); marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marks.draw.connect(draw_marks); hud.root.add_child(marks)
	front = Control.new(); front.set_anchors_preset(Control.PRESET_FULL_RECT); front.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.root.add_child(front)
	# where the eye goes for each page of the counter, see counter.gd PLACES
	VIEWS.by_stone = [Vector3(190, 178, 214), Vector3(214, 92, 100), 58.0, STONE_LAMP]
	VIEWS.by_blocks = [Vector3(-322, 140, 72), Vector3(-315, 120, -75), 60.0, Vector3(-300, 170, 30)]
	VIEWS.by_press = [Vector3(150, 156, 158), Vector3(42, 112, 4), 58.0, PRESS_LAMP]   # the last three with the thing itself to the left, for the card stands to the right
	VIEWS.by_ink = [Vector3(-26, 146, 196), Vector3(-42, 50, 84), 56.0, PRESS_LAMP]
	VIEWS.by_book = [Vector3(-334, 150, 72), Vector3(-368, 88, 148), 58.0, Vector3(-330, 180, 90)]   # the order book, open on the table under the window
	VIEWS.by_books = [Vector3(-350, 150, 50), Vector3(-440, 90, 140), 58.0, Vector3(-320, 180, 60)]   # the table under the window in the hearth room
	for k in ["news", "over", "closing"]: VIEWS[k] = VIEWS.room
	VIEWS.start = VIEWS.room; view = "start"; eye = VIEWS.start[0]; facing = aim(VIEWS.start); from_eye = eye; from_facing = facing
	place_camera(0.0, true)
	hand = hud.label("☞", 46, hud.roman); hand.add_theme_color_override("font_outline_color", Hud.INK); hand.add_theme_constant_override("outline_size", 12)
	hand.visible = false; hud.root.add_child(hand)
	go("start")
	if "to-bed" in OS.get_cmdline_user_args(): straight_to_bed()
	if "devil" in OS.get_cmdline_user_args(): shape_devil()
	if "dreams" in OS.get_cmdline_user_args(): shape_dreams()

func teach(what: String) -> void:
	if lesson: hud.words("The apprentice", "“%s”" % Talk.LESSON[what])

## The hand stands before the last button in the bar, the one to press.
func point_at_button() -> void:
	hand_at = null
	for b in hud.buttons.get_children(): if not b.is_queued_for_deletion(): hand_at = b

func point() -> void:
	var on := false
	if stage == "cut" and not busy: on = near_px(spot_at(cuts)) < 44 if cuts < spots.size() else false
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if on else Input.CURSOR_ARROW)

# ---------- 1. an order is taken up ----------

func take(o: Dictionary) -> void:
	if o.get("book", false): order = o; show_book(o); return
	by = led.free_hand() if led.busy("you") != "" and led.free_hand() != "" else "you"
	order = o; text = o.texts[0]; way = "under"; led.desk = o.id; pic = box.design(o); leaf = 0; piece = ""
	if draws(): start_picture()
	else: VIEWS.compose = [Vector3(196, 176, 214), Vector3(226, 84, 96), 56.0, STONE_LAMP]
	snd.play("paper")
	go("compose")

# ---------- 2. setting out the sheet ----------

func enter_start() -> void: dusk = 0.0; candle = 1.0; super()
func enter_order() -> void: take_down(); super()
func close_up() -> void:
	if not busy: take_down(); street.toll(); create_tween().tween_property(self, "dusk", 1.0, 1.4).set_trans(Tween.TRANS_SINE)
	super()

func enter_compose() -> void:
	hud.step(1); clear_front(); hud.hide_reading()
	if lesson: teach("words")
	else: compose_buttons()
	for m in ["ink_map", "press_map"]: hud.sheet_rect.material.set_shader_parameter(m, even_map())
	hud.sheet_rect.material.set_shader_parameter("wet", 0.5); hud.sheet_rect.material.set_shader_parameter("shift", Vector2.ZERO)
	hud.stand_sheet(0.80)
	choices(); redo()
	if draws(): forme_out(); set_type()

## The forme on the bench, wedged loosely, with nothing inked.
func forme_out() -> void:
	ink.fill(0); pressure.fill(0); refresh_maps()
	shop.forme.reparent(shop); shop.forme.rotation = Vector3.ZERO; shop.forme.position = Vector3(240, 80, 120) * Wood.CM
	for i in 4: tight[i] = 0; seat_quoin(i)
	sorts.start_afresh(); sorts.show_rows(0); shop.forme.visible = true; shop.mallet.position = Stone.MALLET * Wood.CM

## The last button says what is still in the way, or gets on with it.
func compose_buttons() -> void:
	var bs := [["The counter", back_to_orders]]; var s := led.lacks(order)
	if led.busy(by) != "": pass
	elif s != "": bs.append(["Send for %s" % s, send_out])
	elif still().size() == 1 and box.cant_buy(still()[0]) == "": var id: String = still()[0]; var n: String = box.bare(box.called(id)); bs.append(["Order %s, %s" % ["the " + n if n.length() < 20 else "it", Ledger.money(box.cost(id))], func(): box.buy(id); snd.play("wood", 1.4, -8); hud.status(led); changed()])
	elif still().size(): bs.append(["What is still to get", to_get])
	elif to_cut() and not led.can_cut(): pass
	else: bs.append(["Cut the block" if to_cut() else ("Print it" if by == "you" else "Hand it over"), begin_cut])
	hud.set_buttons(bs, bs.size() > 1); weigh()

## A block that has first to be cut at your bench. Pictures put together from the box have nothing to cut.
func to_cut() -> bool: return order.block != "" and not shelf.has(order.block)
## The pieces chosen that are not yours yet.
func still() -> Array: return [] if lesson else box.fresh(order, pic)
func to_get() -> void:
	var id: String = still()[0]; tool = "borders"; spot = ""; piece = id
	if box.P[id].slot == "base": spot = "base"
	elif box.P[id].slot != "border": for k in pic: if pic[k] == id: spot = "base" if k == "head" else k
	choices()

func send_out() -> void:
	var c := led.fetch_cost(int(order.paper), int(order.ink))
	if not led.can_pay(c): return
	led.fetch(int(order.paper), int(order.ink)); snd.play("wood", 1.4, -8); hud.status(led); compose_buttons()

## What these words will do, said before you choose them.
func weigh() -> void:
	if lesson: return
	var f := led.forecast(order, text, by, box.weigh(order, text, pic)); var s := led.lacks(order); var need := still(); var p := person(order.from)
	var after := led.talk + int(f.talk); var cool: int = Ledger.TALK.cool
	var law := "" if f.talk <= 0 else (" That is past bearing: Mr Hale will come for you." if after >= Ledger.TALK.arrest else (" That is enough for a warrant." if after - cool >= Ledger.TALK.stages[2] else (" That is enough for Mr Hale to ask questions." if after - cool >= Ledger.TALK.stages[1] and led.stage() < 2 else "")))
	var a := "%s %s these words. " % ["She" if p.she else "He", "will like" if f.liked else ("won’t like" if f.disliked else "will take")]
	a += "The talk stays at %d." % led.talk if f.talk == 0 else "The talk goes from %d to %d." % [led.talk, clampi(after, 0, 100)]
	var kept: int = f.pay - Ledger.worth(order)
	var keeps := "" if draws() or law != "" and kept >= 0 else (" You keep %s after paper and ink." % Ledger.money(kept) if kept >= 0 else " You lose %s, with the paper and ink." % Ledger.money(-kept))
	var n := "Your name %s.%s" % ["suffers" if f.name >= 10 else ("suffers a little" if f.name > 0 else ("mends a little" if f.name < 0 else "stays as it is")), law + keeps]
	if led.busy(by) != "": n = "%s: %s." % [WHO[by], led.busy(by)]
	elif s != "": var c := led.fetch_cost(int(order.paper), int(order.ink)); n = "You are short of %s. Ezra Pell’s boy will fetch it for %s%s." % [s, Ledger.money(c), "" if c <= led.purse else (", on Mother Gilby’s money" if led.can_pay(c) else ", but nobody will lend you that")]
	elif need.size(): n = "Not yours yet: %s. Hans Brandt cuts two a day to order%s." % [box.called(need[0]) if need.size() == 1 else "%d pieces of this picture" % need.size(), ["; come back tomorrow", "; one more today", ""][clampi(led.brandt_left(), 0, 2)]]
	elif to_cut() and not led.can_cut(): n = "You have cut a block today, and your bench does one a day. Order this one, or come back tomorrow."
	hud.words("Set out the sheet", a, n)

func back_to_orders() -> void:
	led.desk = ""; setting_out += 1; stage = "order"; shop.forme.visible = false; hud.hide_reading(); clear_front(); hud.set_buttons([]); set_view("order"); enter_order()

func even_map() -> ImageTexture:
	var a := PackedFloat32Array(); a.resize(GW * GH); a.fill(1.0); return map_tex(a)

func choices() -> void:
	clear_front()
	if draws(): picture_table(box.weigh(order, text, pic)); return
	var c := hud.panel(Hud.PAPER); c.position = Vector2(36, 64); c.custom_minimum_size = Vector2(720, 0); front.add_child(c)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 5); c.add_child(v)
	v.add_child(hud.label("The words", 24, hud.sc, Hud.INK))
	for t in order.texts: v.add_child(text_row(t))
	if lesson and learnt < 1: return
	page_ways(v)
	if lesson and learnt < 2: return
	border_row(v, "Round it", "border", func(b): border = b; shown(3); choices(); redo(); if not lesson: compose_buttons())
	if lesson: return
	border_orders(v); printed_by(v); block_row(v)

func page_ways(v: VBoxContainer) -> void:
	var row := named_row(v, "The picture" if draws() else "Picture")
	for w in Page.WAYS: row.add_child(chip(w[1], way == w[0], func(): way = w[0]; shown(2); choices(); redo()))
func say_text(t: Dictionary) -> void: text = t; choices_again(); redo()
const TERMS := {you = "full pay", boy = "85 in the hundred, and pale more often", jm = "95 in the hundred"}
func hands_row(v: VBoxContainer) -> void:
	line(v, "Printed by", hud.sc, 19, v.custom_minimum_size.x)
	for h in led.hands():
		var why := led.busy(h); var c := small(WHO[h] + ": " + (why if why != "" else TERMS[h]), func(): by = h; choices_again()); if h == by and why == "": dress(c, true, 16, hud.roman, 3)
		narrow(c, v.custom_minimum_size.x); if why != "": grey(c)
		v.add_child(c)

func printed_by(v: VBoxContainer) -> void:
	var row := named_row(v, "Printed by")
	for h in led.hands():
		var why := led.busy(h); var c2 := chip(WHO[h] + ": " + (why if why != "" else TERMS[h]), by == h, func(): by = h; choices(); compose_buttons())
		if why != "": grey(c2)
		row.add_child(c2)

func choices_again() -> void: choices(); compose_buttons()
func rework() -> void: redo()
func text_now() -> Dictionary: return text
func by_now() -> String: return by

## What is being chosen, and the choices beside it.
func named_row(v: VBoxContainer, t: String, wide := 96) -> HFlowContainer:
	if draws():   # in a side panel the choices stand under their name
		v.add_child(hud.label(t, 20, hud.sc, Hud.INK)); var u := HFlowContainer.new(); u.custom_minimum_size.x = WIDE; u.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(u); return u
	var r := along(v, 8); var l := hud.label(t, 21, hud.sc, Hud.INK); l.custom_minimum_size.x = wide; r.add_child(l)
	var f := HFlowContainer.new(); f.custom_minimum_size.x = 676 - wide; f.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_child(f); return f

## The block: whether it is yours, who can cut it, and what use has done to it.
func block_row(v: VBoxContainer) -> void:
	var k: String = order.block; var own := shelf.has(k); var w := led.worn(k) and own; var st := led.stale(k)
	if own and not w and st == 0.0: line(v, "The block is on your shelf.", hud.ital, 18, 690); return
	if st > 0.0: line(v, "The town has seen this picture too often of late. It pays %d in the hundred less." % int(round(st * 100)), hud.ital, 18, 690)
	if w: line(v, "The block is worn with use and prints broken, for %d in the hundred less." % int(Ledger.BLOCK.less * 100), hud.ital, 18, 690)
	if own and not w: return
	if led.can_cut() and not own: return
	var row := HFlowContainer.new(); v.add_child(row)
	if w and led.can_cut(): row.add_child(chip("Cut it afresh, for today’s cut", false, func(): shelf.erase(k); choices(); compose_buttons()))
	var c := chip("Order it from Hans Brandt, %s%s" % [Ledger.money(led.block_price()), ": half price, your first" if led.brandt_first else ""], false, func(): led.order_block(k); hud.status(led); choices(); compose_buttons())
	if not led.can_order(): grey(c); c.text = "Hans Brandt cuts two a day, and has both your orders" if led.brandt_left() <= 0 else c.text + ": nobody will lend you that"
	row.add_child(c)

## A choice made in the lesson brings the next one.
func shown(n: int) -> void:
	if not lesson or n != learnt + 1: return
	learnt = n; teach(["words", "page", "round", "set"][n])
	if n == 3: hud.set_buttons([["Cut the block", begin_cut]]); point_at_button()

func text_row(t: Dictionary) -> Control:
	var on: bool = t.tier == text.tier
	var b := Button.new(); dress(b, on, 19, hud.sc); b.custom_minimum_size = Vector2(690, 84)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -2); v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 14; v.offset_right = -122; v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v)
	var ls := [hud.label("%s: %s" % [TIERS[t.tier], Page.title(t.headline)], 20, hud.sc), wrapped(hud.label(t.gist, 18, hud.ital), 552)]
	var f := led.forecast(order, t, by, box.weigh(order, t, pic))
	var m := VBoxContainer.new(); m.mouse_filter = Control.MOUSE_FILTER_IGNORE; m.add_theme_constant_override("separation", -2); m.set_anchors_preset(Control.PRESET_FULL_RECT); m.offset_left = 570; m.offset_right = -12; m.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(m)
	var money := [hud.label("Pays %s" % Ledger.money(f.pay), 20, hud.roman), hud.label("Talk +%d" % f.talk if f.talk > 0 else ("Talk −%d" % -f.talk if f.talk < 0 else "No talk"), 18, hud.ital)]
	for l in money: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; m.add_child(l)
	ls.append_array(money)
	var tint := func(dark: bool): hud.tint(ls, dark)
	for l in ls.slice(0, 2): v.add_child(l)
	tint.call(on)
	b.pressed.connect(func(): text = t; shown(1); snd.play("tick", 1.0, -8); choices(); redo(); weigh())
	return b

## The page set out afresh: as it will print, and, for a picture put together here, as it stands on the forme with its empty boxes.
func redo() -> void:
	setting_out += 1; var mine := setting_out
	var t: ImageTexture = await page.set_out(order, text, way, border, box.cut_picture(order, pic))
	if mine != setting_out: return
	art_tex = t; hud.sheet_rect.material.set_shader_parameter("art", t)
	if draws():
		is_open(true); var im := box.cut_picture(order, pic); is_open(false)
		await page.set_out(order, text, way, border, im, true)
		if mine != setting_out: return
		forme_rect = page.pic_rect
	show_on_forme(draws()); ready_for = mine
	hud.sheet_rect.visible = stage == "compose" and not draws()

## The forme is made up of its pieces, as the page was last set out.
func lifted(k: String) -> float: return sorts.height(k)
func show_on_forme(open_: bool) -> void:
	is_open(open_); var art := box.cut_picture(order, pic); is_open(false); sorts.lay(page, blocks_at(open_, page.pic_rect), art)

func begin_cut() -> void:
	if busy or led.lacks(order) != "" or led.busy(by) != "" or still().size() or (to_cut() and not led.can_cut()): return
	busy = true; hud.set_buttons([])
	while art_tex == null: await get_tree().process_frame
	clear_front(); hud.hide_reading()
	setting_out += 1
	art_tex = await page.set_out(order, text, way, border, box.cut_picture(order, pic))   # what you saw last is what is printed
	show_on_forme(false); hud.sheet_rect.material.set_shader_parameter("art", art_tex)
	if by != "you" and not to_cut(): hand_over(); return
	if draws(): VIEWS.cut = VIEWS.lock
	else: lay_block()
	go("cut")

# ---------- 3. cutting ----------

func make_knife() -> void:
	knife = Wood.group(shop, KNIFE.x, KNIFE.y, KNIFE.z)
	Stone.knife(knife); knife.rotation = Vector3(PI / 2, 0.7, 0)
	gouge = Wood.group(shop, GOUGE.x, GOUGE.y, GOUGE.z); Stone.gouge(gouge); gouge.rotation = knife.rotation

func lay_block() -> void:
	if block: block.queue_free()
	for c in litter: if is_instance_valid(c): c.queue_free()
	litter.clear(); var r := page.pic_rect
	block_size = Vector2(r.size.x * Shop.PAGE.x, r.size.y * Shop.PAGE.y)
	block = Wood.group(shop, 240, 80, 122)
	Wood.box(block, block_size.x, 2.3, block_size.y, shop.oak, 0, 1.15, 0)
	block_m = Wood.mat({shader = preload("res://shaders/block.gdshader"), wood = true, tone = 0.8, ang = 0.0, wob = 0.3})
	block_m.set_shader_parameter("art", box.cut_picture(order, pic))
	var im := box.cut_picture(order, pic).get_image(); if im.is_compressed(): im.decompress()
	im.clear_mipmaps(); im.convert(Image.FORMAT_L8); im.resize(MAP, MAP, Image.INTERPOLATE_TRILINEAR); im.flip_x(); drawn = im.get_data()
	block_m.set_shader_parameter("relief", box.relief(order, pic)); block_m.set_shader_parameter("size_cm", block_size)
	cut_img = Image.create(MAP, MAP, false, Image.FORMAT_L8)
	if not to_cut(): cut_img.fill(Color.WHITE)
	cut_tex = ImageTexture.create_from_image(cut_img)
	block_m.set_shader_parameter("cut_map", cut_tex)
	Wood.plane(block, block_size.x, block_size.y, block_m, 0, 2.36, 0)
	shop.forme.visible = false; shop.mallet.position = Stone.MALLET * Wood.CM
	# the camera comes as near as the block is small
	var big := maxf(block_size.x / 1.55, block_size.y)
	var off := Vector3(-3, 34, 26).normalized() * (big * 1.17 + 12.0)
	VIEWS.cut = [Vector3(240, 82, 122) + off, Vector3(240, 80, 122.6), 46.0, Vector3(214, 108, 108)]

func enter_cut() -> void:
	if not draws(): Engine.time_scale = maxf(Engine.time_scale, PACE); set_block_down()
	hud.step(2); cuts = 0; next_cut = false
	spots = [Vector2(0.20, 0.27), Vector2(0.80, 0.24), Vector2(0.50, 0.50), Vector2(0.19, 0.76), Vector2(0.80, 0.77)]
	if not to_cut():
		busy = true
		if draws(): into_forme(); return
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
	if stage != "cut" or not to_cut() or moving(): return
	for i in range(cuts + (1 if busy else 0), spots.size()):
		var p := cam.unproject_position(spot_at(i) * Wood.CM) / hud.scale.x; var now := i == cuts
		marks.draw_circle(p, 21, Hud.PAPER, true, -1, true)
		marks.draw_circle(p, 18, Hud.INK if now else Hud.PAPER, true, -1, true)
		if not now: marks.draw_arc(p, 18, 0, TAU, 40, Hud.INK, 2, true)
		var s := str(i + 1); var w := hud.sc.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
		marks.draw_string(hud.sc, p + Vector2(-w.x / 2, 8), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Hud.PAPER if now else Hud.INK)

var lay_next := 0
func _process(dt: float) -> void:
	super(dt); folds()
	if dream == null and made_ready == null and not busy and not moving() and clock > 4.0 and Time.get_ticks_usec() > lay_next:   # the street of tonight, little by little: only while the eye is still, and one part in fifteen of the time
		var t0_ := Time.get_ticks_usec(); if Dream.ahead(1.0): lay_next = 1 << 62
		else: lay_next = Time.get_ticks_usec() + (Time.get_ticks_usec() - t0_) * 14
	marks.queue_redraw(); sorts.up = spot if stage == "compose" and draws() and not busy else ""
	hand.visible = is_instance_valid(hand_at) and not hand_at.is_queued_for_deletion()
	if hand.visible: hand.position = hand_at.global_position + Vector2(-hand.size.x - 12 + sin(clock * 4.0) * 5.0, hand_at.size.y / 2 - hand.size.y / 2)

func press_cut(_r: bool) -> void:
	if cuts < CUTS and near_px(spot_at(cuts)) < 44: carve()

func _unhandled_input(e: InputEvent) -> void:
	# a quick hand may click the next mark while the knife is still at work
	if stage == "cut" and busy and e is InputEventMouseButton and e.pressed and cuts + 1 < CUTS and cam.unproject_position(spot_at(cuts + 1) * Wood.CM).distance_to(e.position) < 44: next_cut = true
	super(e)

## One part of the block. First the knife, held like a pen, goes along the edges of what is drawn there; then the gouge
## pushes the waste out in long strokes, stepping over the lines that stay, a shaving curling up before it.
func carve() -> void:
	busy = true; next_cut = false
	if setting_down and setting_down.is_running(): await setting_down.finished
	var n := cuts; var mine := part_of(n); var own := {}; for q in mine: own[q] = true
	var held_so := Quaternion.from_euler(Vector3(0.50, 0, -0.62)); var first := true
	for way_: PackedVector2Array in edges_in(own):
		await Motion.carry(knife, on_block(way_[0]), held_so, 5.0 if first else 1.2, 0.20 if first else 0.09, 0.0).finished; first = false
		snd.play("cut", 1.25 + rng.randf() * 0.3, -9); var got := [0]
		await over_time(clampf(way_.size() * 0.0054, 0.14, 0.25), func(v: float):
			var at := smoothstep(0.0, 1.0, v) * (way_.size() - 1); var k := int(at); var p := way_[k].lerp(way_[mini(k + 1, way_.size() - 1)], at - k); var on := way_[mini(k + 4, way_.size() - 1)] - way_[maxi(k - 4, 0)]
			while got[0] <= k: groove(way_[got[0]], own); got[0] += 1
			cut_tex.update(cut_img); knife.position = (on_block(p) - Vector3(0, 0.12, 0)) * Wood.CM
			knife.quaternion = knife.quaternion.slerp(Quaternion(Vector3.UP, 0.45 * sin(on.angle())) * held_so, 0.25))
	lay_by(knife, KNIFE)
	# the gouge, away from the hand on one part, across on the next
	var along := n % 2 == 0; var dir := Vector3(0, 0, -1) if along else Vector3(-1, 0, 0); var side := Vector3(1, 0, 0) if along else Vector3(0, 0, -1)
	var c0 := MAP; var c1 := 0; for q: Vector2i in mine: var c := q.x if along else q.y; c0 = mini(c0, c); c1 = maxi(c1, c)
	var wide := (c1 - c0 + 1) / float(STROKES); var strips := []; for i in STROKES: strips.append([])
	for q: Vector2i in mine:
		var c := q.x if along else q.y; var r := q.y if along else q.x; var at := (c - c0 + 0.5) / wide + 0.16 * sin(r * 0.31 + n * 2.0); var i := clampi(int(at), 0, STROKES - 1)
		strips[i].append([r + 5.0 * pow(absf(at - i - 0.5) * 2.0, 2.0), q])   # the blade is round, and its middle goes before
	for i in STROKES:
		var strip: Array = strips[i]; if strip.is_empty(): continue
		strip.sort_custom(func(a, b): return a[0] > b[0]); var from: float = strip[0][0]; var to_: float = strip[-1][0]; var mid := c0 + (i + 0.5) * wide; var up_ := [0.0]; var gone_ := [0]
		var spot := func(r: float) -> Vector3: return on_block(Vector2(mid, r) if along else Vector2(r, mid))
		var held := func(v: float) -> Quaternion: var y := -dir * cos(0.66 - 0.26 * v) + Vector3.UP * sin(0.66 - 0.26 * v); return Basis(side, y, side.cross(y)).get_rotation_quaternion()
		await Motion.carry(gouge, spot.call(from) + Vector3(0, 0.3, 0), held.call(0.0), 5.0 if i == 0 else 1.6, 0.20 if i == 0 else 0.09, 0.0).finished
		snd.play("cut", 0.75 + rng.randf() * 0.4, -5); var curl := Wood.add(shop, shaving(), box_wood(), Vector3.ZERO, false); litter.append(curl)
		await over_time(0.125 + 0.0010 * (from - to_), func(v: float):
			var e := v * v * (3.0 - 2.0 * v) * 0.6 + v * 0.4; var r := lerpf(from, to_, e)
			while gone_[0] < strip.size() and strip[gone_[0]][0] >= r: var q: Vector2i = strip[gone_[0]][1]; cut_img.set_pixel(q.x, q.y, Color.WHITE); gone_[0] += 1
			cut_tex.update(cut_img); var here := Vector2i(int(mid), int(r)) if along else Vector2i(int(r), int(mid)); up_[0] = lerpf(up_[0], 0.24 if stays(here) else -0.16 * sin(PI * minf(v * 1.3, 1.0)), 0.4)
			var p: Vector3 = spot.call(r) + Vector3(0, up_[0], 0); gouge.position = p * Wood.CM; gouge.quaternion = held.call(v); block.position = (BLOCK_AT + dir * 0.10 * sin(PI * v)) * Wood.CM
			curl.position = (p + dir * 0.5 + Vector3(0, 0.6, 0)) * Wood.CM; curl.quaternion = Quaternion(side, 5.0 * v) * Quaternion(Vector3.UP, 0.0 if along else PI / 2); curl.scale = Vector3.ONE * (0.12 + 0.88 * v))
		fling(curl, dir, 1.0); crumb(gouge.position, dir)
	for q in mine: cut_img.set_pixel(q.x, q.y, Color.WHITE)
	cut_tex.update(cut_img); block.position = BLOCK_AT * Wood.CM
	cuts += 1
	busy = false
	if cuts >= CUTS: cut_done(); return
	say_cut()
	if next_cut: carve()
	else: lay_by(gouge, GOUGE)

const STROKES := 5
const KNIFE := Vector3(262, 81.0, 150); const GOUGE := Vector3(265.4, 81.3, 147.2); const BLOCK_AT := Vector3(240, 80, 122)
var gouge: Node3D; var litter: Array = []; var setting_down: Tween
var drawn := PackedByteArray()   # what is drawn on the wood, on the map's own scale: under 128 it stays
func on_block(m: Vector2) -> Vector3: return Vector3(240 + ((m.x + 0.5) / MAP - 0.5) * block_size.x, 82.4, 122 + ((m.y + 0.5) / MAP - 0.5) * block_size.y)
func stays(q: Vector2i) -> bool: return drawn.size() > 0 and q.x >= 0 and q.y >= 0 and q.x < MAP and q.y < MAP and drawn[q.y * MAP + q.x] < 128
func lay_by(n: Node3D, at: Vector3) -> void: Motion.carry(n, at, Quaternion.from_euler(Vector3(PI / 2, 0.7, 0)), 5, 0.42, 0.0)
func over_time(t: float, f: Callable) -> void:
	var e := 0.0
	while e < t: await get_tree().process_frame; e += get_process_delta_time(); f.call(minf(e / t, 1.0))

## The places on the map that lie nearest to this mark.
func part_of(n: int) -> Array:
	var mine := []
	for y in MAP:
		for x in MAP:
			var u := Vector2((x + 0.5) / MAP, (y + 0.5) / MAP); var best := 0; var d := INF
			for k in CUTS:
				var e: float = ((u - spots[k]) * block_size).length_squared()
				if e < d: d = e; best = k
			if best == n: mine.append(Vector2i(x, y))
	return mine

## The two longest edges of the drawing in this part, each as one line for the knife.
func edges_in(own: Dictionary) -> Array:
	var left := {}; var found := []
	for q: Vector2i in own: if not stays(q) and (stays(q + Vector2i.LEFT) or stays(q + Vector2i.RIGHT) or stays(q + Vector2i.UP) or stays(q + Vector2i.DOWN)): left[q] = true
	while not left.is_empty():
		var q: Vector2i = left.keys()[0]; left.erase(q); var way_ := PackedVector2Array([q]); var last := Vector2.DOWN
		while way_.size() < 90:
			var best = null; var most := -INF
			for y in [-1, 0, 1]: for x in [-1, 0, 1]: if left.has(q + Vector2i(x, y)): var fits := Vector2(x, y).normalized().dot(last); if fits > most: most = fits; best = q + Vector2i(x, y)
			if best == null: break
			last = (last * 0.6 + Vector2(best - q).normalized() * 0.4).normalized(); q = best; left.erase(q); way_.append(q)
		if way_.size() > 9: found.append(way_)
	found.sort_custom(func(a, b): return a.size() > b.size()); return found.slice(0, 2)

func groove(p: Vector2, own: Dictionary) -> void:
	for d in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: var q: Vector2i = Vector2i(p) + d; if own.has(q): cut_img.set_pixel(q.x, q.y, Color.WHITE)

## A shaving: a thin strip rolled up on itself. There are four, and none is quite like another.
static var rolls: Array = []; var of_box: ShaderMaterial
func box_wood() -> ShaderMaterial:
	if of_box == null: of_box = Wood.mat({tone = 1.25, lo = -0.05, side = 0.8, wob = 0.1, stuff = 21.0})
	return of_box
func shaving() -> Mesh:
	if rolls.is_empty():
		for k in 4:
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var w := 0.42 + 0.10 * k; var turns := 0.85 + 0.22 * k; var a := []; var steps := 18
			for i in steps + 1:
				var v := i / float(steps); var q := v * TAU * turns; var r := 0.26 + 0.62 * v * v + 0.12 * v; a.append([Vector3(-w * (1.0 - 0.5 * v), sin(q) * r, cos(q) * r) * Wood.CM, Vector3((w + 0.25 * v) * (1.0 - 0.4 * v), sin(q) * r, cos(q) * r) * Wood.CM])
			for i in steps:
				for t in [[0, 0, 1, 0, 1, 1], [0, 0, 1, 1, 0, 1]]:
					for o in [[0, 1, 2], [0, 2, 1]]:
						var c := []; for m in o: c.append(a[i + t[m * 2]][t[m * 2 + 1]])
						var nn: Vector3 = (c[2] - c[0]).cross(c[1] - c[0]).normalized(); for p in c: st.set_normal(nn); st.set_uv(Vector2(p.x, p.z) * 100.0); st.add_vertex(p)
			rolls.append(st.commit())
	return rolls[rng.randi() % rolls.size()]

## Off the end of the stroke it springs away, over the edge of the block, and lies there.
func fling(c: Node3D, dir: Vector3, far: float) -> void:
	var a := c.position; var b := a + Vector3(rng.randf_range(-3, 3), 0, rng.randf_range(-3, 3)) * Wood.CM; var half := block_size / 2 * Wood.CM; var off := rng.randf_range(1.2, 6.5) * far * Wood.CM
	if absf(dir.z) > 0.5: b.z = BLOCK_AT.z * Wood.CM - half.y - off
	else: b.x = BLOCK_AT.x * Wood.CM - half.x - off
	b.y = 0.8070; var r := c.quaternion; var lies := Quaternion.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)); var ax := Vector3(dir.z, 0.3, -dir.x).normalized(); var way_ := a.distance_to(b); var tw := c.create_tween()
	tw.tween_method(func(v: float): c.position = a.lerp(b, v) + Vector3(0, 4.0 * v * (1.0 - v) * (0.03 + way_ * 0.3), 0); c.quaternion = r.slerp(lies, v) * Quaternion(ax, 9.0 * (1.0 - v) * v), 0.0, 1.0, 0.30 + way_ * 1.1)
	tw.tween_method(func(v: float): c.position = b + Vector3(dir.x, 0, dir.z) * 0.008 * v + Vector3(0, 0.006 * sin(PI * v), 0), 0.0, 1.0, 0.13)
	tw.tween_callback(func(): c.get_child(0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED)

## Small crumbs stay about where they were cut.
func crumb(from: Vector3, dir: Vector3) -> void:
	for i in 2:
		var c := Wood.box(shop, rng.randf_range(0.25, 0.6), 0.10, rng.randf_range(0.15, 0.3), box_wood()); c.get_child(0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; litter.append(c)
		var a := from; var b := from + (dir * rng.randf_range(-1.0, 4.0) + Vector3(rng.randf_range(-3, 3), 0, rng.randf_range(-3, 3))) * Wood.CM
		b.y = 0.8005 if absf(b.x - 2.4) > block_size.x * 0.005 or absf(b.z - 1.22) > block_size.y * 0.005 else 0.8245
		var spin := Vector3(rng.randf() * 9, rng.randf() * 9, 0); var lies := rng.randf() * PI
		c.create_tween().tween_method(func(v: float): c.position = a.lerp(b, v) + Vector3(0, 4.0 * v * (1.0 - v) * 0.03, 0); c.rotation = spin * (1.0 - v) + Vector3(0, lies, 0), 0.0, 1.0, 0.26)

## The block is set down on the stone: one edge first, then flat, with a knock.
func set_block_down() -> void:
	var to := BLOCK_AT * Wood.CM; var turn := Quaternion.from_euler(Vector3(0.30, 0.22, -0.16)); var a := to + Vector3(9, 15, 8) * Wood.CM; var shade := Motion.lift_shadow(block, block_size); var b := block; b.position = a; b.quaternion = turn; setting_down = b.create_tween()
	setting_down.tween_method(func(v: float): var e := Motion.smooth(v); b.position = a.lerp(to + Vector3(0, 0.012, 0), e); b.quaternion = turn.slerp(Quaternion.from_euler(Vector3(0.05, 0, 0)), e); shade.call(0.5 * (1.0 - 0.5 * v)), 0.0, 1.0, 0.72)
	setting_down.tween_method(func(v: float): b.position = to + Vector3(0, 0.012 * (1.0 - v), 0); b.quaternion = Quaternion.from_euler(Vector3(0.05 * (1.0 - v), 0, 0)), 0.0, 1.0, 0.09).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	setting_down.tween_callback(func(): shade.call(-1.0); snd.play("thud", 1.5, -9); jolt(0.10))

## Taken up, turned to the light, the dust blown off it, and set down again.
func look_at_it() -> void:
	var b := block; var at := BLOCK_AT * Wood.CM; var shade := Motion.lift_shadow(b, block_size); var up_ := func(v: float): b.position = at + Vector3(0, 0.040 * v, 0.022 * v); b.quaternion = Quaternion.from_euler(Vector3(0.26 * v, 0, 0.07 * v)); shade.call(0.4 * v)
	await swing(up_, 0.0, 1.0, 0.42).finished; blow_off(); snd.play("paper", 0.55, -8)
	await swing(func(v: float): b.quaternion = Quaternion.from_euler(Vector3(0.26, 0, 0.07 - 0.14 * v)), 0.0, 1.0, 0.50).finished
	var down := func(v: float): up_.call(v); b.quaternion = Quaternion.from_euler(Vector3(0.26 * v, 0, -0.07 * v))
	await create_tween().tween_method(down, 1.0, 0.0, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT).finished; shade.call(-1.0); snd.play("thud", 1.6, -10); jolt(0.08)
func blow_off() -> void:
	for c in litter:
		if not is_instance_valid(c): continue
		var a: Vector3 = c.position; var out := (a - (BLOCK_AT + Vector3(0, 0, 14)) * Wood.CM) * Vector3(1, 0, 1); var tw: Tween = c.create_tween(); tw.tween_interval(out.length() * 0.6)
		tw.tween_method(func(v: float): c.position = a + out.normalized() * 0.34 * v * (2.0 - v) + Vector3(0, 0.05 * sin(PI * v), 0); c.rotate_x(0.35 * (1.0 - v)); c.scale = Vector3.ONE * maxf(0.01, 1.0 - v * v * v), 0.0, 1.0, 0.55); tw.tween_callback(c.queue_free)
	litter.clear()

func cut_done() -> void:
	busy = true
	led.cut(order.block); lay_by(gouge, GOUGE)
	hud.words("Cut the block", "Cut clean: %s. It goes in with the type." % book.blocks[order.block].name)
	teach("kept"); show_skip()
	await pause_for(0.12); await look_at_it(); await pause_for(3.6 if lesson else 0.15)
	if by != "you": slow(); block.queue_free(); block = null; hand_over(); return
	into_forme()

## Another pair of hands prints it while you see to something else.
func hand_over() -> void:
	if not lesson: quality = led.luck_of(by)
	set_quality(quality, rng.randi()); ink = want_ink.duplicate(); pressure = want_press.duplicate(); refresh_maps()
	shop.forme.visible = false; wet_and_shift(hud.sheet_rect.material); snd.play("paper", 0.9); busy = false; set_view("reading"); go("reading")

## The letters fly out of the case and into the page, line upon line.
func set_type() -> void:
	var sheet_ := order.id as String
	var rows := 15; var last: Tween
	var one := BoxMesh.new(); one.size = Vector3(1.0, 2.3, 1.5) * Wood.CM   # all the letters share one body, and cast no shadow while they fly
	for r in rows:
		var z := 120 + ((r + 0.5) / rows - 0.5) * Shop.PAGE.y
		for k in 6:
			var b := Wood.add(shop, one, shop.lead, Vector3(240 + rng.randf_range(-36, 36), 104, -60 + rng.randf_range(-14, 14)), false); b.rotation = Vector3(rng.randf() * 6, rng.randf() * 6, 0)
			var x := 240 + (0.5 - (k + rng.randf()) / 6.0) * Shop.PAGE.x; var t := rng.randf_range(0.5, 0.62)
			create_tween().tween_property(b, "rotation", Vector3.ZERO, t); last = arc(b, Vector3(x, 81.2, z), 26, t); last.tween_callback(b.queue_free)
		create_tween().tween_callback(func(): sorts.show_rows(maxi(sorts.rows, r + 1))).set_delay(0.55)
		if r % 2 == 0: snd.play("type", 0.9 + rng.randf() * 0.25, -8)
		await pause_for(0.09)
		if draws() and (stage != "compose" or order.id != sheet_): break
	await last.finished; await pause_for(0.12)
	sorts.show_rows(Pieces.ROWS)

## The block takes its place in the page, the wedges are knocked up, and the forme goes to the press.
func into_forme() -> void:
	busy = true; ink.fill(0); pressure.fill(0); refresh_maps()
	shop.forme.reparent(shop); shop.forme.rotation = Vector3.ZERO; shop.forme.position = Vector3(240, 80, 120) * Wood.CM
	for i in 4: tight[i] = 0; seat_quoin(i)
	if draws():
		sorts.show_rows(Pieces.ROWS); shop.forme.visible = true; set_view("lock"); show_skip(); shop.mallet.rotation = Vector3.ZERO
		hud.words("Lock up", "The pieces of the picture stand close among the type."); await pause_for(0.9); wedge(); return
	hud.words("Lock up", "The type is set round the block, letter by letter.")
	var c := page.pic_rect.get_center()
	var home := Vector3(240 + (0.5 - c.x) * Shop.PAGE.x, 80.1, 120 + (c.y - 0.5) * Shop.PAGE.y)
	sorts.start_afresh(); sorts.show_rows(0); sorts.cuts.visible = false; shop.forme.visible = true; set_view("lock")
	Motion.carry(block, home + Vector3(0, 7, 0), block.quaternion, 8, 0.7)
	await set_type()
	await fly(block, home + Vector3(0, 1.0, 0), 0.3).finished
	snd.play("thud", 1.7, -8)
	await Motion.carry(shop.planer, home + Vector3(0, 5.4, 0), Quaternion(), 8, 0.5).finished; snd.play("wood", 1.5, -12)
	hud.words("Lock up", "Two taps through a block of wood bed it down level with the type.")
	for i in 2:
		await blow(home + Vector3(0, 12.6 - 0.5 * i, 0), Vector3.DOWN, Vector3.BACK, 0.45 + 0.15 * i)
		block.position.y = (home.y + 0.5 * (1 - i)) * Wood.CM; shop.planer.position.y = (home.y + 5.4 - 0.5 * i) * Wood.CM; snd.play("plane", 1.0, -2); jolt(0.08)
	await pause_for(0.18); Motion.carry(shop.planer, Shop.PLANER, Quaternion(), 6, 0.5)
	block.queue_free(); block = null; sorts.cuts.visible = true
	wedge()

## The planing-block goes over the page, a tap at the head and a tap at the foot, so that all of it stands level.
func plane_down() -> void:
	for z in [-9.0, 9.0]:
		await Motion.carry(shop.planer, Vector3(240, 84.4, 120 + z), Quaternion(), 6 if z < 0 else 2.5, 0.46 if z < 0 else 0.3).finished; snd.play("wood", 1.5, -12)
		await blow(Vector3(240, 91.6, 120 + z), Vector3.DOWN, Vector3.BACK, 0.5); snd.play("plane", 1.0 if z < 0 else 0.94, -2); jolt(0.06); nudge(shop.planer, Vector3(0, -0.12, 0))
	Motion.carry(shop.planer, Shop.PLANER, Quaternion(), 6, 0.5)

## The four wedges are knocked up, and the forme goes to the press.
func wedge() -> void:
	hud.words("Lock up", "Picture and type are wedged tight in the iron frame." if draws() else "Block and type are wedged tight in the iron frame.")
	shaded = Motion.lift_shadow(shop.mallet, Vector2(11, 13)); if draws(): await plane_down()
	for i in 4:
		# the mallet strikes the shooting-stick, and the stick drives the wedge
		var q := at(shop.quoins[i]); var back := (Vector3(0, 0.34, 0.94) if i < 2 else Vector3(0.94, 0.34, 0)) * 9.0; var out := back.normalized(); var far := q + Vector3(0, 0.9, 0) + out * 25.0
		Motion.carry(shop.shooter, q + Vector3(0, 0.9, 0) + out * 9.8, Quaternion(Vector3.RIGHT, out), 5 if i % 2 == 0 else 3, 0.34)
		for k in 2:
			await blow(far, -out, Vector3.RIGHT if i < 2 else Vector3.BACK, 0.42 + 0.22 * k); nudge(shop.shooter, -out * 0.5)   # a tap to find it, then the blow
			tight[i] = 1 + 2 * k; seat_quoin(i); snd.play("wedge", 0.86 + 0.14 * k, -3 + 3 * k); jolt(0.08 + 0.06 * k)
		await pause_for(0.07)
	if mallet_tw: mallet_tw.kill()
	Motion.carry(shop.mallet, Stone.MALLET, Quaternion(), 6, 0.5); Motion.carry(shop.shooter, Shop.SHOOTER, Quaternion(Vector3.UP, 0.5), 5, 0.55)
	await pause_for(0.5); shaded.call(-1.0); shaded = Callable(); await to_press(); go("inking")

## The forme is heavy: one edge is raised first, then the whole; it is carried low across the shop, the eye going with it, and is let down on its far edge, then flat.
func to_press() -> void:
	var f: Node3D = shop.forme; var a := f.position; var b := shop.to_local(shop.coffin.to_global(Vector3(0, 5.4, 0) * Wood.CM)); var shade := Motion.lift_shadow(f, Vector2(48, 58))
	snd.play("wood", 0.7, -8); var up_ := func(v: float): f.rotation.z = -0.09 * v; f.position = a + Vector3(0, 0.022 * v, 0); shade.call(0.5 * v)
	await swing(up_, 0.0, 1.0, 0.30).finished
	set_view("inking"); watched = f; var c := f.position
	var over := func(v: float):
		var x := Motion.smooth((v - 0.04) / 0.90); var z := Motion.smooth(v / 0.72); var h := smoothstep(0.0, 0.34, v) - smoothstep(0.58, 1.0, v)
		f.position = Vector3(lerpf(c.x, b.x, x), lerpf(c.y, b.y + 0.022, x) + 0.24 * h, lerpf(c.z, b.z, z))
		f.rotation = Vector3(0.05 * sin(TAU * v) * sin(PI * v), 0.10 * sin(PI * v) * sin(PI * v), lerpf(-0.09, 0.075, smoothstep(0.15, 0.85, v)) - 0.05 * sin(TAU * v) * sin(PI * v)); shade.call(0.5 + 0.2 * sin(PI * v))
		if v > 0.7: watched = null
	var tw := create_tween(); tw.tween_method(over, 0.0, 1.0, 1.9); await tw.finished
	snd.play("wood", 0.6, -6); jolt(0.1); tw = create_tween()
	tw.tween_method(func(v: float): f.rotation.z = 0.075 * (1.0 - v); f.position.y = b.y + 0.022 * (1.0 - v); shade.call(0.5 * (1.0 - v)), 0.0, 1.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished; shade.call(-1.0); f.reparent(shop.coffin); f.rotation = Vector3.ZERO; f.position = Vector3(0, 5.4, 0) * Wood.CM
	snd.play("thud"); jolt(0.32)

# ---------- 4. the printing: three buttons ----------

func pause_for(t: float) -> Signal: return get_tree().create_timer(t).timeout

## A tool that is carried about over the work keeps its own colour, whether it goes through sun or shade.
func in_hand(n: Node3D) -> void:
	var own := {}
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var of := m.material_override as ShaderMaterial; if of == null: continue
		if not own.has(of): own[of] = of.duplicate(); own[of].set_shader_parameter("carried", 1.0)
		m.material_override = own[of]

## One blow of the mallet, from the wrist: its face meets `on`, going the way of `way`, the handle lying along `grip`. It is swung back
## without haste, hangs a moment, comes down fast, and springs back off what it struck.
var mallet_tw: Tween
func blow(on: Vector3, way_: Vector3, grip: Vector3, hard: float) -> void:
	if mallet_tw: mallet_tw.kill()
	var m: Node3D = shop.mallet; var held_so := Basis(-way_, grip.cross(-way_), grip).get_rotation_quaternion(); var ax := way_.cross(-grip).normalized()
	var pose := func(q: float, lift_: float) -> Array: var r := Quaternion(ax, q); return [(on + grip * 22.0 + r * (-grip * 22.0) + Vector3(0, lift_, 0)) * Wood.CM, r * held_so]
	var put := func(q: float, lift_: float): var p: Array = pose.call(q, lift_); m.position = p[0]; m.quaternion = p[1]
	var back_: Array = pose.call(hard, 2.0)
	if m.position.distance_to(back_[0]) > 0.16: await Motion.carry(m, back_[0] / Wood.CM, back_[1], 5, 0.38, 0.0).finished
	else:
		var p0 := m.position; var q0 := m.quaternion; await swing(func(v: float): m.position = p0.lerp(back_[0], v); m.quaternion = q0.slerp(back_[1], v), 0.0, 1.0, 0.24).finished
	var tw := create_tween(); tw.tween_method(func(v: float): put.call(hard + 0.10 * v, 2.0), 0.0, 1.0, 0.07).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(v: float): put.call((hard + 0.10) * (1.0 - v), 2.0 * (1.0 - v)), 0.0, 1.0, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	mallet_tw = create_tween(); mallet_tw.tween_method(func(v: float): put.call(v, v * 4.0), 0.0, 0.22 * hard + 0.03, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## What is struck gives, and comes back.
func nudge(n: Node3D, by_: Vector3) -> void:
	var p := n.position; var tw := n.create_tween(); tw.tween_property(n, "position", p + by_ * Wood.CM, 0.03); tw.tween_property(n, "position", p, 0.09).set_trans(Tween.TRANS_SINE)

## Pressing this only hurries what is on its way; nothing about the print changes.
const PACE := 1.18   # the work goes a little brisker than it is written down
func show_skip() -> void:
	Engine.time_scale = maxf(Engine.time_scale, PACE)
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
	if quality == "spoiled" and "screw" in led.gear: quality = "clean"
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
	set_view("dip"); await pause_for(trip_time * 0.45)   # one bends over the ink while the balls take it up
	for i in 3:   # worked round on the block
		var on := Vector2([-6, 6, 0][i], [-4, 3, 0][i]); await dab(Vector3(-78 + on.x, 80.6, 72 + on.y), 0.26 if i else 0.46, [-0.5, 0.45, 0.0][i])
		for s in [-6.6, 6.6]: shop.print_ink(on.x, on.y + s)
	set_view("ink")
	for z in [-13, 0, 13]:
		for x in ([-9, 0, 9] if z != 0 else [9, 0, -9]):
			await dab(Vector3(x, 78.8, 70 + z), 0.16 if x != -9 or z != -13 else 0.62, rng.randf_range(-0.28, 0.28), 11.0 if x == -9 and z == -13 else 4.5)
			for k in ink.size():
				var cx := (0.5 - (k % GW + 0.5) / GW) * Shop.PAGE.x; var cz := ((k / GW + 0.5) / GH - 0.5) * Shop.PAGE.y
				var d := minf(Vector2(cx - x, cz - z + 6.6).length(), Vector2(cx - x, cz - z - 6.6).length())
				ink[k] = maxf(ink[k], want_ink[k] * (1.0 - smoothstep(6.0, 9.5, d)))
			ink_tex.update(map_image(ink))
	ink = want_ink.duplicate(); ink_tex.update(map_image(ink))
	Motion.carry(b, Vector3(-78, 81, 72), Quaternion(), 10, 0.6)
	# the paper goes on, and both frames fold down over it
	hud.words("Ink", "A damp sheet goes on, and the frames fold down over the type.")
	sheet_m = Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.4, ang = 0.9, wob = 0.1, lo = -0.25, side = 0.0, turn = 0.6})
	sheet_m.set_shader_parameter("art", art_tex); sheet_m.set_shader_parameter("ink_map", ink_tex); sheet_m.set_shader_parameter("press_map", press_tex)
	if sheet: sheet.queue_free(); sheet = null
	set_view("lay"); await pause_for(trip_time * 0.55)   # the eye is on the heap before a sheet is taken from it
	sheet = Wood.plane(shop.tympan, Shop.SHEET.x, Shop.SHEET.y, sheet_m, sheet_off.x, -0.5, -33 + sheet_off.y, 6, true); sheet.rotation.z = PI
	for n in [sheet] + sheet.find_children("*", "GeometryInstance3D", true, false): if n is GeometryInstance3D: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # near the candle it would darken half the press
	snd.play("paper")
	await from_heap(sheet, 1.35)
	snd.play("paper", 1.2)
	await pause_for(0.10)
	fall(shop.open_frisket, 0.72, "paper", 1.5, 0.03); await pause_for(0.80)   # the one is not quite still when the other is already on its way
	set_view("pulling")
	await fall(shop.open_tympan, 0.78, "thud", 1.4, 0.022)
	await pause_for(0.35)
	go("pulling")

## A sheet lifted off the white heap and carried over to where it now lies.
func from_heap(n: Node3D, t: float) -> Signal:
	var a := shop.top_blank.global_transform; var b := n.global_transform; var qa := a.basis.get_rotation_quaternion(); var qb := b.basis.get_rotation_quaternion()
	var turned := qa * Quaternion(Vector3.UP, PI); if turned.angle_to(qb) < qa.angle_to(qb): qa = turned
	return Motion.leaf(n, Shop.SHEET, Transform3D(Basis(qa), a.origin + Vector3(0, 0.004, 0)), func(): return b, Vector3(75, 150, 60) * Wood.CM, t).finished   # past the edge of the open tympan and round before it

func dab(to: Vector3, t: float, twist := 0.0, high := 4.5) -> void:
	var b: Node3D = shop.balls; var a := b.position; var r := b.rotation; var on := to * Wood.CM; var roll_ := Vector3(-0.05 if b.rotation.x > 0.0 else 0.05, twist, 0); var way_ := create_tween()
	way_.tween_method(func(v: float): b.position = a.lerp(on, smoothstep(0.0, 1.0, v)) + Vector3(0, sin(PI * v) * high * Wood.CM, 0); b.rotation = r.lerp(roll_, smoothstep(0.0, 1.0, v)), 0.0, 1.0, t)   # it comes down with some weight, now on the one ball, now on the other
	await way_.finished
	snd.play("pat", 1.0, -3); jolt(0.02)
	for k in shop.ball:
		var give: Tween = k.create_tween(); give.tween_property(k, "scale", Vector3(1.09, 0.82, 1.09), 0.045).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		give.tween_property(k, "scale", Vector3(0.98, 1.04, 0.98), 0.07).set_trans(Tween.TRANS_SINE); give.tween_property(k, "scale", Vector3.ONE, 0.05)
	await pause_for(0.055)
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
	var tw := create_tween(); var was := [run]; var from := run
	tw.tween_method(func(k_: float):
		var v := lerpf(from, to, k_ * k_ * k_ * (4.0 - 3.0 * k_) * 0.45 + Motion.smooth(k_) * 0.55)   # it is slow to start, and runs up against its stop
		run = v; seat_carriage()
		if int(was[0] / 9) != int(v / 9): snd.play("wood", 0.5 + rng.randf() * 0.1, -10)
		was[0] = v, 0.0, 1.0, t)
	await tw.finished
	snd.play("wood", 0.8, -8); jolt(0.06 + 0.08 * clampf(absf(to - from) / 60.0, 0.0, 1.0))
	var give := 0.5 * signf(from - to); tw = create_tween(); tw.tween_method(func(k_: float): run = to + give * sin(PI * k_) * (1.0 - k_); seat_carriage(), 0.0, 1.0, 0.16); await tw.finished

## The old wood gives under the pull, and springs back when the bar is let go: strained follows the force like a stiff spring.
var strained := 0.0; var springing := 0.0; var shaken := 99.0
func give(dt: float) -> void:
	var to := clampf(force(), 0.0, 1.0) if stage in ["pull", "pulling"] else 0.0
	if to > 0.0 or absf(strained) + absf(springing) * 0.02 > 0.002:
		var step_ := minf(dt, 0.05) / 4.0
		for i in 4: springing += ((to - strained) * 2600.0 - springing * 22.0) * step_; strained += springing * step_
		shop.strain(strained)
	elif strained != 0.0: strained = 0.0; springing = 0.0; shop.strain(0.0)
	if shaken < 9.0: shaken += dt; shop.dusting(shaken)

## The bar swings, bites, stiffens and stops dead, and is held a breath; then it is led back by hand and laid on its catch.
func one_pull(which: int) -> void:
	var set_bar := func(v: float): pull = v; seat_bar()
	var full := bite() + 0.25
	await swing(set_bar, pull, -0.025, 0.13).finished   # taken in the hand
	var to_bite := create_tween(); to_bite.tween_method(set_bar, -0.025, bite(), 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT); await to_bite.finished
	quiet = true; snd.play("bite"); jolt(0.2)
	var groan := snd.groan(true)
	var tw := create_tween(); tw.tween_method(func(v: float): set_bar.call(lerpf(bite(), full, 1.0 - pow(1.0 - v, 2.0)) + 0.005 * sin(v * 34.0) * v * (1.0 - v)), 0.0, 1.0, 0.46)   # the whole back is in it now, and the wood trembles
	await tw.finished
	if groan: groan.stop()
	snd.play("home"); jolt(0.6); shaken = 0.0
	for j in GH:   # what lies under the platen now takes the ink
		var z := ((j + 0.5) / GH - 0.5) * Shop.PAGE.y + run
		if absf(z) > 11.6: continue
		for i in GW: pressure[j * GW + i] = maxf(pressure[j * GW + i], want_press[j * GW + i])
	press_tex.update(map_image(pressure))
	await pause_for(0.26)
	tw = create_tween()   # the press throws the bar back; the hand catches it, leads it home and lays it on its catch
	tw.tween_method(set_bar, full, bite() * 0.86, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_method(set_bar, bite() * 0.86, 0.0, 0.46).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(v: float): set_bar.call(0.022 * sin(PI * v) * (1.0 - v)), 0.0, 1.0, 0.13)
	await tw.finished
	quiet = false; snd.play("rest", 1.0, -7); jolt(0.03); snd.play("creak", 0.62, -17)   # and the wood settles

func wet_and_shift(m: ShaderMaterial) -> void:
	m.set_shader_parameter("wet", wetness); m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	m.set_shader_parameter("ink_map", ink_tex); m.set_shader_parameter("press_map", press_tex)

func lift() -> void:
	for m in [sheet_m, hud.sheet_rect.material]: wet_and_shift(m)
	sheet_m.set_shader_parameter("is_printed", 1.0)
	set_view("reading"); quiet = true
	await get_tree().create_timer(1.1).timeout   # nothing at all is heard; then the sheet comes away
	snd.play("peel")
	await swing(shop.open_tympan, 0.0, 0.07, 0.45).finished
	throw_open(shop.open_tympan, 0.07, 1.05); await pause_for(0.80)   # it once sprang open, and its paper was a flash of white
	await throw_open(shop.open_frisket, 0.0, 0.85)

## A frame thrown open: it goes over by its own weight at the end, comes against its stay, and gives a little.
func throw_open(f: Callable, from: float, t: float) -> void:
	var tw := create_tween(); tw.tween_method(func(v: float): f.call(lerpf(from, 1.0, Motion.smooth(v) * 0.5 + v * v * (3.0 - 2.0 * v) * 0.5)), 0.0, 1.0, t)
	tw.tween_callback(func(): snd.play("wood", 1.1, -11)); tw.tween_method(func(v: float): f.call(1.0 - 0.014 * sin(PI * v) * (1.0 - v)), 0.0, 1.0, 0.22); await tw.finished

func what_it_is() -> Array:
	match quality:
		"clean": return ["Clean.", "Black, sharp and even."]
		"pale": return ["Pale.", "The ink went on thin, and in places it hardly took. Still, it can be read."]
	return {"flooded": ["Spoiled.", "Too much ink. The lines have run together."],
		"slipped": ["Spoiled.", "The paper slipped, and the page is jammed into one corner."],
		"missed": ["Spoiled.", "The second pull went wrong, and the foot of the page barely printed."]}[fault]

func enter_reading() -> void:
	slow(); quiet = false; hud.step(3)
	hud.stand_sheet(0.30)
	hud.show_reading([what_it_is()] + ([] if by == "you" else [["%s’s work." % {boy = "The apprentice", jm = "The journeyman"}[by], "The first sheet off the press, brought to you before it is hung up."]]))
	hud.words("The sheet", "It comes off the press." if by == "you" else "%s brings you the first sheet off the press." % {boy = "The apprentice", jm = "The journeyman"}[by], "The shop’s luck, good or bad: nothing you chose made it so.")
	if lesson: teach("read")
	else: hud.hold_up(true)
	if sheet and sheet.visible: into_hand()
	else: in_hand_ = 1.0; hud.bring_sheet(Vector2(hud.root.size.x * 0.4, hud.root.size.y * 1.4), 420.0)   # another's sheet is brought in from below
	hud.set_buttons([["Hang it up", func(): go("hanging")]])

## Where a sheet must stand in the shop, before the eye and square to it, to be seen exactly where `r` is on the glass.
func before_eye(r: Rect2) -> Transform3D:
	var k := hud.scale.x; var tall := get_viewport().get_visible_rect().size.y; var far := Shop.SHEET.y * Wood.CM * tall / (2.0 * tan(deg_to_rad(cam.fov) / 2.0) * r.size.y * k)
	var b := cam.global_basis.orthonormalized(); return Transform3D(Basis(b.x, b.z, -b.y), cam.project_position(r.get_center() * k, far))
## The sheet itself comes off the tympan, bends, turns to you, and in the last of its flight becomes the one you read.
var in_hand_ := 1.0
var flight: Tween
func into_hand() -> void:
	in_hand_ = 0.0; var home := hud.sheet_at_now(); hud.sheet_rect.modulate.a = 0.0; hud.read_panel.modulate.a = 0.0; var s := sheet; var a := s.global_transform
	var via := a.origin.lerp(cam.global_position, 0.45) + Vector3(0, 0.20, 0); snd.play("paper", 0.9)
	var seen := func(v: float):
		in_hand_ = v; if v < 0.72: return
		var c := s.global_position; var up := s.global_basis.z.normalized() * Shop.SHEET.y / 2 * Wood.CM; var k := hud.scale.x; var h := cam.unproject_position(c - up).distance_to(cam.unproject_position(c + up)) / k; var w := h * 0.7548
		hud.put_sheet(Rect2(cam.unproject_position(c) / k - Vector2(w, h) / 2, Vector2(w, h)), smoothstep(0.74, 0.94, v)); hud.read_panel.modulate.a = smoothstep(0.80, 1.0, v)
	flight = Motion.leaf(s, Shop.SHEET, a, func(): return before_eye(home), via, 1.05, 0.72, seen)
	await flight.finished
	hud.sheet_rect.modulate.a = 1.0; hud.read_panel.modulate.a = 1.0; hud.lay_sheet(); s.visible = false; in_hand_ = 1.0

# ---------- 5. hanging up, and what the customer says ----------

func enter_hanging() -> void:
	from_hand = Transform3D(); if in_hand_ < 1.0: from_hand = sheet.global_transform; flight.kill(); sheet.visible = false; in_hand_ = 1.0   # sent to the line while it was still in the air: it goes on from there
	elif hud.sheet_rect.visible: from_hand = before_eye(hud.sheet_at_now())
	if from_hand != Transform3D(): hud.let_go()
	hud.step(4); hud.hide_reading()
	if sheet: sheet.queue_free(); sheet = null
	if by == "you":
		hung += 1
		if quality == "clean": good += 1
	hang_up()
	shop.forme.reparent(shop); shop.forme.visible = false
	delivered(led.start(order, text, by, quality, {way = way, border = border, design = pic}))

## The sheet is out of the shop’s hands: its account, or, for a big picture, when it will be dry.
func delivered(f: Dictionary) -> void:
	stage = "hanging"; hud.step(4); hud.hide_reading(); set_view("hanging"); hud.status(led)
	if order.id == "wf-devils": laid = [way, border]
	if order.id == "wf-devils": devil = {order = order, text = text, art = art_tex, ink = ink.duplicate(), pressure = pressure.duplicate(), wetness = wetness, off = sheet_off, quality = quality}
	if f.is_empty(): on_the_press(order, text, by)
	else: tally(f)
	if lesson: teach("hung"); hud.set_buttons([["Shut the shop", close_up]])
	elif led.over != "": hud.set_buttons([["Go on", func(): go("over")]])
	else: hud.set_buttons([["The counter", back_to_orders]])

## The first sheet goes from your hands to the line, the others are lifted up after it from below. Each swings under its cord till it is still.
var from_hand := Transform3D()
func to_line(p: MeshInstance3D) -> void:
	var b := p.global_transform; var t := p.transform; snd.play("paper")
	await Motion.leaf(p, Shop.SHEET, from_hand, func(): return b, from_hand.origin.lerp(b.origin, 0.5) + Vector3(0, 0.16, 0), maxf(0.95, trip_time * 0.82)).finished
	if is_instance_valid(p): p.transform = t; dangle(p, 0.0, 0.16, 0.0, 1.0)
func up_on_line(p: MeshInstance3D, wait: float, pitch: float, side: float) -> void:
	p.visible = false; var tw := p.create_tween(); tw.tween_interval(maxf(0.01, wait)); tw.tween_callback(func(): p.visible = true; snd.play("paper", pitch, 0 if wait == 0.0 else -12); dangle(p, 0.85, 0.24, 0.07 * side, side))
func dangle(p: MeshInstance3D, below: float, much: float, askew: float, side: float) -> void:
	var t := p.transform; var pin_ := Motion.cord(Shop.SHEET.y); var top := t * pin_; var tw := p.create_tween()
	var hang_ := func(s: float):
		var dies := exp(-2.4 * s) * (1.0 - s / 2.6); var up := 1.0 - pow(1.0 - minf(s / 0.66, 1.0), 3.0); var b := Basis(Vector3.FORWARD, askew * dies * cos(5.0 * s)) * Basis(Vector3.RIGHT, side * much * dies * sin(6.2 * s + 0.6)) * t.basis
		p.transform = Transform3D(b, top - Vector3(0, below * (1.0 - up), 0) - b * pin_); Motion.bend(p, Shop.SHEET.x, Shop.SHEET.y, 0.0, 0.0, 1.5 * dies, s * 7.0, 1.0 if s >= 2.6 else maxf(0.001, smoothstep(-0.02, 0.22, s) if below == 0.0 else smoothstep(0.34, 0.62, s)))   # its head is thrown over the cord as it gets there
	hang_.call(0.0); tw.tween_method(hang_, 0.0, 2.6, 2.6)   # at once, or it is seen for a moment where it will hang
	tw.tween_callback(func(): p.transform = t)

func hang_up() -> void:
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.6, ang = 0.9, wob = 0.1, lo = -0.25, side = 0.0, turn = 0.6})
	m.set_shader_parameter("art", art_tex)
	m.set_shader_parameter("ink_map", map_tex(ink)); m.set_shader_parameter("press_map", map_tex(pressure))
	m.set_shader_parameter("wet", wetness); m.set_shader_parameter("is_printed", 1.0)
	m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y))
	# the day's run fills the near line, copy after copy; one of each stays on the far line until the week is out
	run_down()
	last_hung = null
	for i in 6:
		var mc: ShaderMaterial = m if i == 0 else m.duplicate()
		var p := pin(mc, [152, 190, 114, 228, 76, 266][i], 190); p.set_meta("run", true)
		if i == 0: last_hung = p
		mc.set_shader_parameter("lot", 0.2)   # one run is all on one paper
		if i == 0 and from_hand != Transform3D(): to_line(p)
		else: up_on_line(p, 0.0 if i == 0 else trip_time * 0.82 + (i - 1) * 0.19, 1.0 + i * 0.04, 1.0 if i % 2 else -1.0)
	shop.top_sheet.material_override = m.duplicate()
	var kept := pin(m.duplicate(), 226 - (week_hung % 12) * 36, -70); kept.set_meta("week", true); if order.id == "wf-devils": kept.set_meta("devils", true)
	week_hung += 1

## The run is dry and goes to its customer. What the week has made stays on the far line.
func run_down() -> void:
	for old in shop.line_g.get_children(): if old.has_meta("run"): old.queue_free()

## The same, seen: as you walk away the sheets come off the cord one after another, float over to the printed heap on the paper bench and lie down there.
func take_down() -> void:
	var up := shop.line_g.get_children().filter(func(q): return q.has_meta("run") and not q.has_meta("going") and not q.is_queued_for_deletion()); up.sort_custom(func(a, b): return a.position.x > b.position.x)   # those in your way first
	for i in up.size():
		var p: MeshInstance3D = up[i]; p.set_meta("going", true); var tw := p.create_tween(); tw.tween_interval(0.02 + i * 0.16)
		tw.tween_callback(func(): float_down(p, i))
func float_down(p: MeshInstance3D, i: int) -> void:
	p.visible = true; snd.play("paper", 0.92 + i * 0.03, -9.0 - i * 1.5); var a := p.global_transform; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var goal := func() -> Transform3D: var t: Transform3D = shop.top_sheet.global_transform; t.origin.y += 0.002 + i * 0.0006; return t
	var b: Transform3D = goal.call(); await Motion.leaf(p, Shop.SHEET, a, goal, a.origin.lerp(b.origin, 0.35) + Vector3(0, -0.10, 0.42), 1.15 + i * 0.03).finished
	if is_instance_valid(p): p.queue_free()

func pin(m: ShaderMaterial, x: float, z: float) -> Node3D:
	var p := Wood.plane(shop.line_g, Shop.SHEET.x, Shop.SHEET.y, m, x, 187, z, 4, true)
	var to_room := z < 0.0   # the far line faces the room, the near one the press
	m.set_shader_parameter("faces", 1.0 if to_room else -1.0)
	# it hangs over the cord, square to it and along its slope
	var end_ := (-196.0 if to_room else -230.0) if x < 50.0 else 338.0; var up_ := (213.0 if x < 50.0 else 214.0) - 208.0; var on := Vector3(x, 208.0 + up_ * (x - 50.0) / (end_ - 50.0), z) * Wood.CM
	p.basis = Basis(Vector3.BACK, atan(up_ / (end_ - 50.0))) * Basis.from_euler(Vector3(PI / 2 + 0.03, (0.0 if to_room else PI) + rng.randf_range(-0.012, 0.012), 0)); p.position = on - p.basis * Motion.cord(Shop.SHEET.y)
	Motion.bend(p, Shop.SHEET.x, Shop.SHEET.y, 0.0, 0.0, 0.0, 0.0, 1.0); m.set_shader_parameter("lot", fposmod(x * 0.0731 + z * 0.0577, 1.0)); return p


# ---------- 6. the night ----------

func to_bed() -> void:
	if busy: return
	busy = true; hud.set_buttons([]); clear_front()
	hud.words("Night", "You bank the fire, and put out the last candle.", "In a printing-house, a candle left burning costs a fine.")
	await pause_for(0.8); quiet = true; await put_out(); quiet = false
	if not devil.is_empty():
		order = devil.order; text = devil.text; art_tex = devil.art; ink = devil.ink; pressure = devil.pressure; wetness = devil.wetness; sheet_off = devil.off; quality = devil.quality; devil = {}
		await dream_of(devil_sheet()); return
	night = "none"; hud.words("", "")
	await pause_for(0.5); wake(); darken(0.0, 1.4)

## The last candle: it leans, flares once and is gone; the dark comes in on where it stood; the wick glows a moment, and the banked fire down the edge of the door; then nothing. Under two seconds in all.
var snuffed := false; var red: ColorRect
func put_out() -> void:
	var at: Vector3 = shop.flames[LAST].global_position; plate.last_light = at
	var dims := create_tween(); dims.tween_property(self, "candle", 0.4, 0.08); dims.tween_property(self, "candle", 1.15, 0.09); dims.tween_property(self, "candle", 0.6, 0.06); await dims.finished
	snuffed = true; snd.play("puff", 1.0, -4); plate.smoke(at)
	var falls := create_tween().set_parallel(); falls.tween_property(self, "candle", 0.0, 0.45); falls.tween_method(close_in, 0.0, 1.0, 0.5); await falls.finished
	var dies := create_tween(); dies.tween_method(glow, 1.0, 0.72, 0.6); dies.tween_method(glow, 0.72, 0.0, 0.3).set_trans(Tween.TRANS_SINE); await dies.finished
	await darken(1.0, 0.15).finished; close_in(0.0); snuffed = false; await pause_for(0.3)
func close_in(k: float) -> void:
	plate.closing = k
	if red == null: red = ColorRect.new(); red.set_anchors_preset(Control.PRESET_FULL_RECT); red.mouse_filter = Control.MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = preload("res://shaders/snuffed.gdshader"); red.material = m; suite.film.add_child(red)
	red.visible = k > 0.0; red.material.set_shader_parameter("black", smoothstep(0.55, 1.0, k)); glow(smoothstep(0.15, 0.6, k))
func glow(g: float) -> void:
	var m: ShaderMaterial = red.material; var px := get_viewport().get_visible_rect().size; var full := Vector2(get_viewport().size) / px   # the shader counts in the screen's own pixels
	m.set_shader_parameter("candle", Looks.filmed(Looks.last.flame)); m.set_shader_parameter("fire", Looks.filmed(Looks.last.ember_hot)); m.set_shader_parameter("glow", g); m.set_shader_parameter("t", Time.get_ticks_msec() * 0.001); m.set_shader_parameter("unit", px.y * full.y / 720.0)
	m.set_shader_parameter("wick_px", cam.unproject_position(plate.last_light) * full)
	for q in [["door_a", 20.0], ["door_b", 150.0]]: m.set_shader_parameter(q[0], cam.unproject_position(shop.door.to_global(Vector3(71.5, q[1], 0) * Wood.CM)) * full)   # the sill itself is hidden by the paper bench

## Full dark over everything, the grain of the film as well; it never catches the mouse.
var night_: ColorRect
var laid := ["under", ""]   # how the sheet of devils was set out
func darken(to: float, long: float) -> Tween:
	if night_ == null:
		var over := CanvasLayer.new(); over.layer = 100; add_child(over); night_ = ColorRect.new(); night_.color = Color(0, 0, 0, 0); night_.set_anchors_preset(Control.PRESET_FULL_RECT); night_.mouse_filter = Control.MOUSE_FILTER_IGNORE; over.add_child(night_)
	night_.visible = true; var t := create_tween(); t.tween_property(night_, "color:a", to, long).set_trans(Tween.TRANS_SINE)
	if to == 0.0: t.tween_callback(func(): night_.visible = false)
	return t

## Where the Devil is shaped: from the panel (F2), or with #devil at the end of the page's address.
var studio: CanvasLayer
func shape_devil() -> void:
	if is_instance_valid(studio) or dream: return
	studio = DevilSuite.new(); studio.g = self; add_child(studio)
## Where the looks of the dreams are made: likewise, or with #dreams.
func shape_dreams() -> void:
	if is_instance_valid(studio) or dream or busy: return
	studio = DreamSuite.new(); studio.g = self; add_child(studio)
## Where his movement is made.
func shape_moves() -> void:
	if is_instance_valid(studio) or dream or busy: return
	studio = MoveSuite.new(); studio.g = self; add_child(studio)

## #dream at the end of the page's address: the Devil sheet is printed already, and it is night.
func straight_to_bed(tone := 2) -> void:
	if busy or dream: return
	busy = true
	order = book.orders.filter(func(o): return o.id == "wf-devils")[0]; text = order.texts[tone]
	set_quality("clean", 5); ink = want_ink.duplicate(); pressure = want_press.duplicate()
	art_tex = await page.set_out(order, text, "under", ""); led.fill()
	clear_front(); hud.hide_reading(); hud.set_buttons([]); dusk = 1.0; set_view("order"); trip = 1.0; place_camera(0.0, true); busy = true; candle = 0.0; darken(1.0, 0.01)
	await dream_of(devil_sheet())

## The sheet of devils where it really hangs: the one that is kept of it on the far line, till the week is out.
func devil_sheet() -> MeshInstance3D:
	for p in shop.line_g.get_children(): if p.has_meta("devils") and not p.is_queued_for_deletion(): return p
	var p := pin(as_printed(), 226, -70); p.set_meta("week", true); p.set_meta("devils", true); return p

## Into the dream by way of the sheet, see threshold.gd.
func dream_of(p: MeshInstance3D) -> void:
	busy = true; quiet = true; clear_front(); put_by_hud(); var way_in := Threshold.new(); add_child(way_in); way_in.setup(self, p.material_override)
	var home := p.transform; await way_in.come(p); p.transform = home; p.visible = true; Motion.bend(p, Shop.SHEET.x, Shop.SHEET.y, 0.0, 0.0, 0.0, 0.0, 1.0); quiet = false
	fall_asleep(); dream.write_on_walls(way_in.m.get_shader_parameter("art2"), way_in.later); busy = true; await way_in.read(); held = false; busy = false; way_in.rip(dream.open)

func put_by_hud() -> void: for c in hud.root.get_children(): if not c.has_meta("was"): c.set_meta("was", c.visible); c.visible = false
func as_printed() -> ShaderMaterial:
	var m := Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.6, ang = 0.9, wob = 0.1, lo = -0.25, side = 0.0, turn = 0.6})
	m.set_shader_parameter("art", art_tex); m.set_shader_parameter("ink_map", map_tex(ink)); m.set_shader_parameter("press_map", map_tex(pressure))
	m.set_shader_parameter("wet", wetness); m.set_shader_parameter("is_printed", 1.0); m.set_shader_parameter("shift", Vector2(sheet_off.x / Shop.PAGE.x, -sheet_off.y / Shop.PAGE.y)); return m

func outdoors() -> void:
	shop.visible = false; room_lights = [plate.flame if plate.flame else room_lights[0]]; plate.flame = null   # the graver now goes by the moon
	for l in plate.get_children(): if l is Light3D: l.visible = false
	for c in [cam, plate.lit_cam]: c.near = 0.12; c.far = 260.0
func fall_asleep() -> void: lie_down(text.tier, as_printed(), {clean = 0.0, pale = 0.22, spoiled = 0.34}[quality], rng.randi())
## The dream is built beforehand, unseen, while it is black: it takes a while. For two pictures it is drawn under the dark, so that its stuffs are ready as well.
var made_ready: Dream
func make_ready() -> void:
	made_ready = Dream.new(); made_ready.jolt = jolt; made_ready.visible = false; add_child(made_ready); made_ready.setup(plate, snd, hud, text.tier, as_printed(), {clean = 0.0, pale = 0.22, spoiled = 0.34}[quality], rng.randi())
	await get_tree().process_frame; if night_ and night_.visible and night_.color.a > 0.99: made_ready.visible = true; await get_tree().process_frame; await get_tree().process_frame; made_ready.visible = false
func lie_down(tier: String, m: ShaderMaterial, worn: float, seed_: int) -> void:
	clear_front(); put_by_hud(); outdoors()
	Looks.apply(1.0); Inks.give("evening", 1.0); Inks.give("gloom", 0.0); suite.shut();   # by the light of the shop at night
	shop.stock.g.visible = false; dream = made_ready if made_ready else Dream.new()
	stage = "dream"; busy = false; held = false; kick = 0; kick_v = 0
	if made_ready: made_ready = null; dream.visible = true
	else: dream.jolt = jolt; add_child(dream); dream.setup(plate, snd, hud, tier, m, worn, seed_)
	dream.over.connect(wake_from); dream.indoors = indoors
	dream.begin()

## The dream ends in the shop itself, by its last candle: the street is left behind, and all in here is as it was when you lay down.
func indoors(r: Refuge) -> void:
	for c in [cam, plate.lit_cam]: c.near = 0.05; c.far = 12.0
	plate.flame = room_lights[0]; for l in plate.get_children(): if l is Light3D: l.visible = true
	shop.visible = true; plate.dusk_was = -1.0; plate.dusk(1.0); plate.burning = 0.1; plate.motes.visible = false; snuffed = false
	shop.wall_m.set_shader_parameter("deep", 0.93); shop.back_m.set_shader_parameter("deep", 0.93); shop.shade(1.0); shop.door.rotation.y = PI * 1.5; ajar = 0.0
	Inks.give("gloom", 0.55); Inks.give("focus", Vector3(0.6, 0.9, 0.6))
	light.position = shop.flames[LAST].global_position + Vector3(0, 0.12, 0)
	r.shop = shop; r.light = light; r.flame = shop.flames[LAST]; for f in shop.flames: f.visible = f == r.flame

func tick_dream(dt: float) -> void:
	if studio is DreamSuite: studio.drive(dt); return
	dream.tick(dt, mouse, get_viewport().get_visible_rect().size, held, kick)
func move_dream(rel: Vector2) -> void: dream.moved_mouse(rel, get_viewport().get_visible_rect().size)

func wake_from(was_caught: bool) -> void:
	night = "caught" if was_caught else "home"; leave_dream(); wake()
func leave_dream() -> void:
	dream.get_parent().remove_child(dream); dream.queue_free(); dream = null; shop.stock.g.visible = true; plate.dusk_was = -1.0
	for c in [cam, plate.lit_cam]: c.near = 0.05; c.far = 12.0
	plate.flame = room_lights[0]
	for l in plate.get_children(): if l is Light3D: l.visible = true
	shop.visible = true
	for c in hud.root.get_children(): if c.has_meta("was"): c.visible = c.get_meta("was"); c.remove_meta("was")

func wake() -> void:
	candle = 0.0; create_tween().tween_property(self, "candle", 1.0, 1.6).set_trans(Tween.TRANS_SINE); create_tween().tween_property(self, "dusk", 0.0, 1.6).set_trans(Tween.TRANS_SINE)   # the sun comes up
	lesson = false; stage = "order"; order = {}
	news = led.morning()
	if led.day % Ledger.DAYS == 0:
		week_hung = 0
		for p in shop.line_g.get_children(): if p.has_meta("week"): p.queue_free()
	set_view("order"); trip = 1.0; place_camera(0.0, true); busy = false
	morning()

## The day goes by with the work: each sheet you print takes the sun further. The room darkens away from where you are busy.
var hour := 0.0; var suite: Suite; var pace: Pace; var close_up_ := 0.0
func motes_and_gloom(dt: float, jump: bool) -> void:
	var late := 0.0 if led.used.get("you", -1) != led.day else 1.0
	if late == 0.0 and led.used.get("boy", -1) == led.day: late = 0.5
	# the sun stands still while one works, and goes on, without haste, once one is back at the counter
	if jump or late < hour: hour = late
	elif stage in ["order", "start", "news", "closing"]: hour = move_toward(hour, late, dt * 0.12)
	plate.time_of_day(snappedf(hour, 0.005)); plate.motes.visible = dusk < 0.3 and not plate.wet
	var room_ := view in ["order", "start", "news", "closing"]
	var v = VIEWS.get(view, VIEWS.room); var at: Vector3 = (Vector3(60, 90, 60) if room_ else v[1]) * Wood.CM
	if stage == "reading" and in_hand_ < 1.0 and sheet: at = sheet.global_position   # the eye keeps to the sheet that is coming
	focus = at if jump else focus.lerp(at, 1.0 - exp(-dt * 2.5)); gloom = lerpf(gloom, 0.55 if room_ else 1.0, 1.0 if jump else 1.0 - exp(-dt * 2.5))
	Inks.give("focus", focus); Inks.give("gloom", gloom)
var focus := Vector3(0.6, 0.9, 0.6); var gloom := 0.55

## The two heaps by the press: what paper is used up goes, half a ream at a time, from the white heap to the printed one.
## The carrier has the printed sheets away before morning.
var heap_w := -1; var heap_d := 0; var heap_day := -1; var heap_t := 0.0
func heaps(dt: float) -> void:
	var want := led.paper * 2
	if led.day != heap_day or want > heap_w:
		var came := heap_day == led.day; heap_d = 0 if led.day != heap_day else heap_d; heap_day = led.day; heap_w = want; lay_out(came)
	elif want == heap_w or stage != "order" or moving() or heap_t + dt < 0.16: heap_t += dt; lay_out(true)
	else: heap_t = 0.0; heap_w -= 1; heap_d = mini(heap_d + 1, Shop.SLABS); lay_out(true); snd.play("paper", 0.8 + rng.randf() * 0.1, -12)
## The white heap is the paper that is open; whatever is more than that is still in its wrappers, see stock.gd.
var heaps_lie := []
func lay_out(seen_: bool) -> void:
	shop.stock.g.visible = dream == null
	var wrapped := maxi(0, ceili(heap_w / 2.0) - Stock.OPEN / 2)
	if heaps_lie != [heap_w, heap_d]: heaps_lie = [heap_w, heap_d]; shop.set_heaps(mini(heap_w - wrapped * 2, Shop.SLABS), heap_d)
	if shop.stock.show(wrapped, led, not seen_): snd.play("wood", 1.1, -12)

## The door to the room behind is shut as evening comes, so that the last candle is all the light there is, and opened in the morning.
## Whoever looks at the hearth itself has gone through it.
var ajar := 1.0; var flung := 0.0   # whoever goes to the blocks throws it right back against the wall
func shut_door(jump: bool) -> void:
	var now := 1.0 - smoothstep(0.05, 0.92, dusk * (1.0 - by_fire)); var wide := move_toward(flung, 1.0 if view in ["by_blocks", "by_book", "by_books"] else 0.0, 9.0 if jump else get_process_delta_time() * 1.6); if now == ajar and wide == flung: return
	flung = wide
	if not jump and by_fire == 0.0 and now != ajar:
		if ajar == 1.0: snd.play("creak", 0.9, -15)
		elif now == 0.0: snd.play("knock", 1.5, -13); snd.play("wood", 0.9, -14)
	ajar = now; shop.door.rotation.y = lerpf(lerpf(PI * 1.5, PI - 0.17, ajar), PI / 2 + 0.10, smoothstep(0.0, 1.0, flung))

var shaded := Callable()   # the soft shadow of the mallet, while it is in use
var by_fire := 0.0   # by the hearth nothing but the fire gives light, not even the last candle in the shop
func place_camera(dt: float, jump := false) -> void:
	plate.wet = Street.rains(led.day, weather); street.wet = plate.wet and dream == null; street.day = 0.0 if dream else 1.0 - dusk
	street.hush = 1.0 if quiet or dream or stage == "reading" else 0.0
	if dream == null: plate.air(Looks.blur, focus, dusk < 0.7 and not plate.wet and Looks.last.get("ray", 0.0) > 0.01)
	if dream: street.fire = 0.0; return   # the dream has its own eyes
	super(dt, jump); heaps(dt)
	if shaded.is_valid(): shaded.call(0.55)
	if stage == "order" and not moving(): traces.follow(led)
	plate.burning = minf(lerpf(0.10, 1.0, candle), lerpf(1.0, lerpf(0.2, 0.85, by_fire), smoothstep(0.35, 0.95, dusk)))   # it dies down as the day does, and is banked with the last candle; but whoever goes in to it of an evening stirs it up, for they have no other light
	by_fire = move_toward(by_fire, 1.0 if view in ["hearth", "by_blocks", "by_book", "by_books"] else 0.0, 9.0 if jump else dt * 1.5)
	shut_door(jump)
	light.light_energy *= candle * lerpf(1.0, pow((plate.burning - 0.1) / 0.9, 2.0), by_fire); street.fire = plate.burning; motes_and_gloom(dt, jump)
	give(dt)
	close_up_ = move_toward(close_up_, 1.0 if stage in ["compose", "set", "lock", "cut", "ink", "inking", "pulling", "reading"] and not suite.sample else 0.0, dt * 0.7); Looks.apply(dusk, snappedf(close_up_, 0.02)); if Looks.apply_cards(snappedf(dusk, 0.1)): hud.dress()
	plate.dusk(dusk); shop.wall_m.set_shader_parameter("deep", lerpf(0.58, 0.93, dusk)); shop.back_m.set_shader_parameter("deep", lerpf(0.58, 0.93, dusk))
	shop.shade(dusk); shop.patch_m.set_shader_parameter("glow", 0.5 * (1.0 - dusk)); shop.patch_m.set_shader_parameter("lo", lerpf(0.05, 0.62, dusk))
	near_work = move_toward(near_work, 1.0 if view in ["lock", "cut", "compose"] and dusk == 0.0 else 0.0, dt * 1.2); RenderingServer.global_shader_parameter_set("pool", smoothstep(0.0, 1.0, near_work) * close_light)
	light.position = light.position.lerp(shop.flames[LAST].global_position + Vector3(0, 0.12, 0), dusk * (1.0 - by_fire)); light.light_energy *= 1.0 + 0.9 * dusk
	for i in shop.flames.size(): shop.flames[i].visible = dusk < 0.3 or i == LAST and candle > 0.1 and not snuffed   # the rest are snuffed

# ---------- the sheet on the wall ----------

func over_leaf() -> bool: return view == "order" and not lesson and near_px(House.LEAF) < cam.unproject_position((House.LEAF + Vector3(0, 13, 0)) * Wood.CM).distance_to(cam.unproject_position(House.LEAF * Wood.CM))
func press_order(_r: bool) -> void: if over_leaf(): examine()
func examine() -> void:
	clear_front(); snd.play("paper", 0.9, -8); go("leaf")
func enter_leaf() -> void:
	hud.words("Nailed to the wall", "“The World turn’d upside down,” printed in London this year, 1647, for John Smith.", "T. J. mocks these distracted times: the cart goes before the horse, and the mouse hunts the cat.")
	hud.set_buttons([["Back to the shop", func(): go("order")]])
