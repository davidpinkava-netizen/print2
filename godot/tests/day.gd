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
	if DisplayServer.get_name() == "headless": return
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
func inside(c: Control) -> bool: return Rect2(0, 56, 1280, get_viewport().get_visible_rect().size.y - 164).encloses(c.get_global_rect())

func g_script(): return load("res://scripts/counter.gd")
func mid(c: Control) -> Vector2: return c.get_global_rect().get_center() * (g.hud.scale.x if g.hud.is_ancestor_of(c) else 1.0)

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE   # the window is square when there is no screen; the game’s own is 1280 by 720
	if a.size() > 1 and a[1] == "pages": await pages(); print("DAY: all well" if fails == 0 else "DAY: %d wrong" % fails); get_tree().quit(fails); return
	Shelf.put("")
	var small: bool = a.size() > 2 and a[1] == "design" and a[2] in ["own", "cards", "suite", "suite2", "sheets"]
	if not small: Looks.day.c_size = 1.0; Looks.night.c_size = 1.0; Looks.in_use.c_size = 1.0; g_script().folding = false
	g = load("res://day.tscn").instantiate(); add_child(g); await frames(3)
	if a[1] != "lesson": g.begin(false); await frames(1); g.news = []; g.go("order"); await frames(1)
	if a.size() > 1 and a[1] == "lesson": await a_lesson()
	elif a.size() > 1 and a[1] == "odds": odds()
	elif a.size() > 1 and a[1] in ["trade", "law"]: await trade(a[1] == "law")
	elif a[1] == "lines": await lines()
	elif a[1] == "tales": await stories()
	elif a.size() > 1 and a[1] == "luck": await luck()
	elif a.size() > 1 and a[1] == "pause": await a_pause()
	elif a.size() > 1 and a[1] == "dream": await a_dream(a[2] if a.size() > 2 else "inflammatory")
	elif a.size() > 1 and a[1] == "fit": await fit(int(a[2]))
	elif a.size() > 1 and a[1] == "chase": await chase()
	elif a.size() > 1 and a[1] == "refuge": await refuge(a[2] if a.size() > 2 else "inflammatory")
	elif a.size() > 1 and a[1] == "way": await way_in()
	elif a.size() > 1 and a[1] == "blocks": await blocks()
	elif a.size() > 1 and a[1] == "soak": await soak()
	elif a.size() > 1 and a[1] == "design": await design(a[2] if a.size() > 2 else "play")
	else: await one_day()
	print("DAY: all well" if fails == 0 else "DAY: %d wrong" % fails)
	get_tree().quit(fails)

func odds() -> void:
	var n := {clean = 0, pale = 0, spoiled = 0}
	for i in 20000: g.draw_lots(); n[g.quality] += 1
	ok(absf(n.clean / 20000.0 - 0.80) < 0.015 and absf(n.pale / 20000.0 - 0.17) < 0.015 and absf(n.spoiled / 20000.0 - 0.03) < 0.006, "80, 17 and 3 in a hundred: %s" % n)
	var bad := 0
	for d in 300:
		g.led.offers = []; g.led.day = d % 36; g.led.fill()
		var o: Array = g.led.offers.map(func(q): return q.id)
		if o.size() != 3 or o[0] == o[1] or o[1] == o[2] or o[0] == o[2]: bad += 1
	var off := 0
	for i in 400: g.set_quality("spoiled", i); if absf(g.sheet_off.x) > (Shop.SHEET.x - Shop.PAGE.x) / 2 or absf(g.sheet_off.y) > (Shop.SHEET.y - Shop.PAGE.y) / 2: off += 1
	ok(off == 0, "however the paper slips, the whole page stays on it")
	ok(bad == 0, "three different orders every morning for 300 mornings")
	for o in g.book.orders:
		if not Talk.SAID.has(o.from) or (o.ask.is_empty() and not (ResourceLoader.exists("res://art/relief/%s.png" % o.block) and ResourceLoader.exists("res://art/blocks/%s.png" % o.block))): ok(false, "%s has no picture or no answer" % o.id)
	ok(true, "%d orders have a picture, or one to put together, and an answer" % g.book.orders.size())

## Every order, every text, every arrangement: do the words fit?
func pages() -> void:
	var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/orders.json"))
	var led_ := Ledger.new(book, JSON.parse_string(FileAccess.get_file_as_string("res://data/stories.json"))); var page := Page.new(); add_child(page); var n := 0; var few: Array[Image] = []
	for o in book.orders:
		for t in o.texts:
			for w in Page.WAYS:
				var im: ImageTexture = await page.set_out(o, t, w[0], ["scrolls", "", "fleurons"][n % 3], led_.box.cut_picture(o, led_.box.first_try(o) if o.ask.size() else {})); n += 1
				if page.spills: ok(false, "%s %s %s: the words do not fit" % [o.id, t.tier, w[0]])
				if n % 11 == 0 or t.verse.size() and t.tier == "plain": var k := im.get_image(); k.clear_mipmaps(); k.resize(256, 350, Image.INTERPOLATE_LANCZOS); few.append(k)
	var all := Image.create(260 * 8, 354 * ceili(few.size() / 8.0), false, Image.FORMAT_L8)
	for i in few.size(): all.blit_rect(few[i], Rect2i(0, 0, 256, 350), Vector2i(i % 8 * 260, i / 8 * 354))
	all.save_png(out + "/pages.png")
	ok(true, "%d pages looked at" % n)

func card(i: int) -> Control: return g.front.get_child(0 if g.lesson else 1).get_child(i)
## These three orders, and no others, are at the counter.
func three(ids: Array) -> void:
	g.led.offers = ids.map(func(k): return {id = k, until = g.led.day + 1})

## Nothing may lie over the bar, run off the screen, or make the bar too tall.
func tidy(tag: String) -> void:
	await until(func(): return g.hud.coming == 1.0 and g.in_hand_ == 1.0 and not g.hud.root.has_node("Going"), 20.0); await frames(3); var bar: Control = g.hud.buttons.get_parent().get_parent(); var top: float = bar.get_global_rect().position.y
	if bar.size.y > 125: ok(false, tag + ": the bar is too tall")
	for c in g.hud.root.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree() or c.is_queued_for_deletion() or bar.is_ancestor_of(c) or c == bar or c.size.x > 1250 or c.size.y < 1 or g.hud.top_bar.is_ancestor_of(c) or c == g.hud.top_bar: continue
		var r: Rect2 = c.get_global_rect()
		if r.end.y > top + 1 or r.end.x > 1281 or r.position.x < 0 or r.position.y < 55: ok(false, "%s: %s %s is off its place %s" % [tag, c.get_class(), c.text.left(30) if "text" in c else "", r]); break
	for c in g.hud.top_bar.find_children("*", "Label", true, false): if c.is_visible_in_tree() and c.get_global_rect().end.x > 1281: ok(false, tag + ": the top bar runs off")
	if not tag.begins_with("tale-") or tag in ["tale-raid", "tale-tench", "tale-press", "tale-curse"]: await shot("S-" + tag)

func pick(ids: Array) -> void: three(ids); g.open("orders"); await frames(2)
func press(t: String) -> bool:
	var b := find(g.front, t); if b == null: ok(false, "no button: " + t); return false
	await click(b.get_global_rect().get_center()); await frames(2); return true
func words_done() -> void: await until(func(): return g.ready_for == g.setting_out and g.setting_out > 0 and g.stage == "compose"); await frames(3)

## The shop itself, with a real mouse: every tab, promises, hands, books, stories, Saturday, the law, all the ends, and keeping your place.
func trade(law: bool) -> void:
	await until(func(): return not g.moving()); Engine.time_scale = 4.0
	if law: await the_law(); return
	await pick(["n-goodfellow", "comet", "wf-fire"]); await tidy("orders")
	for q in [["book", "by_book"], ["box", "by_blocks"], ["shop", "by_press"], ["pell", "by_ink"], ["books", "by_books"], ["orders", "order"]]:   # each page has its place in the shop, and the eye goes there
		await press(g.TABS.filter(func(x): return x[0] == q[0])[0][1]); ok(g.view == q[1], "%s: the eye goes to its place" % q[0])
	await until(func(): return not g.moving(), 20.0); await frames(2)
	for q in ["order", "by_stone", "by_press", "by_ink"]:   # into the hearth room and out again by the door, never through the wall
		for way in [[q, "by_blocks"], ["by_blocks", q], [q, "by_books"], ["by_books", q], [q, "by_book"], ["by_book", q]]:
			g.eye = g.VIEWS[way[0]][0]; g.set_view(way[1]); var last: Vector3 = g.eye; var at_wall := Vector3.ZERO
			for i in 101:
				var u := i / 100.0; var e: Vector3 = g.from_eye.lerp(g.by_way, u).lerp(g.by_way.lerp(g.VIEWS[way[1]][0], u), u)
				if (last.x < -234.0) != (e.x < -234.0): at_wall = e
				last = e
			ok(at_wall.z > 68 and at_wall.z < 132 and at_wall.y < 188, "%s to %s goes through the doorway: %s" % [way[0], way[1], at_wall])
	g.set_view("order"); g.trip = 1.0; g.place_camera(0.0, true)
	var st: Stock = g.shop.stock; var many := func(a: Array) -> int: return a.filter(func(n): return n.visible).size()   # the shop shows what the books say
	var lie := func() -> int: return st.seen.reams * 2 + many.call(g.shop.white.get_children().filter(func(n): return not n is MeshInstance3D))
	var had := [g.led.paper, g.led.ink, g.led.gear, g.led.promised, g.led.shelf]
	g.led.paper = 9; g.led.ink = 5; g.led.gear = ["loft"]; g.led.promised = [{id = "comet", due = 30}, {id = "n-hunt", due = 30}]; g.led.shelf = {comet = true, arms = true, alcdee = true, stocksblock = true, lovers = true, bkdoor = true, popbargain = true, goatride = true, dogfight = true}; await frames(3)
	ok(lie.call() == 18 and st.seen.pots == 5 and st.pots.size() in [1, 2], "nine reams and five pots stand in the shop: %d half-reams, %d pots" % [lie.call(), st.seen.pots])
	ok(st.slips.size() == 2 and st.faces.size() == 7 and st.pile != null, "a slip for each promise, and the blocks in their rack")
	ok(st.gear.has("loft") and not st.gear.has("bookpress") and g.shop.screws[0].visible and not g.shop.screws[1].visible, "the ladder is there once it is bought, and the screw is still of wood")
	g.led.gear = ["loft", "screw"]; g.led.paper = 7; await until(func(): return lie.call() == 14, 20.0); ok(lie.call() == 14 and st.seen.reams == 4 and g.shop.screws[1].visible, "two reams are used up, and the smith's screw is in")
	g.led.paper = had[0]; g.led.ink = had[1]; g.led.gear = had[2]; g.led.promised = had[3]; g.led.shelf = had[4]; await until(func(): return lie.call() == had[0] * 2, 20.0); ok(st.slips.is_empty() and st.faces.is_empty() and st.gear.is_empty() and st.pile == null, "and none of it stays when it is gone")
	var mix := {block = 0, figure = 0}   # two offers in three want a whole block
	for i in 300:
		var l_ := Ledger.new(g.book, g.tales); l_.rng.seed = i * 7 + 1; l_.day = 12; l_.log = [{id = "comet", day = 1, block = "comet", tier = "plain", again = -1, book = false}]; l_.fill()
		for o_ in l_.offers: var w_: Dictionary = l_.order(o_.id); mix["figure" if w_.ask.size() else "block"] += 1
	var part_: float = float(mix.block) / (mix.block + mix.figure); ok(absf(part_ - 0.667) < 0.05, "of the offers %.0f in the hundred want a whole block: %s" % [part_ * 100.0, mix])
	var on_: Array = g.book.orders.filter(func(x): return x.weight > 0 and not g.book.people[x.from].story); ok(on_.filter(func(x): return x.block != "").size() == 2 * on_.filter(func(x): return x.ask.size()).size() + 1, "and so it is in the book of jobs: %d" % on_.size())
	# the blocks of the trade are of the 1640s and before, and a shop kept from before they were changed goes on with the new ones
	for k in Ledger.PERIOD: ok(g.book.orders.all(func(x): return x.block != k and not k in x.accepts) and g.book.blocks.has(Ledger.PERIOD[k]), "%s is too late a cut for 1647, and no order wants it" % k)
	# the witch-finder's own jobs: other pictures, the same words
	for w in [["wf-sabbath", "bksabbath", "The whole sabbath, as the Suffolk women confessed it"], ["wf-imps", "bkgifts", "The Devil giving out the imps to his new-made witches"], ["wf-feast", "bkfeast", "The feast after the dance"], ["wf-broom", "bkgoatflight", "Witches riding to their meeting"], ["wf-serpent", "bkserpent", "A witch at her conjuring in the serpent's ring"]]:
		var q_: Dictionary = g.led.order(w[0]); ok(q_.block == w[1] and q_.line.begins_with(w[2]) and q_.texts.size() == 3, "%s keeps its words and has a cut of the period" % w[0])
	for k in Ledger.PERIOD_JOB: ok(g.led.order(k).is_empty() and not g.led.order(Ledger.PERIOD_JOB[k]).is_empty(), "%s is the job now" % Ledger.PERIOD_JOB[k])
	var old_ := Ledger.new(g.book, g.tales); old_.shelf = {bkhorns = true, whale = true}; old_.promised = [{id = "b-door", due = 9}]; var s_ := old_.pack()
	for m in [Ledger.PERIOD, Ledger.PERIOD_JOB]: for k in m: s_ = s_.replace("\"%s\"" % m[k], "\"%s\"" % k)
	var new_ := Ledger.new(g.book, g.tales); ok("popconjurer" in s_ and new_.unpack(s_) and new_.shelf.has("bkhorns") and new_.shelf.has("whale") and new_.promised[0].id == "b-door", "a kept shop has the new blocks for the old")
	await blocks_page(); await from_the_bench()
	var body_: Image = Box.image("man"); var whole_: Image = Box.figure("man"); ok(whole_.get_height() > body_.get_height() * 1.1 and Box.figure("milkmaid").get_size() == Box.image("milkmaid").get_size(), "the figures wear their heads in the box")
	await press("Promise for"); ok(g.led.promised.size() == 1 and g.led.offers.size() == 2, "one is promised"); await press("Refuse"); ok(g.led.offers.size() == 1, "one is refused")
	await press("Order book"); await tidy("book"); await press("Paper and ink"); await tidy("pell")
	var was: int = g.led.purse; await press("Six reams"); ok(g.led.paper == 10 and g.led.purse == was - 60, "six reams bought"); ok(g.hud.stock_l.text == "Paper 10  Ink 3", "and shown")
	await press("One more"); ok(g.led.standing.paper == 5, "the standing order can be changed"); await press("Stop the standing order"); ok(not g.led.standing.on, "and stopped"); await tidy("pell-off"); await press("Start a standing order")
	g.led.purse = -230; g.open("pell"); await frames(2); ok(find(g.front, "A ream").disabled and not find(g.front, "A pot").disabled, "credit goes so far and no further"); await tidy("pell-poor")
	g.led.purse = 2000; await press("The shop"); await tidy("shop"); for k in ["the smith", "the typefounder"]: await press("Buy it from " + k)
	await press("Buy it from the joiner"); await press("Buy it from the joiner"); ok(g.led.gear.size() == 4, "every improvement bought"); await press("Hire a journeyman"); ok(g.led.jm, "and a journeyman"); await tidy("shop-full")
	for b in ["whale", "comet", "nonsuch"]: g.led.shelf[b] = true
	g.led.talk = 65; await press("The books"); await tidy("books"); was = g.led.purse; await press("Burn"); ok(g.led.talk == 50 and g.led.purse == was - 48 and find(g.front, "Burn").disabled, "burned once, and only once a day")
	await pick(["nonsuch", "alc-dee", "weymouth-whale", "wf-devils", "ages-of-man"]); g.led.offers[4].id = "herbal"; g.open("orders"); await tidy("orders-five")
	g.take(g.led.order("herbal")); await tidy("a-book"); ok(find(g.hud, "Send for") == null or await act("Send for"), "stock for the book"); await act("Give it to the journeyman"); await frames(3); ok(not g.led.on_book.is_empty() and g.led.busy("jm") != "", "the journeyman has the book"); await tidy("book-full")
	# a day's work for the apprentice, with a block still to cut
	g.led.paper = 0; await pick(["dog-fight", "comet", "goat-ride"]); await click(card(0).get_global_rect().position + Vector2(60, 40)); await words_done()
	await press("The apprentice"); ok(g.by == "boy", "the apprentice shall print it"); await tidy("weigh"); ok(find(g.hud, "Send for paper") != null and find(g.hud, "Cut") == null, "no paper, no printing"); await act("Send for paper"); await frames(2); ok(find(g.hud, "Cut the block") != null, "and then it can")
	await act("Cut the block"); await until(func(): return g.stage == "cut")
	while g.stage == "cut":
		if not g.busy and g.cuts < 5: g.carve()
		await frames(1)
	ok(g.stage == "reading" and g.hud.sheet_rect.visible and g.led.log.is_empty(), "he shows you his sheet before it is hung"); await frames(4); await act("Hang it up"); await until(func(): return g.stage == "hanging")
	ok(g.stage == "hanging" and g.led.log.size() == 1 and g.led.log[0].hand == "boy" and g.led.busy("boy") != "" and g.led.busy("you") == "", "you cut, he prints, you are still free"); await tidy("tally")
	await act("The counter"); await until(func(): return g.stage == "order"); await pick(["toad-rain", "comet"]); await click(card(0).get_global_rect().position + Vector2(60, 40)); await words_done()
	ok(g.by == "you" and find(g.front, "Order it from Hans Brandt") != null and find(g.hud, "Cut") == null, "one block a day at the bench, so Hans Brandt"); await tidy("brandt"); await press("Order it"); await frames(2); await act("Send for"); await frames(2); ok(find(g.hud, "Print it") != null, "and his block prints at once")
	# a big picture stays on the press
	await act("The counter"); await until(func(): return g.stage == "order"); g.led.used = {}; await pick(["nonsuch"]); await click(card(0).get_global_rect().position + Vector2(60, 40)); await words_done(); await press("The apprentice"); if find(g.hud, "Send for"): await act("Send for"); await frames(2)
	await act("Hand it over"); await until(func(): return g.stage == "reading"); ok("apprentice brings" in g.hud.say.text and g.hud.sheet_rect.visible, "the apprentice shows you the sheet"); await frames(4); await act("Hang it up"); await until(func(): return g.stage == "hanging"); ok(g.led.running.size() == 1 and g.led.log.size() == 1, "two days on the press, not paid yet"); await tidy("on-the-press")
	await act("The counter"); await until(func(): return g.stage == "order"); g.led.promised = []; await act("Shut the shop"); await tidy("shut"); await act("Shut the shop"); await tidy("day-done"); await act("Go to bed"); await until(func(): return g.led.day == 1 and g.stage in ["news", "order"])
	# a mishap in the night can rightly hold the press a day longer: not in this test
	ok(g.led.day == 1, "Tuesday"); await to_counter("tuesday"); g.led.running[0].done = 1; g.led.tied.boy[0] = 1; g.led.log[0].tier = "plain"; g.led.wanted["pious"] = 9
	var kept: String = Shelf.take(); ok(kept.length() > 100, "the shop is kept"); g.go("start"); await frames(3); await tidy("start"); await act("Carry on"); await frames(2); ok(g.stage == "order" and g.led.day == 1 and g.led.running.size() == 1 and g.led.gear.size() == 4, "just as it was")
	await act("Shut the shop"); await act("Shut the shop"); await until(func(): return g.led.log.size() == 2); await tidy("dry"); ok(g.led.running.is_empty(), "dry on the second night, and paid")

## The blocks you have, in the Box: laid out in squares, and the one you click drawn large beside them, like the figures.
func blocks_page() -> void:
	var shelf_: Dictionary = g.led.shelf; g.led.shelf = {whale = true, comet = true, bkdoor = true, bkmaypole = true}; await press("The box"); await until(func(): return not g.moving(), 20.0); await press("Blocks, 4")
	var pics := func() -> Array: return g.front.find_children("*", "TextureRect", true, false).filter(func(n): return not n.is_queued_for_deletion() and n.is_visible_in_tree() and n.size.x > 40.0)
	var big_ := func() -> Control: var a: Array = pics.call(); a.sort_custom(func(x, y): return x.size.x * x.size.y > y.size.x * y.size.y); return a[0]
	ok(g.piece == "bkmaypole" and pics.call().size() >= 5, "the four blocks are laid out and the newest is looked at: %s, %d pictures" % [g.piece, pics.call().size()]); await tidy("box-blocks")
	var small: Array = pics.call().filter(func(n): return n != big_.call()); var one: Control = small[0]; await click(one.get_global_rect().get_center()); await frames(3)
	ok(g.piece == "whale" and big_.call().size.x > 1.8 * small.reduce(func(a, n): return maxf(a, n.size.x) if is_instance_valid(n) else a, 100.0), "a click, and that one is seen large: %s, %s" % [g.piece, big_.call().size])
	g.led.shelf = {}; g.open("box"); await frames(2); ok(find(g.front, "Blocks, 0") != null, "and with none it says so"); await tidy("box-no-blocks"); g.led.shelf = shelf_; g.kind = "base"; g.piece = ""; await press("New orders"); await until(func(): return not g.moving(), 20.0)

## What was changed at the block-cutter's bench takes the place of the game's own picture, and nothing else does.
func from_the_bench() -> void:
	var was := Bench.tex("res://art/blocks/whale.png"); var i := Image.create(300, 200, false, Image.FORMAT_RGBA8); i.fill(Color.BLACK); var story: Dictionary = g.tales.stories[0]; var art: String = story.art
	Bench.read(JSON.stringify({cuts = {whale = "data:image/png;base64," + Marshalls.raw_to_base64(i.save_png_to_buffer())}, heads = {"story:" + story.id: "popduel"}, at = {}})); Bench.head(g.tales)
	var t := Bench.tex("res://art/blocks/whale.png"); var r := Bench.tex("res://art/relief/whale.png")
	ok(t != was and t.get_size() == Vector2(300, 200) and t.get_image().get_pixel(5, 5).r < 0.1 and r.get_width() == 480, "a changed cut is printed, and its block stands up with it"); ok(Bench.tex("res://art/blocks/comet.png") == load("res://art/blocks/comet.png"), "the others are as they were")
	ok(story.art == "popduel", "and a story has the picture chosen for it"); story.art = art; Bench.read(""); ok(Bench.tex("res://art/blocks/whale.png") == was, "with nothing changed, all is the game's own")

func to_counter(tag := "") -> void:
	var k := 0
	while g.stage != "order" and g.led.over == "":
		if g.stage == "news" or g.stage == "closing":
			if tag != "" and k < 6: await tidy("%s-%d" % [tag, k])
			k += 1
			if find(g.hud, "Go on"): await act("Go on")
			elif find(g.hud, "Go to bed"): await act("Go to bed")
			else:
				for b in g.front.find_children("*", "Button", true, false): if not b.is_queued_for_deletion() and not b.disabled: await click(b.get_global_rect().get_center()); break
		await frames(2)

func the_law() -> void:
	g.led.day = 1; g.led.talk = 95; g.led.hot = [{day = 1, title = "The Divell Let Loose", fined = false}]; g.led.purse = 400; g.led.standing.on = false; g.to_bed(); await until(func(): return g.stage == "news"); await frames(2)
	ok(g.led.warrant == 5 and g.led.purse <= 364, "a warrant is signed and a sheet traced"); await to_counter("law"); ok("Warrant" in g.hud.talk_l.text, "and stands at the top"); await tidy("law-orders")
	g.led.day = 32; g.led.purse = 2543; g.led.paper = 16; g.led.ink = 16; g.led.warrant = 34; g.hud.status(g.led); await tidy("fullest-top"); g.led.warrant = -1
	g.led.day = 5; g.led.talk = 0; g.led.purse = 100; g.led.offers = []; g.close_up(); await frames(3); ok(g.led.purse < -188, "short of the rent, and Mother Gilby lends: %d" % g.led.purse); await tidy("saturday-bag"); await act("Good night, Hans"); await frames(2); await tidy("saturday"); await act("Go to bed"); await until(func(): return g.stage in ["news", "order"])
	ok(g.led.day == 6 and g.hud.of_week == 1, "Monday comes in new colours"); await to_counter("monday")
	g.led.day = 11; g.led.purse = 10; g.close_up(); await frames(3); await act("Go on"); await frames(3); ok(g.stage == "over" and g.led.over == "bailiffs", "past the limit, and the bailiffs"); await tidy("bailiffs")
	ok(Shelf.take() == "", "a finished game is not kept"); await act("Begin again"); await frames(2); await act("I know the work"); await frames(2); await tidy("intro"); await act("Go on"); await tidy("intro-2"); await act("Go on"); await frames(2); ok(g.stage == "order" and g.led.day == 0 and g.led.purse == 120, "a new shop")
	for w in Talk.TAKEN: g.led.over = "arrested"; g.led.why = w; g.go("over"); await tidy("taken-" + w)
	g.begin(false); g.news = []; g.led.day = 35; g.led.purse = 900; g.close_up(); await frames(2); await act("Go on"); await frames(3); ok(g.led.over == "season", "six weeks out"); await tidy("season")

## Both drying lines, seen from the press and from the room.
func lines() -> void:
	g.order = g.led.order("weymouth-whale"); g.text = g.order.texts[0]; g.set_quality("clean", 5); g.ink = g.want_ink.duplicate(); g.pressure = g.want_press.duplicate()
	g.art_tex = await g.page.set_out(g.order, g.text, "top", "scrolls"); g.clear_front(); g.hud.sheet_rect.visible = false
	for i in 3: g.hung += 1; g.hang_up()
	await get_tree().create_timer(3.5).timeout; var run := 0; var kept := 0
	for p in g.shop.line_g.get_children(): run += int(p.has_meta("run") and not p.is_queued_for_deletion()); kept += int(p.has_meta("week"))
	ok(run == 6 and kept == 3, "six of today’s sheet, and one of each kept"); g.clear_front()
	for v in ["hanging", "order"]:
		if v == "order":
			g.take_down(); g.take_down(); await get_tree().create_timer(0.1).timeout; var on: Array = g.shop.line_g.get_children().filter(func(q): return q.has_meta("run") and not q.is_queued_for_deletion()); ok(on.size() == 6, "nothing vanishes at a stroke")
			var first_: MeshInstance3D = on[0]; for q in on: if q.position.x > first_.position.x: first_ = q
			var from_: float = first_.global_position.y; await get_tree().create_timer(0.6).timeout; ok(is_instance_valid(first_) and first_.global_position.y < from_ - 0.1, "the first is on its way down")
			await get_tree().create_timer(3.2).timeout; ok(g.shop.line_g.get_children().filter(func(q): return q.has_meta("run")).is_empty(), "and all are gone to the heap")
		g.view = v; g.trip = 1.0; g.eye = g.VIEWS[v][0]; g.from_eye = g.eye; g.facing = g.aim(g.VIEWS[v]); g.from_facing = g.facing; g.place_camera(0.0, true); await frames(3); await shot("lines-" + v)

