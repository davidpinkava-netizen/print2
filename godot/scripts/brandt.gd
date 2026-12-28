extends "res://scripts/counter.gd"
## The pictures you put together yourself: choosing the pieces on the page, Hans Brandt's stock and his Saturday bag, your box and
## your commonplace book. The rules are in box.gd; day.gd, which builds on this, sets out the page and prints it.

const EDGES := "A whole edge is a piece of yours, a dashed edge one of Hans Brandt’s that you may try. A heavy edge is in the picture."
var pic := {}                  # the picture being put together: the ledger keeps it
var side := "words"            # what is being chosen for the sheet: words, picture or page
var kind := "base"             # which kind of piece is laid out
var piece := ""                # the piece looked at
var leaf := 0                  # which page of pieces
var rows := 2                  # how many rows of them there is room for
var in_box := "mine"           # the box, his stock or the commonplace book
var box: Box:
	get: return led.box

func rework() -> void: pass    # the design has changed: day.gd sets it out again

# ---------- the pieces themselves ----------

func art_of(tex: Texture2D, w: float, h: float) -> TextureRect:
	var t := TextureRect.new(); t.texture = tex; t.material = in_ink(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var k := minf(w / tex.get_width(), h / tex.get_height()); t.custom_minimum_size = Vector2(tex.get_width(), tex.get_height()) * k
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; t.size_flags_vertical = Control.SIZE_SHRINK_CENTER; return t

## One piece in a square: the edge is whole if it is yours and dashed if it is not, and heavy if it is in the picture.
func square(id: String, size: float, on: bool, looked: bool, f: Callable) -> Button:
	var b := Button.new(); b.custom_minimum_size = Vector2(size, size); b.focus_mode = Control.FOCUS_NONE; b.set_meta("piece", id)
	for st in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var t := TextureRect.new(); t.texture = Box.thumb(id); var m := ShaderMaterial.new(); m.shader = preload("res://shaders/piece.gdshader"); t.material = m
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(t); t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); t.offset_left = 9; t.offset_top = 9; t.offset_right = -9; t.offset_bottom = -9
	var mine := box.owns(id)
	b.draw.connect(func():
		var w := 5.0 if on else (4.0 if b.is_hovered() else 2.0); var r := Rect2(Vector2.ONE * w / 2, Vector2(size, size) - Vector2.ONE * w)
		if mine: b.draw_rect(r, Hud.INK, false, w)
		else:
			var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
			for i in 4: b.draw_dashed_line(c[i], c[(i + 1) % 4], Hud.INK, w, 9.0)
		if looked: b.draw_rect(Rect2(14, size - 8, size - 28, 3), Hud.INK))
	b.pressed.connect(func(): snd.play("tick", 1.0, -8); f.call()); return b

## Pieces laid out in rows; more than fill them go on another page. Returns the row that turns the page.
func laid_out(v: Control, ids: Array, wide: int, rows: int, size: float, on: Array, f: Callable, turn: Callable) -> HFlowContainer:
	var per := wide * rows; var leaves := maxi(1, ceili(ids.size() / float(per))); leaf = clampi(leaf, 0, leaves - 1)
	var g := GridContainer.new(); g.columns = wide; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); g.custom_minimum_size.y = rows * size + (rows - 1) * 6; v.add_child(g)
	for id in ids.slice(leaf * per, (leaf + 1) * per): g.add_child(square(id, size, id in on, id == piece, f.bind(id)))
	var r := HFlowContainer.new(); r.custom_minimum_size.x = wide * (size + 6) - 6; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(r)
	if leaves < 2: return r
	r.add_child(chip("More pieces: page %d of %d" % [leaf + 1, leaves], false, func(): leaf = (leaf + 1) % leaves; turn.call())); return r

func heat_words(p: Dictionary) -> String:
	var a := []
	if p.heat: a.append("%s to the talk" % Box.sgn(int(p.heat)))
	if p.sell > 0: a.append("sells %s more" % Box.hundred(p.sell))
	return " and ".join(a) if a.size() else "no talk and no extra sales"
