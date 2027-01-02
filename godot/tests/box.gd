extends SceneTree
## The box of designs, by the rules alone, and against what the web game itself says (tests/web_designs.json, made by web_designs.js). --script tests/box.gd
var fails := 0
func ok(c: bool, s: String) -> void:
	print("  ok   " if c else "  FAIL ", s)
	if not c: fails += 1
var book: Dictionary
func shop(all := false) -> Ledger:
	var l := Ledger.new(book, JSON.parse_string(FileAccess.get_file_as_string("res://data/stories.json"))); l.rng.seed = 5
	if all: l.parts = l.box.P.keys().filter(func(id): return not l.box.P[id].get("retired", false))
	return l
func _init() -> void:
	book = JSON.parse_string(FileAccess.get_file_as_string("res://data/orders.json")); var web: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/web_designs.json"))
	var l := shop(); var b := l.box; var bad := []
	for id in b.P: if not b.P[id].none and not b.P[id].get("retired", false) and not ResourceLoader.exists("res://art/parts/%s.png" % id): bad.append(id)
	ok(bad.is_empty(), "every piece has a picture %s" % [bad]); bad = []
	for id in web.costs: if web.costs[id] != b.P[id].cost: bad.append(id)
	ok(bad.is_empty(), "every piece at the web game's price %s" % [bad]); bad = []
	# the first try at each order
	var asks: Array = book.orders.filter(func(o): return o.ask.size()); ok(asks.size() == 129, "129 pictures to design")
	for o in asks:
		var p := b.first_try(o); var w: Dictionary = web.tries[o.id]
		for k in ["base", "head", "scene", "side1", "side2", "side3", "side4", "decor", "decor2"]: if p.get(k, "") != w.get(k, ""): bad.append("%s %s: %s, web %s" % [o.id, k, p.get(k, ""), w.get(k, "")])
	ok(bad.is_empty(), "the first try is the web game's %s" % [bad.slice(0, 5)])
	# designs judged
	bad = []; var kinds := {}
	for x in web.designs:
		l = shop(true); b = l.box; l.day = 19; l.name = 25; l.talk = 10; var o := l.order(x.id); var t := l.text_of(o, x.tier); var w := b.weigh(o, t, x.pic); var g := b.geometry(x.pic); kinds[x.v] = true
		var say := func(what: String, a, c) -> void: bad.append("%s %s: %s, web %s" % [x.id, what, a, c])
		if absf(w.fit - x.fit) > 1e-3: say.call("fit", w.fit, x.fit)
		if w.heat != x.heat: say.call("heat", w.heat, x.heat)
		if absf(w.sell - x.sell) > 1e-3: say.call("sell", w.sell, x.sell)
		if w.judge.v != x.v: say.call("verdict", w.judge.v, x.v)
		if w.missing != x.missing or w.near.map(func(n): return n.by) != x.near: say.call("missing", w.missing, x.missing)
		if absf(b.fig_x(x.pic) + g.w - x.w) > 0.01 or absf(g.panel - x.panel) > 0.01: say.call("width", b.fig_x(x.pic) + g.w, x.w)
		for k in x.items: if not g.items.has(k) or absf(g.items[k].position.x - x.items[k].x) + absf(g.items[k].position.y - x.items[k].y) + absf(g.items[k].size.x - x.items[k].w) + absf(g.items[k].size.y - x.items[k].h) > 0.02: say.call(k, g.items.get(k), x.items[k])
		var f := l.settle({id = o.id, tier = t.tier, hand = "you", quality = "clean", start = 19, done = 19, due = 30, pic = w, design = x.pic})
		if absf(f.pay - x.paid) > 1: say.call("paid", f.pay, x.paid)
		if f.goodwill != x.goodwill: say.call("goodwill", "%d (%s)" % [f.goodwill, f.because], x.goodwill)
	ok(bad.is_empty(), "%d designs fit, heat, sell, stand, pay and please as in the web game (%s)" % [web.designs.size(), ", ".join(kinds.keys())]); for x in bad.slice(0, 12): print("       ", x)
	# Hans Brandt's stock
	bad = []
	for day in web.stock:
		l = shop(); l.day = int(day) - 1; l.promised = web.stock[day].ids.map(func(id): return {id = id, due = 35})
		for s in web.stock[day].has:
			var a: Array = l.box.stock_in(s); a.sort(); var c: Array = web.stock[day].has[s].duplicate(); if s == "border": c = c.filter(func(id): return a.has(id) or not l.box.P[id].get("onShow", false)); a = a.filter(func(id): return c.has(id) or not l.box.P[id].get("onShow", false))
			if a != c: bad.append("day %s %s: %s, web %s" % [day, s, a, c])
	ok(bad.is_empty(), "his stock is the web game's %s" % [bad.slice(0, 2)]); bad = []
	# every order can be answered: from the box and his stock, on the first day it may come
	for o in asks:
		l = shop(); b = l.box; l.day = maxi(0, int(o.week) - 1) * 6; l.desk = o.id; var pic := b.design(o)
		for t in o.ask:
			if b.tags_of(pic).has(t): continue
			var done := false
			for s in ["base", "head", "held", "feet", "decor", "scene"]:
				if done or (s == "scene" and not b.is_scene(o)): continue
				for id in b.pieces_for(o, s, pic):
					if not t in b.P[id].tags: continue
					var was := pic.duplicate(); var kept: Array = o.ask.filter(func(q): return b.tags_of(was).has(q))
					if s in ["base", "head", "scene"]: pic[s] = id; b.wear_head(pic); b.tidy(pic)
					else: b.put(pic, b.free_box(pic, id), id)
					if kept.all(func(q): return b.tags_of(pic).has(q)): done = true; break
					pic.clear(); pic.merge(was)
		for t in b.fit(o, pic).missing:   # a fine hat may come only with another man's body: buy him, and change the heads
			var h := b.by_its_head(t, pic.base); if h.is_empty(): continue
			b.gain(pic.base, "bought"); b.gain(h.base, "bought"); pic.head = h.head; b.wear_head(pic)
		var f := b.fit(o, pic)
		if f.missing.size() or f.near.size(): bad.append("%s %s" % [o.id, f])
		var v := l.forecast(o, o.texts[0], "you", b.weigh(o, o.texts[0], pic)); if v.pay <= 0: bad.append(o.id + " pays nothing")
		for id in b.fresh(o, pic): if b.cost(id) <= 0: bad.append(id + " has no price")
	ok(bad.is_empty(), "every order can be answered, and pays %s" % [bad.slice(0, 5)])
	# buying, the day's one order, the first at half price
	l = shop(); b = l.box; l.purse = 1000; var c := b.cost("crone"); ok(c == int(round(b.P.crone.cost / 2.0)) and b.set_id("hood2") == "crone", "the first order is at half price, and a head comes with its figure"); b.buy("crone")
	ok(b.owns("crone") and b.owns("hood2") and l.purse == 1000 - c and l.brandt_left() == 1, "one more order today"); l.brandt_cut(); ok(b.cant_buy("cat") != "" and not l.can_order(), "two orders a day, blocks and pieces alike"); l.day = 1; ok(b.cant_buy("cat") == "" and b.cost("cat") == b.P.cat.cost, "and at the full price tomorrow")
	l.day = 5; var pick := b.saturday_bag(); ok(pick.size() == 3 and pick.all(func(id): return b.P[id].get("exclusive", false)), "three of his own designs on a Saturday %s" % [pick]); ok(b.in_stock(pick[0]), "and from then on they are in his stock")
	var r := {out = {}, purse = 0}; var was := l.purse; b.buy_bag(pick[0], r); ok(l.purse == was - b.bag_cost(pick[0]) and r.out.blocks == b.bag_cost(pick[0]) and not l.week.out.has("blocks") == (c == 0), "bought on Saturday, in the old week's books")
	l.purse = 5; ok(b.cant_buy(pick[1]).begins_with("coin only"), "coin only"); var id := b.gift(); ok(b.owns(id) and l.got[id][0] == "gift", "a gift: " + id)
	# a design is kept, worn, seen before, and written in the commonplace book
	l = shop(true); b = l.box; l.fill(); var o := l.order("n-seaman"); l.offer(o.id); var pic := b.design(o); pic.border = "scrolls"; pic.inner = "knots"; pic.layout = "left"; b.put(pic, "side1", "ship"); b.put(pic, "side2", "fish")
	var two := shop(); ok(two.unpack(l.pack()) and two.pack() == l.pack() and two.designs[o.id] == pic and two.box.owns("ship"), "a design and the box are kept from day to day")
	var t: Dictionary = o.texts[0]; l.paper = 99; l.ink = 99; var f := l.start(o, t, "you", "clean", {design = pic}); if f.is_empty(): f = l.settle(l.running.pop_back())
	ok(l.found == ["a sea wonder"] and f.job.get("combo", "") == "a sea wonder", "a picture that goes together is written down: %s" % [l.found]); ok(l.last_border == "scrolls" and l.last_inner == "knots", "the next sheet starts with the same borders")
	for i in 7: l.start(o, t, "you", "clean", {design = pic.duplicate()}); if l.running.size(): l.settle(l.running.pop_back())
	ok(b.worn("ship") and b.runs("ship") == 8 and b.weigh(o, t, pic).worn.size() >= 3, "eight sheets wear it out"); ok(is_equal_approx(b.weigh(o, t, pic).seen.cut, 0.3), "and the town is tired of it"); l.day = 1; l.purse = 900; b.renew("ship"); ok(not b.worn("ship"), "cut afresh")
	two = shop(); ok(two.unpack(l.pack()) and two.pack() == l.pack(), "and all that is kept too")
	# the picture itself
	var t0 := Time.get_ticks_msec(); var im := b.compose(pic); var t1 := Time.get_ticks_msec(); ok(im.get_width() > 300 and im.get_height() > 700, "the picture is put together: %s in %d thousandths" % [im.get_size(), t1 - t0]); im.save_png(OS.get_user_data_dir() + "/design.png")
	var rl := b.relief(o, pic); ok(rl.get_width() > 100, "and its relief: %d thousandths" % (Time.get_ticks_msec() - t1))
	print("BOX: all well" if fails == 0 else "BOX: %d wrong" % fails); quit(fails)
