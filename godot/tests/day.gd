extends Node
## Plays days of work with a real mouse. -- <folder for pictures> <first|odds>
var g
var out := ""
var fails := 0
func ok(c: bool, what: String) -> void:
	print("  ok   " if c else "  FAIL ", what)
	if not c: fails += 1
func frames(k: int) -> void: for i in k: await get_tree().process_frame
func shot(nm: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, nm])
func click(p: Vector2) -> void:
	var m := InputEventMouseMotion.new(); m.position = p; m.global_position = p; get_viewport().push_input(m, true); await frames(1)
	for d in [true, false]:
		var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = d; get_viewport().push_input(e, true); await frames(1)
func find(n: Node, t: String) -> Button:
	for b in n.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and b.text.begins_with(t): return b
	return null
func act(t: String) -> bool:
	var b := find(g.hud, t)
	if b == null: return false
	await click(b.get_global_rect().get_center()); return true
func until(f: Callable, sec := 60.0) -> bool:
	var t0 := Time.get_ticks_msec()
	while not f.call():
		if Time.get_ticks_msec() - t0 > sec * 1000: return false
		await frames(1)
	return true
func inside(c: Control) -> bool: return Rect2(0, 56, 1280, 556).encloses(c.get_global_rect())

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]
	if a.size() > 1 and a[1] == "pages": await pages(); print("DAY: all well" if fails == 0 else "DAY: %d wrong" % fails); get_tree().quit(fails); return
	g = load("res://day.tscn").instantiate(); add_child(g); await frames(3)
	if a.size() > 1 and a[1] == "odds": odds()
	elif a.size() > 1 and a[1] == "luck": await luck()
	else: await one_day()
	print("DAY: all well" if fails == 0 else "DAY: %d wrong" % fails)
	get_tree().quit(fails)

func odds() -> void:
	var n := {clean = 0, pale = 0, spoiled = 0}
	for i in 20000: g.draw_lots(); n[g.quality] += 1
	ok(absf(n.clean / 20000.0 - 0.80) < 0.015 and absf(n.pale / 20000.0 - 0.17) < 0.015 and absf(n.spoiled / 20000.0 - 0.03) < 0.006, "80, 17 and 3 in a hundred: %s" % n)
	var bad := 0
	for d in 300:
		g.day = d
		var o: Array = g.deal()
		if o.size() != 3 or o[0] == o[1] or o[1] == o[2] or o[0] == o[2]: bad += 1
	ok(bad == 0, "three different orders every morning for 300 mornings")
	for o in g.book.orders:
		ok(Talk.SAID.has(o.from) and ResourceLoader.exists("res://art/blocks/%s.png" % o.block), "%s has a picture and an answer" % o.id)

## Every order, every text, every arrangement: do the words fit?
func pages() -> void:
	var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/orders.json"))
	var page := Page.new(); add_child(page); var n := 0; var few: Array[Image] = []
	for o in book.orders:
		for t in o.texts:
			for w in Page.WAYS:
				var im: ImageTexture = await page.set_out(o, t, w[0], ["scrolls", "", "fleurons"][n % 3]); n += 1
				if page.spills: ok(false, "%s %s %s: the words do not fit" % [o.id, t.tier, w[0]])
				if n % 11 == 0 or t.verse.size() and t.tier == "plain": var k := im.get_image(); k.clear_mipmaps(); k.resize(256, 350, Image.INTERPOLATE_LANCZOS); few.append(k)
	var all := Image.create(260 * 8, 354 * ceili(few.size() / 8.0), false, Image.FORMAT_L8)
	for i in few.size(): all.blit_rect(few[i], Rect2i(0, 0, 256, 350), Vector2i(i % 8 * 260, i / 8 * 354))
	all.save_png(out + "/pages.png")
	ok(true, "%d pages looked at" % n)