## Every story and every fortune, shown and answered in every way.
func stories() -> void:
	var all: Array = g.tales.stories + g.tales.fortunes; var part := int(OS.get_cmdline_user_args()[2])   # 0 or 1
	for i in all.size():
		if i % 2 != part: continue
		var s: Dictionary = all[i]
		g.led.purse = 0; g.led.over = ""; g.led.jm = true; g.news = [{who = s.get("who", ""), title = s.title, text = s.text, art = s.art, tally = ["It costs you 5s."] if s.choices.is_empty() else [], tale = {} if s.choices.is_empty() else s}]
		g.go("news"); await tidy("tale-" + s.id)
		for c in s.choices: g.led.over = ""; g.led.purse = 500; g.choose(s, c); await tidy("tale-%s-%s" % [s.id, c.label.left(12)])
	ok(true, "half of %d told" % all.size())

func one_day() -> void:
	ok(g.led.offers.size() == 3, "three orders wait"); await frames(2)
	three(["nonsuch", "alc-dee", "weymouth-whale"])
	g.open("orders"); await frames(4)
	for i in 3: ok(inside(card(i)), "an order card is on the screen: %s" % card(i).get_global_rect())
	await shot("1-orders")
	await click(card(0).get_global_rect().position + Vector2(60, 40)); ok(g.stage == "compose" and g.order.id == "nonsuch", "one is taken")
	await act("The counter"); await frames(3); ok(g.stage == "order" and g.front.get_child(1).get_child_count() == 3, "and can be put back")
	await click(card(2).get_global_rect().position + Vector2(60, 40))
	ok(g.stage == "compose" and g.order.id == "weymouth-whale", "one is taken"); await until(func(): return g.hud.sheet_rect.visible)
	await frames(6)
	ok(inside(g.front.get_children()[-1]), "the choices are on the screen: %s" % g.front.get_children()[-1].get_global_rect())
	await shot("2-compose")
	await click(g.front.get_children()[-1].find_children("*", "Button", true, false)[1].get_global_rect().get_center()); ok(g.text.tier == "sensational", "the text can be changed")
	await act("At the top"); ok(g.way == "top", "the page can be changed")
	await act("Scrolls"); ok(g.border == "scrolls", "the border can be changed"); ok(find(g.hud, "Cut") == null, "but the scrolls are not ours yet"); await act("Order it from Hans Brandt"); ok(g.box.owns("scrolls"), "and now they are"); await frames(8)
	await shot("2-compose-b")
	await act("Cut the block"); ok(await until(func(): return g.stage == "cut" and not g.moving()), "to the bench"); await frames(2)
	await shot("3-cut-a")
	for i in 5:
		ok(await until(func(): return not g.busy), "the knife is free")
		await click(g.cam.unproject_position(g.spot_at(i) * 0.01))
		if i == 2: await until(func(): return g.cuts == 3); await frames(1); await shot("3-cut-b")
	ok(await until(func(): return g.cuts == 5), "five cuts"); ok(g.shelf.has("whale"), "the block is yours")
	await shot("3-cut-c")
	await until(func(): return g.shop.forme.visible and (g.sorts.rows / float(Pieces.ROWS)) > 0.4); await shot("3-type")
	if g.shop.forme.visible: await until(func(): return g.shop.mallet.position.z < 1.35 and g.shop.forme.visible); await shot("3-hammer")
	await act("Skip"); ok(await until(func(): return g.stage == "inking" and not g.busy), "at the press"); ok(Engine.time_scale == 1.0, "and at a natural pace again"); await frames(3)
	await shot("4-ink")
	g.set_quality("clean", 5)
	await act("Ink it"); await act("Skip"); ok(await until(func(): return g.stage == "pulling" and not g.busy), "inked, and the paper laid on"); await until(func(): return not g.moving())
	await shot("5-pull")
	await act("Pull"); await act("Skip"); ok(await until(func(): return g.stage == "reading"), "pulled and lifted"); await frames(3)
	await shot("6-read")
	await act("Hang it up"); ok(g.hung == 1 and g.good == 1, "it hangs"); await get_tree().create_timer(3.4).timeout; await frames(4)
	await shot("7-hung")
	await act("The counter"); await until(func(): return g.stage == "order"); await act("Shut the shop"); await act("Shut the shop"); await frames(2); await act("Go to bed"); ok(await until(func(): return g.night_ != null and g.night_.color.a > 0.99), "it grows wholly dark when the last candle is out"); await until(func(): return g.candle < 0.35); await shot("8-night"); await until(func(): return g.day == 1); await to_counter(); ok(g.day == 1 and g.led.offers.size() == 3, "Tuesday brings more")
	g.led.paper = 4; g.led.ink = 4
	# the same block again is not cut twice
	g.take(g.book.orders.filter(func(o): return o.id == "weymouth-whale")[0]); ok(await until(func(): return g.hud.sheet_rect.visible), "on to the page"); await frames(3)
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
		for c in g.hud.root.find_children("*", "Control", true, false):
			if not c.is_visible_in_tree() or c.is_queued_for_deletion() or bar.is_ancestor_of(c) or c == bar or c.size.x > 1200 or c.size.y < 1 or (c == g.hud.sheet_rect and g.stage == "reading"): continue   # the finished sheet is held up over everything
			var r: Rect2 = c.get_global_rect()
			if r.end.y > top + 1 or r.end.x > 1281: bad["%s: %s %s" % [tag, c.get_class(), c.text.left(30) if c is Label else ""]] = r
	var part := int(OS.get_cmdline_user_args()[2])   # 0 to 3: eight orders each, so that the parts can run side by side
	var some: Array = g.book.orders.filter(func(x): return x.block != ""); var asks: Array = g.book.orders.filter(func(x): return x.ask.size()); for i in range(0, 8, 2): some.insert(i * 4, asks[i * 16])   # the blocks, and four put together
	g.led.parts = g.box.P.keys()
	for d in range(part * 9, mini(part * 9 + 9, some.size())):
		Engine.time_scale = 12.0
		var o: Dictionary = some[d]; g.led.paper = 5; g.led.ink = 5; g.led.cut_day = -1; g.led.log = []; g.led.talk = d * 3; g.led.over = ""
		three([o.id, some[(d + 11) % 34].id, some[(d + 19) % 34].id]); g.led.used = {}; g.led.running = []; g.led.tied = {}; g.stage = "order"; g.open("orders"); await frames(3); look.call("orders " + o.id)
		g.take(o)
		await words_done()
		for t in o.texts: g.text = t; g.choices(); await frames(11 if o.ask.size() else 2); look.call("set out %s %s" % [o.id, t.tier])
		g.begin_cut(); await until(func(): return g.stage != "compose")
		while g.stage == "cut":
			Engine.time_scale = 12.0
			if not g.busy: g.carve()
			await frames(1)
		await until(func(): return g.stage == "inking"); g.set_quality(["clean", "pale", "spoiled"][(d + d / 3) % 3], d)
		g.ink_up(); Engine.time_scale = 12.0; await until(func(): return g.stage == "pulling" and not g.busy)
		g.do_pull(); Engine.time_scale = 12.0; await until(func(): return g.stage == "reading"); await frames(1); look.call("read " + g.quality + g.fault); await frames(3); look.call("read " + g.quality + g.fault)
		g.go("hanging"); await frames(2); look.call("hung " + o.from + " " + g.quality); g.go("order")
	for b in bad: ok(false, "%s %s" % [b, bad[b]])
	ok(g.hung >= 7, "orders %d on played" % (part * 9))

## The first job, with a real mouse, doing only what the apprentice says.
func a_lesson() -> void:
	var says := func(k: String) -> bool: return g.hud.title.text == "The apprentice" and g.hud.say.text == "“%s”" % Talk.LESSON[k]
	var fits := func() -> bool: return g.hud.buttons.get_parent().get_parent().size.y < 125
	await shot("L0-start")
	ok(find(g.hud, "I know the work") != null, "it can be passed over")
	await act("Show me the work"); await until(func(): return not g.moving()); await frames(2)
	ok(g.lesson and says.call("order") and fits.call(), "the lesson begins"); ok(g.led.offers.size() == 1, "only one order today"); await shot("L1-order")
	await click(card(0).get_global_rect().get_center()); ok(await until(func(): return g.stage == "compose" and g.hud.sheet_rect.visible), "to the page"); await frames(2)
	ok(says.call("words") and fits.call() and find(g.hud, "Cut the block") == null and find(g.front, "Knots") == null, "first only the words"); await shot("L2-words")
	await click(g.front.find_children("*", "Button", true, false)[1].get_global_rect().get_center()); await frames(2)
	ok(says.call("page") and find(g.front, "Knots") == null and find(g.front, "At the") != null, "then the page"); await shot("L3-page")
	await click(g.front.find_children("*", "Button", true, false)[0].get_global_rect().get_center()); await frames(1); ok(g.learnt == 1 and g.text.tier == "plain", "going back changes nothing he has shown")
	await act("At the top"); ok(says.call("round") and find(g.hud, "Cut the block") == null, "then the border")
	await act("Fleurons"); await frames(3); ok(says.call("set") and fits.call() and find(g.hud, "Cut the block") != null, "then the button"); await shot("L4-set")
	await act("Cut the block"); ok(await until(func(): return g.stage == "cut" and g.trip >= 1.0 and not g.busy), "to the bench"); await frames(2); ok(says.call("cut") and fits.call(), "how to cut")
	for i in 5:
		await until(func(): return not g.busy); if i == 1: ok(says.call("cut1"), "what the cut did"); await shot("L5-cut")
		await click(g.cam.unproject_position(g.spot_at(i) * 0.01))
	await until(func(): return g.cuts == 5); ok(says.call("kept") and fits.call(), "the block is ours")
	await act("Skip"); ok(await until(func(): return g.stage == "inking" and not g.busy), "at the press"); await frames(2); ok(says.call("ink"), "three words to give")
	await act("Ink it"); await act("Skip"); ok(await until(func(): return g.stage == "pulling" and not g.busy), "inked"); ok(says.call("pull") and fits.call(), "the pull")
	await act("Pull"); await act("Skip"); ok(await until(func(): return g.stage == "reading"), "pulled"); await frames(2)
	ok(says.call("read") and fits.call() and g.quality == "clean", "a clean first sheet, and the luck told truly"); await shot("L6-read")
	await act("Hang it up"); await frames(2); ok(says.call("hung") and fits.call(), "what comes next"); await until(func(): return not g.moving()); await shot("L7-hung")
	await act("Shut the shop"); await until(func(): return g.day == 1); await to_counter(); ok(not g.lesson and g.led.offers.size() == 3 and not g.led.offers.any(func(o): return o.id == "love-ballad"), "Tuesday is a real day with three new orders"); await frames(2); ok(not g.hand.visible, "and the hand is gone")

## Straight to bed with the Devil sheet.
func devil_night(tier: String) -> void:
	g.order = g.book.orders.filter(func(o): return o.id == "wf-devils")[0]
	g.text = g.order.texts.filter(func(x): return x.tier == tier)[0]
	g.set_quality("clean", 5); g.ink = g.want_ink.duplicate(); g.pressure = g.want_press.duplicate()
	g.art_tex = await g.page.set_out(g.order, g.text, "under", ""); g.clear_front(); g.fall_asleep(); g.dream.open()

## The card that stops the work: as a program it can fill the screen, name the graphics card and be left.
func a_pause() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; await frames(3); g.hud.pause(g); await frames(3)
	for t in ["Sound:", "The whole screen:", "Leave the game", "Back to work"]: ok(find(g.hud, t) != null, "the pause card has: " + t)
	var p: Control = g.hud.stop.get_child(0).get_child(0); ok(p.size.y < 700 and p.size.x < 1200, "it fits the screen: %s" % p.size); g.hud.resume(g); ok(g.hud.stop == null, "and it goes away")

## The dream played through without its way in: the film, the run, the door or the claws, and awake again.
func a_dream(tier: String) -> void:
	await devil_night(tier); var d: Dream = g.dream
	ok(g.stage == "dream" and not g.shop.visible, "asleep"); g.set_process(false); var s_ := d.s; var nigh := 99.0; var lurch := 0.0; var eye0 := Vector3.ZERO; var most := 0.0; var yaw_ := 0.0
	for i in 400:
		if d.state != "film": break
		d.tick(0.05, Vector2(640, 360), Vector2(1280, 720), false, 0.0)
		if d.film > Dream.TIP and d.film < Dream.BACK_: yaw_ = absf(angle_difference(d.yaw, d.onward(d.s))); most = maxf(most, d.eye_in); nigh = minf(nigh, d.face().distance_to(d.plate.cam.position)); lurch = maxf(lurch, d.plate.cam.position.distance_to(eye0)) if eye0 != Vector3.ZERO else 0.0
		eye0 = d.plate.cam.position
	ok(d.state == "run" and d.s == s_, "the film ends by itself, and you have not moved"); ok(yaw_ > 3.1 and most > 0.99, "it turned you round and drew nearer to him"); ok(absf(angle_difference(d.yaw, d.onward(d.s))) < 0.01 and d.eye_in == 0.0 and d.plate.cam.fov == Dream.EYE, "and gave you your eyes back")
	ok(nigh > 7.5, "but he is never seen close: %.1f m" % nigh); ok(lurch < 0.15, "and it goes slowly: %.2f m in a picture" % lurch)
	for q in [["the cry", d.cry.stream, 3000], ["your breath", d.breath.stream, 600]]:   # loud enough to be heard, and not cut off at the top
		var b_: PackedByteArray = q[1].data; var sum := 0.0; var top_ := 0; var flat := 0
		for i in range(0, b_.size(), 2): var v := absi(b_.decode_s16(i)); sum += float(v) * v; top_ = maxi(top_, v); flat += int(v > 29500)
		var rms := sqrt(sum / (b_.size() / 2.0)); print("  %s: %.0f, highest %d, at the top %d of %d" % [q[0], rms, top_, flat, b_.size() / 2]); ok(rms > q[2] and flat < b_.size() / 40, q[0] + " can be heard")
	var half_ := Devil.between(Devil.POSES.cut, Devil.step(0.3, 1.0), 0.5); ok(half_.jaw is Vector3 and half_.hips is Vector3 and half_.has("hang_l"), "he goes from the pose of the print into the run")
	var tri_ := 0
	for h in d.houses: for z_ in [h[0], h[2]]: if z_.visible: for q in z_.get_children(): if q.layers == 2: tri_ += q.mesh.get_faces().size() / 3
	print("  houses in sight %d, triangles %d" % [d.houses.filter(func(h): return h[0].visible or h[2].visible).size(), tri_]); ok(tri_ < 400000, "a street a browser can draw")
	var beside := d.house(3); var kept_: Array = Dream.Pile.dressed(Dream.ready_houses[6], d.mats); ok(beside.size() == kept_.size() and range(beside.size()).all(func(i): return beside[i][1] == kept_[i][1] and beside[i][0].surface_get_array_len(0) == kept_[i][0].surface_get_array_len(0) and beside[i][0].get_aabb().is_equal_approx(kept_[i][0].get_aabb())), "a house built little by little is the same house")
	ok(Dream.HOUSES.any(func(h): return h.f == 5) and d.houses.size() > 120 and Dream.HOUSES.all(func(h): return h.w < 3.2), "narrow houses, tall among low: %d" % d.houses.size()); var stuffs := d.house(3).map(func(q): return q[1]); ok(stuffs.has(d.mats.glass) and stuffs.has(d.mats.tile) and stuffs.has(d.mats.iron) and d.house(8).any(func(q): return q[1] == d.mats.moulded) and d.house(6).any(func(q): return q[1] == d.mats.brick), "leaded glass, tiles, ironwork, brick and worked plaster on the fronts"); var ways_ := {}; for h in Dream.HOUSES: ways_[h.up] = true
	ok(ways_.size() >= 9, "%d ways of facing a house" % ways_.size()); ok(d.him.tall < 2.2, "he is a man's size"); ok(d.plate.veil.visible and d.soft > 0.1, "what is not looked at is out of focus"); ok(is_equal_approx(d.him.shape.eyes_lit, 0.975) and is_equal_approx(d.him.shape.stoop, -17.4), "he is shaped as the designer set him"); ok(absf(d.onward(-60.0) - d.onward(2.0)) > 0.9, "the street turns away behind him"); ok(d.own_light.position.distance_to(d.plate.cam.position) < 1.0, "a little light goes with you")
	ok(d.lanterns.is_empty(), "no lanterns on the houses"); var g_: Dictionary = Devil.step(0.3, 1.0, {swipe = 0.0}); ok(g_.hand_r.y > g_.hand_l.y + 8.0 and g_.hand_r.z > 60.0, "he runs with his arms held as in the print")
	var y_ := d.yaw; d.moved_mouse(Vector2(100, 0), Vector2.ZERO); ok(d.yaw < y_, "the mouse to the right looks right"); d.yaw = y_
	ok(d.him.smears.all(func(q): return q[0].visible), "running, he smears"); d.him.smear(0.1, 0.0); ok(not d.him.smears.any(func(q): return q[0].visible), "standing, he is clean")
	ok(d.gap() > 8.0, "with a start of him: %.1f m" % d.gap())
	if tier == "plain":
		for i in 1200: if d.state == "run": bot(d); d.tick(0.0, Vector2(640, 360), Vector2(1280, 720), false, 0.0)
		ok(d.state == "home", "one who runs well gets home")
	else:
		for i in 300: if d.state == "run": d.go_on(0.05, Vector2.ZERO); d.tick(0.0, Vector2(640, 360), Vector2(1280, 720), false, 0.0)
		ok(d.state == "caught", "one who stands still is caught")
		var g0: float = d.gap(); var psy_ := 0.0; var inv_ := 0.0; var stood_ := 0; var c_ := 0
		while d.taken < Dream.taking() and c_ < 900: var gg: float = d.gap(); d.tick(0.02, Vector2(640, 360), Vector2(1280, 720), false, 0.0); c_ += 1; stood_ += int(d.gap() >= gg); psy_ = maxf(psy_, Looks.film.get_shader_parameter("e_psy")); inv_ = maxf(inv_, Looks.film.get_shader_parameter("e_inv"))
		ok(psy_ > 0.5 and inv_ > 0.5 and Looks.film.get_shader_parameter("e_black") > 0.99, "the colours, inside out, and the dark: %.2f, %.2f" % [psy_, inv_]); ok(stood_ < 3 and d.gap() < g0, "and he comes on all the while, %.2f m to %.2f" % [g0, d.gap()])
	g.set_process(true)
	ok(await until(func(): return g.stage in ["order", "news"], 90.0), "and awake again"); await to_counter(); await frames(3)
	ok(g.shop.visible and g.hud.top_bar.visible and g.plate.flame != null, "the shop is as it was")
	ok(["e_psy", "e_inv", "e_black"].all(func(n): return Looks.film.get_shader_parameter(n) == 0.0), "and nothing of the colours is left")

## The quiet, the alley, the sheets, the door of the shop and the bar; and who is within, and who is not.
func refuge(tier: String) -> void:
	await devil_night(tier); var d: Dream = g.dream; g.set_process(false); var go_ := func(dt_: float): d.tick(dt_, Vector2(640, 360), Vector2(1280, 720), false, 0.0)
	while d.state == "film": go_.call(0.05)
	ok(d.sheets.max() > 2.8 and d.sheets[0] < 1.0 and d.sheets.size() > 30, "the sheets grow along the way: %d of them" % d.sheets.size())
	var wide_ := 0.0
	var lie: Array = d.things.map(func(q): return q.node.transform); var apart := 9.0; var jerk := 0.0; var xx: float = d.devil_x
	while d.state == "run":
		bot(d); go_.call(0.0); if d.state == "run": wide_ = maxf(wide_, d.plate.cam.fov)
		for q in d.things: if absf(d.devil_s - q.s) < 3.0: apart = minf(apart, Vector2(d.devil_x - q.x, d.devil_s - q.s).length() - q.half)
		jerk = maxf(jerk, absf(d.devil_x - xx)); xx = d.devil_x; ok(d.devil.visible, "he never leaves you") if not d.devil.visible else null
	ok(apart > 0.2 and jerk < 0.2, "he goes round what stands in the way, by %.2f m, and softly: %.2f" % [apart, jerk]); ok(d.things.map(func(q): return q.node.transform) == lie, "and nothing is knocked over")
	ok(d.state == "home" and wide_ > 105.0, "the street draws out: %.0f degrees" % wide_)
	ok(await until(func(): return d.state == "shop", 10.0), "into the shop"); var r := d.refuge; var shop: Shop = g.shop
	ok(shop.visible and not shop.outside.visible and d.own_light.visible == false and g.plate.flame != null and g.plate.flame.is_visible_in_tree(), "the real shop, lit by its last candle")
	if tier == "inflammatory": through_things(r)
	while r.t < 1.0: go_.call(0.05)
	ok(shop.leaf_out.rotation.y > 0.8 and not d.devil.visible, "the door stands open, and nobody is seen in it"); var told_ := []; d.over.connect(func(c): told_.append(c))
	var cam: Camera3D = g.plate.cam; var was := cam.global_transform; var fast := 0.0; var spin := 0.0; var was_v := 0.0; var was_a := 0.0; var sudden := 0.0; var high := 0.0; var saw := false; var heard := ""; var held_ := true; var fades := 0.0; var clear_ := 999.0
	while d.state == "shop":
		go_.call(1.0 / 60.0); if d.state != "shop": break
		var v := cam.position.distance_to(was.origin) * 60.0; var a := rad_to_deg(cam.basis.get_rotation_quaternion().angle_to(was.basis.get_rotation_quaternion())) * 60.0; was = cam.global_transform
		if r.t > 1.1: fast = maxf(fast, v); spin = maxf(spin, a); sudden = maxf(sudden, maxf(absf(v - was_v) * 20.0, absf(a - was_a)))
		was_v = v; was_a = a; high = maxf(high, shop.bolt.position.y - Refuge.LIES.y * Wood.CM) if r.bar_ >= 1.0 else high
		if r.t < Refuge.STEP_OUT: held_ = held_ and not d.devil.visible
		if r.t < Refuge.QUIET: fades = maxf(fades, d.dark.modulate.a)
		if r.t > 2.0: var e := r.eye; clear_ = minf(clear_, maxf(maxf(28.0 - e.x, e.x - 188.0), maxf(191.0 - e.z, e.z - 267.0)))
		saw = saw or d.devil.visible and r.t > 5.0; d.moved_mouse(Vector2(300, 40), Vector2.ZERO)
	ok(r.turned == Vector2.ZERO, "the mouse no longer turns you"); ok(Refuge.DOWN - Refuge.BAR < 0.6, "it is barred in haste"); ok(high > 0.05, "the bar leaps %.0f cm" % (high * 100.0)); ok(held_ and fades == 0.0, "nobody is seen in between, and nothing fades"); ok(clear_ > 12.0, "you back past the trough, %.0f cm from it" % clear_)
	ok(fast < 2.5 and spin < 200.0 and sudden < 12.0, "the eye goes softly: %.2f m and %.0f degrees in a second, never changing by more than %.1f at once" % [fast, spin, sudden])
	ok(d.state == "woken" and saw == (tier == "inflammatory"), "he was within" if saw else "and nothing still")
	if saw: var horns: float = r.top; ok(horns < 2.1, "he can stand upright in the shop: %.2f m" % horns); ok(d.word.text == "", "and there it ends")
	g.set_process(true); ok(await until(func(): return g.stage in ["order", "news"] and g.dream == null, 60.0), "awake"); await frames(2)
	ok(shop.outside.visible and shop.leaf_out.rotation == Vector3.ZERO and shop.bolt.position.is_equal_approx(Refuge.LIES * Wood.CM) and not shop.shaken.visible and shop.white.is_visible_in_tree(), "and the door is as it was"); ok(told_ == [tier == "inflammatory"], "the morning knows of it")

