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
	if a[1] != "lesson": g.begin(false); await frames(1)
	if a.size() > 1 and a[1] == "lesson": await a_lesson()
	elif a.size() > 1 and a[1] == "odds": odds()
	elif a.size() > 1 and a[1] == "luck": await luck()
	elif a.size() > 1 and a[1] == "blocks": await blocks()
	elif a.size() > 1 and a[1] == "soak": await soak()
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
		ok(Talk.SAID.has(o.from) and Talk.DOOR.has(o.from) and ResourceLoader.exists("res://art/relief/%s.png" % o.block) and ResourceLoader.exists("res://art/blocks/%s.png" % o.block), "%s has a picture and an answer" % o.id)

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

func at_door() -> bool: return g.stage == "order" and not g.busy and find(g.hud, "Take the work") != null
func one_day() -> void:
	ok(g.offers.size() == 3, "three orders today")
	g.offers = ["nonsuch", "northampton-witches", "weymouth-whale"].map(func(k): return g.book.orders.filter(func(o): return o.id == k)[0])
	g.offers[1] = g.book.orders.filter(func(o): return o.id == "alc-dee")[0]
	ok(await until(at_door), "a knock, and somebody is at the door"); ok(g.line_l.visible_ratio < 1.0, "they speak")
	await click(Vector2(300, 90)); await frames(2); ok(g.line_l.visible_ratio == 1.0, "a click brings the rest of the words"); await shot("1-door-a")
	await act("Ask them to wait"); ok(g.waiting.size() == 1 and g.busy, "the first waits"); await frames(2); await shot("1-door-b")
	ok(await until(at_door), "the next knocks"); g.press_order(false); await frames(2); await shot("1-door-c")
	await act("Ask them to wait"); ok(await until(at_door), "and the third"); g.press_order(false); await frames(2)
	ok(g.waiting.size() == 2 and find(g.hud, "Ask them to wait") == null, "nobody comes after the third"); await shot("1-door-d")
	await act("Take the work"); ok(g.stage == "order" and find(g.hud, "Set out the sheet") != null, "the other two are told"); await frames(2); await shot("1-door-e")
	await act("Set out the sheet")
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
	if g.shop.forme.visible == false: await until(func(): return g.shop.mallet.position.z < 1.35 and g.shop.forme.visible); await shot("3-hammer")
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
	ok(await until(at_door), "somebody knocks on Tuesday"); g.take(g.book.orders.filter(func(o): return o.id == "weymouth-whale")[0]); await frames(2); await act("Set out the sheet"); ok(await until(func(): return g.hud.sheet_rect.visible), "on to the page"); await frames(3)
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

## A few blocks, half cut and whole.
func blocks() -> void:
	for k in ["weymouth-whale", "love-ballad"]:
		var o: Dictionary = g.book.orders.filter(func(q): return q.id == k)[0]
		g.stage = "compose"; g.order = o; g.text = o.texts[0]; g.setting_out += 1
		await g.page.set_out(o, g.text, "under", ""); g.lay_block(); g.clear_front()
		for y in g.MAP: for x in g.MAP: if x < g.MAP * 0.62 or k != "weymouth-whale": g.cut_img.set_pixel(x, y, Color.WHITE)
		g.cut_tex.update(g.cut_img); g.view = "cut"; g.from_eye = g.VIEWS.cut[0]; g.eye = g.from_eye; g.place_camera(0, true); await frames(3); await shot("block-" + k)

