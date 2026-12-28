extends SceneTree
## Many seasons kept by different sorts of printer, by the rules alone. --script tests/trade.gd [-- seasons]
var fails := 0
func ok(c: bool, s: String) -> void:
	print("  ok   " if c else "  FAIL ", s)
	if not c: fails += 1
func worth(l: Ledger, o: Dictionary, t: Dictionary, pic: Dictionary) -> float: var w := l.box.weigh(o, t, pic); return l.forecast(o, t, "you", w).pay * (1.0 + 0.08 * w.mood)
func put_in(l: Ledger, o: Dictionary, pic: Dictionary, s: String, id: String) -> Dictionary:
	var b := l.box; var p := pic.duplicate()
	if s in ["base", "head", "scene"]: p[s] = id; b.wear_head(p); b.tidy(p); return p
	var k := b.free_box(p, id); if k == "": k = "decor" if s == "decor" else "side1"
	b.put(p, k, id); return p
## A thinking printer turns over what is in the box, and with money to spare orders the one piece that would answer the job best.
func improve(l: Ledger, best: Dictionary) -> void:
	var b := l.box; var o: Dictionary = best.o; var pic: Dictionary = best.pic; l.desk = o.id; var most := worth(l, o, best.t, pic)
	for s in ["base", "head", "held", "feet", "decor", "scene"]:
		if s == "scene" and not b.is_scene(o): continue
		for id in b.of_kind(s):
			if not b.owns(id) or b.blank(id) or not b.piece_for(o, id) or (s == "head" and not b.head_fits(pic.base, id)): continue
			var p := put_in(l, o, pic, s, id); var v := worth(l, o, best.t, p); if v > most: most = v; pic = p
	best.pic = pic
	if l.brandt_day == l.day or b.fit(o, pic).missing.is_empty(): return
	var win := {}; var spare := l.purse - Ledger.RENT * (l.day % 6 + 1) / 6
	for s in ["base", "head", "held", "feet", "scene"]:
		if s == "scene" and not b.is_scene(o): continue
		for id in b.stock_in(s):
			if b.cost(id) > spare or not b.answers(id): continue
			var p := put_in(l, o, pic, s, id); var v := worth(l, o, best.t, p)
			if v > most + b.cost(id) / 3.0: most = v; win = {id = id, pic = p}
	if not win.is_empty(): b.buy(win.id); best.pic = win.pic

