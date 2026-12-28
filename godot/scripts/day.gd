extends "res://scripts/main.gd"
## The day's work: three orders come in, you take one, choose its words and its page, cut the block, and the shop prints it.
## The hand-played printing is retired to main.gd, whose camera and machinery this uses.

const ODDS := {clean = 0.80, pale = 0.17, spoiled = 0.03}
const DAYS := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
const TIERS := {plain = "Plain", sensational = "Sensational", inflammatory = "Inflammatory"}
const CUTS := 5
const MAP := 128

var book: Dictionary          # orders, people, blocks
var borders: Dictionary
var page: Page
var day := 0
var seen: Array[String] = []  # orders offered since they last all came round
var offers := []
var caller := 0                # which of the three is at the door
var waiting := []             # those asked to wait
var line_l: Label
var line_tw: Tween
var order := {}
var text := {}
var way := "under"
var border := ""
var shelf := {}               # blocks already cut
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

func _ready() -> void:
	rng.randomize(); Engine.time_scale = 1.0
	book = JSON.parse_string(FileAccess.get_file_as_string("res://data/orders.json"))
	borders = JSON.parse_string(FileAccess.get_file_as_string("res://data/borders.json"))
	VIEWS.order = [Vector3(-50, 151, 130), Vector3(-60, 138, 288), 46.0, Vector3(30, 176, 190)]; VIEWS.inking = VIEWS.ink; VIEWS.pulling = VIEWS.pull; VIEWS.reading = VIEWS.peel; VIEWS.hanging = VIEWS.wait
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
	VIEWS.start = VIEWS.room; view = "start"; eye = VIEWS.start[0]; facing = aim(VIEWS.start); from_eye = eye; from_facing = facing
	place_camera(0.0, true)
	hand = hud.label("☞", 46, hud.roman); hand.add_theme_color_override("font_outline_color", Hud.INK); hand.add_theme_constant_override("outline_size", 12)
	hand.visible = false; hud.root.add_child(hand)
	go("start")

# ---------- 0. the first morning ----------

func enter_start() -> void:
	hud.step(-1)
	hud.hung.text = today()
	hud.words("The shop is yours", "London, 1647. A press, a case of type, and an apprentice who knows the trade.", "Your first job can be a lesson, a few minutes long.")
	hud.set_buttons([["I know the work", begin.bind(false)], ["Show me the work", begin.bind(true)]])

func begin(learn: bool) -> void:
	lesson = learn; learnt = 0
	go("order")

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
func today() -> String: return DAYS[day % 6]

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
	hud.step(0); clear_front(); hud.hide_reading()
	offers = first_job() if lesson else deal(); caller = 0; waiting = []
	hud.hung.text = today() + ("" if hung == 0 else ". %d %s hung up, %d clean" % [hung, "sheet" if hung == 1 else "sheets", good])
	hud.words("%s morning" % today(), "The shop opens. There is time for one sheet today.")
	teach("knock"); knock()

## Somebody knocks; the top half of the door swings in, and there they are.
func knock() -> void:
	busy = true; hud.set_buttons([])
	var o: Dictionary = offers[caller]; var p := person(o.from)
	shop.open_door(0); shop.caller.visible = false; shop.note_g.visible = false
	while moving(): await get_tree().process_frame
	await pause_for(0.35)
	for i in 3: snd.play("tack", 0.34 + 0.03 * i, 5); snd.play("thud", 1.9, -5); await pause_for(0.19)
	await pause_for(0.35)
	if stage != "order": return
	if p.face: shop.caller_m.set_shader_parameter("art", load("res://art/faces/%s.png" % o.from))
	shop.caller.visible = p.face; shop.note_g.visible = not p.face
	var y: float = shop.caller.position.y
	snd.play("creak", 1.5, -4)
	await swing(shop.open_door, 0.0, 1.0, 0.55).finished
	create_tween().tween_property(shop.caller, "position:y", y, 0.3).from(y - 0.05).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	busy = false
	say_order(o)

func pause_for(t: float) -> Signal: return get_tree().create_timer(t).timeout