## He must pass through nothing: the shop is cut into cubes of 3 cm, and no more of his skin than the tips of his hair may lie in one that is filled.
func through_things(r: Refuge) -> void:
	var heads := 0; for c: Color in Devil.skin_mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]: heads += 1 if c.a > 0.9 else 0
	ok(heads > 1000 and r.d.him.mat.get_shader_parameter("head_white_") == 0.0, "nothing on his head is white but his eyes: %d points of it" % heads)
	var full := {}; var cell := 0.03; var box := AABB(Vector3(-0.6, 0.05, -1.55), Vector3(2.4, 2.6, 2.6))
	for m: MeshInstance3D in g.shop.find_children("*", "MeshInstance3D", true, false):
		if m.layers & 1 == 0 or not m.is_visible_in_tree() or not (m.global_transform * m.get_aabb()).intersects(box): continue
		var f: PackedVector3Array = m.mesh.get_faces(); var x: Transform3D = m.global_transform
		for i in range(0, f.size(), 3):
			var a := x * f[i]; var b := x * f[i + 1]; var c := x * f[i + 2]
			if not AABB(a, Vector3.ZERO).expand(b).expand(c).grow(0.01).intersects(box): continue
			var n := clampi(ceili(maxf(a.distance_to(b), a.distance_to(c)) / 0.02), 1, 220); var k := clampi(ceili(b.distance_to(c) / 0.02), 1, 220)
			for u in n + 1: for v in (k * u / n) + 1: var p := a.lerp(b, float(u) / n).lerp(a.lerp(c, float(u) / n), float(v) / maxi(k * u / n, 1)); if box.has_point(p): full[Vector3i((p / cell).floor())] = m
	var sk: Skeleton3D = r.d.him.skel; var ar := Devil.skin_mesh.surface_get_arrays(0); var all: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var bi: PackedInt32Array = ar[Mesh.ARRAY_BONES]; var bw: PackedFloat32Array = ar[Mesh.ARRAY_WEIGHTS]; var hers := all.size() / 5000 + 1
	var binds := []; for i in sk.get_bone_count(): binds.append(sk.get_bone_rest(i).affine_inverse())
	var worst := 0; var said := ""; var near_ := 9.0; r.eye = Vector3(112, 157, 120); var t := Refuge.STEP_OUT
	var last_z := 0.0; var halts := 0; var claw := 9.0; var face_ := 9.0; var you_ := Vector3(1.12, 1.57, 1.20)
	if OS.get_environment("PUT"):   # to try something: "re=0.5,rx@22.62=36"
		Moves.start(); for q in OS.get_environment("PUT").split(","): for k in Moves.keys: if (absf(k[0] - float(q.get_slice("=", 0).get_slice("@", 1))) < 0.02 if q.contains("@") else k[0] > 20.0 and k[0] < 25.3): k[Refuge.HOW.find(q.get_slice("=", 0).get_slice("@", 0))] = float(q.get_slice("=", 1))
	while t < Refuge.ends():
		r.emerge(t); var bones_ := []; for i in binds.size(): bones_.append(sk.global_transform * sk.get_bone_pose(i) * binds[i])
		var hit := {}; var in_ := 0; var mid_ := Vector3.ZERO
		for i in range(0, all.size(), hers):
			var p := Vector3.ZERO
			for k in 4: if bw[i * 4 + k] > 0.0: p += bones_[bi[i * 4 + k]] * all[i] * bw[i * 4 + k]
			if t < 28.0: near_ = minf(near_, p.distance_to(you_))
			var q := Vector3i((p / cell).floor()); if full.has(q): in_ += 1; mid_ += p; hit[str(full[q].get_parent().name) + str(AABB((full[q].global_transform * full[q].get_aabb()).position * 100.0, (full[q].global_transform * full[q].get_aabb()).size * 100.0))] = 1
		if in_ > 0 and OS.get_environment("SAY") == "1": print("HIT %.1f %d of %d at %s %s" % [t, in_, all.size() / hers, (mid_ / in_ * 100.0).round(), hit.keys().slice(0, 3)])
		if in_ > worst and t > 25.6: worst = in_; said = "%.1f s, %s" % [t, (mid_ / in_ * 100.0).round()]
		if t > 26.6: halts += 1 if r.d.devil.position.z - last_z < 0.008 else 0; face_ = minf(face_, r.d.face().distance_to(you_)); for h_ in ["handL", "handR"]: claw = minf(claw, (sk.global_transform * sk.get_bone_pose_position(r.d.him.bone[h_])).distance_to(you_))
		last_z = r.d.devil.position.z; t += 0.15
	var d_: Dream = r.d; d_.street_from_door(); d_.street_at_door(Vector3(-0.095, -0.03, 3.0)); var rows := 0; var inside := 0
	for c: Node3D in d_.town.get_children(): if d_.houses.any(func(h): return c in h): rows += 1; inside += 1 if c.global_position.z < 3.0 else 0
	ok(rows > 8 and inside == 0 and d_.moonlight.light_cull_mask == Dream.DOOR_MOON, "the street stands before the open door (%d houses), none of it in the shop, and its moon does not light the shop" % rows)
	d_.street_from_door(); ok(d_.town == null and d_.houses.all(func(h): return h[0].get_parent() == d_ and not h[0].visible and not h[2].visible) and d_.moonlight.light_cull_mask == 1, "and is gone when it is shut")
	d_.street_at_door(Vector3(-0.095, -0.03, 3.0))
	ok(halts == 0 and claw < 0.45 and face_ > 0.15 and face_ < 0.5, "he comes on until it is black, and never stands still (%d): his face %.2f m from yours, his claws %.2f" % [halts, face_, claw])
	for w in [22.6, 23.3, 24.1, 24.7, 25.3, 26.5, 28.0, 30.0, 32.0, 33.5]:   # his face is on you: how far it looks past you, to the side and up
		r.emerge(w); var hb: int = r.d.him.bone.head; var b: Basis = sk.global_transform.basis.orthonormalized() * Basis(sk.get_bone_pose_rotation(hb)) * (r.d.him.lies.head as Basis).inverse(); var at_: Vector3 = sk.global_transform * sk.get_bone_pose_position(hb); var you := (Vector3(1.12, 1.57, 1.20) - at_).normalized(); var f_ := b.z
		var side_ := rad_to_deg(angle_difference(atan2(you.x, you.z), atan2(f_.x, f_.z))); var up_ := rad_to_deg(asin(f_.y) - asin(you.y)); if OS.get_environment("SAY") == "1": print("FACE %.1f side %.0f up %.0f at %s" % [w, side_, up_, (at_ * 100.0).round()])
		if w > 23.0: ok(absf(side_) < 22.0 and absf(up_) < 12.0, "at %.1f s he looks at you: %.0f and %.0f degrees off" % [w, side_, up_])
	r.d.devil.visible = false; ok(full.size() > 2000 and worst < 25, "once he is out from behind the press he passes through nothing in the shop (before that it is not seen, and the designer does not mind): at most %d points of him (%s)" % [worst, said]); ok(near_ > 0.15, "and not through you: %.2f m" % near_)

## One who looks where the street goes, and runs round what is in the way.
func bot(d: Dream, dt := 0.05) -> void:
	var aim_ := 0.0
	for t in d.things: if t.s > d.s - 0.5 and t.s < d.s + 9.0: aim_ = t.x - signf(t.x) * (t.half + 0.9); break
	var to := d.spot(d.s + 4.0, aim_) - d.spot(d.s, d.x); d.yaw = lerp_angle(d.yaw, atan2(-to.x, -to.z), 1.0 - exp(-dt * 7.0)); d.go_on(dt, Vector2(0, 1))

## The suite for the looks of the dreams: every scene runs, every page fits, and the shop is left as it was.
func dream_suite() -> void:
	find(g.suite, "Dreams").pressed.emit(); ok(await until(func(): return g.studio is DreamSuite and g.studio.ready_, 40.0), "the dream runs beside its panel"); var z: DreamSuite = g.studio
	var began: Dictionary = DreamLook.sets.duplicate(true)
	ok(is_equal_approx(DreamLook.made().devil.press.end_which, 0.715) and is_equal_approx(DreamLook.made().devil.press.inv_soft, 4.143), "the designer's own look of the ending is in the game")
	for q in DreamLook.DREAMS[0][2] + [DreamLook.DREAMS[0][2][0]]:
		z.go(q[0]); await pause(0.4); ok(z.d.scene() == q[0], "scene %s is the one that runs: %s" % [q[0], z.d.scene()])
		for n in z.pages(): z.page = n; z.build(); await frames(2); var r: Vector2 = z.panel.get_child(0).get_child(0).size; ok(r.y <= 696.5 and r.x <= Suite.WIDE - 23.0, "%s, %s fits: %s" % [q[0], n, r]); if OS.get_environment("DS") == "1": await shot("ds-%s-%s" % [q[0], n])
	ok(g.shop.visible == false and z.d.moonlight.visible and g.plate.flame == null, "and one can go out of the shop into the street again")
	z.go("press"); await frames(2); z.turn_page("Trip"); ok(z.d.refuge.t > Refuge.STEP_OUT and z.d.refuge.t < Refuge.trip_at(), "the pages of the ending play the ending"); var long_ := Refuge.ends(); ok(Refuge.SOONER > 0.5 and long_ < Refuge.trip_at() + 20.0, "it is dark a little sooner than he would reach you"); z.change("inv_long", 5.0); ok(is_equal_approx(Refuge.ends(), long_ + 5.0 - began.devil.press.inv_long), "and a slider makes it longer")
	z.d.refuge.t = Refuge.trip_at() + 2.5; await frames(2); ok(Looks.film.get_shader_parameter("e_psy") > 0.2, "the colours come"); z.back(); z.turn_page("Film"); ok(Looks.film.get_shader_parameter("e_psy") == 0.0 and Looks.film.get_shader_parameter("e_inv") == 0.0, "and are gone with the page"); z.go("street"); await pause(0.3)
	z.still = true; await frames(2); var s_: float = z.d.s; await frames(4); ok(z.d.s == s_, "it can be held still"); z.still = false; await pause(0.3); ok(z.d.s > s_, "and let go")
	z.go("press"); z.d.refuge.t = 24.0; for i in 6: z.d.him.smear(0.1, 3.0); z.d.refuge.place(0.1)
	z.go("shop"); ok(z.d.him.smears.all(func(q): return not q[0].visible), "nothing of him is left hanging when another scene is chosen"); z.go("street"); await pause(0.3)
	z.d.s = 85.0; await frames(3); ok(z.d.s < 30.0, "the scene begins again at its end")
	z.change("grain", 3.0); ok(DreamLook.now.grain == 3.0 and DreamLook.sets.devil.face.grain == began.devil.face.grain, "a slider works at once, and in its own scene"); z.page = "Film"; z.to_all(true); ok(DreamLook.sets.devil.press.grain == 3.0, "until it is given to all"); var t: String = DreamLook.pack()
	z.back(); z.back(); ok(DreamLook.sets.devil.street.grain == began.devil.street.grain and DreamLook.sets.devil.press.grain == began.devil.press.grain, "undone"); z.paste(t); ok(DreamLook.sets.devil.press.grain == 3.0, "settings can be pasted"); z.paste("{}" + " ".repeat(50)); ok(z.told.text.begins_with("That is not"), "but only such"); DreamLook.keep(); DreamLook.sets = {}; DreamLook.start(); ok(DreamLook.sets.devil.press.grain == 3.0, "and they are kept"); DreamLook.sets = began; DreamLook.keep()
	await move_suite(z); z = g.studio
	find(z, "Devil").pressed.emit(); await frames(4); ok(g.studio is DevilSuite and g.dream == null and not is_instance_valid(z), "from there one goes to the Devil"); find(g.studio, "Shop").pressed.emit(); await frames(4); ok(g.studio == null and g.suite.panel.visible and g.shop.visible and g.stage == "order" and g.hud.visible, "and back to the shop"); ok(is_equal_approx(g.plate.cam.far, 12.0) and g.plate.flame != null and g.dusk == 0.0, "which is as it was")
	find(g.suite, "Dreams").pressed.emit(); await until(func(): return g.studio is DreamSuite and g.studio.ready_, 40.0)

## The mouse itself: down, moved if so wished, and up again.
func mouse_(p: Vector2, to := Vector2.INF) -> void:
	var at_ := p; var go_ := func(e: InputEventMouse, where: Vector2) -> void: e.position = where; e.global_position = where; get_viewport().push_input(e, true)
	go_.call(InputEventMouseMotion.new(), p); await frames(1)
	var b := InputEventMouseButton.new(); b.button_index = MOUSE_BUTTON_LEFT; b.pressed = true; b.button_mask = MOUSE_BUTTON_MASK_LEFT; go_.call(b, p); await frames(2)
	if to != Vector2.INF:
		for i in 4: at_ = p.lerp(to, (i + 1) / 4.0); var m := InputEventMouseMotion.new(); m.button_mask = MOUSE_BUTTON_MASK_LEFT; go_.call(m, at_); await frames(1)
	var u := InputEventMouseButton.new(); u.button_index = MOUSE_BUTTON_LEFT; go_.call(u, at_); await frames(3)
func press_at(z: Node, t: String) -> void:
	var b := find(z, t); ok(b != null and not b.disabled, "the button %s is there" % t)
	if b: await mouse_(b.get_global_rect().get_center())

## The suite in which his coming from behind the press is made; from the dreams and back to them.
func move_suite(from: DreamSuite) -> void:
	find(from, "Moves").pressed.emit(); await until(func(): return g.studio is MoveSuite and g.studio.ready_, 40.0); var z: MoveSuite = g.studio; var made_ := Moves.made()
	ok(Moves.read(JSON.parse_string(Moves.pack())).size() == made_.size() and Moves.keys.size() == made_.size(), "every moment is there")
	for n in MoveSuite.SHEETS: z.page = n; z.build(); await frames(2); var r: Vector2 = z.panel.get_child(0).get_child(0).size; ok(r.y <= 696.5 and r.x <= Suite.WIDE - 23.0, "Moves, %s fits: %s" % [n, r])
	z.choose(4); await frames(2); ok(z.still and absf(z.when() - Moves.keys[4][0]) < 0.01, "a moment can be chosen, and he stands still in it")
	z.seek(z.t_of(24.12)); await frames(2); var knob := Vector3(41.9, 124.3, -50); var wrist := z.hand("r") * 100.0; ok(wrist.distance_to(knob) < 18.0 and wrist.y > knob.y, "his right hand lies on the ball of the press: %s" % wrist); ok(z.hand("l").x * 100.0 > 84.0, "and his left is stretched out: %s" % (z.hand("l") * 100.0))
	var was_ := z.hand("l"); z.choose(4); z.set_hand("l", was_ + Vector3(-0.08, 0.15, 0.0)); await frames(3); ok(z.hand("l").y > was_.y + 0.10 and Moves.keys.size() == made_.size(), "a hand goes where it is drawn, and the moment is altered")
	var c := z.d.plate.cam; z.undo.clear(); z.touched = 0; var p := c.unproject_position(z.hand("l")); z.draw_to("l", p + Vector2(-20, 0)); await frames(3); ok(c.unproject_position(z.hand("l")).distance_to(p + Vector2(-20, 0)) < 9.0, "it follows the mouse"); z.back(); await frames(2)
	z.choose(4); z.seek(27.0); z.put("bow", 30.0); ok(Moves.keys.size() == made_.size() + 1 and absf(Moves.keys[z.pick][0] - 27.0) < 0.02, "between two moments a new one is made"); z.shift(0.1); ok(absf(Moves.keys[z.pick][0] - 27.1) < 0.02, "and can come later")
	var t := Moves.pack(); z.begin_again(); ok(str(Moves.keys) == str(made_), "all as it began"); z.paste(t); ok(Moves.keys.size() == made_.size() + 1, "pasted"); var twice := JSON.parse_string(t) as Dictionary; twice.moves.emerge.append(twice.moves.emerge[3]); ok(Moves.read(twice).size() == Moves.keys.size(), "two moments at one time are one"); z.paste("{}" + " ".repeat(50)); ok(z.told.text.begins_with("That is not"), "but only such")
	Moves.keep(); Moves.keys = []; Moves.start(); ok(Moves.keys.size() == made_.size() + 1, "and kept"); find(z, "Take it out").pressed.emit(); ok(Moves.keys.size() == made_.size(), "a moment can be taken out")
	z.choose(3); z.play(); var t_: float = z.d.refuge.t; await pause(0.4); ok(z.d.refuge.t > t_, "it plays"); z.seek(z.last() - 0.02); await pause(0.5); ok(z.d.refuge != null and z.d.refuge.t < 24.0, "and begins again at the end"); z.walk = true; z.clear_ = true; await frames(3); ok(not z.s.film.visible, "one can walk round him in clear light")
	# with the mouse itself, as one does
	z.walk = false; z.clear_ = false; z.still = true; z.page = "Left hand"; z.choose(4); await frames(3)
	await press_at(z, "Play"); ok(not z.still, "a click plays"); await press_at(z, "Hold still"); ok(z.still, "and holds still"); await press_at(z, "Walk round him"); ok(z.walk, "walks round him"); await press_at(z, "As you dream it"); ok(not z.walk, "and back"); await press_at(z, "Clear view"); ok(z.clear_, "the clear view"); await press_at(z, "Slowly"); ok(z.slow, "slowly"); await press_at(z, "Slowly")
	z.choose(4); await frames(2); await press_at(z, "Next"); ok(z.pick == 5, "the next moment"); await press_at(z, "Before"); ok(z.pick == 4, "the one before"); await press_at(z, "Later"); ok(Moves.keys[4][0] > made_[4][0], "later"); await press_at(z, "Undo"); ok(is_equal_approx(Moves.keys[4][0], made_[4][0]), "undone")
	for n in ["Right hand", "Body", "Face", "Left hand"]: await press_at(z, n); ok(z.page == n, "the page " + n)
	z.choose(4); await frames(2); await press_at(z, "Let it go"); ok(Moves.keys[4][Refuge.HOW.find("left")] == 0.0, "a hand let go"); await press_at(z, "Rest it on the knob"); ok(Moves.keys[4][Refuge.HOW.find("lx")] == Refuge.ON_KNOB.x, "and laid on the knob"); await press_at(z, "This moment as it began"); ok(str(Moves.keys[4]) == str(made_[4]), "this moment as it began")
	var e_: HSlider = z.panel.find_children("*", "HSlider", true, false).filter(func(q): return q.get_meta("key") == "ly")[0]; var r_ := e_.get_global_rect(); await mouse_(r_.position + Vector2(r_.size.x * 0.9, r_.size.y * 0.5)); ok(Moves.keys[4][Refuge.HOW.find("ly")] > 180.0, "a slider can be moved: %s" % Moves.keys[4][Refuge.HOW.find("ly")]); await press_at(z, "All"); ok(str(Moves.keys) == str(made_), "all as it began")
	var l_ := z.line.get_global_rect(); await mouse_(l_.position + Vector2(z.at_x(z.t_of(Moves.keys[7][0])), 20)); ok(z.pick == 7, "a moment on the line can be clicked"); z.choose(4); await frames(3)
	var h_ := z.d.plate.cam.unproject_position(z.hand("l")); await mouse_(h_, h_ + Vector2(-60, 30)); ok(z.d.plate.cam.unproject_position(z.hand("l")).distance_to(h_) > 25.0, "a ring can be drawn in the picture"); z.begin_again()
	Moves.keys = Moves.made(); Moves.keep(); find(z, "Dreams").pressed.emit(); await until(func(): return g.studio is DreamSuite and not g.studio is MoveSuite and g.studio.ready_, 40.0); ok(g.suite.film.visible and g.plate.cam.near < 0.2, "and back to the dreams")

## Into the dream from the look panel, by way of the sheet, and out again.
func way_in() -> void:
	# from the bed to the lane: the sheet leaves the line, turns, is torn, and is back on the line in the morning
	g.busy = false; g.suite.open_up(); await frames(3); await paced(); await dream_suite()
	Engine.time_scale = 5.0; find(g.studio, "inflammatory").pressed.emit(); ok(await until(func(): return g.get_children().any(func(q): return q is Threshold), 20.0), "you dream")
	var way_: Threshold = g.get_children().filter(func(q): return q is Threshold)[0]; ok(await until(func(): return g.dream != null, 40.0), "the sheet has flown up and its words have run (the street took %.1f s to build)" % way_.building); print("BUILT %.2f" % way_.building); ok(Dream.ready_houses.size() == Dream.HOUSES.size() * 2 and Dream.mason == null, "the houses are kept")
	ok(way_.m.get_shader_parameter("melt") == 1.0 and way_.m.get_shader_parameter("gloom") == 1.0 and way_.m.get_shader_parameter("there") == 1.0, "nothing of the shop is seen behind it"); ok(not g.page.spills, "and the new words fit on it")
	await frames(3); way_.clicked.emit(); ok(await until(func(): return g.dream.state == "film", 10.0), "a click tears it"); ok(await until(func(): return not is_instance_valid(way_), 30.0), "and it is gone")
	ok(g.shop.line_g.get_children().any(func(q): return q.has_meta("devils") and q.visible), "the sheet hangs where it hung"); var s_: float = g.dream.s
	ok(await until(func(): return g.dream.state == "run", 30.0) and g.dream.s == s_, "the film plays by itself, and then the street is yours")
	Engine.time_scale = 1.0; g.dream.finish(true, "x"); await until(func(): return g.dream == null, 20.0); await until(func(): return g.stage in ["order", "news"], 20.0); ok(g.hud.top_bar.visible, "awake")

## Can it be won by running well, and lost by not? Eight streets.
func chase() -> void:
	var won := 0; var lost := 0; var left := 0.0; var long := 0.0; var least := 99.0; var n := 8
	for i in n:
		var d := Dream.new(); add_child(d); d.jolt = func(_a): pass   # one street for both who run in it: to build it takes longer than to run
		d.setup(g.plate, g.snd, g.hud, "plain", Wood.mat({}), 0.0, i * 77 + 3); d.begin(); d.film = Dream.YOURS; d.devil_s += 1.5
		var from := [d.s, d.x, d.devil_s, d.devil_x, d.devil_v, d.devil_aside, d.walked, d.stride]
		for well in [true, false]:
			d.s = from[0]; d.x = from[1]; d.devil_s = from[2]; d.devil_x = from[3]; d.devil_v = from[4]; d.devil_aside = from[5]; d.walked = from[6]; d.stride = from[7]; d.speed = Vector2.ZERO; d.set_off()
			var t := 0.0; var near := 99.0
			while d.state == "run" and t < 120.0:
				if well: bot(d)
				else: d.go_on(0.05, Vector2(0, 1))   # runs, but does not look where the street goes
				t += 0.05; near = minf(near, d.gap())
				if absf(d.x) > Dream.wide(d.s): ok(false, "out of the street")
			if well: won += int(d.state == "home"); left += d.gap() / n; long += t / n; least = minf(least, near)
			else: lost += int(d.state == "caught")
		d.free()
	print("  running well %d of %d home in %.0f s, he came within %.1f m; running blind %d of %d caught" % [won, n, long, least, lost, n])
	ok(won == n, "one who runs well gets home"); ok(least < 9.0, "but not easily"); ok(lost >= n - 2, "one who does not look where he runs is caught")
	await frames(2)

## Every order, words, arrangement and border, measured as it was really laid out: nothing off the page, nothing over anything else.
func fit(part: int) -> void:
	var page := Page.new(); add_child(page); var n := 0; var bad := {}
	for i in g.book.orders.size():
		if i % 4 != part: continue
		var o: Dictionary = g.book.orders[i]; var tex: Texture2D = g.box.cut_picture(o, wild(o, i) if o.ask.size() else {})
		for t in o.texts:
			for w in Page.WAYS:
				for b in ["", "scrolls"]:   # every border stands in the same margin
					await page.set_out(o, t, w[0], b, tex); n += 1
					var wrong := page.misfits()
					if wrong != "": bad["%s | %s | %s | %s" % [o.id, t.tier, w[0], b]] = wrong
	for k in bad: print("  misfit ", k, " : ", bad[k])
	ok(bad.is_empty(), "%d pages measured, %d wrong" % [n, bad.size()])

## A picture as full as it can be, never the same one twice.
func wild(o: Dictionary, n: int) -> Dictionary:
	var b: Box = g.box; var r := RandomNumberGenerator.new(); r.seed = n * 31 + 7; var p := b.first_try(o); var layouts := ["centre", "left", "right"]
	var one := func(s: String) -> String: var a := b.of_kind(s).filter(func(id): return b.piece_for(o, id) and not b.blank(id) and (s != "head" or b.head_fits(p.base, id))); return a[r.randi() % a.size()]
	p.layout = layouts[n % 3]; p.base = one.call("base"); p.head = one.call("head"); if b.is_scene(o): p.scene = one.call("scene")
	for s in ["held", "feet", "held", "feet", "decor", "decor"]: if r.randf() < 0.6: var id: String = one.call(s); var k := b.free_box(p, id); if k != "" and not id in p.values(): b.put(p, k, id)
	b.tidy(p); p.border = ["", "scrolls"][n % 2]; p.inner = ["", "knots", "noborder"][n % 3]; return p

func square(id: String) -> Button:
	for b in g.front.find_children("*", "Button", true, false): if not b.is_queued_for_deletion() and b.has_meta("piece") and b.get_meta("piece") == id: return b
	return null
## A real click on a box of the forme.
func says(t: String) -> bool: return g.front.find_children("*", "Label", true, false).any(func(l): return not l.is_queued_for_deletion() and t in l.text)
## The lines of the reckoning come to what it pays.
func adds_up() -> void:
	var w: Dictionary = g.box.weigh(g.order, g.text, g.pic); var pay: int = g.led.forecast(g.order, g.text, g.by, w).pay; var c: Array = g.causes(w, pay)
	ok(c.reduce(func(a, x): return a + int(x[1]), 0) == pay, "the lines come to the pay"); var full: float = g.led.pay_of(g.order) * g.text.mult
	ok(absf(c[0][1] - full) < 6.0, "and begin with the full price: %s for %s" % [c[0][1], full])
func click_box(k: String) -> void:
	await until(func(): return not g.moving()); await until(func(): return g.ready_for == g.setting_out); await frames(2); var q: PackedVector2Array = g.corners(k); if q.size() < 4: ok(false, "no box on the forme: " + k); return
	var p := Vector2.ZERO
	for u in [0.5, 0.25, 0.75, 0.1, 0.9]: for v in [0.5, 0.8, 0.2]: if p == Vector2.ZERO: var x: Vector2 = q[0].lerp(q[1], u).lerp(q[3].lerp(q[2], u), v); if g.box_under(x) == k: p = x
	await click(p); await frames(2); ok(g.spot == k, "a click on the forme chooses the box: " + k)
func press_piece(id: String) -> void:
	var b := square(id)
	for i in 9:
		if b != null: break
		if find(g.front, "More"): await press("More")
		b = square(id)
	if b == null: ok(false, "no such piece shown: " + id); return
	await click(b.get_global_rect().get_center()); await frames(2)