func shows(id: String) -> String: var t: Array = box.P[id].tags; return "Shows %s" % Box.list(t.map(box.tag_name)) if t.size() else "Shows nothing anybody asks for by name"
## What there is to know of a piece, in a line or two.
func facts(id: String) -> Array:
	var p: Dictionary = box.P[id]; var out := []
	if p.slot == "border": out = ["Goes round a sheet or a picture: %s." % heat_words(p)]
	else: out = ["%s: %s." % [shows(id), heat_words(p)], box.asked_how(id) + "."]
	if p.get("whole", false): out.append("Cut whole: it takes no other head.")
	elif Box.body_of.get(p.get("natural", ""), "") == id: out.append("Its own head comes with it.")
	if p.get("exclusive", false): out.append("Hans Brandt’s own design, cut for nobody else: half as much again, and coin only.")
	return out
func got_how(id: String) -> String:
	if not led.got.has(id): return "In the box when you took the shop."
	var g: Array = led.got[id]; var when := "week %d, %s" % [int(g[1]) / Ledger.DAYS + 1, Ledger.day_name(int(g[1]))]
	return {"bought": "Cut to order by Hans Brandt, %s.", "brandt": "Out of Hans Brandt’s Saturday bag, %s.", "gift": "A gift, %s."}[g[0]] % when
## A button to order it, and the reason if it can't be.
func order_chip(id: String, then: Callable) -> Button:
	var s := box.set_id(id); var why := box.cant_buy(s); var half: bool = led.brandt_first and not box.P[s].get("exclusive", false)
	var c := chip("Order %s from Hans Brandt, %s%s" % ["it" if s == id else "the figure it belongs to", Ledger.money(box.cost(s)), ": half price, your first" if half and why == "" else ""], false, func(): box.buy(s); snd.play("wood", 1.4, -8); hud.status(led); then.call())
	if why != "": c.text = "%s from Hans Brandt: %s" % [Ledger.money(box.cost(s)), why.replace("Hans Brandt cuts", "he cuts")]; grey(c)
	return c
func renew_chip(id: String, then: Callable) -> Button:
	var why := box.cant_renew(id); var c := chip("Have it cut afresh, %s" % Ledger.money(int(box.P[id].cost)) + (": " + why if why != "" else ""), false, func(): box.renew(id); snd.play("wood", 1.4, -8); hud.status(led); then.call())
	if why != "": grey(c)
	return c

# ---------- putting the picture together ----------

func on_page() -> Array: return box.ids_of(pic)
func looked_place() -> String:
	for k in box.item_keys(pic): if pic[k] == piece: return k
	return ""

func use(id: String) -> void:
	piece = id; if id in on_page(): changed(false); return
	match String(box.P[id].slot):
		"base": pic.base = id; box.wear_head(pic)
		"head": pic.head = id
		"scene": pic.scene = id; box.tidy(pic)
		_:
			var k := box.free_box(pic, id)
			if k == "": var full := box.item_keys(pic, Box.DECOR if box.P[id].slot == "decor" else Box.SIDE); k = full[-1] if full.size() else ""   # no room: it takes the last one's place
			if k != "": box.put(pic, k, id)
	changed()

func take_away() -> void:
	if piece == pic.get("scene", ""): pic.scene = "noscene"
	else: box.take_out(pic, looked_place())
	piece = ""; changed()

## On to the next place of its kind; whatever stands there changes places with it.
func move_it() -> void:
	var k := looked_place(); var all := (Box.DECOR if Box.kind_of(k) == "decor" else Box.SIDE).filter(func(x): return box.box_on(x, pic)); var to: String = all[(all.find(k) + 1) % all.size()]
	var there: String = pic.get(to, ""); box.take_out(pic, k); pic[to] = piece
	if there != "" and not box.blank(there): pic[k] = there
	changed()

func changed(redraw := true) -> void: choices_again(); if redraw: rework()
func choices_again() -> void: pass

func judge_words(w: Dictionary) -> Array:
	var o := order; var out := ["Asked for %s." % Box.list(o.ask.map(box.tag_name))]
	if w.missing.size(): out.append("It shows no %s." % " and no ".join(w.missing.map(box.bare)))
	if w.near.size(): out.append("%s will %s." % [Box.list(w.near.map(box.near_text)), "have to do"])
	if w.missing.is_empty() and w.near.is_empty(): out.append("It shows what was asked.")
	return out