## What they want, spoken: the words come as they are said. A click brings the rest at once.
func say_order(o: Dictionary) -> void:
	clear_front(); var p := person(o.from)
	var c := hud.panel(Hud.PAPER); c.position = Vector2(690, 84); front.add_child(c)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 4); c.add_child(v)
	v.add_child(hud.label(p.name, 28, hud.sc, Hud.INK))
	v.add_child(wrapped(hud.label(p.trade if p.face else p.trade + ". A boy brings a letter", 19, hud.ital, Hud.INK), 500))
	line_l = wrapped(hud.label("“%s”" % o.line, 21 if o.line.length() > 200 else 23, hud.ital, Hud.INK), 500)
	line_l.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING; line_l.visible_ratio = 0.0; v.add_child(line_l)
	var pic := picture(o, 118 if caller else 150, 500); v.add_child(pic); pic.modulate.a = 0.0
	var what := wrapped(hud.label("%s: %s%s" % [o.kind, book.blocks[o.block].name, ". The block is on your shelf" if shelf.has(o.block) else ""], 19, hud.sc, Hud.INK), 500); v.add_child(what); what.modulate.a = 0.0
	waiting_row()
	var left := offers.size() - 1 - caller
	hud.words("%s is at the door" % p.name if p.face else "A letter from %s" % p.name.replace("The ", "the "), ["Nobody else will come today.", "One more is on the way.", "Two more are on their way."][left],
		"Take the work, or ask them to wait and hear who comes next. You can only do one job today." if left else "Take this one, or go back to someone who is waiting. You can only do one job today.")
	if lesson: teach("door")
	hud.set_buttons(([["Ask them to wait", hold_on]] if left else []) + [["Take the work", func(): take(o)]])
	if lesson: point_at_button()
	if line_tw: line_tw.kill()
	line_tw = create_tween(); line_tw.tween_property(line_l, "visible_ratio", 1.0, o.line.length() / 42.0)
	line_tw.tween_property(pic, "modulate:a", 1.0, 0.15); line_tw.parallel().tween_property(what, "modulate:a", 1.0, 0.15)

func press_order(_r: bool) -> void:
	if line_tw and line_tw.is_running(): line_tw.custom_step(99.0)

func picture(o: Dictionary, tall: float, wide: float) -> TextureRect:
	var pic := TextureRect.new(); pic.texture = load("res://art/blocks/%s.png" % o.block); pic.material = in_ink()
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var k := minf(tall / pic.texture.get_height(), wide / pic.texture.get_width())
	pic.custom_minimum_size = pic.texture.get_size() * k; pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic

## Those who wait stand along the foot of the room; click one to take their work instead.
func waiting_row() -> void:
	var row := HBoxContainer.new(); row.name = "waiting"; row.add_theme_constant_override("separation", 14); row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.offset_left = 690; row.offset_right = 690; row.offset_bottom = -126; row.offset_top = -126; front.add_child(row)
	for o in waiting:
		var p := person(o.from); var c := hud.panel(Hud.PAPER); row.add_child(c)
		c.mouse_filter = Control.MOUSE_FILTER_STOP; c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(h)
		if p.face: h.add_child(face(o.from, 62))
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(v)
		for l in [[p.name, 18, hud.sc], [book.blocks[o.block].name, 16, hud.ital], ["Take this work", 18, hud.sc]]: v.add_child(wrapped(hud.label(l[0], l[1], l[2], Hud.INK), 152))
		c.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and stage == "order" and not busy: take(o))
		c.mouse_entered.connect(func(): c.add_theme_stylebox_override("panel", hud.style(Hud.PAPER, 3)); c.material = null)
		c.mouse_exited.connect(func(): c.add_theme_stylebox_override("panel", hud.style(Hud.PAPER)); c.material = hud.card())

func hold_on() -> void:
	if busy: return
	busy = true; hud.set_buttons([]); press_order(false); clear_front()
	var o: Dictionary = offers[caller]
	speak([[o, Talk.DOOR[o.from].wait]], Vector2(690, 84))
	waiting.append(o)
	await pause_for(1.5)
	shop.caller.visible = false; shop.note_g.visible = false
	snd.play("creak", 1.7, -6); await swing(shop.open_door, 1.0, 0.0, 0.4).finished
	snd.play("thud", 1.3, -4); clear_front(); waiting_row()
	caller += 1
	hud.words("%s morning" % today(), "One waits inside." if waiting.size() == 1 else "Two wait inside.")
	knock()

func speak(who: Array, where: Vector2) -> void:
	var c := hud.panel(Hud.PAPER); c.position = where; front.add_child(c)
	var all := VBoxContainer.new(); all.add_theme_constant_override("separation", 12); c.add_child(all)
	for w in who:
		var o: Dictionary = w[0]; var p := person(o.from); var t: String = w[1]
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); all.add_child(row)
		if p.face: row.add_child(face(o.from, 84))
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); row.add_child(v)
		v.add_child(hud.label(p.name, 22, hud.sc, Hud.INK)); v.add_child(wrapped(hud.label(t if t.begins_with("“") else "“%s”" % t, 22, hud.ital, Hud.INK), 380))

func first_job() -> Array:
	seen.append("love-ballad")
	return book.orders.filter(func(o): return o.id == "love-ballad")

## Three orders from three people, none seen before until all have been.
func deal() -> Array:
	var out := []; var who := []
	var pool: Array = book.orders.filter(func(o): return not o.id in seen and (o.id != "wf-devils" or day >= 8))   # his last word to London comes late
	if pool.size() < 6: seen.clear(); pool = book.orders.duplicate()
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i); var x = pool[i]; pool[i] = pool[j]; pool[j] = x
	for o in pool:
		if out.size() < 3 and not o.from in who and not out.any(func(q): return q.block == o.block): out.append(o); who.append(o.from); seen.append(o.id)
	for o in pool:   # few people left: then let one of them ask twice
		if out.size() < 3 and not o in out: out.append(o); seen.append(o.id)
	return out

