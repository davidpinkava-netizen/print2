extends "res://scripts/brandt.gd"
## Putting a picture together, laid out as in the web game: the forme in the middle, with a box for every piece; on the left the
## customer and the words, or what stands in the box you clicked and all that could go there; on the right what was asked for,
## what the sheet will do, and a small proof of it. The rules are in box.gd, his stock in brandt.gd.
const STONE_LAMP := Vector3(180, 150, 92)

const WIDE := 328.0            # the words in a side panel
const TOOLS := [["text", "Text"], ["layout", "Layout"], ["borders", "Borders"], ["proof", "Proof"]]
var glass: Glass               # made when it is first taken out
var looking := false           # the glass is out
var turned := false            # has tried the wheel
var spot := ""                 # the box chosen on the forme: base, scene, side1 to side4, decor, decor2; or "" for none
var tool := "text"             # what the left panel shows when no box is chosen
var leaves := {}               # which page of pieces, for each kind
var tried := []                # pieces tried at this sitting: they stay at hand
var over: Control              # the boxes drawn on the forme, and the clicks on them
var beneath := ""                # the box under the mouse
var forme_rect := Rect2()      # where the picture stands on the forme, 0 to 1 of the page
var knows := false              # has clicked a box before
var ready_for := 0             # the last setting out that has been drawn

func draws() -> bool: return order.get("ask", []).size() > 0
func is_open(on: bool) -> void: box.open = on; box.open_scene = on and box.is_scene(order)

func start_picture() -> void:
	spot = ""; tool = "text"; leaves = {}; tried = []; piece = ""; beneath = ""
	VIEWS.compose = [Vector3(240.9, 181, 124.6), Vector3(240.9, 80, 123.6), 36.0, STONE_LAMP]

# ---------- the forme, and the boxes on it ----------

func place_rect(k: String) -> Rect2:
	is_open(true); var g := box.geometry(pic); var fx := box.fig_x(pic); is_open(false)
	if k == "base": return Rect2(fx + g.panel + g.ink[0], 0, g.ink[1] - g.ink[0], Box.TALL)
	if k == "scene": return Rect2(0, 0, fx - Box.SCENE_GAP, Box.TALL) if fx > 0 else Rect2()
	if not g.boxes.has(k): return Rect2()
	var r: Rect2 = g.boxes[k]; r.position.x += fx; return r

## The piece itself, which may be smaller than its place.
func piece_rect(k: String) -> Rect2:
	is_open(true); var g := box.geometry(pic); var fx := box.fig_x(pic); is_open(false)
	return g.items[k].grow(3.0) if g.items.has(k) else place_rect(k)

func places() -> Array:
	is_open(true); var ks: Array = box.geometry(pic).boxes.keys(); is_open(false)
	return (["scene"] if box.is_scene(order) else []) + ["base"] + ks
func filled(k: String) -> bool: return k == "base" or (box.scene_of(pic) != "" if k == "scene" else k in box.item_keys(pic))

## A box’s four corners on the screen. The type is a mirror image of the sheet.
func corners(k: String, of_piece := false) -> PackedVector2Array:
	var r := piece_rect(k) if of_piece else place_rect(k); var out := PackedVector2Array(); if r.size.x <= 0 or forme_rect.size.x <= 0: return out
	is_open(true); var g := box.geometry(pic); var w: float = box.fig_x(pic) + g.w; is_open(false)
	var t := box.frame_width(pic.get("inner", "")); var pad := t + (4.0 if t > 0 else 0.0); var all := Vector2(w + 2 * pad, Box.TALL + 2 * pad)
	r = r.grow(-1.0)
	for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		var q: Vector2 = forme_rect.position + (c + Vector2(pad, pad)) / all * forme_rect.size
		out.append(cam.unproject_position(Vector3(240 + (0.5 - q.x) * Shop.PAGE.x, 80 + Shop.FORME_TOP + lifted(k), 120 + (q.y - 0.5) * Shop.PAGE.y) * Wood.CM) / hud.scale.x)
	return out

