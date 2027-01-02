extends "res://scripts/counter.gd"
## The pictures you put together yourself: choosing the pieces on the page, Hans Brandt's stock and his Saturday bag, your box and
## your commonplace book. The rules are in box.gd; day.gd, which builds on this, sets out the page and prints it.

var pic := {}                  # the picture being put together: the ledger keeps it
var kind := "base"             # which kind of piece is laid out
var piece := ""                # the piece looked at
var leaf := 0                  # which page of pieces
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
func square(id: String, size: float, on: bool, looked: bool, f: Callable, cut_ := false) -> Button:
	var b := Button.new(); b.custom_minimum_size = Vector2(size, size); b.focus_mode = Control.FOCUS_NONE; b.set_meta("piece", id)
	for st in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var t := TextureRect.new(); 
	if cut_: t.texture = Bench.tex("res://art/blocks/%s.png" % id); t.material = in_ink()
	else: t.texture = Box.thumb(id); var m := ShaderMaterial.new(); m.shader = preload("res://shaders/piece.gdshader"); t.material = m
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(t); t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); t.offset_left = 9; t.offset_top = 9; t.offset_right = -9; t.offset_bottom = -9
	var mine := cut_ or box.owns(id)
	b.draw.connect(func():
		var w := 5.0 if on else (4.0 if b.is_hovered() else 2.0); var r := Rect2(Vector2.ONE * w / 2, Vector2(size, size) - Vector2.ONE * w)
		if mine: b.draw_rect(r, Hud.INK, false, w)
		else:
			var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
			for i in 4: b.draw_dashed_line(c[i], c[(i + 1) % 4], Hud.INK, w, 9.0)
		if looked: b.draw_rect(Rect2(14, size - 8, size - 28, 3), Hud.INK))
	b.pressed.connect(func(): snd.play("tick", 1.0, -8); f.call()); return b

## Pieces laid out in rows; more than fill them go on another page. Returns the row that turns the page.
func laid_out(v: Control, ids: Array, wide: int, rows: int, size: float, on: Array, f: Callable, turn: Callable, cut_ := false) -> HFlowContainer:
	var per := wide * rows; var leaves := maxi(1, ceili(ids.size() / float(per))); leaf = clampi(leaf, 0, leaves - 1)
	var g := GridContainer.new(); g.columns = wide; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); g.custom_minimum_size.y = rows * size + (rows - 1) * 6; v.add_child(g)
	for id in ids.slice(leaf * per, (leaf + 1) * per): g.add_child(square(id, size, id in on, id == piece, f.bind(id), cut_))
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

func changed(redraw := true) -> void: choices_again(); if redraw: rework()
func choices_again() -> void: pass

## How high a label will stand, before it is laid out.
func high_of(l: Label, done := false) -> float:
	var h: float = l.get_theme_font("font").get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, l.custom_minimum_size.x, l.get_theme_font_size("font_size")).y
	if done: l.free()
	return h
func text_now() -> Dictionary: return order.texts[0]
func by_now() -> String: return "you"

## Borders, a row of them; one not yours may be tried, and must be ordered before it is printed.
func border_row(v: VBoxContainer, t: String, k: String, f: Callable) -> void:
	var row := named_row(v, t); row.add_child(chip("Nothing", pic.get(k, "") == "", func(): f.call("")))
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
		had.append(b); line(v, "%s: not yours yet." % borders[b].name, hud.ital, 18, 328 if order.ask.size() else 690); var c := order_chip(b, func(): changed()); v.add_child(narrow(c, 328) if order.ask.size() else c)

# ---------- the box, his stock, the commonplace book ----------

func the_box() -> void:
	# as large as the window allows, so that the pieces can be seen: three rows of them, and the one looked at larger still beside them
	var room := hud.root.size; var high := room.y - 218.0 - 190.0; var big := clampf(floorf(high / 3.0) - 6.0, 92.0, 250.0); var wide_ := clampf(room.x * 0.22, 330.0, 470.0)
	var many := maxi(5, floori((minf(room.x - 120.0, 2000.0) - wide_ - 26.0) / (big + 6.0))); var left_ := many * (big + 6.0) - 6.0
	var v := big_card("", left_ + 26.0 + wide_, "", "", stage != "compose"); var r := along(v, 8)
	for x in [["mine", "Your box"], ["stock", "Hans Brandt’s stock"], ["found", "Commonplace book"]]: r.add_child(chip(x[1], in_box == x[0], func(): in_box = x[0]; leaf = 0; piece = ""; open("box")))
	if in_box == "found": commonplace(v); hud.words("The commonplace book", "Pictures that go together, as you find them out."); return
	var kinds := Box.KINDS + ([["block", "Blocks"]] if in_box == "mine" else []); r = along(v, 8); var here := kind if kinds.any(func(x): return x[0] == kind) else "base"
	for k in kinds:
		var n: int = pieces_here(k[0]).size(); r.add_child(chip("%s, %d" % [k[1], n], here == k[0], func(): kind = k[0]; leaf = 0; piece = ""; open("box")))
	if here == "block": blocks_shelf(v, high, big, left_ + 26.0 + wide_); return
	var ids := pieces_here(here); if not piece in ids: piece = ids[0] if ids.size() else ""
	var cols := along(v, 26); var a := column(cols, left_, 6); var b := column(cols, wide_, 5)
	if ids.is_empty(): line(a, "Nothing of this kind yet." if in_box == "mine" else ("He shows backgrounds when somebody has asked you for a scene." if here == "scene" else "Nothing of this kind that you don’t have."), null, 20, left_)
	laid_out(a, ids, many, 3, big, [], func(id): piece = id; open("box"), func(): piece = ""; open("box"))
	if piece != "":
		var h := CenterContainer.new(); var tall := clampf(high * 0.52, 150.0, 430.0); h.custom_minimum_size = Vector2(wide_, tall); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h); var t := art_of(Box.thumb(piece), wide_, tall); t.material = ShaderMaterial.new(); t.material.shader = preload("res://shaders/piece.gdshader"); h.add_child(t)
		line(b, box.P[piece].name, hud.sc, 22, wide_)
		for f in facts(piece): line(b, f, null, 18, wide_)
		if stage == "compose" and here != "border": b.add_child(narrow(try_chip(piece), wide_))
		if box.owns(piece):
			line(b, got_how(piece), hud.ital, 18, wide_); line(b, "Cast metal: it doesn’t wear." if here == "border" else box.wear_text(piece), hud.ital, 18, wide_)
			if here != "border" and box.runs(piece) >= box.d.wear.wearing: b.add_child(renew_chip(piece, after_deal))
		else: b.add_child(narrow(order_chip(piece, after_deal), wide_))
		if suite_on(): b.add_child(narrow(bench_chip(piece), wide_))
	hud.words("The box of designs" if in_box == "mine" else "Hans Brandt’s stock", "Every piece you can make a picture of." if in_box == "mine" else led.brandt_says() + (" Your first is at half price." if led.brandt_first else ""), "")