func _init() -> void:
	var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/orders.json")); var tales: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/stories.json"))
	var a := OS.get_cmdline_user_args(); var n := int(a[0]) if a.size() else 60; var got := {}; var told := {}; var luck := {}
	for how in ["plain", "canny", "hot", "random", "idle"]:
		var ends := {}; var purse := 0.0; var weeks := [0, 0, 0, 0, 0, 0]; var sheets := 0; var boy := 0; var days := 0; var talk := 0.0; var least := 99; var books := 0; var again := 0; var figs := 0; var got_ := 0
		for i in n:
			var l := Ledger.new(book, tales); l.rng.seed = i * 31 + 5; l.fill(); var plays := 0
			while l.over == "":
				days += 1; talk += l.talk; least = mini(least, l.offers.size()); plays += 1
				if how == "canny" and l.purse > 700 and not "loft" in l.gear: l.get_gear("loft")
				if how == "canny" and l.purse > 900 and not l.jm: l.hire()
				if how == "canny" and l.purse > 1000: l.get_gear("bookpress")
				if how == "idle" and i % 2: l.standing.on = false
				if how != "idle": for h in l.hands():
					if l.busy(h) != "": continue
					var best := {}
					for q in l.offers + l.promised:
						var o := l.order(q.id); var is_b: bool = o.get("book", false)
						if is_b and (h == "boy" or not l.on_book.is_empty()): continue
						if o.block != "" and not l.shelf.has(o.block) and not l.can_cut(): continue
						var pic: Dictionary = l.box.design(o) if not is_b else {}
						if not l.can_pay(l.fetch_cost(o.paper, o.ink)): continue
						for t in o.texts:
							var f := l.forecast(o, t, h, l.box.weigh(o, t, pic) if not is_b else {}); var v: float = (f.pay - l.fetch_cost(o.paper, o.ink)) / o.days
							if how == "plain" and t.tier != "plain": continue
							if how == "canny" and l.talk + f.talk > 45: continue
							if how == "random": v = l.rng.randf()
							if best.is_empty() or v > best.v: best = {v = v, o = o, t = t, pic = pic}
					if best.is_empty(): continue
					if best.o.ask.size() and how != "random": improve(l, best); got_ = got_ + 1 if l.brandt_day == l.day else got_
					var o: Dictionary = best.o; l.fetch(o.paper, o.ink)
					if o.block != "" and not l.shelf.has(o.block): l.cut(o.block)
					sheets += 1; if h == "boy": boy += 1
					if o.get("book", false): books += 1
					if o.ask.size(): figs += 1
					l.start(o, best.t, h, l.luck_of("jm" if h == "you" else h), {design = best.pic} if not o.get("book", false) else {})
					if l.over != "": break
				if l.over != "": break
				for r in l.reprints(): if l.free_hand() != "" and l.lacks(l.order(r.id)) == "": l.reprint(r, l.free_hand()); again += 1
				if l.over != "": break
				if how == "canny" and l.warrant >= 0 and l.can_burn(): l.burn()
				var c := l.close(); if not c.report.is_empty(): weeks[c.report.week - 1] += c.report.purse / 12.0 / n
				if l.over != "": break
				for x in l.morning():
					if x.tale.is_empty(): if x.title != "": luck[x.title] = 1
					if x.tale.is_empty(): continue
					told[x.tale.id] = told.get(x.tale.id, 0) + 1
					var cs := l.choices(x.tale).filter(func(k): return l.cant(x.tale, k) == "")
					if cs.is_empty(): ok(false, "no way out of " + x.tale.id); continue
					var k: Dictionary = cs[l.rng.randi() % cs.size()] if how != "idle" else cs.back()
					var was := l.purse; l.apply(k.effect)
					if l.purse < was and l.on_credit(k) == "" and l.purse < -Ledger.DEBT.limit: ok(false, "over the limit unasked: " + x.tale.id)
					if l.over != "": break
				if plays == 9 and i < 6:
					var c2 := Ledger.new(book, tales); if not (c2.unpack(l.pack()) and c2.pack() == l.pack()): ok(false, how + ": the books cannot be put away and taken out again")
			ends[l.over] = ends.get(l.over, 0) + 1; purse += l.purse / 12.0 / n
		got[how] = ends
		print("%-7s %s  Saturdays %s  talk %.0f  %.1f sheets a season (%.1f the boy's, %.1f books, %.1f reprints; %.1f of their own design, %.1f orders to Hans Brandt)  fewest at the counter %d" % [how, ends, weeks.map(func(x): return "%.0fs" % x), talk / days, sheets / float(n), boy / float(n), books / float(n), again / float(n), figs / float(n), got_ / float(n), least])
	print("stories told: %d of %d; not: %s" % [told.size(), tales.stories.size(), tales.stories.map(func(s): return s.id).filter(func(s): return not told.has(s))]); print("happenings seen: %d" % luck.size())
	var share := func(h: String, e: String) -> float: return got[h].get(e, 0) / float(n)
	ok(share.call("plain", "season") > 0.5, "a sober printer can keep the shop"); ok(share.call("canny", "season") > 0.7, "a canny one mostly does")
	ok(share.call("hot", "arrested") > 0.6, "one who only prints the hottest is arrested"); ok(share.call("idle", "bailiffs") == 1.0, "an idle one goes to the bailiffs")
	ok(tales.stories.size() - told.size() <= 3, "the stories come round")
	print("TRADE: all well" if fails == 0 else "TRADE: %d wrong" % fails); quit(fails)