## Where the little cross stands that takes a piece out: just inside the piece’s own top left corner as you look at it.
## Only the piece under the mouse, or the one chosen, shows it.
func cross_at(q: PackedVector2Array) -> Rect2: return Rect2(q[1] + Vector2(3, 3), Vector2(22, 22))
func shows_cross(k: String) -> bool: return can_empty(k) and k in [spot, beneath]
func can_empty(k: String) -> bool: return k != "base" and filled(k)

func box_under(p: Vector2) -> String:
	var hit := ""; var least := INF
	for k in places():   # the smallest box under the mouse
		var q := corners(k); if q.size() == 4 and Geometry2D.is_point_in_polygon(p, q): var a := absf((q[1] - q[0]).cross(q[3] - q[0])); if a < least: least = a; hit = k
	return hit

## Where each cut stands on the page, 0 to 1, every one on its own block. open_: with the empty boxes, as while choosing.
func blocks_at(open_: bool, whole: Rect2) -> Array:
	if not draws(): return [["block", order.block, whole, true]]
	is_open(open_); var g := box.geometry(pic); var fx := box.fig_x(pic); var out := [["base", "%s %s" % [pic.base, pic.get("head", "")], Rect2(fx + g.panel + g.ink[0], 0, g.ink[1] - g.ink[0], Box.TALL)]]
	if box.scene_of(pic) != "": out.append(["scene", pic.scene, Rect2(0, 0, fx - Box.SCENE_GAP, Box.TALL)])
	for k in g.items: out.append([k, pic[k], g.items[k].grow(3.0)])
	is_open(false); var t := box.frame_width(pic.get("inner", "")); var pad := t + (4.0 if t > 0 else 0.0); var all := Vector2(fx + g.w + 2 * pad, Box.TALL + 2 * pad); var room := Rect2(Vector2.ZERO, all)
	for b in out: b[2].position += Vector2(pad, pad); b.append(box.owns(pic[b[0]]) and (b[0] != "base" or box.is_whole(pic) or box.owns(pic.head)))
	if t > 0:
		var i := 0
		for r in [Rect2(0, 0, all.x, t), Rect2(0, all.y - t, all.x, t), Rect2(0, t, t, all.y - 2 * t), Rect2(all.x - t, t, t, all.y - 2 * t)]: i += 1; out.append(["frame%d" % i, pic.inner, r, box.owns(pic.inner)])
	for b in out: var c: Rect2 = b[2].intersection(room); b[2] = Rect2(whole.position + c.position / all * whole.size, c.size / all * whole.size)
	return out

func take_glass() -> void: looking = not looking; snd.play("tick", 0.9, -8); choices_again()
func see_through() -> void:
	if not looking and glass == null: return
	if glass == null: glass = Glass.new(); add_child(glass); glass.borrow(plate); glass.dress(shop.stone_g)
	if not looking or stage != "compose" or not is_instance_valid(over) or over.is_queued_for_deletion() or moving(): glass.put_away(); return
	glass.dress(shop.forme); var room := over.get_global_rect(); glass.hold(mouse.clamp(room.position * hud.scale.x, room.end * hud.scale.x), cam, over)

## How high the piece in a box is held just now, in cm: its box goes up with it.
func lifted(_k: String) -> float: return 0.0