## Pictures put together: with a real mouse (play), or every order and kind of piece looked over for its place on the screen (0 to 3).
func design(what: String) -> void:
	await until(func(): return not g.moving()); Engine.time_scale = 4.0
	if what == "table": await table(); return
	if what == "sums": await sums(); return
	if what == "strewn": await strewn(); return
	if what == "room": await room(); return
	if what == "hands": await hands(); return
	if what == "traces": await traces(); return
	if what == "things": await things(); return
	if what == "troughs": await troughs(); return
	if what == "cases": await cases(); return
	if what == "house": await house(); return
	if what == "building": await building(); return
	if what == "stone": await stone(); return
	if what == "work": await at_work(); return
	if what == "press": await the_press(); return
	if what == "pressing": await pressing(); return
	if what == "dump": await dump(); return
	if what == "plates": await plates(); return
	if what == "looks": await looks(); return
	if what == "suite": await suite(); return
	if what == "devil": await devil_suite(); return
	if what == "tints": await tints(); return
	if what == "cards": await cards(); return
	if what == "own": await own(); return
	if what == "sheets": await sheets(); return
	if what == "air": await air(); return
	if what == "flames": await flames(); return
	if what == "printing": await printing(); return
	if what == "steady": await steady(); return
	if what == "cutting": await cutting(); return
	if what == "suite2": await suite2(); return
	if what == "speed": await speed(); return
	if what == "evening": await evening(); return
	if what == "forme": await forme_shots(); return
	if what == "late": await late_shots(); return
	if what != "play": await look_over(int(what)); return
	g.led.purse = 900; g.led.brandt_first = true
	await pick(["n-seaman", "n-hunt", "chelmsford"]); await tidy("d-orders"); ok(find(g.front, "The box") != null, "the box has its own tab"); ok(find(card(0), "Set it out") != null, "every order has a button that takes it")
	await click(card(0).get_global_rect().position + Vector2(60, 40)); await words_done(); ok(g.stage == "compose" and g.order.id == "n-seaman", "a picture to put together"); await until(func(): return not g.moving()); await pause(2.6); await tidy("d-words")
	ok(g.shop.forme.visible and find(g.front, "Borders") != null, "the forme lies in the middle, the words beside it")
	var w: Dictionary = g.box.weigh(g.order, g.text, g.pic); ok(w.missing == ["ship"], "it shows no ship yet")
	await click_box("base"); await tidy("d-figure"); ok(square(g.pic.base) != null and square(g.pic.head) != null, "the figure and its head to choose from")
	await click_box("side1"); await tidy("d-empty"); ok(square("ship") == null, "his ship is not among your pieces"); await press("Brandt’s stock"); ok(g.stage == "compose" and g.in_box == "stock", "his stock opens over the sheet")
	var k: String = "feet" if g.box.stock_in("feet").has("ship") else "held"; g.kind = k; g.open("box"); await frames(2); await tidy("d-stock-from-sheet"); await press_piece("ship"); await press("Try it in the picture")
	ok(g.box.weigh(g.order, g.text, g.pic).missing.is_empty() and g.pic.get("side1", "") == "ship", "a ship out of his stock stands in the box, on trial"); await until(func(): return g.ready_for == g.setting_out); await tidy("d-tried")
	ok(find(g.hud, "Print it") == null and find(g.hud, "Order the ship under sail, ") != null, "but it cannot be printed yet, and the button names the ship and its price"); ok(says("a ship, not yours yet") and not says("a ship, there"), "a ship not yours is not called there"); adds_up(); await press("Text"); ok(g.spot == "", "back to the words"); ok(not g.shows_cross("side1"), "no cross on a piece not pointed at"); g.spot = "side1"; g.piece = "ship"; g.choices_again(); await frames(2)
	await press("Layout"); await tidy("d-layout"); await press("On the left"); ok(g.pic.layout == "left", "the figure stands on the left"); await click_box("side2"); await press_piece("ship"); ok(g.pic.get("side2", "") == "ship" and not g.pic.has("side1"), "the ship moves to another box")
	await until(func(): return g.ready_for == g.setting_out); await click(g.cross_at(g.corners("side2", true)).get_center()); await frames(2); ok(g.box.weigh(g.order, g.text, g.pic).missing == ["ship"], "its cross takes it out"); await press_piece("ship")
	var was: int = g.led.purse; await press("Order it from Hans Brandt"); ok(g.box.owns("ship") and g.led.purse < was, "bought"); ok(says("a ship, there"), "now it is there"); adds_up(); await tidy("d-bought")
	await press("Borders"); await press("Scrolls"); ok(g.border == "scrolls" and find(g.hud, "Order ") != null, "a border not yours can be tried"); await tidy("d-page"); await press("Proof"); await tidy("d-proof")
	g.pic.border = ""; g.pic.inner = "noborder"; g.choices_again(); await frames(2); if find(g.hud, "Send for"): await act("Send for"); await frames(2)
	g.redo(); await frames(8); ok(find(g.hud, "Print it") != null, "and now it can be printed"); await shot("S-d-ready"); await act("Print it"); ok(await until(func(): return g.stage == "cut"), "to the bench"); await until(func(): return g.trip >= 1.0); await frames(2); await shot("S-d-forme")
	await until(func(): return g.stage == "inking" and not g.busy); g.set_quality("clean", 5); await act("Ink it"); await act("Skip"); await until(func(): return g.stage == "pulling" and not g.busy); await act("Pull"); await act("Skip"); ok(await until(func(): return g.stage == "reading"), "printed"); await frames(3); await shot("S-d-read"); await frames(4); await act("Hang it up"); await frames(3)
	ok(g.led.log.size() == 1 and "ship" in g.led.log[0].ids and g.led.runs.get("piece:ship", 0) == 1, "delivered, and the wood has worn a little"); await tidy("d-tally")
	await act("The counter"); await until(func(): return g.stage == "order"); g.led.day = 1; g.led.used = {}; g.led.paper = 9; g.led.ink = 9; g.led.parts = g.box.P.keys(); g.led.found = []
	# the fullest account there can be
	await pick(["n-prayer", "chelmsford"]); var id := "n-prayer"; g.led.promise(id); g.take(g.led.order(id)); await words_done(); g.pic.clear(); g.pic.merge(wild(g.order, 4));
	for i in 9: g.led.log.append({day = 1, id = id, tier = "sensational", block = "", pay = 60, hand = "you", quality = "clean", again = -1, ids = g.box.known_ids(g.pic), base = g.pic.base, pic = {}, book = false})
	for x in g.box.wood(g.pic): g.led.runs["piece:" + x] = 9
	g.by = "boy" if g.led.busy("you") != "" else "you"; g.spot = "side1"; g.choices(); g.redo(); await words_done(); await settled(); adds_up(); await tidy("d-worst"); g.text = g.order.texts[-1]; g.begin_cut(); await until(func(): return g.stage in ["cut", "reading"]); if g.stage == "cut": await until(func(): return g.stage == "inking")
	g.go("hanging")
	await frames(3); await tidy("d-tally-worst"); await act("The counter"); await until(func(): return g.stage == "order")
	# the box
	g.led.parts = g.box.d.start + ["ship"]; g.led.runs = {"piece:man": 6}; await press("The box"); await tidy("d-box"); for t in Box.KINDS: await press(t[1]); await tidy("d-box-" + t[0])
	await press("Your box"); await press("Blocks"); for b in g.book.blocks.keys().slice(0, 12): g.led.shelf[b] = true
	g.open("box"); await tidy("d-box-blocks"); await press("Hans Brandt"); for t in Box.KINDS: await press(t[1]); await tidy("d-stock-" + t[0])
	await press("Commonplace book"); await tidy("d-found-none"); g.led.found = g.box.d.judge.secret.map(func(c): return c.name); g.open("box"); await tidy("d-found-all")
	# Saturday
	g.led.running = []; g.led.day = 5; g.led.purse = 1500; g.led.offers = []; g.led.promised = []; g.close_up(); await frames(3); ok("Hans Brandt" == g.hud.title.text and find(g.hud, "Good night, Hans") != null, "his bag on Saturday night"); await tidy("d-bag"); was = g.led.purse; await press("Buy it"); ok(g.led.purse < was and g.led.got.values().any(func(q): return q[0] == "brandt"), "a design of his bought"); await tidy("d-bag-bought"); g.led.purse = 3; g.bag(["scrolls", "fleurons", "hare"], {}); await tidy("d-bag-poor")
	g.led.purse = was - 90; await act("Good night, Hans"); await frames(2); ok(g.hud.title.text == "The week’s account", "and then the week's account"); await tidy("d-reckoning")
	ok(g.front.find_children("*", "Label", true, false).any(func(l): return l.text.begins_with("In the purse on Monday") or l.text.begins_with("Owed to Mother Gilby on Monday")), "the week begins with what was in the purse")

## Pictures of the delivery, the evening and the night, and of the press room by day.
func evening() -> void:

	if not DisplayServer.get_name() == "headless" and "short" in OS.get_cmdline_user_args(): pass
	else:
		await pick(["weymouth-whale"]); await click(card(0).get_global_rect().position + Vector2(60, 40)); await words_done(); g.set_quality("clean", 5); g.ink = g.want_ink.duplicate(); g.pressure = g.want_press.duplicate(); g.art_tex = await g.page.set_out(g.order, g.text, "under", ""); g.go("hanging"); await until(func(): return not g.moving()); await pause(4.0); await shot("e-tally")
	g.go("order"); await until(func(): return not g.moving()); g.close_up(); await until(func(): return g.dusk == 1.0 and not g.moving()); await shot("e-done"); g.clear_front(); await frames(2); await shot("e-night"); ok(not g.shop.flames[0].visible and g.shop.flames[2].visible, "one candle is left")

## Pictures of the counter, the book, the books and the Saturday account.
func sums() -> void:
	await pick(["n-seaman", "chelmsford", "dog-fight"]); await pause(1.0); await shot("s-orders"); await pick(["n-seaman", "chelmsford", "dog-fight", "comet", "toad-rain"]); await shot("s-five")
	g.led.promise("comet"); g.led.promise("toad-rain"); g.open("book"); await frames(3); await shot("s-book"); g.take(g.led.order("dog-fight")); await words_done(); await pause(1.0); await shot("s-block"); g.back_to_orders()
	g.led.pay("sheets", 300); g.led.pay("stock", -120); g.led.pay("fines", -36); g.led.wages = 48; g.led.hot.clear(); g.open("books"); await frames(3); await shot("s-books")
	g.led.day = 5; g.led.promised = []; var r: Dictionary = g.led.close().report; g.reckoning(r); await frames(3); await shot("s-saturday"); ok(true, "pictures taken")

## Pictures of the screen alone: a scene with much in it, a head and body not yours, and the worn end of a week.
func table() -> void:
	for id in ["chelmsford", "n-seaman", "n-smithfield"]:
		await pick([id]); g.led.promise(id) if id == "chelmsford" else null; g.take(g.led.order(id)); await words_done(); await pause(3.0)
		if id == "chelmsford": await shot("t-scene-empty"); g.pic.clear(); g.pic.merge(wild(g.order, 4)); g.spot = "scene"; g.changed()
		if id == "n-seaman": g.box.put(g.pic, "side1", "ship"); g.spot = "side1"; g.changed()
		if id == "n-smithfield": var o: Dictionary = g.order; g.pic.clear(); g.pic.merge(wild(o, 7)); g.spot = "base"; g.changed()
		await until(func(): return g.ready_for == g.setting_out); await settled(); await shot("t-" + id); g.back_to_orders()
	ok(true, "pictures taken")

## Lays out the finished sheets that lie about the shop, and saves them small.
func strewn() -> void:
	for id in Clutter.SHEETS:
		var o: Dictionary = g.led.order(id); var t: ImageTexture = await g.page.set_out(o, o.texts[0], "under", "")
		var im := t.get_image(); im.clear_mipmaps(); im.convert(Image.FORMAT_L8); im.resize(512, 700, Image.INTERPOLATE_LANCZOS); im.save_png("res://art/strewn/%s.png" % id)
	ok(true, "sheets saved")

## The pace keeper: lowers the fineness when pictures come slowly for long, never for one hitch, and never while tests are run.
func paced() -> void:
	var p: Pace = g.pace; ok(not p.on and Pace.step == 0, "no test is drawn coarser"); p.on = true; p.wait = 0.0
	p.watch(1.0 / 60.0); p.watch(1.0 / 30.0); p.watch(1.0 / 60.0); p.watch(1.0 / 30.0); ok(Pace.step == 0, "a hitch now and then changes nothing"); p.watch(1.0 / 30.0); ok(Pace.step == 1 and Plate.over == 1.6, "slow for long: one step less fine")
	for i in 20: p.watch(1.0 / 20.0)
	ok(Pace.step == 3 and Plate.over == 1.0 and get_window().msaa_3d == Viewport.MSAA_2X, "and no further than the last"); for i in 9: p.watch(1.0 / 90.0)
	ok(Pace.step == 3, "it does not waver"); p.on = false; p.set_step(0); ok(Plate.over == 2.0, "and back")
	for s in ["wood", "devil"]: ok(FileAccess.get_file_as_string("res://shaders/%s.gdshader" % s).count("discard;") == (0 if s == "wood" else 1), "%s throws nothing away that costs the rest" % s)
	ok(FileAccess.get_file_as_string("res://shaders/wood_body.gdshaderinc").contains("#ifdef ASH"), "only ash has a ragged rim")

## What each part of a picture costs, standing still: the whole, and then without one thing after another. Not a test, a measure. WHERE=shop, street or press.
func cost() -> void:
	var where := OS.get_environment("WHERE"); var d: Dream = null; var p: Plate = g.plate
	if where == "shop": await pick(["weymouth-whale"]); await pause(1.0)
	else:
		await devil_night("inflammatory"); d = g.dream; d.dark.modulate.a = 0.0; var go_ := func(dt_: float): d.tick(dt_, Vector2(480, 270), Vector2(960, 540), false, 0.0); g.set_process(false)
		while d.state == "film": go_.call(0.05)
		for j in 60: bot(d); go_.call(0.0)
		if where == "press":
			d.s = Dream.LONG - 0.5; d.x = 0.0; d.devil_s = d.s - 9.0
			while d.state != "shop": bot(d); go_.call(0.0); await get_tree().process_frame
			d.refuge.t = 26.0; go_.call(0.02); d.refuge.seat(Vector3(85, 0, -60), 0.5); await pause(1.2)
	g.set_process(false); await frames(6); var vp: RID = p.lit_vp.get_viewport_rid(); var i := func(v: RID, a_: int, b_: int) -> int: return RenderingServer.viewport_get_render_info(v, a_, b_)
	print("COST %s: grey %s, things drawn: light %d (%d k triangles), shadows %d (%d k), picture %d (%d k)" % [where, p.lit_vp.size, i.call(vp, 0, 2), i.call(vp, 0, 1) / 1000, i.call(vp, 1, 2), i.call(vp, 1, 1) / 1000, i.call(get_viewport().get_viewport_rid(), 0, 2), i.call(get_viewport().get_viewport_rid(), 0, 1) / 1000])
	var time := func(each: Callable = Callable()) -> float:
		await frames(2); var t0 := Time.get_ticks_usec(); var n := 0
		while n < 3 or Time.get_ticks_usec() - t0 < 1500000:
			n += 1
			if each.is_valid(): each.call(n)
			await get_tree().process_frame
		return (Time.get_ticks_usec() - t0) / 1000.0 / n
	var all: float = await time.call(); print("COST %s all: %.0f ms" % [where, all]); var lamp_: OmniLight3D = p.flame if where == "shop" else d.own_light if where == "street" else d.refuge.light; var had := lamp_.position
	var with := func(n: String, off: Callable, on: Callable) -> void: off.call(); var c: float = await time.call(); on.call(); print("COST %s without %s: %.0f ms, %.0f%%" % [where, n, c, 100.0 * (c - all) / all])
	var size_: Vector2i = p.lit_vp.size
	await with.call("the finer grey (1 to 1)", func(): p.lit_vp.size = size_ / 2, func(): p.lit_vp.size = size_)
	await with.call("the finer grey (1.5 to 1)", func(): p.lit_vp.size = size_ * 3 / 4, func(): p.lit_vp.size = size_)
	await with.call("the grey at all", func(): p.lit_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED, func(): p.lit_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS)
	var ms: int = get_viewport().msaa_3d; await with.call("smooth rims", func(): get_viewport().msaa_3d = Viewport.MSAA_DISABLED, func(): get_viewport().msaa_3d = ms)
	await with.call("smooth rims, 2 for 4", func(): get_viewport().msaa_3d = Viewport.MSAA_2X, func(): get_viewport().msaa_3d = ms)
	var v_ := p.veil.visible; await with.call("the air (out of focus, smear)", func(): p.veil.visible = false, func(): p.veil.visible = v_)
	for c in g.get_children(): if c is CanvasLayer: var l_: CanvasLayer = c; var was_ := l_.visible; if was_: await with.call("layer %d %s" % [l_.layer, l_.name], func(): l_.visible = false, func(): l_.visible = true)
	if d: await with.call("him", func(): d.devil.visible = false, func(): d.devil.visible = true); await with.call("his smears", func(): for q in d.him.smears: q[0].visible = false, func(): for q in d.him.smears: q[0].visible = true)
	var far_: float = p.cam.far; await with.call("the engraved picture", func(): p.cam.cull_mask = 0, func(): p.cam.cull_mask = 2 | 16); p.cam.far = far_
	var c2: float = await time.call(func(n: int): lamp_.position = had + Vector3(0.001 * (n % 2), 0, 0)); lamp_.position = had; print("COST %s with the light moving: %.0f ms, %+.0f%%" % [where, c2, 100.0 * (c2 - all) / all]); ok(true, "measured")

## Where the time goes: the longest frames of a day's work, and how much there is to draw. Not a test, a measure.
func speed() -> void:
	Engine.time_scale = 1.0; var seen := {}; var last := [Time.get_ticks_usec()]; var tag := ["counter"]
	var tick := func() -> void:
		var now := Time.get_ticks_usec(); var ms: float = (now - last[0]) / 1000.0; last[0] = now
		var k: String = tag[0]; if not seen.has(k): seen[k] = [0, 0.0, 0.0, 0]
		seen[k][0] += 1; seen[k][1] += ms; seen[k][2] = maxf(seen[k][2], ms); if ms > 50.0: seen[k][3] += 1
	get_tree().process_frame.connect(tick)
	var vp: RID = g.plate.lit_vp.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	var load_ := func(n: String) -> void:
		await frames(4); var i := func(t: int, w: int) -> int: return RenderingServer.viewport_get_render_info(vp, t, w)
		print("DRAWS ", n, ": light pass ", i.call(0, 2), ", shadows ", i.call(1, 2), ", picture ", RenderingServer.viewport_get_render_info(get_viewport().get_viewport_rid(), 0, 2))
	await pick(["weymouth-whale"]); await load_.call("counter")
	tag[0] = "taking the order"; await click(card(0).get_global_rect().position + Vector2(60, 40)); await words_done(); await pause(1.0)
	g.set_quality("clean", 5); g.ink = g.want_ink.duplicate(); g.pressure = g.want_press.duplicate()
	g.art_tex = await g.page.set_out(g.order, g.order.texts[0], "under", "", g.box.cut_picture(g.order, g.pic)); await load_.call("stone")
	tag[0] = "type into the forme"; g.set_view("lock"); await until(func(): return not g.moving()); g.sorts.start_afresh(); g.sorts.show_rows(0); g.shop.forme.visible = true
	g.set_type(); await pause(0.8); await load_.call("type flying"); await pause(1.6)
	tag[0] = "moving to the press"; g.set_view("inking"); await until(func(): return not g.moving())
	get_tree().process_frame.disconnect(tick)
	for k in seen: print("SPEED %s: %d frames, middling %.1f ms, longest %.0f ms, over 50 ms: %d" % [k, seen[k][0], seen[k][1] / seen[k][0], seen[k][2], seen[k][3]])
	ok(true, "measured")

## Pictures of what lies about.
## The planing-block, the shooting-stick and the mallet at work; the street; the rain; the quiet round the peel.
func hands() -> void:
	var wet_days := range(1, 401).filter(func(d): return Street.rains(d, g.weather)).size()
	ok(not Street.rains(0, g.weather) and wet_days > 70 and wet_days < 130, "a dry first day, and about one wet day in four (%d in 400)" % wet_days)
	var st: Street = g.street; await until(func(): return st.level[st.bed] > 0.9, 25.0); ok(st.bed.playing and st.level[st.bed] > 0.9, "the street is heard by day (level %.2f, playing %s, %.1f frames a second)" % [st.level[st.bed], st.bed.playing, Engine.get_frames_per_second()])
	g.quiet = true; await until(func(): return not st.bed.playing, 12.0); ok(not st.bed.playing, "and nothing of it when the sheet comes away"); g.quiet = false
	g.clear_front(); g.order = {id = "none"}; g.busy = true; g.shop.forme.visible = true; g.shop.forme.reparent(g.shop); g.shop.forme.rotation = Vector3.ZERO; g.shop.forme.position = Vector3(240, 80, 120) * Wood.CM
	g.set_view("lock"); g.trip = 1.0; g.place_camera(0.0, true); await frames(3)
	for i in 4: g.tight[i] = 0; g.seat_quoin(i)
	g.stage = "forme"; g.plane_down(); await until(func(): return g.shop.planer.position.z < 1.15 and g.shop.mallet.position.distance_to(g.shop.planer.position) < 0.14, 4.0); await shot("w-plane")
	await until(func(): return g.shop.planer.position.distance_to(Shop.PLANER * Wood.CM) < 0.01 and g.shop.planer.position.z > 1.28, 6.0)
	g.wedge(); await until(func(): return g.tight[0] == 1, 6.0); await shot("w-wedge-1"); await until(func(): return g.tight[2] == 1, 6.0); await shot("w-wedge-2")
	await until(func(): return g.tight[3] == 3, 6.0); await until(func(): return g.shop.shooter.position.distance_to(Shop.SHOOTER * Wood.CM) < 0.01, 3.0); ok(true, "stick and block go back to their places")
	await until(func(): return g.stage == "inking", 6.0); await frames(2)
	g.clear_front(); g.stage = "order"; g.set_view("order"); g.trip = 1.0; g.led.day = range(1, 60).filter(func(d): return Street.rains(d, g.weather))[0]; g.place_camera(0.0, true); await frames(5); await shot("w-rain"); ok(g.plate.sunbeam.light_energy < 0.01, "no sun in the rain")
	st.toll(); ok(st.strokes == 4, "the bell at dusk"); await until(func(): return st.bell.playing, 20.0); ok(st.bell.playing, "is heard")

## The four-plate look, beside nothing: pictures only.
func plates() -> void:
	g.clear_front(); g.stage = "order"; g.trip = 1.0
	for i in 6: g.led.log.append({day = 0, id = ["weymouth-whale", "comet", "goat-ride", "dog-fight", "ages-of-man", "love-ballad"][i], tier = "plain", block = "", pay = 0, hand = "you", quality = "clean", again = -1, ids = [], base = "", pic = {}, book = false})
	await until(func(): return g.traces.shown == 6 and not g.traces.busy, 60.0); g.shop.set_heaps(6, 4)
	for v in [["room", g.VIEWS.room], ["press", [Vector3(206, 146, 176), Vector3(-10, 112, 20), 50.0]]]: await near_to(v[1][0], v[1][1], v[1][2], "x-" + v[0])
	g.led.used = {you = g.led.day}; await until(func(): return g.hour > 0.99, 30.0); await near_to(g.VIEWS.room[0], g.VIEWS.room[1], g.VIEWS.room[2], "x-late")
	for i in range(1, 6): g.hud.week(i); g.led.used = {}; g.hour = 0.5; await near_to(g.VIEWS.room[0], g.VIEWS.room[1], g.VIEWS.room[2], "x-week%d" % (i + 1))
	ok(true, "pictures taken")

## The design suite, used as the designer would use it.
func suite() -> void:
	var u: Suite = g.suite; u.kept = {}; u.undo = []; Looks.day = Looks.start("red"); Looks.night = Looks.start("blue"); u.from = {day = "red", night = "blue"}
	ok(u.opener.visible and not u.panel.visible, "the button waits at the counter")
	await click(u.opener.get_global_rect().get_center()); ok(u.panel.visible, "it opens")
	var tall := func() -> bool: var r: Rect2 = u.panel.get_child(0).get_child(0).get_global_rect(); return r.size.y <= u.panel.size.y - 20.0 and r.size.x <= Suite.WIDE - 20.0
	for n in Suite.PAGES: u.page = n; u.build(); await frames(3); ok(tall.call(), "%s fits: %s" % [n, u.panel.get_child(0).get_child(0).get_global_rect()]); await shot("u-" + n)
	u.page = "Film"; u.build(); await frames(2)
	var by := func(k: String): return u.body.find_children("*", "HSlider", true, false).filter(func(c): return c.get_meta("key") == k)[0]
	var r: Rect2 = by.call("contrast").get_global_rect(); await click(r.position + Vector2(r.size.x * 0.8, r.size.y / 2)); ok(Looks.day.contrast > 1.4, "a slider moves the contrast: %.2f" % Looks.day.contrast)
	await frames(2); ok(is_equal_approx(Looks.last.contrast, Looks.day.contrast) and Looks.night.contrast == 1.0, "the room takes it at once, the night keeps its own")
	u.back(); ok(Looks.day.contrast == 1.0, "undone")
	u.change("wood_lit", Color.GREEN); u.keep_as("1"); u.start("blue"); ok(Looks.day.ink == Color("06192f"), "begun again from the blue"); u.start("1647"); ok(Looks.day.ages == 1.0 and Looks.day.brick == Color("a4573b"), "or from 1647"); u.start("oak"); ok(Looks.day.sheen == 0.5 and Looks.day.ages == 0.0 and Looks.start("oak", true).wood_lit == Color("60744b"), "or from old black oak, day and night"); ok(Looks.day.card == Color("f1ede4") and is_equal_approx(Looks.day.c_take, JSON.parse_string(FileAccess.get_file_as_string("res://data/look-oak.json")).day.c_take), "and black oak brings its own cards"); ok(contrast(Looks.day.card_head, Looks.day.card) > 7.0, "whose headings are dark enough to read"); u.start("saved"); ok(Looks.day.ages == 0.0 and Looks.day.brick == Color("aac6e7"), "or from the designer's own as it was saved"); ok(Looks.day.card_ink == Color("131447"), "with the designer's own cards again"); u.start("blue"); u.bring("1"); ok(Looks.day.wood_lit.is_equal_approx(Color.GREEN), "what was kept comes back")
	var s: String = Looks.pack(); u.start("red"); u.paste(s); ok(Looks.day.wood_lit.is_equal_approx(Color.GREEN), "pasted settings are taken"); var before: String = Looks.pack(); u.paste("{nonsense, and more than forty letters of it, to be sure}"); ok(Looks.pack() == before, "nonsense is not")
	u.put_away(); Looks.day = Looks.start("blue"); u.recall(); ok(Looks.day.wood_lit.is_equal_approx(Color.GREEN), "it is still so at the next sitting")
	u.start("red"); u.from.day = "red"; u.compare(true); u.compare(false); ok(Looks.day.ink == Color("110f0d"), "compared")
	var o: Dictionary = Looks.start("yours"); var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/look.json")).day; for k in ["brick", "brick_dark", "mortar", "fire", "fire_deep"]: old.erase(k)
	Looks.take(o, old); ok(o.brick == o.wood_lit and o.fire == o.flame and o.mortar.is_equal_approx(o.wood_half.lerp(o.wall_half, 0.6)), "older settings give the hearth the colours it had")
	var w: Color = Looks.day.wood_lit; u.change("brick", Color("4f6f8f")); u.change("fire", Color("9fe07a")); await frames(2); ok(Looks.last.brick == Color("4f6f8f") and Looks.day.wood_lit == w, "brick changes by itself, and not the wood")
	var t: String = Looks.pack(); u.start("red"); u.paste(t); ok(Looks.day.brick.is_equal_approx(Color("4f6f8f")), "and is copied with the rest")
	u.page = "Colours"; u.build(); u.see("hearth"); ok(g.view == "hearth", "the panel shows the hearth"); await until(func(): return not g.moving(), 20.0); await pause(1.5); await shot("u-hearth"); u.start("red")
	for q in [["press", "pull"], ["stone", "lock"], ["letters", "set"]]: g.front.visible = false; g.set_view(q[1]); await until(func(): return not g.moving(), 20.0); await pause(1.5); await shot("u-" + q[0])
	u.time(true); await until(func(): return g.dusk > 0.99, 20.0); g.set_view("order"); await until(func(): return not g.moving(), 20.0); await pause(1.5); await shot("u-night")
	u.shut(); await frames(2); ok(g.dusk == 0.0 and g.front.visible and g.view == "order", "all is as it was"); await until(func(): return not g.moving(), 20.0); await shot("u-counter")
	u.kept = {}; Looks.day = Looks.start("red"); Looks.night = Looks.start("blue"); u.put_away()