func picture_view(v: VBoxContainer, w: Dictionary) -> void:
	var top := along(v, 16); var left := column(top, 296, 4); var right := column(top, 368, 1)
	var hold := CenterContainer.new(); hold.custom_minimum_size = Vector2(296, 138); hold.mouse_filter = Control.MOUSE_FILTER_IGNORE; left.add_child(hold)
	var im := art_of(box.cut_picture(order, pic), 296, 138); im.mouse_filter = Control.MOUSE_FILTER_STOP; im.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; hold.add_child(im); im.set_meta("design", true)
	im.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: look_under(e.position / im.size))
	var ls := along(left, 6); var fl := hud.label("Figure", 19, hud.sc, Hud.INK); fl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ls.add_child(fl)
	for x in box.d.layouts: ls.add_child(chip({centre = "Middle", left = "Left", right = "Right"}[x.id], box.layout_of(pic).id == x.id, func(): pic.layout = x.id; changed()))
	for s in judge_words(w): line(right, s, null, 18, 368)
	if w.judge.v != "plain": line(right, "%s: %s." % [w.judge.v[0].to_upper() + w.judge.v.substr(1), box.judge_short(w.judge)], hud.ital, 18, 368)
	var f := led.forecast(order, text_now(), by_now(), w); line(right, "Pays %s. %s." % [Ledger.money(f.pay), "%s to the talk" % Box.sgn(f.talk) if f.talk else "No talk"], null, 18, 368)
	var marks_ := []
	if w.fit < 1.0: marks_.append("%s for a likeness not true" % Box.hundred(w.fit))
	if w.seen.over.size(): marks_.append("%s less, for the town has lately seen %s" % [Box.hundred(w.seen.cut), "these pieces" if w.seen.over.size() > 1 else box.seen_line(w.seen.over)])
	if w.worn.size(): marks_.append("%s less, for worn wood" % Box.hundred(box.d.wear.cut * w.worn.size()))
	if marks_.size(): line(right, "Pays " + ", and ".join(marks_) + ".", hud.ital, 17, 368)
	var ks := along(v, 6)
	for k in Box.KINDS:
		if k[0] == "border" or (k[0] == "scene" and not box.is_scene(order)): continue
		ks.add_child(chip(k[1], kind == k[0], func(): kind = k[0]; leaf = 0; piece = first_of(kind); choices_again()))
	if kind == "head" and box.is_whole(pic): line(v, "This figure is cut whole, and takes no other head.", null, 19, 680); return
	if right.get_children().reduce(func(x, l): return x + high_of(l) + 1, 0.0) > 215: for l in right.get_children(): l.add_theme_font_size_override("font_size", 15)
	# a picture with much to be said of it leaves room for one row of pieces, not two
	var said := maxf(177, right.get_children().reduce(func(a, l): return a + high_of(l) + 1, 0.0)); var ids := box.pieces_for(order, kind, pic); rows = 2 if said + high_of(wrapped(hud.label(piece_text() if piece_text() != "" else EDGES, 17, hud.roman), 680), true) + (38 if piece_text() != "" and not box.owns(piece) else 0) < 244 else 1
	var r := laid_out(v, ids, 9, rows, 69, on_page(), use, choices_again)
	piece_lines(v, r); v.move_child(r, -1); if r.get_child_count() == 0: r.queue_free()

func piece_text() -> String:
	if piece == "" or box.P[piece].slot != kind: return ""
	var f := facts(piece); return "%s. %s" % [box.P[piece].name, " ".join([f[0]] + f.slice(2).map(func(s): return "His own design: half as much again, and coin only." if s.begins_with("Hans") else s))] + (" " + box.wear_text(piece) if box.owns(piece) and box.runs(piece) >= box.d.wear.wearing else "")
## How high a label will stand, before it is laid out.
func high_of(l: Label, done := false) -> float:
	var h: float = l.get_theme_font("font").get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, l.custom_minimum_size.x, l.get_theme_font_size("font_size")).y
	if done: l.free()
	return h
func first_of(k: String) -> String:
	for id in on_page(): if box.P[id].slot == k and not box.blank(id): return id
	return ""

func piece_lines(v: Control, r: Control) -> void:
	if piece == "" or box.P[piece].slot != kind: line(v, EDGES, hud.ital, 17, 680); return
	line(v, piece_text(), null, 17, 680)
	var k := looked_place()
	if not box.owns(piece): r.add_child(order_chip(piece, func(): changed()))
	elif box.runs(piece) >= box.d.wear.wearing: r.add_child(renew_chip(piece, func(): changed()))
	if k != "" and box.P[piece].slot != "decor" or k != "" and box.scene_of(pic) == "": r.add_child(chip("Move it", false, move_it))
	if k != "" or piece == box.scene_of(pic) and piece != "": r.add_child(chip("Take it out", false, take_away))