func take(o: Dictionary) -> void:
	order = o; text = o.texts[0]; way = "under"; border = ""
	snd.play("paper")
	var others := waiting.filter(func(q): return q != o)
	if caller > waiting.size() - 1 and offers[caller] != o: others.append(offers[caller])
	if others.is_empty(): go("compose"); return
	# the rest hear that the day is taken
	if line_tw: line_tw.kill()
	clear_front()
	speak(others.map(func(q): return [q, Talk.DOOR[q.from].gone]), Vector2(690, 84))
	hud.words("The work is %s’s" % person(o.from).name, "%s to go elsewhere." % ("The other has" if others.size() == 1 else "The other two have"))
	hud.set_buttons([["Set out the sheet", func(): go("compose")]])

# ---------- 2. setting out the sheet ----------

func enter_compose() -> void:
	hud.step(1); clear_front(); hud.hide_reading()
	shop.open_door(0); shop.caller.visible = false; shop.note_g.visible = false
	var p := person(order.from)
	hud.words("Set out the sheet", "Choose the words, where the picture stands, and what goes round it.", "%s. %s" % [p.name, String(p.sketch).get_slice(". ", 0).trim_suffix(".") + "."])
	if lesson: teach("words")
	else: hud.set_buttons([["Print it" if shelf.has(order.block) else "Cut the block", begin_cut]])
	for m in ["ink_map", "press_map"]: hud.sheet_rect.material.set_shader_parameter(m, even_map())
	hud.sheet_rect.material.set_shader_parameter("wet", 0.5); hud.sheet_rect.material.set_shader_parameter("shift", Vector2.ZERO)
	hud.sheet_rect.anchor_left = 0.76; hud.sheet_rect.anchor_right = 0.76
	choices(); redo()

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
	v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 14; v.offset_right = -14; v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v)
	var ls := [hud.label("%s: %s" % [TIERS[t.tier], Page.title(t.headline)], 20, hud.sc), wrapped(hud.label(t.gist, 18, hud.ital), 590)]
	var tint := func(dark: bool): for l in ls: l.add_theme_color_override("font_color", Hud.PAPER if dark else Hud.INK)
	for l in ls: v.add_child(l)
	tint.call(on)
	b.pressed.connect(func(): text = t; shown(1); snd.play("tick", 1.0, -8); choices(); redo())
	return b

func redo() -> void:
	setting_out += 1; var mine := setting_out
	var t: ImageTexture = await page.set_out(order, text, way, border)
	if mine != setting_out: return
	art_tex = t
	shop.forme_m.set_shader_parameter("art", t); hud.sheet_rect.material.set_shader_parameter("art", t)
	hud.sheet_rect.visible = stage == "compose"

func begin_cut() -> void:
	if busy: return
	busy = true; hud.set_buttons([])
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
	shelf[order.block] = true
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
	if fault == "slipped": sheet_off = Vector2(4.6 if r.randf() < 0.5 else -4.6, 3.4)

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
		"slipped": ["Spoiled.", "The paper slipped, and the page hangs off its middle."],
		"missed": ["Spoiled.", "The second pull went wrong, and the foot of the page barely printed."]}[fault]

func enter_reading() -> void:
	slow(); hud.step(3)
	sheet.visible = false
	hud.sheet_rect.anchor_left = 0.30; hud.sheet_rect.anchor_right = 0.30
	hud.show_reading([what_it_is()])
	hud.words("The sheet", "It comes off the press.", "The shop’s luck, good or bad: nothing you chose made it so.")
	teach("read"); hud.set_buttons([["Hang it up", func(): go("hanging")]])

# ---------- 5. hanging up, and what the customer says ----------

func enter_hanging() -> void:
	hud.step(4); hud.hide_reading()
	if sheet: sheet.queue_free(); sheet = null
	hung += 1
	if quality == "clean": good += 1
	hang_up()
	shop.forme.reparent(shop); shop.forme.visible = false
	hud.hung.text = today() + ". %d %s hung up, %d clean" % [hung, "sheet" if hung == 1 else "sheets", good]
	var p := person(order.from)
	hud.words("Hung up to dry", "The apprentice washes the type and puts it back. The block goes on the shelf.")
	var c := hud.panel(Hud.PAPER); c.position = Vector2(40, 84); front.add_child(c)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 18); c.add_child(row)
	if p.face: row.add_child(face(order.from, 120))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); row.add_child(v)
	v.add_child(hud.label(p.name, 26, hud.sc, Hud.INK))
	v.add_child(wrapped(hud.label("“%s”" % Talk.verdict(p, order.from, text.tier, quality), 24, hud.ital, Hud.INK), 380))
	teach("hung"); hud.set_buttons([["Next morning", func(): day += 1; lesson = false; go("order")]])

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