func one_day() -> void:
	ok(g.offers.size() == 3, "three orders wait")
	var cards: Array = g.front.get_child(0).get_children(); await frames(2)
	for c in cards: ok(inside(c), "an order card is on the screen: %s" % c.get_global_rect())
	await shot("1-orders")
	g.offers[1] = g.book.orders.filter(func(o): return o.id == "weymouth-whale")[0]; g.back_to_orders(); await frames(4)
	await click(g.front.get_children()[-1].get_child(1).get_global_rect().get_center())
	ok(g.stage == "compose" and g.order.id == "weymouth-whale", "one is taken"); await until(func(): return g.art_tex != null and g.hud.sheet_rect.visible)
	await frames(6)
	ok(inside(g.front.get_children()[-1]), "the choices are on the screen: %s" % g.front.get_children()[-1].get_global_rect())
	await shot("2-compose")
	await click(g.front.get_children()[-1].find_children("*", "Button", true, false)[1].get_global_rect().get_center()); ok(g.text.tier == "sensational", "the text can be changed")
	await act("Picture at the top"); ok(g.way == "top", "the page can be changed")
	await act("Scrolls"); ok(g.border == "scrolls", "the border can be changed"); await frames(8)
	await shot("2-compose-b")
	await act("Cut the block"); ok(await until(func(): return g.stage == "cut" and not g.moving()), "to the bench"); await frames(2)
	await shot("3-cut-a")
	for i in 5:
		ok(await until(func(): return not g.busy), "the knife is free")
		await click(g.cam.unproject_position(g.spot_at(i) * 0.01))
		if i == 2: await until(func(): return g.cuts == 3); await frames(1); await shot("3-cut-b")
	ok(await until(func(): return g.cuts == 5), "five cuts"); ok(g.shelf.has("whale"), "the block is yours")
	await shot("3-cut-c")
	await act("Skip"); ok(await until(func(): return g.stage == "inking" and not g.busy), "at the press"); ok(Engine.time_scale == 1.0, "and at a natural pace again"); await frames(3)
	await shot("4-ink")
	g.set_quality("clean", 5)
	await act("Ink it"); await act("Skip"); ok(await until(func(): return g.stage == "pulling" and not g.busy), "inked, and the paper laid on"); await until(func(): return not g.moving())
	await shot("5-pull")
	await act("Pull"); await act("Skip"); ok(await until(func(): return g.stage == "reading"), "pulled and lifted"); await frames(3)
	await shot("6-read")
	await act("Hang it up"); ok(g.hung == 1 and g.good == 1, "it hangs"); await until(func(): return not g.moving()); await frames(4)
	await shot("7-hung")
	await act("Next morning"); ok(g.stage == "order" and g.day == 1 and g.offers.size() == 3, "Tuesday brings three more")
	# the same block again is not cut twice
	g.take(g.book.orders.filter(func(o): return o.id == "weymouth-whale")[0]); await until(func(): return g.hud.sheet_rect.visible); await frames(3)
	ok(find(g.hud, "Print it") != null, "a block on the shelf goes straight to print")

## The five ways a sheet can come out, held up to be read.
func luck() -> void:
	g.take(g.book.orders.filter(func(o): return o.id == "love-ballad")[0]); await until(func(): return g.hud.sheet_rect.visible)
	g.clear_front(); var got := {}
	for sd in 40:
		for q in ["pale", "spoiled"]:
			g.set_quality(q, sd); var k: String = q + g.fault
			if got.has(k): continue
			got[k] = true
			g.ink = g.want_ink.duplicate(); g.pressure = g.want_press.duplicate(); g.refresh_maps()
			var m: ShaderMaterial = g.hud.sheet_rect.material
			m.set_shader_parameter("ink_map", g.ink_tex); m.set_shader_parameter("press_map", g.press_tex); m.set_shader_parameter("wet", g.wetness)
			m.set_shader_parameter("shift", Vector2(g.sheet_off.x / Shop.PAGE.x, -g.sheet_off.y / Shop.PAGE.y))
			g.hud.show_reading([g.what_it_is()]); await frames(3); await shot("luck-" + k)
	ok(got.size() == 4, "pale, flooded, slipped and missed: %s" % [got.keys()])