## A click on the picture: the piece under it, front ones first.
func look_under(at: Vector2) -> void:
	var g := box.geometry(pic); var t := box.frame_width(pic.get("inner", "")); var pad := t + (4.0 if t > 0 else 0.0); var fx := box.fig_x(pic); var p := at * Vector2(fx + g.w + 2 * pad, Box.TALL + 2 * pad) - Vector2(pad, pad); var hit := ""
	for k in g.items: if g.items[k].has_point(p - Vector2(fx, 0)): hit = pic[k]
	if hit == "" and p.x < fx and box.scene_of(pic) != "": hit = pic.scene
	if hit == "" and p.x >= fx: var b: Dictionary = box.P[pic.base].at; hit = pic.head if not box.is_whole(pic) and p.y < b.chin[1] else pic.base
	if hit == "" or box.blank(hit): return
	snd.play("tick", 1.0, -8); piece = hit; kind = box.P[hit].slot; var i := box.pieces_for(order, kind, pic).find(hit); leaf = maxi(0, i) / (9 * rows); choices_again()

func text_now() -> Dictionary: return order.texts[0]
func by_now() -> String: return "you"

## Borders, a row of them; one not yours may be tried, and must be ordered before it is printed.
func border_row(v: VBoxContainer, t: String, k: String, f: Callable) -> void:
	var row := named_row(v, t, 174 if order.ask.size() else 96); row.add_child(chip("Nothing", pic.get(k, "") == "", func(): f.call("")))
	for b in borders:
		var mine := box.owns(b) or lesson; if not mine and not box.P[b].get("onShow", false) and not box.in_stock(b): continue
		if lesson and not b in ["fleurons", "scrolls", "knots", "rulethick"]: continue
		var c := chip(borders[b].name, pic.get(k, "") == b, func(): f.call(b)); row.add_child(c)
		if not mine: dashed(c)
func dashed(c: Button) -> void:
	for st in ["normal", "hover", "pressed"]: var s: StyleBoxFlat = c.get_theme_stylebox(st).duplicate(); s.set_border_width_all(0); c.add_theme_stylebox_override(st, s)
	c.draw.connect(func():
		var z := c.size - Vector2(2, 2); var q := [Vector2.ONE, Vector2(z.x + 1, 1), z + Vector2.ONE, Vector2(1, z.y + 1)]; var w := 4.0 if c.is_hovered() else 2.0
		for i in 4: c.draw_dashed_line(q[i], q[(i + 1) % 4], Hud.INK, w, 8.0))
var borders: Dictionary
func named_row(_v: VBoxContainer, _t: String, _wide := 96) -> HFlowContainer: return null

func border_orders(v: VBoxContainer) -> void:
	var had := []
	for k in ["border", "inner"]:
		var b: String = pic.get(k, ""); if b == "" or box.owns(b) or lesson or b in had: continue
		had.append(b); line(v, "%s: not yours yet." % borders[b].name, hud.ital, 18, 690); var r := along(v); r.add_child(order_chip(b, func(): changed()))

# ---------- the box, his stock, the commonplace book ----------