func boxes_over() -> void:
	over = Control.new(); front.add_child(over); over.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); over.mouse_filter = Control.MOUSE_FILTER_STOP
	over.offset_left = 388; over.offset_right = -388; over.offset_top = 60; over.offset_bottom = -112
	var o := over
	o.draw.connect(func():
		if moving() or stage != "compose": return
		for k in places():
			var q := corners(k); if q.size() < 4: continue
			for i in 4: q[i] -= o.global_position
			if not filled(k): o.draw_colored_polygon(q, Color(Hud.PAPER, 0.8 if k == beneath else 0.5))   # an empty place lies open
			var w := 4.0 if k == spot else (3.0 if k == beneath else 1.6)
			for i in 4:
				if k in [spot, beneath]: o.draw_line(q[i], q[(i + 1) % 4], Hud.PAPER, w + 4)
			for i in 4:
				if k == spot: o.draw_line(q[i], q[(i + 1) % 4], Hud.INK, w)
				else: o.draw_dashed_line(q[i], q[(i + 1) % 4], Hud.INK, w, 7.0)
			if not shows_cross(k): continue
			q = corners(k, true); for i in q.size(): q[i] -= o.global_position
			var c := cross_at(q); o.draw_rect(c, Hud.PAPER); o.draw_rect(c, Hud.INK, false, 2)
			o.draw_line(c.position + Vector2(6, 6), c.end - Vector2(6, 6), Hud.INK, 2); o.draw_line(c.position + Vector2(16, 6), c.position + Vector2(6, 16), Hud.INK, 2))
	o.mouse_exited.connect(func(): beneath = "")
	o.gui_input.connect(func(e):
		if moving(): return
		var p: Vector2 = e.global_position if e is InputEventMouse else Vector2.INF
		if e is InputEventMouse: mouse = p; p /= hud.scale.x   # the hand is on the screen, the boxes are on the cards' own scale
		if e is InputEventMouseMotion: beneath = box_under(p); o.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if beneath != "" else Control.CURSOR_ARROW
		if looking and e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: turned = true; glass.near = clampf(glass.near * (1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.893), 1.5, 6.0)
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for k in places():
				var q := corners(k, true); if q.size() == 4 and shows_cross(k) and cross_at(q).has_point(p): empty(k); return
			var k := box_under(p); if k != "": look_at_box(k))

func look_at_box(k: String) -> void: snd.play("tick", 1.0, -8); knows = true; spot = k; piece = ""; choices_again()
func empty(k: String) -> void:
	snd.play("tick", 0.8, -8); spot = k; piece = ""
	if k == "scene": pic.scene = "noscene"
	else: box.take_out(pic, k)
	changed()

func _process(dt: float) -> void:
	super(dt)
	if is_instance_valid(over): over.queue_redraw()
	see_through()

# ---------- the three columns ----------

func picture_table(w: Dictionary) -> void:
	boxes_over()
	var l := side_card(false); tools_row(l); if spot != "": box_side(l)
	elif tool == "text": text_side(l)
	elif tool == "layout": layout_side(l)
	elif tool == "borders": borders_side(l)
	else: line(l, "The proof, as it will print", hud.sc, 21, WIDE); l.add_child(proof(func(): return maxf(WIDE * minf(1.0, Looks.in_use.c_sheet), (hud.root.size.y - 62.0 - 112.0 - 100.0) / 1.325 * Looks.in_use.c_sheet)))
	keep_in(l.get_parent(), false); var r := side_card(true); sums(r, w); keep_in(r.get_parent(), true)

func side_card(right: bool) -> VBoxContainer:
	var c := hud.panel(Hud.PAPER); front.add_child(c); c.set_anchors_preset(Control.PRESET_TOP_RIGHT if right else Control.PRESET_TOP_LEFT)
	if right: c.grow_horizontal = Control.GROW_DIRECTION_BEGIN; c.offset_right = -10; c.offset_left = -10
	else: c.offset_left = 10
	c.offset_top = 62; return column(c, WIDE, 4)

## A side panel with much to say says it smaller, so that all of it stays above the bar. How much smaller is remembered, so
## that it doesn’t twitch each time it is drawn.
var squeezed := {}
func keep_in(c: Control, right: bool) -> void:
	var key := str([order.id, text_now().tier, right, "" if right else spot + tool, piece, box.owns(piece)]); var n: int = squeezed.get(key, 0)
	for i in n: squeeze(c, i)
	for i in range(n, 12):
		await get_tree().process_frame
		if not is_instance_valid(c) or not c.is_inside_tree(): return
		c.reset_size()
		if c.size.y <= hud.root.size.y - 62 - 112: return
		squeeze(c, i); squeezed[key] = i + 1