## The game's own look, by day and at night, without the panel.
func own() -> void:
	ok(g.led.box.cut_picture(g.led.order("n-seaman"), {}) == null, "a design never set down is no picture, and no harm")
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true)   # whatever an earlier run has kept
	ok(Looks.FIRST == "oak" and ["yours", "saved", "1647"].all(func(n): return Looks.FILES.has(n)) and Looks.start("yours").ink == Color("131447"), "black oak is the standard, and the other looks are kept")
	var mine: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/look-oak.json"))
	ok(Looks.day.ink == Color(mine.day.ink) and is_equal_approx(Looks.night.hue, mine.night.hue) and Looks.night.wall == Color(mine.night.wall) and Looks.day.size() == Looks.COLOURS.size() + Looks.DIALS.size() + Looks.CARD_COLOURS.size() + Looks.CARD_DIALS.size(), "the look is the designer's")
	for k in 7: var j := {id = ["weymouth-whale", "comet", "goat-ride", "dog-fight", "ages-of-man", "love-ballad", "comet"][k], tier = "plain"}; g.pin(Traces.material(await g.traces.art_of(g.led, j), "clean"), 226 - k * 36, -70)
	g.front.visible = false; g.suite.opener.modulate.a = 0.0; await pause(1.0); await shot("o-day")
	g.set_view("pull"); await until(func(): return not g.moving(), 20.0); await pause(1.0); await shot("o-press")
	g.set_view("order"); g.dusk = 1.0; await until(func(): return not g.moving(), 20.0); await pause(1.0); await shot("o-night")

## Mock-ups: the day in six weathers, and the night in six tints, one a week.
const WEATHERS := {clear = {}, grey = {sun = 0.0, light = -0.05, saturation = 0.62, warmth = -0.12, shine = "dfe3e6", halo = 0.5, wall = "d3d2d6"},
	rain = {saturation = 0.72, warmth = -0.42, light = -0.06, wall = "bfc8d2", wall_half = "8794a6", shine = "a9bccb", wood_lit = "8f6262", halo = 0.45},
	fog = {contrast = 0.74, bright = 0.05, saturation = 0.45, halo = 1.0, wall = "e2e4de", wall_half = "b9bdb9", shine = "f2f4ee", wood_lit = "a38a7c", deep = "2c3246", ink = "262b48", sun = 0.0},
	frost = {warmth = -0.65, bright = 0.03, shine = "eaf8ff", wall = "e2edf5", wall_half = "a3b4cb", wood_lit = "a9727c", wood_dim = "2f4358", flecks = 0.45, sun = 0.6},
	golden = {warmth = 0.42, shine = "ffe6b0", wall = "f0dcc0", wall_half = "c4a08c", wood_lit = "bd6a48", flame = "f0a85c", sun = 0.9, saturation = 1.12, paper_a = "ecd0b4"}}
func tints() -> void:
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); g.suite.opener.modulate.a = 0.0; await pick(["n-seaman", "comet", "love-ballad"])
	for k in 5: g.pin(Traces.material(await g.traces.art_of(g.led, {id = Suite.HANG[k], tier = "plain"}), "clean"), 226 - k * 36, -70)
	for w in WEATHERS:
		Looks.day = Looks.start(Looks.FIRST); for k in WEATHERS[w]: var v = WEATHERS[w][k]; Looks.day[k] = Color(v) if v is String else v
		g.led.day = 1 if w == "rain" else 0
		while w == "rain" and not Street.rains(1, g.weather): g.weather += 1
		await pause(0.6); await frames(4); await shot("w-" + w)
	g.led.day = 0; Looks.day = Looks.start(Looks.FIRST); g.dusk = 1.0; g.clear_front(); g.led.log.append({day = 0, id = "comet", tier = "plain", block = "", pay = 54, hand = "you", quality = "clean", again = -1, ids = [], base = "", pic = {}, book = false}); g.day_done()
	for h in [126, 152, 200, 290, 350, 52]: Looks.night = Looks.start(Looks.FIRST, true); Looks.night.hue = float(h); await pause(0.6); await frames(4); await shot("w-n%d" % h)
	ok(true, "pictures taken")

## The cards' half of the panel, the samples it sets out, the smaller cards, and the third state of the plaster.
func cards() -> void:
	var u: Suite = g.suite; u.kept = {}; u.undo = []; Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); u.from = {day = Looks.FIRST, night = Looks.FIRST, card_day = Looks.FIRST, card_night = Looks.FIRST}; await frames(3)
	await pick(["n-seaman", "comet", "love-ballad"]); var purse: int = g.led.purse; var said: String = JSON.stringify(g.led.pack())
	ok(is_equal_approx(g.hud.scale.x, Looks.day.c_size) and g.hud.scale.x < 0.8, "the cards are smaller"); await frames(2)
	var c := card(0); var low := c.size.y; await shot("c-rest"); var m := InputEventMouseMotion.new(); m.position = mid(c); m.global_position = m.position; get_viewport().push_input(m, true); await frames(4)
	ok(c.size.y > low + 60.0 and find(c, "Refuse").is_visible_in_tree(), "it opens under the mouse: %d, %d" % [low, c.size.y]); await pause(0.5); await shot("c-open")
	m = m.duplicate(); m.position = Vector2(640, 90); m.global_position = m.position; get_viewport().push_input(m, true); await frames(4); ok(c.size.y < low + 2.0, "and folds again")
	await click(u.opener.get_global_rect().get_center()); await until(func(): return u.hung.size() == 7 and not u.hanging, 60.0); ok(u.hung.size() == 7, "sheets hang on the line")
	u.see("sheets"); await until(func(): return not g.moving(), 20.0); await pause(1.0); await shot("c-sheets")
	await u.see("forme"); await until(func(): return g.ready_for == g.setting_out and not g.moving(), 60.0); await pause(3.0); ok(u.sample and g.stage == "compose" and g.shop.forme.visible and not g.front.visible, "a forme is on the stone"); await shot("c-forme")
	await click(find(g.hud, "Print it").get_global_rect().get_center() * g.hud.scale.x if find(g.hud, "Print it") else Vector2(200, 600)); await frames(3); ok(g.stage == "compose", "nothing behind the panel can be pressed")
	await click(find(u.panel, "Cards").get_global_rect().get_center()); await frames(3); ok(g.stage == "order" and not u.sample and g.front.visible, "the cards' half shows the orders")
	var tall := func() -> bool: var r: Rect2 = u.panel.get_child(0).get_child(0).get_global_rect(); return r.size.y <= u.panel.size.y - 20.0 and r.size.x <= Suite.WIDE - 20.0
	u.half(false); u.page = "Tints"; u.build(); await frames(3); ok(tall.call(), "eight pages fit: %s" % u.panel.get_child(0).get_child(0).get_global_rect()); await shot("c-tints")
	var set_: float = JSON.parse_string(FileAccess.get_file_as_string("res://data/look-oak.json")).day.cast; ok(set_ > 0.004, "the designer's own strength: %.3f" % set_)
	ok(is_equal_approx(Looks.day.cast, set_) and is_equal_approx(Looks.last.cast, set_) and Looks.night.cast == 0.0 and Looks.start("yours").cast == 0.0 and Looks.start("saved").cast == 0.0, "the light colours things in the standard look by day, and nowhere else unasked")
	await click(find(u.panel, "Off").get_global_rect().get_center()); await frames(3); ok(Looks.day.cast == 0.0 and Looks.last.cast == 0.0, "one press puts it out"); await click(find(u.panel, "On").get_global_rect().get_center()); await frames(3); ok(is_equal_approx(Looks.day.cast, set_), "and one brings it back")
	await click(find(u.panel, "Off").get_global_rect().get_center()); await frames(2); u.back(); await frames(2); ok(is_equal_approx(Looks.day.cast, set_), "and Undo knows of it"); u.half(true); u.page = "Colours"; u.build(); await frames(3)
	for n in Suite.CARD_PAGES: u.page = n; u.build(); await frames(3); ok(tall.call(), "%s fits: %s" % [n, u.panel.get_child(0).get_child(0).get_global_rect()])
	u.page = "Colours"; u.build(); await pause(0.5); await shot("c-orders")
	var ink: Color = Looks.day.ink; u.start("redletter"); await frames(3); ok(Hud.HEAD.is_equal_approx(Hud.role(Looks.day, 2)) and Looks.day.card_head == Color("b32a17") and Looks.day.ink == ink, "red-letter cards, and the shop as it was")
	await u.see("setting"); await until(func(): return g.ready_for == g.setting_out and not g.moving(), 60.0); u.stand(true); await pause(3.0); ok(g.front.visible, "the setting-out cards"); ok(g.near_work == 1.0 and g.close_light == 0.0, "coming close to the stone lights nothing"); await shot("c-setting"); u.stand(false)
	u.change("card_head", Color.GREEN); await frames(3); ok(absf(Hud.HEAD.g - 1.0) < 0.01 and Hud.INK.g < 0.5, "headings alone change"); u.back()
	u.start("worn"); u.time(true); u.see("day’s end"); await until(func(): return g.dusk > 0.99 and not g.moving(), 30.0); await pause(1.0); ok(Hud.PAPER.is_equal_approx(Hud.role(Looks.night, 1)), "the night has cards of its own"); await shot("c-night")
	u.see("story"); await pause(0.5); await shot("c-story"); u.see("box"); await frames(3); await pause(0.5); await shot("c-box")
	var had: String = Looks.pack(); u.half(false); var ci: Color = Looks.night.card_ink; u.start("red"); ok(Looks.night.card_ink == ci, "the shop begun again leaves the cards"); u.paste(had); ok(Looks.pack() == had, "all of it can be copied and pasted")
	u.paste('{"day":{"card":"00ff00","ink":"131447"},"night":{"card":"00ff00"}}'); ok(Looks.night.card != Color("00ff00"), "settings from before leave the cards alone")
	u.shut(); await frames(3); ok(g.stage == "order" and g.dusk == 0.0 and g.front.visible and u.hung.is_empty() and not u.shield.visible, "all is put away"); var now: String = JSON.stringify(g.led.pack()); var i := 0
	while now != said and now[i] == said[i]: i += 1
	ok(g.led.purse == purse and now == said, "and nothing was printed or bought: %s / %s" % ["" if now == said else said.substr(i - 60, 140), "" if now == said else now.substr(i - 60, 140)])
	await frames(3); await click(mid(card(0)) ); await words_done(); await until(func(): return not g.moving(), 30.0); ok(g.stage == "compose", "an order is taken up at the smaller size")
	var q: PackedVector2Array = g.corners("base"); var at: Vector2 = (q[0] + q[2]) / 2 * g.hud.scale.x; await click(at); await frames(3); ok(g.spot == "base", "and the figure on the forme is where it is clicked"); await pause(1.0); await shot("c-real")
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); ok(Looks.night.c_take == 1.0 and Looks.night.card_ink.v < 0.15 and Looks.night.card.v > 0.8, "the night's cards are of one colour with the room")
	u.at_night = false; u.change("ink", Color.RED); u.put_away(); var f := FileAccess.get_file_as_string(Suite.FILE).replace(u.made(), "older"); var w := FileAccess.open(Suite.FILE, FileAccess.WRITE); w.store_string(f); w.close(); u.undo = []; Looks.day = Looks.start(Looks.FIRST); u.recall()
	ok(Looks.day.ink == Looks.start(Looks.FIRST).ink, "a newer look of the game's own comes before old settings"); u.back(); ok(Looks.day.ink == Color.RED, "and Undo brings those back"); Looks.day = Looks.start(Looks.FIRST); u.put_away()

## Pictures of the looks as they come, and of a change made on the panel.
func suite2() -> void:
	var u: Suite = g.suite; Looks.day = Looks.start("red"); Looks.night = Looks.start("blue"); await click(u.opener.get_global_rect().get_center())
	u.time(true); await until(func(): return g.dusk > 0.99, 20.0); await pause(1.0); await shot("v-night")
	u.time(false); await until(func(): return g.dusk < 0.01, 20.0); u.start("blue"); await pause(1.0); await shot("v-blue")
	u.start("red"); u.change("wood_lit", Color("5f9a6a")); u.change("wood_half", Color("2f5a3c")); u.change("gap", 1.8); u.change("slip", 3.0); await pause(1.0); await shot("v-changed")
	Looks.day = Looks.start("red"); u.put_away(); ok(true, "pictures taken")

## The two looks on trial, one picture of each: x-look2 is the blue, x-look3 the red.
func looks() -> void:
	g.clear_front(); g.stage = "order"; g.trip = 1.0
	for i in 6: g.led.log.append({day = 0, id = ["weymouth-whale", "comet", "goat-ride", "dog-fight", "ages-of-man", "love-ballad"][i], tier = "plain", block = "", pay = 0, hand = "you", quality = "clean", again = -1, ids = [], base = "", pic = {}, book = false})
	await until(func(): return g.traces.shown == 6 and not g.traces.busy, 60.0); g.shop.set_heaps(6, 4); g.hour = 0.0
	for k in 7: var j: Dictionary = g.led.log[k % 6]; var a: Texture2D = await g.traces.art_of(g.led, j); g.pin(Traces.material(a, "clean"), 226 - k * 36, -70)
	for i in [2, 3]: RenderingServer.global_shader_parameter_set("plates", float(i)); await near_to(g.VIEWS.room[0], g.VIEWS.room[1], g.VIEWS.room[2], "x-look%d" % i)
	ok(true, "pictures taken")

## The shop as bare shapes, for lighting it in another program: scene.json says what each piece is, scene.bin holds the points.
func dump() -> void:
	g.clear_front(); g.stage = "order"; g.trip = 1.0; var t: Traces = g.traces
	var ids := ["weymouth-whale", "comet", "goat-ride", "dog-fight", "ages-of-man", "love-ballad"]
	for i in ids.size(): g.led.log.append({day = 0, id = ids[i], tier = "plain", block = "", pay = 0, hand = "you", quality = "pale" if i == 2 else "clean", again = -1, ids = [], base = "", pic = {}, book = false})
	await until(func(): return t.shown == ids.size() and not t.busy, 60.0); g.shop.set_heaps(6, 4)
	var dir := OS.get_cmdline_user_args()[0] + "/../bl/"; var names := {}
	for v in g.shop.get_property_list(): var x = g.shop.get(v.name); if x is ShaderMaterial: names[x] = v.name
	var f := FileAccess.open(dir + "scene.bin", FileAccess.WRITE); var parts := []; var mats := {}; var todo: Array = [g.shop]; var n_art := 0
	while todo.size():
		var n: Node = todo.pop_back(); todo.append_array(n.get_children())
		if not (n is MeshInstance3D) or n.layers != 2 or not n.is_visible_in_tree(): continue
		var m = n.material_override
		if m == null: continue
		if not mats.has(m):
			var d := {id = mats.size(), name = names.get(m, ""), cls = m.get_class()}
			if m is ShaderMaterial:
				d.shader = m.shader.resource_path.get_file(); d.wood = m.has_meta("wood")
				for k in ["tone", "lo", "grain", "glow", "side", "deep", "wob"]: d[k] = m.get_shader_parameter(k)
				var art = m.get_shader_parameter("art")
				if art is Texture2D and d.shader == "sheet.gdshader" and m.get_shader_parameter("is_printed"): var im: Image = art.get_image(); im.clear_mipmaps(); im.save_png(dir + "art%d.png" % n_art); d.art = n_art; n_art += 1
			mats[m] = d
		for i in n.mesh.get_surface_count():
			var a: Array = n.mesh.surface_get_arrays(i); var vs: PackedVector3Array = n.global_transform * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array); var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
			parts.append({m = mats[m].id, at = f.get_position(), v = vs.size(), uv = uv.size(), i = ix.size()})
			f.store_buffer(vs.to_byte_array()); f.store_buffer(uv.to_byte_array()); f.store_buffer(ix.to_byte_array())
	f.close(); var h := FileAccess.open(dir + "scene.json", FileAccess.WRITE); var flames := []
	for fl in g.shop.flames: var p: Vector3 = fl.global_position; flames.append([p.x, p.y, p.z])
	h.store_string(JSON.stringify({parts = parts, mats = mats.values(), flames = flames, views = {room = str(g.VIEWS.room), pull = str(g.VIEWS.pull), ink = str(g.VIEWS.ink)}})); h.close(); ok(parts.size() > 100, "%d pieces, %d stuffs" % [parts.size(), mats.size()])

## A picture of every corner, for going through the things in the shop one by one.
func things() -> void:
	g.clear_front(); g.stage = "order"; g.trip = 1.0; g.shop.set_heaps(6, 4); g.shop.top_sheet.material_override = Clutter.print_of("comet")
	for v in [["press", 150, 150, 150, 10, 120, 0, 55], ["screw", 60, 172, 92, 0, 160, 0, 48], ["case", 232, 160, 40, 240, 98, -60, 55], ["wet", -60, 170, 200, -120, 78, 90, 55], ["trough", 150, 170, 150, 130, 66, 250, 60], ["shelf", 120, 172, -40, 120, 160, -147, 60], ["pegs", 230, 160, 160, 240, 140, 290, 62], ["leftwall", -90, 160, 30, -229, 130, 30, 62], ["reams", -120, 120, 90, -205, 20, 88, 60], ["casks", -90, 130, -20, -125, 30, -110, 55], ["stool", 130, 110, 214, 90, 44, 174, 45], ["beams", 60, 120, 120, 150, 226, 20, 62], ["window", 200, 170, 120, 340, 180, 150, 60], ["corner", 150, 110, -40, 210, 30, -120, 58]]:
		await near_to(Vector3(v[1], v[2], v[3]), Vector3(v[4], v[5], v[6]), v[7], "q-" + v[0])
	ok(true, "pictures taken")

func troughs() -> void:
	if not shots_wanted(): await water_work(); return
	g.clear_front(); g.stage = "order"; g.trip = 1.0
	await near_to(Vector3(120, 152, 285), Vector3(108, 62, 238), 50, "tr-wash"); await near_to(Vector3(20, 120, 285), Vector3(100, 42, 240), 58, "tr-side")
	ok(absf(g.shop.brush.position.y - 0.652) < 0.001, "the brush lies in the trough"); g.shop.stir("wash"); ok(g.shop.waters.wash.get_shader_parameter("stirred") == 1.0, "the lye is stirred"); await until(func(): return g.shop.waters.wash.get_shader_parameter("stirred") == 0.0, 8.0); ok(g.shop.waters.wash.get_shader_parameter("stirred") == 0.0, "and comes to rest")
	g.shop.tub.visible = true; await near_to(Shop.WASH + Vector3(0, 154, 41), Shop.WASH + Vector3(0, 66, -2), 48, "tr-lye"); g.shop.tub.visible = false
	await near_to(Vector3(106, 164, 148), Vector3(106, 82, 240), 50, "tr-wet"); await near_to(Vector3(20, 130, 130), Vector3(110, 45, 240), 55, "tr-bench"); await near_to(Vector3(120, 80, 90), Vector3(74, 14, 34), 40, "tr-bucket")
	g.dusk = 1.0; g.shop.tub.visible = true; await pause(1.0); await near_to(Shop.WASH + Vector3(0, 154, 41), Shop.WASH + Vector3(0, 66, -2), 48, "tr-night"); g.shop.tub.visible = false
	ok(true, "pictures taken")

func cases() -> void:
	for i in Shop.CASE.size(): var c := Cases.cell(i); if Cases.under(c.x, c.z) != i: ok(false, "the box of %s is found again" % Shop.CASE[i])
	ok(Cases.under(20, 0) == -1 and Cases.under(-40, -18) == -1, "elsewhere no capital's box is found"); ok(not g.shop.stick.visible, "the great stick of the first game is out of sight")
	for q in [Cases.upper(), Cases.lower()]:
		var a := 0.0
		for b in q: a += b.get_area()
		ok(absf(a / (Cases.W * Cases.D) - 1.0) < 0.03, "the boxes fill the case")
	if not shots_wanted(): return
	g.clear_front(); g.stage = "order"; g.trip = 1.0; await shot("ca-room")
	await near_to(Vector3(234, 167, 22), Vector3(238, 95, -56), 54, "ca-both"); await near_to(Vector3(215, 122, -8), Vector3(228, 92, -42), 45, "ca-stick"); await near_to(Vector3(262, 150, -30), Vector3(262, 112, -82), 45, "ca-galley")
	await near_to(Vector3(205, 95, 40), Vector3(240, 45, -60), 58, "ca-rack"); await near_to(Vector3(196, 150, -45), Vector3(208, 134, -100), 42, "ca-copy")
	g.dusk = 1.0; await pause(1.0); await near_to(Vector3(234, 167, 22), Vector3(238, 95, -56), 54, "ca-night")
	ok(true, "pictures taken")

func house() -> void:
	ok(g.shop.get_node_or_null("x") == null and g.shop.find_children("*", "MeshInstance3D", true, false).size() < 900, "the shop stands, and is not too many pieces to draw"); if not shots_wanted(): return
	g.clear_front(); g.stage = "order"; g.trip = 1.0
	if OS.get_environment("FROM") == "wall":
		await near_to(Vector3(-60, 150, 190), Vector3(-226, 130, 181), 66, "ho-wall"); await near_to(Vector3(-10, 150, 240), Vector3(-226, 120, 120), 62, "ho-wall-far"); return
	await near_to(Vector3(50, 96, 158), Vector3(93, 50, 176), 40, "ho-supper"); await near_to(Vector3(196, 158, 190), Vector3(196, 142, 290), 58, "ho-pegs"); await near_to(Vector3(266, 170, 215), Vector3(264, 160, 284), 60, "ho-back")
	await near_to(Vector3(110, 178, -65), Vector3(110, 166, -140), 62, "ho-front"); g.dusk = 0.0
	var lamp := OmniLight3D.new(); lamp.omni_range = 4.0; lamp.light_energy = 1.6; lamp.position = Vector3(-1.3, 1.9, 0.2); g.add_child(lamp); await near_to(Vector3(-130, 150, -40), Vector3(-222, 122, -58), 55, "ho-coat"); await near_to(Vector3(-160, 55, -40), Vector3(-205, 2, -62), 40, "ho-shoes"); await near_to(Vector3(-70, 100, -20), Vector3(-122, 30, -110), 50, "ho-casks"); await near_to(Vector3(150, 60, -50), Vector3(142, 22, -118), 45, "ho-broom")
	ok(true, "pictures taken")

func stone() -> void:
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true)
	ok(g.shop.quoins.size() == 4 and g.shop.mallet and g.shop.planer and g.shop.shooter and g.shop.page_g.get_node_or_null("flat") != null, "the forme and its tools are on the stone")
	var on := []; for t in [[g.shop.planer, 1.6], [g.shop.shooter, 1.35], [g.shop.mallet, 4.35]]: on.append(absf(t[0].position.y * 100.0 - t[1] - Stone.TOP))
	ok(on.max() < 0.35, "the tools lie on the stone, neither in it nor over it"); ok(absf(g.shop.forme.position.y * 100.0 - Stone.TOP) < 0.01, "and so does the forme")
	if not shots_wanted(): return
	g.clear_front(); g.stage = "order"; g.trip = 1.0; await frames(12)
	for v in [[Vector3(176, 168, 206), Vector3(236, 60, 116), 56, "all"], [Vector3(180, 128, 126), Vector3(208, 80, 122), 46, "left"], [Vector3(268, 124, 176), Vector3(276, 80, 122), 48, "right"], [Vector3(190, 88, 246), Vector3(236, 40, 130), 50, "under"], [Vector3(84, 90, -40), Vector3(80, 14, -126), 44, "blocks"]]: await near_to(v[0], v[1], v[2], "st-" + v[3])
	g.shop.forme.visible = true; await near_to(g.VIEWS.lock[0], g.VIEWS.lock[1], g.VIEWS.lock[2], "st-forme"); g.dusk = 1.0; await pause(1.0); await near_to(Vector3(176, 168, 206), Vector3(236, 60, 116), 56, "st-night")
	ok(true, "pictures taken")

## The press and all that is used at it, seen from near.
func the_press() -> void:
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true)
	if not shots_wanted(): return
	g.clear_front(); g.stage = "order"; g.trip = 1.0; await frames(12); await near_to(g.VIEWS.room[0], g.VIEWS.room[1], g.VIEWS.room[2], "pr-room")
	for v in [[Vector3(196, 150, 176), Vector3(-6, 104, 20), 52, "all"], [Vector3(66, 150, 84), Vector3(0, 128, -6), 50, "screw"], [Vector3(-10, 142, 116), Vector3(-82, 78, 62), 46, "ink"], [Vector3(96, 150, 104), Vector3(10, 86, 84), 50, "bed"], [Vector3(96, 60, 150), Vector3(0, 60, 40), 56, "low"], [Vector3(96, 150, 104), Vector3(10, 80, 184), 50, "paper"]]: await near_to(v[0], v[1], v[2], "pr-" + v[3])
	g.dusk = 1.0; await pause(1.0); await near_to(Vector3(196, 150, 176), Vector3(-6, 104, 20), 52, "pr-night"); ok(true, "pictures taken")

## The forme on the press, as it is seen at each step of the work, by day and once at night.
func pressing() -> void:
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); g.led.parts = g.box.P.keys()
	g.take(g.led.order("weymouth-whale")); await words_done(); g.show_on_forme(true); g.shop.forme.reparent(g.shop.coffin); g.shop.forme.position = Vector3(0, 5.4, 0) * Wood.CM; g.shop.forme.visible = true; await frames(8)
	for v in ["ink", "lay", "pull", "read"]: await near_to(g.VIEWS[v][0], g.VIEWS[v][1], g.VIEWS[v][2], "ps-" + v)
	g.dusk = 1.0; await pause(1.0); await near_to(g.VIEWS.pull[0], g.VIEWS.pull[1], g.VIEWS.pull[2], "ps-late"); await near_to(Vector3(196, 150, 176), Vector3(-6, 104, 20), 52, "ps-night"); ok(true, "pictures taken")