func try_chip(_id: String) -> Button: return null
func narrow(c: Button, w: float) -> Button: c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; c.custom_minimum_size.x = w; return c
func pieces_here(k: String) -> Array:
	if k == "block": return led.shelf.keys().filter(func(b): return book.blocks.has(b))
	if in_box == "stock": return box.stock_in(k)
	var ids := box.of_kind(k).filter(func(id): return box.owns(id) and not (box.blank(id) and id != "noborder")); ids.sort_custom(func(a, b): return box.P[a].name.naturalnocasecmp_to(box.P[b].name) < 0); return ids

## The blocks cut whole: laid out as the pieces are, with the one looked at drawn large beside them, and what is known of it. They are
## pictures in themselves, so the one looked at has more room than a piece has.
func blocks_shelf(v: Control, high: float, big: float, wide: float) -> void:
	hud.words("Blocks on the shelf", "Cut whole, for one picture each. They stay yours, and come down again when an order wants them.", "")
	var ids := pieces_here("block"); if ids.is_empty(): line(v, "None yet. A block is cut at your bench, or by Hans Brandt, when an order wants it.", null, 20, 1100); return
	if not piece in ids: piece = ids[-1]; leaf = 99   # the newest
	var wide_ := clampf(wide * 0.46, 440.0, 860.0); var many := maxi(3, floori((wide - wide_ - 26.0) / (big + 6.0))); var left_ := many * (big + 6.0) - 6.0; wide_ = wide - left_ - 26.0
	var cols := along(v, 26); var a := column(cols, left_, 6); var b := column(cols, wide_, 5); laid_out(a, ids, many, 3, big, [], func(id): piece = id; open("box"), func(): piece = ""; var l := leaf; open("box"); leaf = l, true)
	var h := CenterContainer.new(); var tall := clampf(high * 0.66, 190.0, 620.0); h.custom_minimum_size = Vector2(wide_, tall); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h); h.add_child(art_of(Bench.tex("res://art/blocks/%s.png" % piece), wide_, tall))
	var nm: String = book.blocks[piece].name; line(b, nm[0].to_upper() + nm.substr(1), hud.sc, 24, wide_); line(b, block_wear(piece), hud.ital, 18, wide_)
	var sheets := led.log.filter(func(l): return l.block == piece and not led.order(l.id).is_empty())
	if sheets.size():
		var l: Dictionary = sheets[-1]; var o: Dictionary = led.order(l.id); line(b, "Last on “%s”, for %s." % [Page.title(led.text_of(o, l.tier).headline), led.person(o.from)], null, 18, wide_)
	var fits := (book.orders as Array).filter(func(o): return o.block != piece and piece in o.accepts and o.weight > 0).map(func(o): return book.blocks[o.block].name if o.block != "" else ""); fits = fits.filter(func(n): return n != "")
	if fits.size(): line(b, "It will do, near enough, where %s is wanted." % Box.list(fits.slice(0, 3).map(func(n): return "“%s”" % n)).replace("” and “", "” or “"), null, 18, wide_)
	if suite_on(): b.add_child(narrow(bench_chip(piece), wide_))
func block_wear(b: String) -> String:
	var n := int(led.runs.get(b, 0)); return "Worn: it prints broken, and can be cut afresh when an order next wants it." if led.worn(b) else ("Printed %s." % ("once" if n == 1 else "%d times" % n) if n else "Fresh from the knife: not printed yet.")
## For the designer: to the bench with the cut that is being looked at. Hidden with the design suite before the game is given to anyone.
func bench_chip(id: String) -> Button: return chip("Change this cut at the block-cutter’s bench", false, func(): to_bench(id))
func suite_on() -> bool: return Bench.web() != null
func to_bench(id := "") -> void: keep(); Bench.open(id)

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