func squeeze(c: Control, i: int) -> void:
	if i > 0: for v in c.find_children("*", "VBoxContainer", true, false): v.add_theme_constant_override("separation", maxi(0, 4 - 2 * i))
	for l in c.find_children("*", "Label", true, false):
		if l.has_meta("name"): continue
		var s: int = l.get_theme_font_size("font_size"); if s > 15 or s > 14 and i > 3: l.add_theme_font_size_override("font_size", s - 1)
		if i > 1: l.add_theme_constant_override("line_spacing", -3)
	for t in c.find_children("*", "Control", true, false):
		if t.has_meta("gives"): t.custom_minimum_size *= 0.84; if i > 4 and t.has_meta("proof"): t.visible = false   # it can still be had large, under Proof
	for b in c.find_children("*", "Button", true, false): if b.has_meta("words"): b.custom_minimum_size.y = b.get_meta("words").call()

## What to work on, at the head of the left card: the forme itself keeps clear of buttons.
func tools_row(v: Control) -> void:
	var r := HFlowContainer.new(); r.custom_minimum_size.x = WIDE; r.add_theme_constant_override("h_separation", 5); r.add_theme_constant_override("v_separation", 4); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(r)
	for t in TOOLS: r.add_child(small(t[1], func(): spot = ""; tool = t[0]; choices_again(), spot == "" and tool == t[0]))
	if box.is_scene(order): r.add_child(small("Background", func(): look_at_box("scene"), spot == "scene"))
	r.add_child(small("Glass", take_glass, looking))
	if looking and not turned: line(v, "Move the glass over the forme. The wheel brings it nearer.", hud.ital, 17, WIDE)
	elif not knows and spot == "" and tool == "text": line(v, "Click the figure, or a place beside it, to choose what goes there.", hud.ital, 17, WIDE)

func proof(wide: Callable) -> TextureRect:
	var t := TextureRect.new(); t.texture = press_tex; t.material = hud.sheet_rect.material; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_SCALE
	var fit := func() -> void: var w: float = wide.call(); t.custom_minimum_size = Vector2(w, w * 1.325)
	fit.call(); t.set_meta("fit", fit); t.add_to_group("proofs"); t.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	t.mouse_filter = Control.MOUSE_FILTER_STOP; t.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	t.gui_input.connect(func(e): if pressed(e): enlarge())
	return t
func pressed(e: InputEvent) -> bool: return e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT

## The proof held up close, as tall as the screen. A click anywhere, or Escape, puts it down.
var large: Control
func enlarge() -> void:
	if is_instance_valid(large): return
	snd.play("paper", 1.0, -4); large = ColorRect.new(); large.color = Color(Hud.INK, 0.94); hud.root.add_child(large); large.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var t := proof(func(): return 0.0); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; large.add_child(t)
	var h: float = hud.tallest(true); t.set_anchors_preset(Control.PRESET_CENTER)
	t.offset_left = -h * 0.3774; t.offset_right = h * 0.3774; t.offset_top = -h / 2; t.offset_bottom = h / 2
	var l := hud.label("Click anywhere to put it down.", 17, hud.ital, Hud.PAPER); large.add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); l.position += Vector2(24, -16)
	large.gui_input.connect(func(e): if pressed(e): put_down())
func put_down() -> void:
	if is_instance_valid(large): large.queue_free(); snd.play("paper", 0.9, -8)
	large = null
func _unhandled_key_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel") and is_instance_valid(large): put_down(); get_viewport().set_input_as_handled()

# ----- the left: the customer and the words -----

func text_side(v: VBoxContainer) -> void:
	var p := person(order.from); var top := along(v, 12); if p.face: top.add_child(face(order.from, 68))
	var n := column(top, WIDE - 80 if p.face else WIDE, 0); line(n, p.name, hud.sc, 22, n.custom_minimum_size.x); line(n, p.trade, hud.ital, 17, n.custom_minimum_size.x)
	line(v, "“%s”" % order.line, hud.ital, 17, WIDE)
	line(v, "The text: how far will you go?", hud.sc, 19, WIDE)
	for t in order.texts: v.add_child(text_box(t))