## The knife on the block, and the mallet on the shooting-stick, each held still for a picture.
func at_work() -> void:
	Looks.day = Looks.start(Looks.FIRST); g.led.parts = g.box.P.keys()
	g.take(g.led.order("weymouth-whale")); await words_done(); g.lay_block(); g.stage = "cut"; g.hud.visible = false
	g.knife.rotation = Vector3(-0.5, 0, -0.55); g.knife.position = Vector3(244, 82.6, 124) * Wood.CM; await near_to(Vector3(238, 118, 156), Vector3(241, 82, 121), 46, "wk-knife")
	g.block.visible = false; g.shop.forme.visible = true; g.show_on_forme(true); await frames(8)
	var q: Vector3 = g.at(g.shop.quoins[0]); var back := Vector3(0, 0.34, 0.94).normalized()
	g.shop.shooter.quaternion = Quaternion(Vector3.RIGHT, back); g.shop.shooter.position = (q + Vector3(0, 0.9, 0) + back * 9.8) * Wood.CM; g.shop.mallet.rotation = Vector3(0, PI / 2, 0); g.shop.mallet.position = (q + Vector3(0, 0.9, 0) + back * 25.0) * Wood.CM
	await near_to(g.VIEWS.lock[0], g.VIEWS.lock[1], g.VIEWS.lock[2], "wk-mallet"); ok(true, "pictures taken")

## The sheets are large whatever the size of the cards, and have a size of their own.
func sheets() -> void:
	Engine.time_scale = 4.0; var u: Suite = g.suite; Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); g.led.parts = g.box.P.keys(); await frames(2)
	var tall := func(c: Control) -> float: return c.get_global_rect().size.y * g.hud.scale.x
	var both := func(c: Callable, what: String, least: float) -> void:
		var h := []
		for k in [0.6, 1.0]: u.change("c_size", k); await frames(3); h.append(tall.call(c.call()))
		u.change("c_size", 0.606); await frames(3); ok(h[0] >= h[1] - 1.0 and h[1] > least, "%s is as large beside small cards: %s" % [what, h])
		u.change("c_sheet", 0.6); await frames(3); ok(absf(tall.call(c.call()) / h[0] - 0.6) < 0.03, "and has a size of its own"); u.change("c_sheet", 1.0); await frames(3)
	await pick(["comet", "n-seaman", "love-ballad"]); g.take(g.led.order("comet")); await words_done(); await until(func(): return not g.moving(), 30.0); await pause(1.0)
	var rect := func() -> Control: return g.hud.sheet_rect
	await both.call(rect, "the page on the counter", 500.0); await shot("sh-page"); await frames(2)
	ok(Rect2(0, 0, 1281, 721).encloses(Rect2(g.hud.sheet_rect.get_global_rect().position * g.hud.scale.x, g.hud.sheet_rect.get_global_rect().size * g.hud.scale.x)), "all of it is in the window")
	g.set_quality("clean", 5); g.ink = g.want_ink.duplicate(); g.pressure = g.want_press.duplicate(); g.ink_tex.update(g.map_image(g.ink)); g.press_tex.update(g.map_image(g.pressure)); g.wet_and_shift(g.hud.sheet_rect.material); g.clear_front(); g.go("reading"); await until(func(): return not g.moving(), 30.0)
	await both.call(rect, "the finished sheet", 690.0); await shot("sh-day"); g.dusk = 1.0; await pause(1.0); await shot("sh-night"); g.dusk = 0.0; await pause(1.0)
	g.back_to_orders(); await until(func(): return not g.moving(), 30.0); await pick(["n-seaman", "comet", "love-ballad"]); g.take(g.led.order("n-seaman")); await words_done(); g.tool = "proof"; g.spot = ""; g.choices_again(); await until(func(): return not g.moving(), 30.0); await frames(14)
	var big := func() -> Control: return g.front.find_children("*", "TextureRect", true, false).filter(func(t): return t.is_in_group("proofs") and not t.has_meta("proof") and not t.is_queued_for_deletion())[0]
	await both.call(big, "the proof", 400.0); await shot("sh-proof"); g.enlarge(); await frames(3); await shot("sh-large"); ok(tall.call(g.large.get_child(0)) > 690.0, "and held up it fills the window"); g.put_down()
	g.back_to_orders(); await until(func(): return not g.moving(), 30.0); u.of_cards = true; u.open_up(); await u.see("sheet"); await until(func(): return g.hud.sheet_rect.visible, 30.0); ok(g.hud.sheet_rect.visible and not g.front.visible, "the look panel can hold up a sheet"); await shot("sh-panel")
	u.see("orders"); await frames(3); ok(not g.hud.sheet_rect.visible and g.front.visible, "and put it down"); u.shut(); Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); u.put_away()

## The ray of the sun, what is out of focus, the flames' own clock, and a sheet carried to the press that keeps its colour.
func air() -> void:
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); g.led.parts = g.box.P.keys(); g.dusk = 0.0; await pause(1.0)
	ok(g.plate.veil.visible, "the sun's ray hangs in the air"); Looks.day.dof = 0.0; Looks.day.ray = 0.0; await frames(4); ok(not g.plate.veil.visible, "and costs nothing when there is none"); Looks.day.ray = 0.8
	var w: float = g.plate.wick; await pause(0.5); ok(g.plate.wick > w, "the flames move"); Looks.day.flicker_fast = 0.0; await frames(4); w = g.plate.wick; await pause(0.5); ok(g.plate.wick == w, "as fast as one likes, or not at all"); Looks.day.flicker_fast = 0.5
	g.clear_front(); g.hud.visible = false; await until(func(): return not g.moving(), 30.0)
	g.take(g.led.order("weymouth-whale")); await words_done(); g.stage = "ink"; var m: ShaderMaterial = Wood.mat({shader = preload("res://shaders/sheet.gdshader"), tone = 2.4, ang = 0.9, wob = 0.1, lo = -0.25, side = 0.0, turn = 0.6})
	var s := Wood.plane(g.shop.tympan, Shop.SHEET.x, Shop.SHEET.y, m, 26, -16, -40, 6, true); s.rotation.z = PI; g.hud.visible = false
	if DisplayServer.get_name() == "headless": ok(true, "no pictures"); return
	var was := Vector3.ZERO; var most := 0.0; var jump := 0.0; var a := s.position; var b := Vector3(0, -0.5, -33) * Wood.CM; await near_to(g.VIEWS.lay[0], g.VIEWS.lay[1], g.VIEWS.lay[2], "ai-lay"); g.set_process(false); g.cam.look_at_from_position(g.VIEWS.lay[0] * Wood.CM, g.VIEWS.lay[1] * Wood.CM, Vector3.UP); g.cam.fov = g.VIEWS.lay[2]; g.plate.follow()
	for i in 9:
		s.position = a.lerp(b, i / 8.0); await frames(3); await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); var p := Vector2i(g.cam.unproject_position(s.global_position)); var c := Vector3.ZERO
		for x in 40: for y in 40: var q := im.get_pixel(clampi(p.x - 20 + x, 0, im.get_width() - 1), clampi(p.y - 20 + y, 0, im.get_height() - 1)); c += Vector3(q.r, q.g, q.b) / 1600.0
		print("     ", c); if i > 0: most = maxf(most, (c.normalized() - was.normalized()).length()); jump = maxf(jump, absf(c.length() - was.length()))
		was = c
	ok(most < 0.04 and jump < 0.2, "carried to the press, the sheet keeps its colour: %.3f and %.3f at most from step to step" % [most, jump]); s.visible = false; g.set_process(true)
	for h in [0.0, 1.0]: g.hour = h; g.plate.time_of_day(h); await near_to(g.VIEWS.room[0], g.VIEWS.room[1], g.VIEWS.room[2], "ai-room%d" % h)
	await near_to(Vector3(120, 150, 260), Vector3(260, 110, 130), 60, "ai-beam"); Looks.day.dof = 0.6; await near_to(g.VIEWS.pull[0], g.VIEWS.pull[1], g.VIEWS.pull[2], "ai-dof"); Looks.day.dof = 0.0

## The flames: what the dials of their page do. FL=fire, wide or candle films them, picture after picture.
func contrast(a: Color, b: Color) -> float: var x := a.srgb_to_linear().get_luminance() + 0.05; var y := b.srgb_to_linear().get_luminance() + 0.05; return maxf(x, y) / minf(x, y)
## The printing, filmed: every frame of one part of it, with what the light is doing. Run with --fixed-fps, so that a slow machine films it evenly.
## PART=lockup, ink, pull or hang; LOOK as in flames().
func printing() -> void:
	var part := OS.get_environment("PART"); var look := OS.get_environment("LOOK") if OS.has_environment("LOOK") else Looks.FIRST
	Looks.day = Looks.start(look); Looks.night = Looks.start(look, true); g.suite.opener.modulate.a = 0.0; g.sway_on = false
	if part == "spots":   # a few places looked at closely, SPOTS=name:ex,ey,ez,lx,ly,lz,fov/...
		g.clear_front(); g.hud.visible = false; await pause(1.0); await frames(3)
		if OS.has_environment("NIGHT"): g.dusk = float(OS.get_environment("NIGHT"));   # 1, or part of the way there
		if OS.has_environment("NIGHT"): g.place_camera(0.1, true); await pause(0.5); await frames(3)
		for w in OS.get_environment("SPOTS").split("/"):
			var e := w.get_slice(":", 1).split_floats(","); await near_to(Vector3(e[0], e[1], e[2]), Vector3(e[3], e[4], e[5]), e[6], "sp-" + w.get_slice(":", 0))
		ok(true, "looked at"); return
	if part == "fronts":   # each of the houses by itself, by an even light, and plain beside it
		await devil_night("inflammatory"); var d: Dream = g.dream; g.set_process(false); d.dark.modulate.a = 0.0; d.tick(0.0001, Vector2(480, 270), Vector2(960, 540), false, 0.0); d.him.visible = false; d.told.visible = false; for q in d.find_children("*", "DirectionalLight3D", true, false): q.visible = false
		d.own_light.visible = false; d.own_light.shadow_enabled = false
		for q in d.houses: q[0].visible = false; q[2].visible = false
		Inks.give("street", 1.0); var all_ := []; var t0 := Time.get_ticks_msec()
		for k in Dream.HOUSES.size(): all_.append(d.house(k))
		var own_ := Dream.Pile.new(d.mats); var lt_ := Dream.Pile.new(d.mats); d.own_house(own_, lt_); all_.append(own_.done(d.mats) + lt_.done(d.mats))
		print("  the houses in %d ms" % (Time.get_ticks_msec() - t0))
		for k in all_.size():
			var tri_ := 0; for q in all_[k]: if q[1]: tri_ += q[0].get_faces().size() / 3
			var pl := 0; for q in d.house(mini(k, Dream.HOUSES.size() - 1), true): if q[1]: pl += q[0].get_faces().size() / 3
			var n := d.stand(all_[k], d); n.position = Vector3(1300, 0, 300); var hi: float = 2.6 + (Dream.HOUSES[mini(k, Dream.HOUSES.size() - 1)].f - 1) * 2.2 + 3.2; var c: Camera3D = d.plate.cam
			var sun := OmniLight3D.new(); d.add_child(sun); sun.omni_range = 60; sun.omni_attenuation = 0.3; sun.light_energy = 2.0; sun.light_cull_mask = 1; sun.position = n.position + Vector3(-7, hi, 12)
			c.fov = 88; c.global_position = n.position + Vector3(1.6, hi * 0.42, hi * 0.56); c.look_at(n.position + Vector3(0, hi * 0.46, 0)); Inks.give("way_a", Vector4(sun.position.x, sun.position.y, sun.position.z, 0.6)); await frames(4); await shot("fr-%d" % k)
			if k > 17: c.global_position = n.position + Vector3(1.8, 1.7, 5.4); c.look_at(n.position + Vector3(0, 2.2, 0)); c.fov = 62; await frames(3); await shot("fr-%d-near" % k)
			d.own_light.visible = false; sun.queue_free(); n.queue_free(); print("  %d: %d triangles, plain %d" % [k, tri_, pl])
		ok(true, "seen"); return
	if part == "look":   # along the street, the eyes lifted a little
		await devil_night("inflammatory"); var d: Dream = g.dream; g.set_process(false); d.dark.modulate.a = 0.0; while d.state == "film": d.tick(0.05, Vector2(480, 270), Vector2(960, 540), false, 0.0)
		d.him.visible = false; d.told.visible = false
		for k in 6:
			for j in 60: d.devil_s = -40.0; bot(d)
			d.tick(0.0, Vector2(480, 270), Vector2(960, 540), false, 0.0); d.plate.cam.rotate_object_local(Vector3.RIGHT, 0.28); d.plate.cam.rotate_y([0.0, 0.5, -0.5][k % 3]); await frames(3); await shot("st-%d" % k)
		ok(true, "seen"); return
	if part == "cost": await cost(); return
	if part == "street":   # moments of the dream's film, and of the run
		await devil_night("inflammatory"); var d: Dream = g.dream; g.set_process(false); d.dark.modulate.a = 0.0; var saw := func(nm: String): d.tick(0.0001, Vector2(480, 270), Vector2(960, 540), false, 0.0); await frames(2); await shot(nm)
		for t in [1.0, 3.9, 4.6, 5.0, 5.5, 6.6, 7.1, 7.35]:
			while d.film < t: d.tick(0.025, Vector2(480, 270), Vector2(960, 540), false, 0.0)
			await saw.call("st-%03d" % int(t * 100))
		while d.state == "film": d.tick(0.05, Vector2(480, 270), Vector2(960, 540), false, 0.0)
		for i in 5:
			for j in 100: if d.state == "run": bot(d); d.tick(0.0, Vector2(480, 270), Vector2(960, 540), false, 0.0)
			d.state = "run" if d.state == "run" else d.state; await saw.call("st-9%d0" % i)
			if i in [0, 2]: var y_ := d.yaw; d.yaw += PI; await saw.call("st-9%d1" % i); d.yaw = y_
		ok(true, "seen"); return
	if part == "refuge":   # the quiet, the last stretch, the door, and what is behind the press
		await devil_night("inflammatory"); var d: Dream = g.dream; g.set_process(false); d.dark.modulate.a = 0.0; var go_ := func(dt_: float): d.tick(dt_, Vector2(480, 270), Vector2(960, 540), false, 0.0)
		var only := OS.get_environment("FROM"); if only == "": var o_: Dictionary = g.order.duplicate(); o_.bare = true; d.write_on_walls(await g.page.set_out(o_, {headline = Threshold.WORDS, gist = "", verse = []}, "under", ""), await g.page.set_out(o_, {headline = Threshold.LATER, gist = "", verse = []}, "under", ""))
		while d.state == "film": go_.call(0.05)
		d.told.visible = false
		if only == "":
			g.set_process(false); var eye_: Transform3D = g.plate.cam.global_transform   # the same place as it looks at a run, and as the eye sweeps round
			for q in [["run", eye_.translated(eye_.basis.z * 0.28)], ["turn", eye_ * Transform3D(Basis(Vector3.UP, 0.10), Vector3.ZERO)]]:
				g.plate.eye_was = q[1]; g.plate.sweep(0.05, 1.0); await frames(2); await shot("rf-03-%s" % q[0])
			g.set_process(true)
			for q in [150.0, 170.0, 182.0, 192.0]:
				while d.s < q and d.state == "run": bot(d); go_.call(0.0)
				await frames(2); await shot("rf-1-%d" % int(q))
			ok(true, "seen"); return
		d.told.visible = false; d.s = Dream.LONG + 0.7; d.home(); await until(func(): return d.state == "shop", 10.0); d.dark.modulate.a = 0.0; var r := d.refuge; d.refuge.t = 0.0; await get_tree().create_timer(0.4).timeout
		if only == "press": r.t = Refuge.STIR - 0.3; r.bar_ = 1.0; d.devil.visible = false; r.place(0.0)
		for q in [0.1, 0.8, 1.3, 1.7, 2.2, 3.2, 5.0, 7.0, 8.4] if only == "shop" else [21.3, 21.9, 22.6, 23.3, 24.1, 24.7, 25.3, 25.9, 26.5, 27.2, 28.0, 28.9, 30.0, 31.0, 31.6, 32.5, 33.3, 34.0]:
			while r.t < q: go_.call(0.02)
			await frames(2); await shot("rf-3-%04d" % int(q * 100))
		ok(true, "seen"); return
	if part == "moves":   # the suite for his movement: WHERE=walk goes round him, dream is as it is dreamt; AT=the seconds
		g.clear_front(); g.shape_moves(); await until(func(): return g.studio.ready_ and g.dream.refuge != null, 60.0); var z: MoveSuite = g.studio; g.set_process(false); z.walk = OS.get_environment("WHERE") == "walk"; z.clear_ = OS.get_environment("CLEAR") != "0"; z.way = Vector2(float(OS.get_environment("WAY")) if OS.get_environment("WAY") else 20.0, 10)
		var n_ := 0; z.hidden_ = OS.get_environment("BARE") == "1"; z.panel.visible = not z.hidden_
		for q in OS.get_environment("AT").split(","):
			if q.contains(":"): z.way = Vector2(float(q.get_slice(":", 1)), float(q.get_slice(":", 2))); z.far = float(q.get_slice(":", 3))
			if q.count(":") > 4: for i in 7: for k in Moves.keys: k[Refuge.HOW.find((OS.get_environment("HAND") if OS.get_environment("HAND") else "r") + "xyzhwre"[i])] = float(q.get_slice(":", 4 + i))   # and how the right hand lies
			z.still = true; z.seek(float(q)); z.d.refuge.place(0.0); z.build(); z.drive(0.0); await frames(1); z.drive(0.0); await frames(2); await shot("mv-%02d" % n_); n_ += 1
		ok(true, "seen"); return
	if part == "back":   # the look back at him, at the beginning
		await devil_night("inflammatory"); var d: Dream = g.dream; g.set_process(false); d.dark.modulate.a = 0.0
		for q in [3.9, 4.6, 5.4, 6.2, 6.8, 7.1]:
			while d.film < q: d.tick(0.04, Vector2(480, 270), Vector2(960, 540), false, 0.0)
			await frames(2); await shot("bk-%d" % int(q * 10))
		while d.state == "film": d.tick(0.05, Vector2(480, 270), Vector2(960, 540), false, 0.0)
		ok(true, "seen"); return
	if part == "plan":   # the shop from above, to find where there is room
		g.stage = "order"; g.hud.visible = false
		for q in [Vector3(-150, 0, -70), Vector3(-130, 0, 130), Vector3(60, 0, -70), Vector3(90, 0, 130), Vector3(230, 0, 90)]: await near_to(q + Vector3(0, 214, 1), q, 84, "pl%d_%d" % [int(q.x), int(q.z)])
		ok(true, "seen"); return
	if part == "stock":   # what the shop has, seen in it
		g.set_process(true); g.led.purse = 900; await pick(["b-door", "b-upsidedown"]); g.led.paper = 9; g.led.ink = 6; g.led.gear = ["screw", "loft", "bookpress", "type"]
		for b in ["bkdoor", "comet", "whale", "popballarm", "popbargain", "lovers", "sun", "goatride"]: g.led.shelf[b] = true
		for o in ["n-seaman", "comet", "n-hunt", "murder"]: g.led.promised.append({id = o, due = 3})
		await frames(3)
		if OS.get_environment("FROM") == "near": await near_to(Vector3(262, 128, 200), Vector3(254, 80, 146), 44, "nk-slips"); await near_to(Vector3(-60, 130, 120), Vector3(-166, 80, 14), 62, "nk-press"); await near_to(Vector3(-20, 120, 170), Vector3(-60, 8, 104), 50, "nk-pots"); await near_to(Vector3(130, 120, -10), Vector3(154, 0, -64), 50, "nk-type"); ok(true, "seen"); return
		if OS.get_environment("FROM") == "way":   # the flight into the hearth room and back, from three places
			g.hud.visible = false
			for q in ["order", "by_books"]:
				g.set_view(q); g.trip = 1.0; g.place_camera(0.0, true); await frames(2); g.set_process(false); g.set_view("by_blocks")
				for i in 4: g.trip = 0.2 + i * 0.2; g.place_camera(0.02); g.shut_door(false); g.plate.follow(); await frames(2); await shot("wy-%s%d" % [q, i])
				g.set_process(true)
			ok(true, "seen"); return
		for q in ["order", "by_press", "by_ink", "by_stone", "by_blocks"]:
			if OS.get_environment("FROM") != "" and not q in OS.get_environment("FROM").split(","): continue
			g.hud.visible = false; g.set_view(q); g.trip = 1.0; g.place_camera(0.0, true); await pause(0.6); await frames(3); await shot("sk-" + q)
		ok(true, "seen"); return
	if part == "hearth":   # the room with the fire, from where the player sees it and from nearer
		g.set_process(true); await pick(["b-door", "comet"]); g.led.shelf = {whale = true, comet = true, bkdoor = true, lovers = true}; await frames(3); g.hud.visible = false; g.set_view("by_books"); g.trip = 1.0; g.place_camera(0.0, true)
		if OS.get_environment("FROM") == "night": g.led.used["you"] = g.led.day; g.hour = 1.0; g.dusk = 1.0
		await pause(1.5)
		for q in ["by_books", "by_book", "by_blocks", "hearth"]: if g.VIEWS.has(q): g.set_view(q); g.trip = 1.0; g.place_camera(0.0, true); await pause(0.5); await frames(3); await shot("hr-" + q)
		g.set_process(false)
		for q in [] if OS.get_environment("FROM") != "" else [["window", Vector3(-345, 135, 60), Vector3(-362, 118, 185), 62.0], ["from-door", Vector3(-246, 158, 100), Vector3(-440, 110, 70), 72.0], ["corner", Vector3(-250, 150, -50), Vector3(-430, 105, 150), 70.0], ["table", Vector3(-364, 140, 90), Vector3(-364, 78, 140), 50.0]]:
			await near_to(q[1], q[2], q[3], "hr-" + q[0])
		ok(true, "seen"); return
	if part == "bricks":   # the hearth from near, by day and of an evening
		g.set_process(true); await pick(["b-door", "comet"]); await frames(3); g.hud.visible = false; g.set_view("hearth"); g.trip = 1.0; g.place_camera(0.0, true); await pause(0.8)
		for w in ["day", "eve"]:
			if w == "eve": g.led.used["you"] = g.led.day; g.hour = 1.0; g.dusk = 1.0; g.set_process(true); await pause(1.0)
			for q in [["a", Vector3(-280, 128, 110), Vector3(-455, 92, 46), 60.0], ["b", Vector3(-345, 128, 78), Vector3(-438, 122, 30), 48.0]]: await near_to(q[1], q[2], q[3], "br-%s-%s" % [w, q[0]])
		ok(true, "seen"); return
	if part == "tabs":   # the pages of the counter, each at its place in the shop
		g.set_process(true); g.led.purse = 900; await pick(["b-door", "b-upsidedown", "n-seaman", "comet"]); Looks.in_use.c_size = 0.606; Looks.day.c_size = 0.606; Looks.night.c_size = 0.606; g.hud.fit(); await frames(3)
		for q in OS.get_environment("FROM").split(",") if OS.get_environment("FROM") != "" else ["orders", "book", "box", "shop", "pell", "books"]:
			if q == "stock": g.in_box = "stock"; g.kind = "base"
			if q == "blocks": g.led.shelf = {whale = true, comet = true, bkdoor = true, lovers = true, bkhorns = true, bkfish = true, bkmaypole = true, bktown = true, bkships = true, bkswim = true}; g.kind = "block"; g.piece = "bkmaypole"
			g.open("box" if q in ["stock", "blocks"] else q); g.trip = 1.0; g.place_camera(0.0, true); await pause(1.0); await frames(4); await shot("tb-" + q)
		ok(true, "seen"); return
	if part == "behind":   # looking back on the run
		await devil_night("inflammatory"); var d: Dream = g.dream; g.set_process(false); d.dark.modulate.a = 0.0
		while d.state == "film": d.tick(0.05, Vector2(480, 270), Vector2(960, 540), false, 0.0)
		for i in 60: d.go_on(0.05, Vector2(0, 1)); d.tick(0.0, Vector2(480, 270), Vector2(960, 540), false, 0.0)
		for q in [9.0, 6.0, 4.0, 3.0, 2.2, 1.6]:
			d.devil_s = d.s - q; d.devil_x = d.x * 0.5; d.yaw = d.onward(d.s) + PI
			for i in 12: d.seat_devil(0.05); d.seat_eye(0.05); DreamLook.step("devil", "street", 0.05); await frames(1)
			await shot("bh-%02d" % int(20 - q * 2))
		ok(true, "seen"); return
	if part == "taken":
		await devil_night("inflammatory"); var d: Dream = g.dream; g.set_process(false); d.dark.modulate.a = 0.0
		while d.state == "film": d.tick(0.05, Vector2(480, 270), Vector2(960, 540), false, 0.0)
		for i in 300: if d.state == "run": d.go_on(0.05, Vector2.ZERO); d.tick(0.0, Vector2(480, 270), Vector2(960, 540), false, 0.0)
		var late := OS.get_environment("FROM") == "late"
		if late: d.tick(0.01, Vector2(480, 270), Vector2(960, 540), false, 0.0); d.taken = 2.9; d.devil_s += (d.gap() - 0.85) * signf(d.s - d.devil_s)
		for q in [3.2, 4.2, 5.2, 6.0, 6.8] if late else [0.1, 0.5, 1.2, 2.2]:
			while d.taken < q: d.tick(0.04, Vector2(480, 270), Vector2(960, 540), false, 0.0); await frames(1)
			await shot("tk-%02d" % int(q * 10))
		ok(true, "seen"); return
	if part == "melt":   # the sheet as it lies in the dream
		await g.page.set_out(g.book.orders[0], g.book.orders[0].texts[0], "under", ""); g.straight_to_bed(); await until(func(): return g.get_children().any(func(q): return q is Threshold), 20.0)
		var th: Threshold = g.get_children().filter(func(q): return q is Threshold)[0]; th.hurry = true; await until(func(): return g.dream != null, 90.0); print("BUILT in %.2f s" % th.building); await frames(4); await shot("me-whole"); g.set_process(false); th.clicked.emit(); await until(func(): return float(th.m.get_shader_parameter("tear")) > 0.25, 20.0); await shot("me-torn")
		await until(func(): return float(th.m.get_shader_parameter("tear")) > 0.6, 20.0); await shot("me-torn2"); ok(true, "seen"); return
	if part == "ink":   # the old words turning into the new, large
		await g.page.set_out(g.book.orders[0], g.book.orders[0].texts[0], "under", ""); g.straight_to_bed(); await until(func(): return g.get_children().any(func(q): return q is Threshold), 20.0)
		var th: Threshold = g.get_children().filter(func(q): return q is Threshold)[0]; await until(func(): return th.drops != null, 20.0); th.word.visible = false; get_viewport().disable_3d = true; g.plate.lit_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		th.drops.get_parent().render_target_update_mode = SubViewport.UPDATE_ALWAYS
		for v in [0.06, 0.16, 0.26, 0.34, 0.42, 0.5, 0.58, 0.66, 0.74, 0.82, 0.9, 1.0]:
			th.put(th.full, 1.0); th.m.set_shader_parameter("gloom", 1.0); th.m.set_shader_parameter("melt", v); th.drops.material.set_shader_parameter("melt", v); await frames(3); await shot("ink-%03d" % int(v * 100))
		ok(true, "seen"); return
	if part == "way":   # the way into the dream, from the dark shop to the lane
		await g.page.set_out(g.book.orders[0], g.book.orders[0].texts[0], "under", ""); g.straight_to_bed(); var t0_ := Time.get_ticks_msec()
		for i in 60:
			await until(func(): return g.get_children().any(func(q): return q is Threshold) or g.dream != null, 20.0)
			await get_tree().create_timer(0.7).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + "/wy-%02d.png" % i); print("%d at %d s" % [i, (Time.get_ticks_msec() - t0_) / 1000])
			if g.dream and g.dream.state != "asleep":
				g.set_process(false); for j in 10: g.dream.tick(0.05, Vector2.ZERO, Vector2(960, 540), g.held, 0.0)
				await frames(2)
			if g.dream and g.dream.state == "run": for j in 8: bot(g.dream)
			if g.dream and g.dream.state == "run" and g.dream.walked > 5.0: break
			var th = g.get_children().filter(func(q): return q is Threshold); if g.dream and g.dream.state == "asleep" and th.size(): th[0].clicked.emit()
		ok(g.dream != null and g.dream.state == "run", "seen"); return
	if part == "gait":   # the walk and the run as he will be seen
		g.clear_front(); g.shape_devil(); var z: DevilSuite = g.studio; z.strike("going"); z.set_process(false); z.to_way = Vector2(-62, 4); z.way = z.to_way; z.far = 560.0; z.to_far = 560.0; z.gait.pace = 1.0
		for i in 8: z.gait.haste = 0.0 if i < 4 else 1.0; z._process(1.0 / 6.0); await frames(2); await shot("ga-%02d" % i)
		ok(true, "seen"); return
	if part == "moon":   # the page of his walk, with the moon behind him
		g.clear_front(); g.shape_devil(); var z: DevilSuite = g.studio; z.strike("going"); z.moonlit(); z.set_process(false); z.to_way = Vector2(-10, 8); z.way = z.to_way; z.far = 560.0; z.to_far = 560.0; z.gait.haste = 1.0; z.gait.pace = 1.2; for j in 14: z._process(0.03)
		await frames(3); await shot("mo"); ok(true, "seen"); return
	if part == "round":   # all the way round him, to see that the room holds from every side
		g.clear_front(); g.shape_devil(); var z: DevilSuite = g.studio; z.clay = OS.get_environment("CLAY") == "1"; z.d.mat.set_shader_parameter("clay", 1.0 if z.clay else 0.0)
		for i in 12: z.to_way = Vector2(-90 + i * 30 + 15 * (i % 2), 6); z.way = z.to_way; z.to_far = float(OS.get_environment("FAR")) if OS.get_environment("FAR") else 470.0; z.far = z.to_far; await frames(4); await shot("rd-%02d" % i)
		ok(true, "seen"); return
	if part == "dreams":   # pictures of the suite for the dreams
		g.clear_front(); g.shape_dreams(); await until(func(): return g.studio.ready_, 60.0); var z: DreamSuite = g.studio
		for q in [["street", "Film"], ["face", "Eye"], ["last", "Light"], ["shop", "Light"], ["press", "Colours"]]:
			if not q[0] in OS.get_environment("SCENES").split(","): continue
			z.page = q[1]; z.go(q[0]); await frames({street = 12, face = 12, last = 24, shop = 30, press = 24}[q[0]]); await shot("ds-" + q[0])
		for n in DreamLook.ENDING: if n in OS.get_environment("SCENES"): z.go("press"); z.turn_page(n); await frames(40 if n == "Trip" else 75); await shot("ds-" + n); return
		if not "zz" in OS.get_environment("SCENES"): return
		z.go("street"); z.page = "Colours"; z.change("pale", Color("e0a060")); z.change("deep_", Color("101a30")); z.change("tint", 0.8); z.change("mist_", Color("805040")); z.change("mist", 0.8); z.change("ghost", 1.0); z.change("wave", 3.0); z.behind = true; z.build(); await frames(12); await shot("ds-zz"); return
	if part == "studio":
		g.clear_front(); g.shape_devil(); var z: DevilSuite = g.studio; await pause(1.5); await frames(3); await shot("st-cut")
		z.lay(); await pause(2.5); await frames(3); await shot("st-laid"); z.lay(); z.page = "Hide"; z.beside.visible = true; z.strike("rear"); z.to_way = Vector2(-40, 6); z.to_mid = Vector3(0, 115, 12); z.to_far = 520.0; await pause(2.5); await frames(3); await shot("st-rear"); ok(true, "seen"); return
	if part == "devil":   # the Devil by himself, by the light of the workshop at night. SPOTS=name:pose,which way he faces,ex,ey,ez,lx,ly,lz,fov/...
		g.clear_front(); g.hud.visible = false; await pause(0.6); g.dusk = 1.0; g.place_camera(0.1, true); await pause(0.4); await devil_shots(); return
	if part == "panel":   # the page that rules the colour of the light, and the shaders seen only at work
		await pick(["n-seaman", "comet", "love-ballad"]); for n in ["carved", "block", "forme", "sort"]: var mi := MeshInstance3D.new(); mi.mesh = BoxMesh.new(); mi.scale = Vector3.ONE * 0.12; mi.position = Vector3(2.2 + 0.2 * ["carved", "block", "forme", "sort"].find(n), 1.0, 1.0); mi.layers = 2; var mt := ShaderMaterial.new(); mt.shader = load("res://shaders/%s.gdshader" % n); mi.material_override = mt; g.shop.add_child(mi)
		g.suite.open_up(); g.suite.page = "Tints"; g.suite.build(); await pause(1.0); await frames(4); await shot("tints"); ok(true, "seen"); return
	if part == "down":   # the sheets come off the line as one walks back to the counter
		g.order = g.led.order("weymouth-whale"); g.text = g.order.texts[0]; g.set_quality("clean", 5); g.ink = g.want_ink.duplicate(); g.pressure = g.want_press.duplicate(); g.art_tex = await g.page.set_out(g.order, g.text, "top", "scrolls"); g.clear_front(); g.hud.sheet_rect.visible = false
		Engine.time_scale = 6.0; g.hang_up(); g.set_view("hanging"); await pause(5.0); Engine.time_scale = 1.0; reel = part; reel_n = 0; var tack: Signal = get_tree().process_frame if DisplayServer.get_name() == "headless" else RenderingServer.frame_post_draw; tack.connect(roll_film)
		g.back_to_orders(); await pause(3.4); tack.disconnect(roll_film); ok(reel_n > 20, "%d frames" % reel_n); return
	if part == "cut":
		await pick(["weymouth-whale"]); g.led.promise("weymouth-whale"); g.take(g.led.order("weymouth-whale")); await words_done(); await pause(0.5); var tock: Signal = get_tree().process_frame if DisplayServer.get_name() == "headless" else RenderingServer.frame_post_draw
		Engine.time_scale = 1.0; reel = part; reel_n = 0; tock.connect(roll_film); g.begin_cut(); await until(func(): return g.stage == "cut", 200.0); await until(func(): return not g.moving(), 200.0)
		while g.stage == "cut" and g.cuts < 5: await frames(1); if not g.busy: g.carve(); if g.cuts == 1: g.next_cut = true
		await until(func(): return g.view == "lock", 200.0); await pause(0.8); tock.disconnect(roll_film); ok(reel_n > 20, "%d frames" % reel_n); return
	await pick(["n-seaman"]); g.led.promise("n-seaman"); g.take(g.led.order("n-seaman")); await until(func(): return g.ready_for == g.setting_out, 200.0); await pause(0.5); g.clear_front()
	if part != "lockup": g.rng.seed = 4; g.sorts.show_rows(Pieces.ROWS); g.shop.forme.visible = true; g.shop.forme.reparent(g.shop.coffin); g.shop.forme.rotation = Vector3.ZERO; g.shop.forme.position = Vector3(0, 5.4, 0) * Wood.CM; g.go("inking"); g.set_quality("clean", 5); await until(func(): return not g.moving(), 200.0)
	if part in ["pull", "hang", "fly"]: Engine.time_scale = 6.0; g.ink_up(); g.show_skip(); Engine.time_scale = 6.0; await until(func(): return g.stage == "pulling" and not g.busy, 300.0); Engine.time_scale = 1.0; await pause(1.5)
	if part == "fly": g.do_pull(); Engine.time_scale = 6.0; await until(func(): return g.stage == "reading", 300.0); Engine.time_scale = 1.0
	if part == "hang": g.do_pull(); Engine.time_scale = 6.0; await until(func(): return g.stage == "reading", 300.0); Engine.time_scale = 1.0; await pause(1.5)
	Engine.time_scale = 1.0; reel = part; reel_n = 0; var tick: Signal = get_tree().process_frame if DisplayServer.get_name() == "headless" else RenderingServer.frame_post_draw; tick.connect(roll_film)
	match part:
		"lockup": g.into_forme(); await until(func(): return g.stage == "inking" and not g.busy, 500.0); await pause(0.6)
		"ink": await pause(0.3); g.ink_up(); await until(func(): return g.stage == "pulling" and not g.busy, 500.0); await pause(0.6)
		"pull": g.do_pull(); await until(func(): return g.stage == "reading", 500.0); await pause(0.8)
		"fly": await until(func(): return g.in_hand_ == 1.0, 100.0); await pause(0.5); g.go("hanging"); await pause(4.8)
		"hang": g.go("hanging"); await pause(4.4)
	tick.disconnect(roll_film); ok(reel_n > 20, "%d frames of %s" % [reel_n, part])