func the_box() -> void:
	var v := big_card("", 1130, "", "", true); var r := along(v, 8)
	for x in [["mine", "Your box"], ["stock", "Hans Brandt’s stock"], ["found", "Commonplace book"]]: r.add_child(chip(x[1], in_box == x[0], func(): in_box = x[0]; leaf = 0; piece = ""; open("box")))
	if in_box == "found": commonplace(v); hud.words("The commonplace book", "Pictures that go together, as you find them out."); return
	var kinds := Box.KINDS + ([["block", "Blocks"]] if in_box == "mine" else []); r = along(v, 8); var here := kind if kinds.any(func(x): return x[0] == kind) else "base"
	for k in kinds:
		var n: int = pieces_here(k[0]).size(); r.add_child(chip("%s, %d" % [k[1], n], here == k[0], func(): kind = k[0]; leaf = 0; piece = ""; open("box")))
	if here == "block": blocks_shelf(v); return
	var ids := pieces_here(here); if not piece in ids: piece = ids[0] if ids.size() else ""
	var cols := along(v, 26); var a := column(cols, 690, 6); var b := column(cols, 400, 5)
	if ids.is_empty(): line(a, "Nothing of this kind yet." if in_box == "mine" else ("He shows backgrounds when somebody has asked you for a scene." if here == "scene" else "Nothing of this kind that you don’t have."), null, 20, 690)
	laid_out(a, ids, 8, 4, 80, [], func(id): piece = id; open("box"), func(): piece = ""; open("box"))
	if piece != "":
		var h := CenterContainer.new(); h.custom_minimum_size = Vector2(400, 150); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h); var t := art_of(Box.thumb(piece), 400, 150); t.material = ShaderMaterial.new(); t.material.shader = preload("res://shaders/piece.gdshader"); h.add_child(t)
		line(b, box.P[piece].name, hud.sc, 22, 400)
		for f in facts(piece): line(b, f, null, 18, 400)
		if box.owns(piece):
			line(b, got_how(piece), hud.ital, 18, 400); line(b, "Cast metal: it doesn’t wear." if here == "border" else box.wear_text(piece), hud.ital, 18, 400)
			if here != "border" and box.runs(piece) >= box.d.wear.wearing: b.add_child(renew_chip(piece, after_deal))
		else: b.add_child(narrow(order_chip(piece, after_deal), 400))
	hud.words("The box of designs" if in_box == "mine" else "Hans Brandt’s stock", "Every piece you can make a picture of." if in_box == "mine" else ("He cuts one a day, and has your order." if led.brandt_day == led.day else "He cuts one a day to order%s" % (", and your first is at half price." if led.brandt_first else ".")), "")

func narrow(c: Button, w: float) -> Button: c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; c.custom_minimum_size.x = w; return c
func pieces_here(k: String) -> Array:
	if k == "block": return led.shelf.keys().filter(func(b): return book.blocks.has(b))
	if in_box == "stock": return box.stock_in(k)
	var ids := box.of_kind(k).filter(func(id): return box.owns(id) and not (box.blank(id) and id != "noborder")); ids.sort_custom(func(a, b): return box.P[a].name.naturalnocasecmp_to(box.P[b].name) < 0); return ids

## The blocks cut whole, with what use has done to them.
func blocks_shelf(v: Control) -> void:
	var ids := pieces_here("block"); if ids.is_empty(): line(v, "None yet. A block is cut at your bench, or by Hans Brandt, when an order wants it.", null, 20, 1100)
	var per := 10; var leaves := maxi(1, ceili(ids.size() / float(per))); leaf = clampi(leaf, 0, leaves - 1); var g := GridContainer.new(); g.columns = 5; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_theme_constant_override("h_separation", 20); v.add_child(g)
	for b in ids.slice(leaf * per, (leaf + 1) * per): var c := column(g, 205, 1); c.add_child(picture("res://art/blocks/%s.png" % b, 200, 92)); var n := int(led.runs.get(b, 0)); line(c, "%s. %s" % [book.blocks[b].name[0].to_upper() + book.blocks[b].name.substr(1), "Worn: it prints broken." if led.worn(b) else ("Printed %s." % ("once" if n == 1 else "%d times" % n) if n else "Fresh.")], null, 16, 205)
	if leaves > 1: var r := along(v); r.add_child(chip("The next blocks" if leaf < leaves - 1 else "Back to the first", false, func(): leaf = (leaf + 1) % leaves; open("box")))
	hud.words("Blocks on the shelf", "Cut whole, for one picture each.")

func commonplace(v: Control) -> void:
	var all: Array = box.d.judge.secret; var n: int = all.filter(func(c): return c.name in led.found).size()
	line(v, ("You have found %d of %d pictures that go together." % [n, all.size()] if n else "Nothing written here yet.") + " Some pieces belong together, on any sheet: put them in one picture and the town takes to it. The first time you print one, you write it down here. Its pieces are never out of place.", null, 17, 1100)
	line(v, "Already known to every printer: a coven of four or more witches, imps and familiars on a sheet about them, and three or more strange beasts on a sheet of wonders.", hud.ital, 16, 1100)
	var g := GridContainer.new(); g.columns = 2; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_theme_constant_override("h_separation", 30); g.add_theme_constant_override("v_separation", 2); v.add_child(g)
	for c in all:
		var a := column(g, 535, 0)
		if not c.name in led.found: line(a, "A blank page", hud.sc, 19, 535); line(a, c.hint, hud.ital, 16, 535); continue
		var needs := []; for t in c.needs: var k: int = c.needs.count(t); var s: String = ("two of " if k > 1 else "") + box.tag_name(t); if not s in needs: needs.append(s)
		line(a, c.name[0].to_upper() + c.name.substr(1), hud.sc, 19, 535)
		line(a, "%s: %s. Sells %s more%s." % [Box.list(needs)[0].to_upper() + Box.list(needs).substr(1), c.says, Box.hundred(c.sell), ", %s to the talk" % Box.sgn(int(c.heat)) if c.heat else ""], null, 16, 535)