func text_box(t: Dictionary) -> Button:
	var on: bool = t.tier == text_now().tier; var b := Button.new(); dress(b, on, 18, hud.sc); var v := column(b, WIDE - 24, -2); v.position = Vector2(12, 5)
	var f := led.forecast(order, t, by_now(), box.weigh(order, t, pic)); var r := along(v, 0); var tier := hud.label({plain = "Plain", sensational = "Sensational", inflammatory = "Inflammatory"}[t.tier], 17, hud.ital); tier.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(tier); r.add_child(hud.label("%s, %s" % [Ledger.money(f.pay), "talk %s" % Box.sgn(f.talk) if f.talk else "no talk"], 17, hud.roman))
	v.add_child(wrapped(hud.label(Page.title(t.headline), 19, hud.sc), WIDE - 24)); v.add_child(wrapped(hud.label(t.gist, 16, hud.ital), WIDE - 24))
	var ls := v.find_children("*", "Label", true, false); hud.tint(ls, on)
	var tall := func() -> float: return high_of(v.get_child(1)) + high_of(v.get_child(2)) + 34
	b.set_meta("words", tall); b.custom_minimum_size = Vector2(WIDE, tall.call()); b.pressed.connect(func(): snd.play("tick", 1.0, -8); say_text(t)); return b
func say_text(_t: Dictionary) -> void: pass       # day.gd: these words, then

# ----- the left: what stands in a box, and what could -----

func box_side(v: VBoxContainer) -> void:
	var ks := ["base", "head"] if spot == "base" else [spot]; var there := ks.map(func(k): return pic.get(k, "")).filter(func(id): return box.P.has(id) and not box.blank(id))
	if not piece in there: var need := there.filter(func(id): return not box.owns(id)); piece = need[0] if need.size() else (there[0] if there.size() else "")
	var word: String = {base = "The figure", scene = "The background"}.get(spot, "A decoration" if spot.begins_with("decor") else "A symbol or a creature")
	line(v, "%s, %s" % [word, "empty" if piece == "" else ("in your box" if box.owns(piece) else "not in your box yet")], hud.sc, 20, WIDE)
	if piece == "": line(v, "Nothing stands here yet: it prints as blank paper. Choose something for it below.", null, 18, WIDE)
	else:
		var r := along(v, 12); var h := CenterContainer.new(); h.custom_minimum_size = Vector2(124, 124); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_child(h); var a := piece_art(piece, 120, 120); h.set_meta("gives", true); a.set_meta("gives", true); h.add_child(a)
		var c := column(r, WIDE - 136, 1); line(c, box.P[piece].name, hud.sc, 19, WIDE - 136)
		for f in facts(piece): line(c, f, null, 16, WIDE - 136)
		if box.owns(piece) and box.runs(piece) >= box.d.wear.wearing: line(v, box.wear_text(piece), hud.ital, 16, WIDE); v.add_child(narrow(renew_chip(piece, func(): changed()), WIDE))
		if not box.owns(piece): v.add_child(narrow(order_chip(piece, func(): changed()), WIDE))
	var crowded: bool = piece != "" and (not box.owns(piece) or box.runs(piece) >= box.d.wear.wearing)   # room for the button that orders it
	match spot:
		"base":
			pieces(v, "The figure", ["base"], 1 if crowded else 2)
			if box.is_whole(pic): line(v, "This figure is one whole cut: the head can’t be changed.", hud.ital, 17, WIDE)
			else: pieces(v, "Its head", ["head"], 1)
		"scene": pieces(v, "The background", ["scene"], 3)
		_:
			if spot.begins_with("decor"): pieces(v, "Decoration", ["decor"], 2 if crowded or box.is_scene(order) else 3)
			else: pieces(v, "Symbol", ["held"], 1 if crowded else 2); pieces(v, "Creature", ["feet"], 1)

func piece_art(id: String, w: float, h: float) -> TextureRect:
	var t := art_of(Box.thumb(id), w, h); t.material = ShaderMaterial.new(); t.material.shader = preload("res://shaders/piece.gdshader"); return t

## What is at hand for a box: your own pieces, and those you are trying. The rest of his is in Hans Brandt’s stock.
func at_hand(slot: String) -> Array: return box.pieces_for(order, slot, pic).filter(func(id): return box.seen(id) or id in pic.values() or id in tried)