var reel := ""; var reel_n := 0
## Nothing in the printing may flash, flicker or change its light by itself.
## The cutting of a block: set down, knife along the drawing, gouge through the waste, and nothing left lying about.
func cutting() -> void:
	await pick(["weymouth-whale"]); g.led.promise("weymouth-whale"); g.take(g.led.order("weymouth-whale")); await words_done(); Engine.time_scale = 1.0; g.begin_cut(); await until(func(): return g.stage == "cut")
	ok(g.block.position.y > 0.85, "the block comes from above"); await until(func(): return not g.setting_down.is_running() and not g.moving()); ok(g.block.position.is_equal_approx(g.BLOCK_AT * Wood.CM) and g.block.quaternion.is_equal_approx(Quaternion()), "and lies flat on the stone")
	var own := {}; for q in g.part_of(0): own[q] = true
	var ways: Array = g.edges_in(own); ok(ways.size() > 0 and ways.all(func(w): return Array(w).all(func(p): return not g.stays(Vector2i(p)))), "the knife goes beside the lines, never into them")
	ok(range(5).reduce(func(a, k): return a + g.part_of(k).size(), 0) == g.MAP * g.MAP, "the five parts make the whole block"); var t0: float = g.clock; g.carve(); await until(func(): return g.cuts == 1); var took: float = (g.clock - t0) / Engine.time_scale; ok(took < 3.2, "a mark takes %.1f s" % took)
	ok(own.keys().all(func(q): return g.cut_img.get_pixel(q.x, q.y).r > 0.9), "all of the first part is cut"); ok(g.cut_img.get_pixel(120, 120).r < 0.1, "and nothing of the last"); await pause(0.9); ok(g.litter.size() > 8 and g.litter.all(func(c): return c.position.y > 0.79 and c.position.y < 0.86), "the shavings lie about")
	ok(g.gouge.position.distance_to(g.GOUGE * Wood.CM) < 0.001 and g.knife.position.distance_to(g.KNIFE * Wood.CM) < 0.001, "the tools are laid by"); var left: Array = g.litter
	Engine.time_scale = 4.0
	while g.cuts < 5: await frames(1); if not g.busy: g.carve()
	await until(func(): return g.view == "lock"); ok(g.litter.is_empty(), "and are blown off at the end"); ok(g.block.position.y > 0.79, "the block goes on to the forme"); Engine.time_scale = 1.0
func steady() -> void:
	# carried: no hard shadow on the way, the old one back at the end, everything set down where it belongs
	var f: Node3D = g.shop.forme; f.visible = true; var hard := func(n: Node3D) -> Array: return n.find_children("*", "GeometryInstance3D", true, false).map(func(q): return q.cast_shadow)
	var had: Array = hard.call(f); var was_at: Transform3D = f.transform; var home_: Node = f.get_parent(); Engine.time_scale = 4.0; var there := [false]; var go := func(): await g.to_press(); there[0] = true
	go.call(); await until(func(): return g.watched == f); ok(hard.call(f).all(func(q): return q == 0), "what is carried throws no hard shadow"); await until(func(): return there[0]); await frames(3)
	ok(hard.call(f) == had, "at rest it has its own shadow again"); ok(f.get_parent() == g.shop.coffin and f.position.is_equal_approx(Vector3(0, 0.054, 0)) and f.rotation.is_zero_approx(), "the forme lies flat in the press"); ok(g.watched == null, "and the eye lets it go")
	f.reparent(home_); f.transform = was_at
	var on := Vector3(240, 91.6, 106); await g.blow(on, Vector3.DOWN, Vector3.BACK, 0.5); var m: Node3D = g.shop.mallet; ok(absf(m.basis.x.normalized().y) > 0.9, "the mallet strikes with its face, not its side: %s" % m.basis.x); g.mallet_tw.kill(); m.position = Stone.MALLET * Wood.CM; m.rotation = Vector3.ZERO; Engine.time_scale = 1.0
	var press: Vector3 = g.VIEWS.inking[3]; for k in ["lay", "pulling", "bite", "reading"]: ok(g.VIEWS[k][3] == press, "one candle by the press: " + k)
	ok(g.VIEWS.lock[3] == g.VIEWS.compose[3] and g.VIEWS.lock[3].y > 140.0, "one by the stone, above the tools")
	for t in [g.shop.mallet, g.shop.planer, g.shop.shooter, g.knife]: ok(t.find_children("*", "MeshInstance3D", true, false).any(func(m): return m.material_override is ShaderMaterial and m.material_override.get_shader_parameter("carried") == 1.0), "a tool keeps its colour in the sun")
	var over := func() -> float: return g.shop.tympan.to_local(g.shop.frisket.to_global(Vector3(0, 0, 0.5))).y
	g.shop.open_frisket(0.05); ok(over.call() < -0.02, "the frisket turns on the side of the sheet"); g.shop.open_frisket(0.5); ok(over.call() < -0.2, "and never through the tympan"); g.shop.open_frisket(1.0)
	await pick(["n-seaman"]); g.led.promise("n-seaman"); g.take(g.led.order("n-seaman")); await until(func(): return g.ready_for == g.setting_out, 100.0); g.clear_front()
	var hour: float = g.hour; var near_: float = 1.0; g.shop.forme.visible = true; g.go("inking"); g.set_quality("clean", 5); await until(func(): return not g.moving()); await pause(2.0); Engine.time_scale = 1.0; g.ink_up()
	await until(func(): return g.sheet != null, 60.0); var start: Vector3 = g.sheet.global_position; ok(start.distance_to(g.shop.top_blank.global_position) < 0.25, "the sheet comes off the heap"); var behind := false; var worst := 0.0; var was: Vector3 = start
	while g.stage == "inking":
		await frames(1); var p: Vector3 = g.shop.tympan.to_local(g.sheet.global_position); if absf(p.x) < 0.42 and p.z < 0.0 and p.y > 0.0 and p.y < 0.15: behind = true
		near_ = minf(near_, g.close_up_)
	ok(not behind, "and round the front of the tympan"); for q in [0.1, 0.4, 0.7]: Motion.bend(g.sheet, 34, 45, 3.6, 7.0 * q, 1.7, q * 11.0); ok(Array(g.sheet.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]).all(func(p): return p.y > -0.0005), "a bent sheet never goes into what is behind it")
	Motion.bend(g.sheet, 34, 45); g.do_pull(); await until(func(): near_ = minf(near_, g.close_up_); return g.stage == "reading", 60.0)
	ok(near_ > 0.95, "grain and glow stay as they are all through"); ok(g.hour == hour, "the sun stands still while one works"); ok(g.in_hand_ < 0.5 and g.sheet.visible and g.hud.sheet_rect.modulate.a == 0.0, "the sheet itself is on its way to you"); await until(func(): return g.in_hand_ > 0.95, 20.0); var r: Rect2 = g.hud.sheet_at_now(); await until(func(): return g.in_hand_ == 1.0, 20.0); ok(r.get_center().distance_to(g.hud.sheet_at_now().get_center()) < 12.0 and absf(r.size.y - g.hud.sheet_at_now().size.y) < 24.0, "and becomes the one you read, where that one stands: %s %s" % [r, g.hud.sheet_at_now()]); ok(g.hud.sheet_rect.modulate.a == 1.0 and not g.sheet.visible, "with nothing left behind"); ok(absf(g.hud.sheet_rect.size.y - g.hud.tallest(true)) < 2.0, "and is there, at its full size")
	# sent to the line while the sheet is still in the air
	g.sheet.visible = true; g.into_hand(); await until(func(): return g.in_hand_ > 0.3); var air: Vector3 = g.sheet.global_position; var paper: Node3D = g.sheet
	g.go("hanging"); ok(g.in_hand_ == 1.0 and not paper.visible and g.hud.sheet_rect.modulate.a == 1.0, "a flight broken off leaves nothing half done"); ok(g.from_hand.origin.distance_to(air) < 0.15, "and the sheet goes on from where it was"); await frames(2); ok(g.shop.line_g.get_children().filter(func(q): return q.has_meta("run")).slice(1).all(func(q): return not q.visible or q.position.y < 1.2), "no copy is seen on the line before it is lifted there")
	await pause(5.0); var run: Array = g.shop.line_g.get_children().filter(func(q): return q.has_meta("run")); ok(run.size() == 6 and run.all(func(q): return q.material_override.get_shader_parameter("lot") == 0.2), "one run, all on one paper"); ok(run.all(func(q): var c: Vector3 = q.transform * Motion.cord(45); var k := 2.08 + absf(c.x - 0.5) * (0.06 / 2.88 if c.x > 0.5 else 0.05 / 2.8); return absf(c.y - k) < 0.003 and absf(c.z - 1.9) < 0.003), "every sheet hangs on the cord itself")
	ok(run.all(func(q): var v: Array = Array(q.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]); return v.any(func(p): return p.y < -0.011) and v.reduce(func(a, p): return minf(a, p.z), 1.0) < Motion.cord(45).z - 0.005), "its head laid over it, and down behind"); ok(g.hour == hour, "the sun waits for the counter")
	g.go("order"); await until(func(): return g.hour > 0.99, 60.0); ok(g.hour > 0.99, "and then goes on")
func roll_film() -> void:
	var L: OmniLight3D = g.light
	print("REEL %s %d t=%.2f stage=%s view=%s trip=%.2f lamp=%s e=%.3f hour=%.2f close=%.2f gloom=%.2f push=%.2f" % [reel, reel_n, reel_n / 10.0, g.stage, g.view, g.trip, (L.position * 100.0).round(), L.light_energy, g.hour, g.close_up_, g.gloom, g.push])
	if DisplayServer.get_name() != "headless": get_viewport().get_texture().get_image().save_jpg("%s/reel-%s-%03d.jpg" % [out, reel, reel_n], 0.9)
	reel_n += 1

func flames() -> void:
	if OS.has_environment("SNUFF"):   # the last candle going out, step by step; SNUFF=x,y,z,x,y,z,fov/... tries other places for the eye
		Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); g.clear_front(); g.suite.opener.modulate.a = 0.0; g.dusk = 1.0; g.hud.visible = false; await pause(1.0); await frames(3); g.set_process(false); g.plate.last_light = g.shop.flames[2].global_position; var n := 0
		for w in OS.get_environment("SNUFF").split("/"):
			var e := w.split_floats(","); var V: Array = [Vector3(e[0], e[1], e[2]), Vector3(e[3], e[4], e[5]), e[6]] if e.size() == 7 else g.VIEWS.room
			g.cam.look_at_from_position(V[0] * Wood.CM, V[1] * Wood.CM, Vector3.UP); g.cam.fov = V[2]; g.plate.follow(); n += 1
			for q in [0.1, 0.6, 1.0] if e.size() < 7 else [0.2]: g.shop.flames[2].visible = q == 0.0; g.close_in(q); g.plate.air(Looks.blur, g.focus, false); await frames(2); await shot("snuff%d-%d" % [n, int(q * 10)])
		ok(true, "snuffed"); return
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true); g.clear_front(); g.suite.opener.modulate.a = 0.0; g.dusk = 0.0; await pause(1.0); await frames(4)
	var c: Node3D = g.shop.flames[2]; ok(g.shop.flames.size() == 5 and g.shop.fire.size() == 1, "five candles and a fire"); ok(Looks.DIALS.filter(func(q): return q[0] == "Flames").size() == 13, "the flames have a page of their own"); ok(Looks.start(Looks.FIRST).has("ember") and Looks.start(Looks.FIRST).has("ember_hot"), "the embers have colours of their own"); var old := Looks.start(Looks.FIRST, true); Looks.take(old, {wood_lit = "f9fbfb", flame = "f9fbfb"}); ok(old.ember.s > 0.5, "older settings keep red embers")
	Looks.day.fl_ghost = 0.9; await frames(3); ok(Looks.last.fl_ghost == 0.9, "the ghosting slider is heard"); Looks.day.fl_ghost = Looks.start(Looks.FIRST).fl_ghost
	ok(g.shop.fire[0].visible, "the fire burns by day"); g.candle = 0.0; await frames(3); ok(not g.shop.fire[0].visible, "banked, only the embers are left"); g.candle = 1.0; await frames(3)
	g.dusk = 1.0; g.place_camera(0.1, true); var since := Time.get_ticks_msec(); var slow_ := Engine.time_scale; g.put_out(); await until(func(): return g.plate.closing > 0.5, 20.0); var tip: Vector3 = g.red.material.get_shader_parameter("candle"); ok(tip.is_equal_approx(Looks.filmed(Looks.night.flame)) and tip.z > 0.4, "the wick keeps the candle's colour, it does not turn red: %s" % tip); ok(g.snuffed and not g.shop.flames[g.LAST].visible and g.red.visible, "the last candle is out, and the dark comes in on it"); await until(func(): return g.night_ != null and g.night_.color.a > 0.99, 20.0); ok(true, "all is dark after %d ms at %s times the pace" % [Time.get_ticks_msec() - since, slow_])
	await until(func(): return not g.snuffed, 20.0); ok(g.plate.closing == 0.0 and not g.red.visible, "and nothing of it is left for the morning"); g.darken(0.0, 0.01); g.candle = 1.0; g.dusk = 0.0; await pause(0.3); await frames(3)
	var part := OS.get_environment("FL"); var at: Vector3 = c.global_position / Wood.CM; if DisplayServer.get_name() == "headless": return
	if part == "": part = "fire"
	var night := part in ["candle", "dusk", "back"] and not OS.has_environment("DAYTIME"); g.dusk = 1.0 if night else 0.0;
	if OS.has_environment("LOOK"): Looks.day = Looks.start(OS.get_environment("LOOK")); Looks.night = Looks.start(OS.get_environment("LOOK"), true)
	if part == "dusk": g.view = "hearth"; g.place_camera(0.1, true)
	if OS.has_environment("HALF"): g.dusk = 0.5; g.place_camera(0.1, true)
	Looks.day.flicker_fast = 0.0; Looks.night.flicker_fast = 0.0; await pause(1.0); await frames(4); g.hud.visible = false; g.set_process(false)
	var v: Array = [at + Vector3(48, 9, 26), at + Vector3(0, -2, 0), 34.0] if part == "candle" else [Vector3(-318, 96, 60), Vector3(-455, 62, 43), 34.0] if part == "fire" else [g.VIEWS.order[0], g.VIEWS.order[1], g.VIEWS.order[2]] if part == "back" else [g.VIEWS.hearth[0], g.VIEWS.hearth[1], g.VIEWS.hearth[2]]
	g.cam.look_at_from_position(v[0] * Wood.CM, v[1] * Wood.CM, Vector3.UP); g.cam.fov = v[2]; if part in ["fire", "wide", "dusk"]: g.light.position = g.VIEWS.hearth[3] * Wood.CM
	g.plate.follow(); g.plate.air(Looks.blur if part == "back" else 0.0, g.focus if part == "back" else v[1] * Wood.CM, false); await frames(2)
	for i in int(OS.get_environment("FN")) if OS.has_environment("FN") else 48: g.plate.wick += 0.12; Inks.give("wick", g.plate.wick); await frames(1); await shot("film-%s%02d" % [part, i])
	ok(true, "filmed")

func building() -> void:
	if OS.get_environment("FL") == "door":   # shut and half open, seen from the shop
		g.clear_front(); await pause(0.5)
		for q in [1.0, 0.5]:
			g.dusk = q; g.place_camera(0.1, true); await frames(3); g.set_process(false); g.light.light_energy = 2.0; g.light.position = Vector3(-80, 150, 150) * Wood.CM; await near_to(Vector3(-60, 130, 120), Vector3(-240, 95, 100), 55, "bd-door%d" % int(q * 10)); g.set_process(true)
		ok(true, "door"); return
	if OS.get_environment("FL") == "broom": Looks.day = Looks.start(Looks.FIRST); g.clear_front(); await pause(1.0); await near_to(Vector3(70, 150, 40), Vector3(36, 95, -140), 60, "bd-broom"); await near_to(Vector3(-20, 170, -20), Vector3(33, 90, -130), 60, "bd-broom2"); ok(true, "broom"); return
	Looks.day = Looks.start(Looks.FIRST); Looks.night = Looks.start(Looks.FIRST, true)   # whatever an earlier run has kept
	ok(g.shop.fire.size() == 1 and g.plate.hearth != null, "a fire is laid in the hearth"); ok(Traces.WALL.all(func(a): return a[0] > 220 or a[1] < 120), "no sheet is nailed over the door")
	g.candle = 1.0; g.place_camera(0.1, true); ok(g.plate.burning > 0.95, "the fire burns by day"); ok(g.ajar == 1.0, "the door stands open by day"); g.candle = 0.0; g.place_camera(0.1, true); ok(g.plate.burning < 0.12, "banked for the night"); g.candle = 1.0; g.dusk = 1.0; g.place_camera(0.1, true); await frames(2); ok(g.plate.burning < 0.21 and not g.shop.fire[0].visible, "in the evening only embers glow"); ok(g.ajar == 0.0 and absf(g.shop.door.rotation.y - PI * 1.5) < 0.01, "and the door is shut on them"); ok(g.shop.door.find_children("*", "MeshInstance3D", true, false).any(func(m): return m.layers == 1), "and what it is seen by swings with it"); g.dusk = 0.0; g.place_camera(0.1, true)
	g.lesson = false; g.busy = false; g.go("order"); await until(func(): return not g.moving(), 20.0); await pause(1.2); g.mouse = g.cam.unproject_position(House.LEAF * Wood.CM); ok(g.over_leaf(), "the sheet on the wall can be pointed at"); g.press_order(false); ok(g.stage == "leaf", "and looked at")
	await until(func(): return not g.moving(), 20.0); await pause(1.5); ok(g.cam.unproject_position((House.LEAF + Vector3(0, 13, 0)) * Wood.CM).y > 0, "all of it is in sight"); await shot("ro-leaf")
	g.go("order"); await until(func(): return not g.moving(), 20.0); ok(g.stage == "order" and g.front.get_child_count() > 0, "and back to the orders")
	if not shots_wanted(): return
	g.clear_front(); g.trip = 1.0; g.place_camera(0.1, true); g.plate.follow(); await frames(5); await shot("ro-counter")
	await near_to(Vector3(-280, 128, 110), Vector3(-455, 92, 46), 60, "ro-hearth"); await near_to(Vector3(-110, 160, 185), Vector3(-330, 100, 72), 60, "ro-door"); await near_to(Vector3(170, 175, 60), Vector3(180, 135, -140), 72, "ro-window")
	await near_to(Vector3(150, 175, 60), Vector3(20, 60, 290), 75, "ro-street"); await near_to(Vector3(-40, 165, 150), Vector3(-180, 70, 260), 62, "ro-wash")
	if OS.get_cmdline_user_args().size() > 3: return
	g.dusk = 1.0; g.place_camera(0.1, true); g.plate.follow(); await frames(5); await shot("ro-night"); g.dusk = 0.0; g.place_camera(0.1, true)