## Fortnight after fortnight, blind and fast: at no moment may anything lie over the buttons or run off the screen.
func soak() -> void:
	var bad := {}
	var look := func(tag: String) -> void:
		var bar: Control = g.hud.buttons.get_parent().get_parent(); var top: float = bar.get_global_rect().position.y
		if bar.size.y > 125: bad["the bar is too tall: " + tag] = bar.size.y
		if g.front.has_node("waiting") and g.front.get_node("waiting").get_child_count():
			var w: Rect2 = g.front.get_node("waiting").get_global_rect()
			for c in g.front.get_children(): if c is PanelContainer and not c.is_queued_for_deletion() and c.get_global_rect().intersects(w): bad["card on those waiting: " + tag] = [c.get_global_rect(), w]
		for c in g.hud.root.find_children("*", "Control", true, false):
			if not c.is_visible_in_tree() or c.is_queued_for_deletion() or bar.is_ancestor_of(c) or c == bar or c.size.x > 1200 or c.size.y < 1: continue
			var r: Rect2 = c.get_global_rect()
			if r.end.y > top + 1 or r.end.x > 1281: bad["%s: %s %s" % [tag, c.get_class(), c.text.left(30) if c is Label else ""]] = r
	var part := int(OS.get_cmdline_user_args()[2])   # 0 to 3: eight orders each, so that the parts can run side by side
	g.day = part * 8
	for d in range(part * 8, part * 8 + 8):
		Engine.time_scale = 12.0
		var o: Dictionary = g.book.orders[d]; g.offers[d % 3] = o
		for v in d % 3: await until(at_door); g.press_order(false); await frames(2); look.call("door " + g.offers[g.caller].id); g.hold_on(); await frames(2); look.call("wait")
		await until(at_door); g.press_order(false); await frames(2); look.call("door " + o.id)
		g.take(o); await frames(2); look.call("gone"); if g.stage == "order": g.go("compose")
		await until(func(): return g.hud.sheet_rect.visible)
		for t in o.texts: g.text = t; g.choices(); await frames(2); look.call("set out %s %s" % [o.id, t.tier])
		g.begin_cut(); await until(func(): return g.stage != "compose")
		while g.stage == "cut":
			Engine.time_scale = 12.0
			if not g.busy: g.carve()
			await frames(1)
		await until(func(): return g.stage == "inking"); g.set_quality(["clean", "pale", "spoiled"][(d + d / 3) % 3], d)
		g.ink_up(); Engine.time_scale = 12.0; await until(func(): return g.stage == "pulling" and not g.busy)
		g.do_pull(); Engine.time_scale = 12.0; await until(func(): return g.stage == "reading"); await frames(1); look.call("read " + g.quality + g.fault); await frames(3); look.call("read " + g.quality + g.fault)
		g.go("hanging"); await frames(2); look.call("hung " + o.from + " " + g.quality); g.day += 1; g.go("order")
	for b in bad: ok(false, "%s %s" % [b, bad[b]])
	ok(g.hung == 8, "eight days played, from order %d" % (part * 8))

## The first job, with a real mouse, doing only what the apprentice says.
func a_lesson() -> void:
	var says := func(k: String) -> bool: return g.hud.title.text == "The apprentice" and g.hud.say.text == "“%s”" % Talk.LESSON[k]
	var fits := func() -> bool: return g.hud.buttons.get_parent().get_parent().size.y < 125
	await shot("L0-start")
	ok(find(g.hud, "I know the work") != null, "it can be passed over")
	await act("Show me the work"); ok(g.lesson and says.call("knock"), "the lesson begins")
	ok(await until(at_door), "one knocks"); ok(g.offers.size() == 1 and find(g.hud, "Ask them to wait") == null, "only one today"); g.press_order(false); await frames(2)
	ok(says.call("door") and fits.call() and g.hand.visible, "the hand points at the button"); await shot("L1-door")
	await act("Take the work"); ok(await until(func(): return g.stage == "compose" and g.hud.sheet_rect.visible), "to the page"); await frames(2)
	ok(says.call("words") and fits.call() and find(g.hud, "Cut the block") == null and find(g.front, "Knots") == null, "first only the words"); await shot("L2-words")
	await click(g.front.find_children("*", "Button", true, false)[1].get_global_rect().get_center()); await frames(2)
	ok(says.call("page") and find(g.front, "Knots") == null and find(g.front, "Picture at") != null, "then the page"); await shot("L3-page")
	await click(g.front.find_children("*", "Button", true, false)[0].get_global_rect().get_center()); await frames(1); ok(g.learnt == 1 and g.text.tier == "plain", "going back changes nothing he has shown")
	await act("Picture at the top"); ok(says.call("round") and find(g.hud, "Cut the block") == null, "then the border")
	await act("Fleurons"); await frames(3); ok(says.call("set") and fits.call() and find(g.hud, "Cut the block") != null, "then the button"); await shot("L4-set")
	await act("Cut the block"); ok(await until(func(): return g.stage == "cut" and not g.moving() and not g.busy), "to the bench"); ok(says.call("cut") and fits.call(), "how to cut")
	for i in 5:
		await until(func(): return not g.busy); if i == 1: ok(says.call("cut1"), "what the cut did"); await shot("L5-cut")
		await click(g.cam.unproject_position(g.spot_at(i) * 0.01))
	await until(func(): return g.cuts == 5); ok(says.call("kept") and fits.call(), "the block is ours")
	await act("Skip"); ok(await until(func(): return g.stage == "inking" and not g.busy), "at the press"); await frames(2); ok(says.call("ink"), "three words to give")
	await act("Ink it"); await act("Skip"); ok(await until(func(): return g.stage == "pulling" and not g.busy), "inked"); ok(says.call("pull") and fits.call(), "the pull")
	await act("Pull"); await act("Skip"); ok(await until(func(): return g.stage == "reading"), "pulled"); await frames(2)
	ok(says.call("read") and fits.call() and g.quality == "clean", "a clean first sheet, and the luck told truly"); await shot("L6-read")
	await act("Hang it up"); await frames(2); ok(says.call("hung") and fits.call(), "what comes next"); await until(func(): return not g.moving()); await shot("L7-hung")
	await act("Next morning"); ok(not g.lesson and g.offers.size() == 3 and not g.offers.any(func(o): return o.id == "love-ballad"), "Tuesday is a real day with three new orders"); await frames(2); ok(not g.hand.visible, "and the hand is gone")