func pieces(v: Control, t: String, slots: Array, deep: int) -> void:
	var slot: String = slots[0]; var ids := at_hand(slot); var per := 4 * deep; var n := maxi(1, ceili(ids.size() / float(per))); var leaf_: int = clampi(leaves.get(slot, maxi(0, ids.find(pic.get("head" if slot == "head" else spot, ""))) / per), 0, n - 1)
	var r := along(v, 8); var l := hud.label(t, 19, hud.sc, Hud.INK); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(l)
	if n > 1: r.add_child(small("More, %d of %d" % [leaf_ + 1, n], func(): leaves[slot] = (leaf_ + 1) % n; choices_again()))
	r.add_child(small("Brandt’s stock", func(): his_stock(slot)))
	if ids.is_empty(): line(v, "Nothing of this kind in your box.", hud.ital, 17, WIDE); return
	var g := GridContainer.new(); g.columns = 4; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_theme_constant_override("h_separation", 5); g.add_theme_constant_override("v_separation", 5); v.add_child(g)
	for id in ids.slice(leaf_ * per, (leaf_ + 1) * per): g.add_child(piece_card(id))

func small(t: String, f: Callable, on := false) -> Button:
	var b := chip(t, on, f); b.add_theme_font_size_override("font_size", 16)
	for st in ["normal", "hover", "pressed"]:
		var q: StyleBoxFlat = b.get_theme_stylebox(st); q.content_margin_top = 0; q.content_margin_bottom = 0; q.content_margin_left = 7; q.content_margin_right = 7
	return b

## A piece on its card, with its name: dark if it stands there, a dashed edge if it is not yours.
func piece_card(id: String) -> Button:
	var on: bool = id in [pic.get(spot, ""), pic.head if spot == "base" and not box.is_whole(pic) else ""]; var b := Button.new(); var size := Vector2(78, 86); dress(b, on, 14, hud.roman, 0); b.custom_minimum_size = size; b.set_meta("piece", id)
	var a := ColorRect.new(); a.color = Hud.PAPER; a.position = Vector2(4, 4); a.size = Vector2(size.x - 8, 46); a.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(a)
	var t := piece_art(id, size.x - 14, 42); t.size = t.custom_minimum_size; t.position = a.position + (a.size - t.size) / 2; b.add_child(t)
	var n := hud.label(box.P[id].name, 14, hud.roman, Hud.PAPER if on else Hud.INK); n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; n.set_meta("name", true); n.position = Vector2(4, 50); n.size = Vector2(size.x - 6, 36); n.custom_minimum_size.x = size.x - 6; n.max_lines_visible = 2; n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; n.add_theme_constant_override("line_spacing", -5); b.add_child(n); n.size = Vector2(size.x - 6, 36)
	if not box.owns(id): dashed(b)
	b.tooltip_text = box.P[id].name; b.pressed.connect(func(): snd.play("tick", 1.0, -8); use(id)); return b

func use(id: String) -> void:
	piece = id; if not box.owns(id) and not id in tried: tried.append(id)
	var slot: String = box.P[id].slot
	match slot:
		"border": pic.border = id; tool = "borders"; spot = ""
		"base": pic.base = id; box.wear_head(pic); spot = "base"
		"head": pic.head = id; spot = "base"
		"scene": pic.scene = id; box.tidy(pic); spot = "scene"
		_:
			var want := "decor" if slot == "decor" else "side"
			if spot in ["", "base", "scene"] or Box.kind_of(spot) != want: spot = box.free_box(pic, id)
			if spot == "": var full := box.item_keys(pic, Box.DECOR if want == "decor" else Box.SIDE); spot = full[-1]   # no room: it takes the last one’s place
			box.put(pic, spot, id)
	changed()

# ----- the left: layout and borders -----

func layout_side(v: VBoxContainer) -> void:
	var r := named_row(v, "The figure")
	for x in box.d.layouts: r.add_child(chip({centre = "In the middle", left = "On the left", right = "On the right"}[x.id], box.layout_of(pic).id == x.id, func(): pic.layout = x.id; changed()))
	page_ways(v)
func page_ways(_v: VBoxContainer) -> void: pass    # where the picture stands on the sheet: day.gd