## The Devil and the suite he is shaped in.
func devil_suite() -> void:
	var z: DevilSuite; g.shape_devil(); z = g.studio; await frames(3); var d := z.d; d.shape = Devil.made(); var at := func(k: String) -> Vector3: return d.skel.get_bone_pose_position(d.bone[k])
	ok(is_instance_valid(z) and not g.shop.visible and not g.hud.visible, "the Devil stands in a room of his own"); ok(d.skel.get_bone_count() == Devil.bones.size() and Devil.skin_mesh.surface_get_array_len(0) > 50000, "he has his bones and his skin")
	for n in DevilSuite.PAGES:
		z.page = n; z.build(); await frames(2); var m: Control = z.panel.get_child(0); ok(m.get_combined_minimum_size().x <= Suite.WIDE and m.get_combined_minimum_size().y <= 720, "the page %s fits: %s" % [n, m.get_combined_minimum_size()])
	for k in Devil.POSES:
		z.strike(k); await frames(1); var p: Dictionary = Devil.POSES[k]; ok(at.call("footL").distance_to(p.foot_l[0]) < 1.0 and at.call("footR").distance_to(p.foot_r[0]) < 1.0, "his feet are where the pose %s puts them" % k)
		var fine := true
		for i in d.skel.get_bone_count(): var t := d.skel.get_bone_pose(i); fine = fine and t.is_finite() and t.origin.length() < 400.0
		ok(fine, "and nothing of him is lost")
	z.strike("cut"); var long: float = at.call("armL").distance_to(at.call("foreL")); z.page = "Limbs"; z.build(); var by := func(k: String): return z.body.find_children("*", "HSlider", true, false).filter(func(c): return c.get_meta("key") == k)[0]
	by.call("arm").value = 1.3; await frames(1); ok(absf(at.call("armL").distance_to(at.call("foreL")) - long * 1.3 / Devil.made().arm) < 0.5, "a slider makes his arm longer"); ok(absf(d.skel.get_bone_pose_scale(d.bone.handL).x - Devil.made().hand) < 0.02, "and leaves the hand as it was")
	var kept_ := z.pack(); z.back(); ok(is_equal_approx(d.shape.arm, Devil.made().arm), "Undo brings the arm back"); z.paste(kept_); ok(absf(d.shape.arm - 1.3) < 0.01, "copied settings can be pasted"); var before := z.pack(); z.paste("{\"day\": {\"wear\": 1.0}, \"night\": {\"wear\": 1.0}}"); ok(z.pack() == before, "the shop's settings are not taken for his")
	z.page_back(); ok(is_equal_approx(d.shape.arm, Devil.made().arm), "a page can be put back as it began")
	for hs_ in [0.0, 1.0]:   # a foot on the ground goes back as fast as he goes forward; no toe goes through the floor; and nothing jumps from one moment to the next
		var slip_ := 0.0; var low := 9.0; var jump := 0.0; var last_ := Devil.step(-0.005, hs_, d.shape)
		for i in 200:
			var k: float = i * 0.005; var w := Devil.step(k, hs_, d.shape); var t: float = k / Devil.rests(hs_)
			if t > 0.06 and t < 0.68: slip_ = maxf(slip_, absf((last_.foot_l[0].z - w.foot_l[0].z) - 0.005 * Devil.stride(Devil.HIGH, hs_, d.shape)))
			for f in [w.foot_l, w.foot_r]: low = minf(low, f[0].y - 27.0 * d.shape.foot * sin(maxf(f[2], 0.0)))
			for q in w: for e in (range(3) if w[q] is Array and q != "plume" else [0]):
				var was_ = last_[q][e] if w[q] is Array else last_[q]; var now_ = w[q][e] if w[q] is Array else w[q]
				jump = maxf(jump, now_.distance_to(was_) if now_ is Vector3 else absf(now_ - was_))
			last_ = w
		ok(slip_ < 0.05, "his feet do not slide (haste %s): %s" % [hs_, slip_]); ok(low > 5.0, "nor go through the floor: %s" % low); ok(jump < 6.0, "and he moves without a jerk: %s" % jump)
	z.strike("going"); z.gait.pace = 1.0; await frames(3); ok(z.page == "Walk" and z.floor_.position.z < 0.0, "the floor goes by under him")
	z.to_far = 760.0; z.far = 760.0; await frames(1); var corner := 0.0
	for q in [Vector3(430, 500, 430), Vector3(-430, 500, 430), Vector3(430, 500, -430), Vector3(-430, 500, -430)]: corner = maxf(corner, g.cam.global_position.distance_to(DevilSuite.AWAY + q * Wood.CM))
	ok(z.stage.global_position.length() > 100.0 and g.plate.flame.global_position.distance_to(z.stage.global_position) < 6.0, "his room is far from the shop's fire, and has the candle in it")
	for c in [g.plate.cam, g.plate.lit_cam]: ok(c.far > corner, "from as far back as one can go every corner of the room is still seen: %s of %s" % [corner, c.far])
	z.close(); await frames(3); ok(g.studio == null and g.shop.visible and g.hud.visible and g.is_processing() and is_equal_approx(g.plate.cam.far, 12.0), "and the shop is as it was")

func devil_shots() -> void:
	var d := Devil.new(); g.add_child(d); d.position = Vector3(0, 0, 0)
	if not OS.has_environment("INSHOP"):
		g.shop.visible = false; var j := Joiner.new(g); var floor_ := Wood.mat({tone = 0.7, wob = 0.5, lo = 0.2, side = 0.2, deep = 0.7, wood = true}); var wall_ := Wood.mat({tone = 0.9, wob = 0.22, lo = 0.0, side = 0.16, deep = 0.46, cracks = 0.2, loose = 1.5, smoke = 0.26})
		for i in 26: j.timber(floor_, Vector3(27.5, 3, 700), Vector3(-350 + i * 28, -1.6, 0), {seed = i * 3.0})
		j.done(); var b := BoxMesh.new(); b.size = Vector3(9, 5, 0.1); Wood.add(g, b, wall_, Vector3(0, 250, -230))
	for l in g.plate.get_children(): if l is Light3D and l != g.plate.flame: l.visible = false
	for w in OS.get_environment("SPOTS").split("/"):
		var e := w.get_slice(":", 1).split(","); d.pose(Devil.POSES[e[0]]); d.rotation.y = deg_to_rad(float(e[1])); var f := func(i: int) -> Vector3: return Vector3(float(e[i]), float(e[i + 1]), float(e[i + 2]))
		if OS.has_environment("INSHOP"): var at_ := OS.get_environment("INSHOP").split_floats(","); d.position = Vector3(at_[0], at_[1], at_[2])
		else: g.plate.flame.position = Vector3(-1.5, 2.1, 2.3); g.plate.flame.omni_range = 9.0
		await near_to(f.call(2), f.call(5), float(e[8]), "sp-" + w.get_slice(":", 0))
	ok(true, "looked at")

func shots_wanted() -> bool: return DisplayServer.get_name() != "headless"
## The two steps done in the troughs still work: paper drawn through the water, ink brushed off the forme.
func water_work() -> void:
	var bare := Node3D.new(); g.add_child(bare); var jk := Joiner.new(bare); jk.leg(g.shop.oak_v, g.shop.oak, Vector3.ZERO, 70.6, 6.6, Vector3(1, 0, 1)); jk.apron(g.shop.oak, 76.0, 11.0, 2.6, Vector3(0, 70.6, 0)); jk.done()
	var box_ := AABB(); var first_ := true
	for m: MeshInstance3D in bare.find_children("*", "MeshInstance3D", true, false):
		var b_: AABB = bare.global_transform.affine_inverse() * m.global_transform * m.get_aabb(); box_ = b_ if first_ else box_.merge(b_); first_ = false
	ok(absf(box_.position.y) < 0.004 and absf(box_.end.y - 0.706) < 0.006 and absf(box_.size.x - 0.76) < 0.01, "a joined leg stands on the floor and reaches the top, and the rail is as long as asked: %s" % box_); bare.queue_free()
	var stage_: String = g.stage; g.stage = "pulling"; g.run = 10.0; g.pull = g.bite() + 0.25
	for i in 90: g.give(1.0 / 60.0)
	ok(g.force() > 0.9 and g.shop.head.position.y > 0.006 and g.shop.cheeks[0].rotation.z > 0.002 and g.shop.cheeks[1].rotation.z < -0.002, "under the pull the head is thrust up and the cheeks lean apart: %.4f" % g.shop.head.position.y)
	g.pull = 0.0; var least := 1.0
	for i in 90: g.give(1.0 / 60.0); least = minf(least, g.shop.head.position.y)
	ok(least < 0.0 and least > -0.006 and g.shop.head.position.y == 0.0 and g.shop.cheeks[0].rotation.z == 0.0, "let go, they spring back a little too far, and come to rest where they were")
	ok(g.shop.shaken.mesh.surface_get_array_len(0) == 90 * 4, "only a little dust")
	g.shop.dusting(1.0); ok(g.shop.shaken.visible, "dust falls"); g.shop.dusting(4.0); ok(not g.shop.shaken.visible, "and is gone")
	g.stage = stage_; g.run = 70.0; g.seat_bar()
	var oak_ := [Looks.start("oak"), Looks.start("oak", true)]
	ok(oak_[0].hue == 0.0 and oak_[1].hue == 0.0 and oak_[1].wood_lit.g > oak_[1].wood_lit.b and oak_[0].wood_lit.lerp(oak_[1].wood_lit, 0.5).g > oak_[0].wood_lit.lerp(oak_[1].wood_lit, 0.5).b, "black oak's night is green in itself, so the evening does not come through purple")
	var split := 0; var bad := 0
	for n in 60:
		var cuts := Joiner.splits(n * 1.37, Vector3(120, 12, 12), 0, 12.0); split += cuts.size()
		for q in cuts: bad += int(cuts[q][4] > 2.5 or cuts[q][0] < 0.2 or cuts[q][0] > 0.8)
	ok(split > 100 and split < 220 and bad == 0 and Joiner.splits(1.0, Vector3(120, 3, 3), 0, 3.0).is_empty(), "stout timber is split, never through, and thin wood is left whole: %d in 240 faces" % split)
	var proud := 0; var struck := 0; var ty: Node3D = g.shop.tympan
	for m: MeshInstance3D in ty.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or g.shop.frisket.is_ancestor_of(m): continue
		var into := ty.global_transform.affine_inverse() * m.global_transform
		for v: Vector3 in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var p := into * v * (1.0 if ty.global_transform.basis.get_scale().x < 0.5 else 100.0)
			if p.y > 1.8 and p.z < -8.0: proud += 1; struck += int(absf(p.x) < 19.8)
	ok(proud > 100 and struck == 0, "the winged nuts stand proud of the tympan, but outside the platen that comes down on it: %d, %d" % [proud, struck])
	var beams := 0; var knows := 0
	for m: MeshInstance3D in g.shop.find_children("*", "MeshInstance3D", true, false):
		if m.layers == 2 and m.material_override is ShaderMaterial and m.material_override.shader == Wood.shader and m.material_override.get_shader_parameter("timbered") == 1.0:
			beams += 1; if m.mesh is ArrayMesh and m.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_CUSTOM0: knows += 1
	ok(beams > 40 and knows > beams * 0.8, "nearly every piece of wood knows its own size, so that it can crack and wear: %d of %d" % [knows, beams])
	ok(g.VIEWS.has("dip") and g.VIEWS.dip[0].distance_to(g.VIEWS.dip[1]) < 0.6 * g.VIEWS.ink[0].distance_to(Vector3(-78, 80, 72)), "one bends over the ink while the balls take it up")
	g.shop.print_ink(2.0, 3.0); await frames(2); ok(g.shop.prints[0].z > 0.5 and g.shop.pool_m.get_shader_parameter("prints").size() == 6, "a ball leaves its print in the ink"); await until(func(): return g.shop.prints[0].z == 0.0, 10.0); ok(g.shop.prints[0].z == 0.0, "and the ink runs together again")
	var panes: Array = g.shop.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.material_override is ShaderMaterial and m.material_override.shader == preload("res://shaders/pane.gdshader")); ok(panes.size() >= 5, "every window has its glass or its paper: %d" % panes.size())
	g.clear_front(); g.busy = false; g.go("wet"); await pause(1.5); g.quire_x = 0.0; g.quire_y = 74.0; await until(func(): return g.dipped and g.dip > 0.3, 12.0)
	ok(g.dipped and g.shop.waters.wet.get_shader_parameter("stirred") > 0.0, "paper in the trough gets wet and stirs the water"); g.quire_x = 60.0; g.grab = "quire"; g.release_wet(); await until(func(): return g.wetness > 0.0, 8.0); ok(g.wetness > 0.1, "drawn out wet")
	g.busy = false; g.grab = ""; g.go("wash"); await until(func(): return g.shop.tub.visible, 8.0); ok(g.shop.tub.visible, "the forme lies in the lye")
	for i in g.ink.size(): g.ink[i] = 1.0
	await pause(1.0); g.busy = false; var clean := false
	for r in 14:
		for x in range(-16, 17, 4):
			for z in [-20, -14, -2, 10, 18]: g.held = true; g.mouse = g.cam.unproject_position((Shop.WASH + Vector3(x, 69, z - 2)) * Wood.CM); g.tick_wash(0.2); clean = clean or g.busy
		if clean: break
	ok(clean, "the brush washes it clean"); ok(absf(g.shop.brush.position.y - 0.652) < 0.001, "and is laid down")

## The shop begins without a printed sheet in it, and fills with what is printed there.
func traces() -> void:
	var t: Traces = g.traces; g.clear_front(); g.stage = "order"; g.trip = 1.0; await until(func(): return t.shown == 0 and not t.busy, 10.0)
	ok(t.up.size() == 1 and t.up["wads"][0] == 0, "no sheet anywhere on the first morning"); await shot("t-0")
	var job := func(id: String, q: String) -> void: g.led.log.append({day = g.led.day, id = id, tier = "plain", block = "", pay = 0, hand = "you", quality = q, again = -1, ids = [], base = "", pic = {}, book = false})
	job.call("weymouth-whale", "clean"); await until(func(): return t.shown == 1 and not t.busy, 20.0)
	ok(t.up.has("floor0") and t.up.has("wall0") and t.up.has("line0") and t.up.size() == 4, "a clean sheet lies, hangs and is nailed up"); await pause(1.0); await shot("t-1")
	job.call("weymouth-whale", "clean"); job.call("comet", "spoiled"); await until(func(): return t.shown == 3 and not t.busy, 20.0)
	ok(not t.up.has("wall1") and t.up.has("line1") and not t.up.has("line2") and t.up.wads[0] == 2, "the same title is nailed up once; a spoiled sheet is crushed and never hung")
	var ids: Array = g.led.book.orders.filter(func(o): return o.block != "").map(func(o): return o.id).slice(0, 14)
	for i in ids.size(): job.call(ids[i], ["clean", "clean", "pale", "clean", "clean", "spoiled"][i % 6])
	await until(func(): return t.shown == 3 + ids.size() and not t.busy, 40.0); await pause(1.0); await shot("t-many")
	ok(t.up.size() == 1 + Traces.FLOOR.size() + Traces.WALL.size() + Traces.LINE.size(), "full, and no fuller"); ok(t.up["floor%d" % ((t.shown - 1) % 7)][0] == t.shown - 1, "the newest is always there")
	for v in [[Vector3(40, 170, 120), Vector3(-220, 110, 90), "t-left"], [Vector3(150, 160, 120), Vector3(120, 70, -140), "t-back"]]: await near_to(v[0], v[1], 62, v[2])
	var kept := Ledger.new(g.book, g.tales); ok(kept.unpack(g.led.pack()), "the game is kept"); ok(Traces.plan(kept.log) == Traces.plan(g.led.log), "and the same sheets are about when it is taken up again")
	g.led = kept; g.stage = "order"; g.trip = 1.0; await until(func(): return t.of == kept and not t.busy, 40.0); ok(t.up.size() == 23, "all of them")

func room() -> void:
	g.clear_front(); await shot("m-room")
	if "grey" in OS.get_cmdline_user_args(): g.plate.lit_vp.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/m-grey.png"); ok(true, "grey"); return
	if not "short" in OS.get_cmdline_user_args():
		await near_to(Vector3(196, 150, 200), Vector3(222, 78, 116), 50, "m-stone")
		await near_to(Vector3(150, 160, 120), Vector3(196, 110, -140), 62, "m-back")
		await near_to(Vector3(40, 170, 120), Vector3(-220, 70, 40), 62, "m-left")
		await near_to(Vector3(210, 190, 190), Vector3(80, 0, 70), 62, "m-floor")
		g.shop.forme.visible = true
		RenderingServer.global_shader_parameter_set("pool", 1.0)
		for v in ["lock", "ink", "pull", "read", "lay"]: await near_to(g.VIEWS[v][0], g.VIEWS[v][1], g.VIEWS[v][2], "m-v-" + v)
	g.shop.top_sheet.material_override = Clutter.print_of("comet"); g.shop.set_heaps(5, 3); await near_to(Vector3(96, 150, 104), Vector3(10, 80, 184), 50, "m-heaps"); await near_to(Vector3(-40, 122, 116), Vector3(-78, 82, 70), 50, "m-inks")
	var had: int = g.heap_w; g.led.paper -= 1; await until(func(): return g.heap_w == had - 2, 8.0); ok(g.heap_w == had - 2 and g.heap_d == 2, "paper used goes over to the printed heap")
	ok(true, "pictures taken")

## Pictures of the forme in its pieces: whole, near, through the glass, a scene, one whole block, and inked on the press.
func near_to(from: Vector3, to: Vector3, wide: float, nm: String) -> void:
	var home: Transform3D = g.cam.global_transform; var fov: float = g.cam.fov; g.hud.visible = false; g.set_process(false)
	g.cam.look_at_from_position(from * Wood.CM, to * Wood.CM, Vector3.UP); g.cam.fov = wide; g.plate.follow(); g.plate.air(Looks.day.dof if g.dusk < 0.5 else 0.0, to * Wood.CM, g.dusk < 0.7 and Looks.day.ray > 0.01); await frames(4); await shot(nm)
	g.cam.global_transform = home; g.cam.fov = fov; g.plate.follow(); g.hud.visible = true; g.set_process(true); await frames(2)
func forme_shots() -> void:
	g.led.parts = g.box.P.keys(); g.knows = true
	await pick(["n-seaman"]); g.take(g.led.order("n-seaman")); await words_done(); await pause(3.0)
	g.text = g.order.texts[1]; g.border = "scrolls"; g.box.put(g.pic, "side1", "ship"); g.changed(); await frames(5); await until(func(): return g.ready_for == g.setting_out); await settled(); await shot("f-table")
	var small: Control = g.front.find_children("*", "TextureRect", true, false).filter(func(t): return t.has_meta("proof"))[0]
	await click(small.get_global_rect().get_center()); await frames(3); ok(is_instance_valid(g.large) and g.large.get_child(0).size.y > 600, "the proof is held up large"); await shot("f-proof"); await click(Vector2(100, 400)); await frames(3); ok(not is_instance_valid(g.large), "and put down again")
	var t0 := Time.get_ticks_usec(); g.sorts.last = ""; g.show_on_forme(true); print("a click costs ms: ", (Time.get_ticks_usec() - t0) / 1000.0)
	await near_to(Vector3(262, 104, 146), Vector3(238, 81, 119), 44.0, "f-near")
	g.look_at_box("base"); await pause(1.2); ok(g.sorts.height("base") > 2.5 and g.sorts.height("side1") == 0.0, "the piece you choose is lifted out"); await shot("f-lift"); g.sorts.up = "base"; await near_to(Vector3(262, 104, 146), Vector3(238, 81, 119), 44.0, "f-lift-near")
	var other: String = "devil" if g.box.P.has("devil") else g.box.of_kind("base")[3]; g.pic.base = other; g.changed(); await until(func(): return g.ready_for == g.setting_out); await pause(0.22); await shot("f-swap"); await pause(1.0); ok(g.sorts.held.base.id.begins_with(other), "another in its place"); g.spot = ""; g.choices_again(); await pause(0.9); ok(g.sorts.height("base") == 0.0, "and let go, it drops home")
	await press("Glass"); await settled()
	for q in [["figure", Vector2(640, 345)], ["type", Vector2(610, 440)]]:
		var m := InputEventMouseMotion.new(); m.position = q[1]; m.global_position = q[1]; get_viewport().push_input(m, true); await frames(5); ok(g.glass.rim.visible and g.glass.vp.render_target_update_mode == SubViewport.UPDATE_ALWAYS, "the glass is out"); await shot("f-glass-" + q[0])
	await press("Glass"); await frames(3); ok(not g.glass.rim.visible and g.glass.vp.render_target_update_mode == SubViewport.UPDATE_DISABLED, "put away, it costs nothing"); await click(find(g.hud, "Print it").get_global_rect().get_center()); await until(func(): return g.stage == "inking" and not g.moving()); await settled(); await shot("f-bare")
	g.ink_up(); g.slow(); await until(func(): return g.view != "inking" or g.ink[g.ink.size() - 1] > 0.5 and g.ink[0] > 0.5); await shot("f-inked")
	g.led.day += 3; ok(g.led.brandt_left() == 2, "two a day"); g.led.brandt_cut(); ok(g.led.brandt_left() == 1, "one more"); g.led.brandt_cut(); ok(g.led.brandt_left() == 0 and not g.led.can_order(), "and no more today")

## The forme inked on the press, the apprentice's sheet held up, and a scene of many blocks.
func late_shots() -> void:
	var devil := "devil-ballad"
	await pick([devil]); await click(card(0).get_global_rect().position + Vector2(60, 40)); await words_done(); await until(func(): return not g.moving()); await pause(3.0); in_the_light(); await shot("l-devil")
	g.led.parts = g.box.P.keys(); g.knows = true
	await pick(["chelmsford"]); g.led.promise("chelmsford"); g.take(g.led.order("chelmsford")); await words_done(); g.pic.clear(); g.pic.merge(wild(g.order, 4)); g.changed(); await until(func(): return g.ready_for == g.setting_out); await pause(3.0); await shot("l-scene")
	g.begin_cut(); await until(func(): return g.stage == "cut"); Engine.time_scale = 8.0; await until(func(): return g.stage == "inking"); g.ink = g.want_ink.duplicate(); g.ink_tex.update(g.map_image(g.ink)); await until(func(): return not g.moving()); await frames(3); await shot("l-inked")
	g.back_to_orders(); await until(func(): return not g.moving()); await pick(["n-seaman"]); g.take(g.led.order("n-seaman")); await words_done(); g.by = "boy"; g.begin_cut(); await until(func(): return g.stage == "reading"); await until(func(): return not g.moving()); await frames(4); ok(g.hud.sheet_rect.visible, "his sheet is held up"); await shot("l-his")

## Nothing may stand between the candle and the page.
func in_the_light() -> void:
	var from: Vector3 = g.lamp * Wood.CM
	for m in g.find_children("*", "MeshInstance3D", true, false):
		if not m.is_visible_in_tree() or m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or not (m.layers & 1): continue
		var box: AABB = m.global_transform * m.get_aabb()
		for q in [Vector3(228, 83, 104), Vector3(240, 83, 120), Vector3(253, 83, 136), Vector3(250, 83, 110)]:
			if box.intersects_segment(from, q * Wood.CM): ok(false, "stands in the light: %s" % m.get_path()); break

func pause(t: float) -> void: await get_tree().create_timer(t).timeout
func settled() -> void: await frames(11)
func highest() -> float: return g.front.find_children("*", "PanelContainer", false, false).reduce(func(a, c): return maxf(a, c.size.y), 0.0)
func look_over(part: int) -> void:
	var asks: Array = g.book.orders.filter(func(o): return o.ask.size()); var tall := 0.0
	for i in asks.size():
		if i % 4 != part: continue
		var o: Dictionary = asks[i]; three([o.id, asks[(i + 40) % asks.size()].id, asks[(i + 77) % asks.size()].id]); g.led.talk = 30; g.led.parts = g.box.d.start.duplicate(); g.led.log = []; g.led.runs = {}; g.open("orders"); await tidy("orders " + o.id)
		g.take(o); g.pic.clear(); g.pic.merge(wild(o, i))
		if i % 8 > 3: for x in 3: g.led.log.append({day = 0, id = o.id, tier = o.texts[0].tier, block = "", pay = 9, hand = "you", quality = "clean", again = -1, ids = g.box.known_ids(g.pic), base = "", pic = {}, book = false})
		for s in g.TOOLS: g.spot = ""; g.tool = s[0]; g.choices_again(); await settled(); await tidy("%s %s" % [o.id, s[0]]); tall = maxf(tall, highest())
		for k in g.places(): g.spot = k; g.piece = ""; g.choices_again(); await settled(); await tidy("%s %s" % [o.id, k]); tall = maxf(tall, highest())
		g.back_to_orders()
	ok(true, "a quarter of %d designs looked over; the tallest card is %d high" % [asks.size(), tall])