# ---------- Saturday night: his bag ----------

func bag(pick: Array, report: Dictionary) -> String:
	var own: int = pick.filter(func(id): return box.P[id].get("exclusive", false)).size()
	var v := big_card("Hans Brandt calls" + (", with designs of his own" if own > 1 else (", with a design of his own" if own else " with his bag")), 1080)
	var says := "“My own work, all of them,” he says. “" if own == pick.size() else ("“%s of them my own work, cut for nobody else,” he says. “" % ["One", "Two"][own - 1] if own else "“")
	line(v, "He comes round after the shutters are down, and lays %s on the counter. %sDear, yes, but every one sells a few more sheets%s What you leave goes back in the bag.”" % [["one design", "two designs", "three designs"][pick.size() - 1], says, "." if own else ",” he says. “"], null, 19, 1080)
	var r := along(v, 24)
	for id in pick:
		var c := column(r, 344, 3); var h := CenterContainer.new(); h.custom_minimum_size = Vector2(344, 150); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(h); var t := art_of(Box.thumb(id), 330, 146); t.material = ShaderMaterial.new(); t.material.shader = preload("res://shaders/piece.gdshader"); h.add_child(t)
		line(c, box.P[id].name, hud.sc, 21, 344)
		for f in facts(id).filter(func(s): return not s.begins_with("Hans Brandt’s own")): line(c, f, null, 17, 344)
		if box.owns(id): line(c, "Yours.", hud.sc, 20, 344); continue
		var price := box.bag_cost(id); var b := chip("Buy it, %s" % Ledger.money(price), false, func(): box.buy_bag(id, report); snd.play("wood", 1.4, -8); hud.status(led); bag(pick, report)); c.add_child(b)
		if led.purse < price: b.text += ": coin only, and " + ("your purse is empty" if led.purse <= 0 else "it is more than your purse"); narrow(b, 344); grey(b)
	hud.words("Hans Brandt", "Half as much again as his usual price, and coin only, no credit.", "You have %s in the purse." % Ledger.money(led.purse) if led.purse > 0 else "")
	return "Good night, Hans"

# ---------- what was said of the picture, in the account ----------

func picture_rows(row: Callable, f: Dictionary) -> void:
	var w: Dictionary = f.job.pic; var o: Dictionary = f.order; var j: Dictionary = w.judge; var s := "Asked for %s" % Box.list(o.ask.map(box.tag_name))
	if w.missing.size(): s += ", but it shows no %s%s. Paid %s." % [" and no ".join(w.missing.map(box.bare)), ", and %s had to do" % Box.list(w.near.map(box.near_text)) if w.near.size() else "", Box.hundred(w.fit)]
	elif w.near.size(): s += ": %s, near enough. Paid %s." % [Box.list(w.near.map(box.near_text)), Box.hundred(w.fit)]
	else: s += ", and that’s what it shows."
	if j.v != "plain": s += " %s: %s." % [j.v[0].to_upper() + j.v.substr(1), box.judge_short(j)]
	if w.heat > 0: s += " It adds %d to the talk." % w.heat
	elif w.heat < 0: s += " A godly picture: it takes %d off the talk." % -w.heat
	row.call("The picture", s)
	if f.job.has("combo"): row.call("Found out", "%s goes in your commonplace book: a picture that goes together." % (f.job.combo[0].to_upper() + f.job.combo.substr(1)))
	if w.worn.size(): row.call("Worn wood", "Printed broken: %s. It sold %s less, and Hans Brandt can cut it afresh." % [box.few(w.worn), Box.hundred(box.d.wear.cut * w.worn.size())])
	if w.seen.over.size(): row.call("Seen before", "The town has lately seen %s: %s less." % [box.seen_line(w.seen.over), Box.hundred(w.seen.cut)])