func borders_side(v: VBoxContainer) -> void:
	border_row(v, "Round the sheet", "border", func(b): pic.border = b; changed()); border_row(v, "Round the picture", "inner", func(b): pic.inner = b; changed())
	border_orders(v); var p := person(order.from)
	line(v, "%s." % ("%s likes a fine border" % p.name if p.borders == "fancy" else "%s likes things plain" % p.name) if p.borders != "" else "A border sells a little more, and some customers mind how fine it is.", hud.ital, 17, WIDE)

# ----- the right: what was asked for, and what it comes to -----

func sums(v: VBoxContainer, w: Dictionary) -> void:
	var t := text_now(); var f := led.forecast(order, t, by_now(), w); var used := Ledger.worth(order); var kept: int = f.pay - used
	reckon(v, "It pays", Ledger.money(f.pay), 25, hud.sc); reckon(v, "Paper and ink used up", Ledger.money(-used)); reckon(v, "You keep" if kept >= 0 else "You lose", Ledger.money(absi(kept)), 20, hud.sc)
	line(v, "Asked for: %s." % "; ".join(order.ask.map(func(a): return "%s, %s" % [box.tag_name(a), stands(a, w)])), null, 18, WIDE)
	var r := along(v, 6); r.add_child(small("Open the box", func(): in_box = "mine"; leaf = 0; piece = ""; open("box"))); r.add_child(small("Hans Brandt’s stock", func(): his_stock(box.look_in(order, pic) if w.missing.size() else "base")))
	for c in causes(w, f.pay): reckon(v, c[0], ("+" if c[1] > 0 and c[2] else "") + Ledger.money(c[1]), 17, hud.roman if c[2] else hud.ital)
	if f.talk or t.heat or w.heat: reckon(v, "The talk: text %s, picture %s" % [Box.sgn(int(t.heat)), Box.sgn(int(w.heat))], Box.sgn(f.talk))
	var more := remarks(w); if more != "": line(v, more, null, 17, WIDE)
	var little := clampf(96.0 / hud.scale.x, 96.0, 130.0); var b := along(v, 14); var small_one := proof(func(): return little); small_one.set_meta("proof", true); small_one.set_meta("gives", true); b.add_child(small_one); var c := column(b, WIDE - little - 14, 4); line(c, "The proof: click to enlarge it", hud.ital, 16, WIDE - little - 14); hands_row(c)

## One line of the reckoning: what for on the left, how much on the right.
func reckon(v: Control, what: String, much: String, size := 17, f: Font = null) -> void:
	var r := along(v, 8); line(r, what, f, size, WIDE - 78); var m := hud.label(much, size, f if f == hud.sc else hud.roman, Hud.INK); m.custom_minimum_size.x = 70; m.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; m.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; r.add_child(m)

## How a thing asked for stands on the sheet. A piece not yours yet is never called there.
func stands(a: String, w: Dictionary) -> String:
	if a in w.missing: return "not there"
	var tags: Array = [a] + w.near.filter(func(n): return n.tag == a).map(func(n): return n.by)
	var have: bool = box.ids_of(pic).any(func(id): return box.owns(id) and box.P[id].tags.any(func(g): return g in tags))
	return ("near enough" if tags.size() > 1 else "there") if have else "not yours yet"

## Why it pays what it pays, in pence, worst first: [what, pence, whether it is a cause]. The lines add up to the pay.
func causes(w: Dictionary, pay: int) -> Array:
	var t := text_now(); var full: float = led.pay_of(order) * t.mult; var at := full; var out := []
	var put := func(what: String, d: float) -> void: if absf(d) >= 0.5: out.append([what, d, true])
	for a in w.missing + w.near:
		var tag: String = a if a is String else a.tag; var m: float = box.d.accuracy["subject" if tag == w.subject else "other"][w.exact]; if not a is String: m = (1.0 + m) / 2.0
		put.call("No %s in it" % box.bare(tag) if a is String else "Only %s" % box.near_text(a), at * (m - 1.0)); at *= m
	var own: float = box.d.figure.matchBonus if box.own_head(pic) == 1 else 0.0; var rest: float = w.judge.sell - own; var worn: float = box.d.wear.cut * w.worn.size(); var why: String = box.judge_short(w.judge).split(", for ")[0]
	put.call("The figure wears its own head", at * own)
	put.call({"confusing": "Out of place: %s" % box.few(w.judge.why), "plain": "The pieces themselves", "just right": "The extras suit it", "overblown": "Too many extras", "lurid": "The hot pieces"}.get(w.judge.v, why[0].to_upper() + why.substr(1)), at * rest)
	put.call("The borders", at * (w.sell - w.judge.sell + worn)); put.call("Worn wood", -at * worn); at *= 1.0 + w.sell
	put.call("Seen lately: %s" % ("these pieces" if w.seen.over.size() > 1 else box.seen_line(w.seen.over)), -at * w.seen.cut); at *= 1.0 - w.seen.cut
	var share: float = Ledger.WORK[by_now()].pay; put.call("Printed by %s" % Ledger.HAND[by_now()], at * (share - 1.0))
	out.sort_custom(func(a, b): return a[1] < b[1]); var sum := 0
	if out.size() > 5:   # the smallest go together, or the card would not hold them
		var by := out.duplicate(); by.sort_custom(func(a, b): return absf(a[1]) > absf(b[1])); var rest_: Array = by.slice(4); out = out.filter(func(x): return not x in rest_)
		out.append(["Smaller things, together", rest_.reduce(func(a, x): return a + x[1], 0.0), true])
	for c in out: c[1] = int(round(c[1])); sum += c[1]
	return [["The %s text, with a true picture" % t.tier, pay - sum, false]] + out
func hands_row(_v: VBoxContainer) -> void: pass    # who prints it: day.gd

## What the customer would still like, and what will cost goodwill but no pence; the rest stands in the reckoning above.
func remarks(w: Dictionary) -> String:
	var p := person(order.from); var t := text_now(); var wants_ := []; var minds := []; var out := []; var own := box.own_head(pic); var more := Box.hundred(box.d.figure.matchBonus)
	if own == -1: var nat: String = box.P[pic.base].natural; out.append("With its own head (%s%s) it would sell %s more." % [box.called(nat), "" if box.owns(nat) else ", not in your box", more])
	if t.tier in p.dislikes: minds.append("the %s text" % t.tier)
	if box.lurid_heat(order, pic) > 0 and p.standing == "honest": minds.append("so lurid a picture")
	var pad := box.padding(order, pic); if p.picky and pad.size(): minds.append("%s, not asked for" % box.few(pad))
	if p.picky and own == -1: minds.append("%s on %s" % [box.called(pic.head), box.called(pic.base)])
	var trees := box.item_keys(pic, Box.DECOR).size() > 0; var showy: bool = box.fancy(pic) >= Box.SHOWY
	if p.decor and not trees: wants_.append("a tree or a bush beside the figure")
	if not p.decor and p.borders == "plain" and trees: minds.append("the decoration")
	if p.borders == "fancy" and not showy: wants_.append("a decorated border")
	if p.borders == "plain" and showy: minds.append("so showy a border")
	var first := true
	for x in [["would still like", wants_], ["will mind", minds]]: if x[1].size(): out.append("%s %s %s." % [p.name if first else ("She" if p.she else "He"), x[0], Box.list(x[1])]); first = false
	return " ".join(out)

# ----- his stock and your box, looked at from the sheet -----

func his_stock(slot: String) -> void: in_box = "stock"; kind = slot; leaf = 0; piece = ""; open("box")
func open(t: String) -> void:
	if stage != "compose": super(t); return
	the_box(); hud.set_buttons([["Back to the sheet", func(): piece = ""; choices_again()]])
## A piece in the box or the stock, tried in the picture you are putting together.
func try_chip(id: String) -> Button:
	var s := box.set_id(id); var why := ""
	if box.P[s].slot == "scene" and not box.is_scene(order): why = "this order wants no background"
	elif not box.piece_for(order, s): why = "it would be out of place on this sheet"
	elif box.P[s].slot == "head" and not box.head_fits(pic.base, s): why = "it doesn’t fit this figure"
	elif box.P[s].slot == "head" and box.is_whole(pic): why = "this figure takes no other head"
	var c := chip("Put it in the picture" if box.owns(s) else "Try it in the picture", false, func(): use(s)); if why != "": c.text += ": " + why; grey(c)
	return c
