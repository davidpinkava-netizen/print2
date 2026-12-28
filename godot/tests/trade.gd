extends SceneTree
## Many seasons kept by different sorts of printer, by the rules alone. --script tests/trade.gd [-- seasons]
var fails := 0
func ok(c: bool, s: String) -> void:
	print("  ok   " if c else "  FAIL ", s)
	if not c: fails += 1
func _init() -> void:
	var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/orders.json"))
	var n := 300; var got := {}
	for how in ["plain", "careless", "canny", "hot", "random"]:
		var ends := {}; var purse := 0.0; var weeks := [0.0, 0.0, 0.0, 0.0]; var talk := 0.0; var fines := 0.0; var again := 0; var short := 0; var bare := 0
		for i in n:
			var l := Ledger.new(book); l.rng.seed = i * 31 + 5; l.fill()
			while l.over == "":
				if l.offers.size() < 3: bare += 1
				var best := {}; var o := {}
				for q in l.offers:
					var a := l.order(q.id)
					for t in a.texts:
						var f := l.forecast(a, t); var v: float = f.pay
						if how in ["plain", "careless"] and t.tier != "plain": continue
						if how in ["careless", "random"]: v = l.rng.randf()
						if how == "canny" and l.talk + f.talk > 58: v -= 500
						if best.is_empty() or v > best.v: best = {v = v, t = t}; o = a
				if l.shelf.has(o.block): again += 1
				if l.paper < 1: l.buy(1 if l.can_buy(1) else 0)
				if l.ink < 1: l.buy(3 if l.can_buy(3) else 2)
				if l.short_of() != "": ok(false, "stuck without " + l.short_of()); break
				l.use_stock(); var r := l.rng.randf(); l.deliver(o, best.t, "clean" if r < 0.8 else ("pale" if r < 0.97 else "spoiled"))
				if l.saturday():
					var w := l.week_no(); var k := l.reckon(); weeks[w] += l.purse / 12.0 / n; fines += k.fines / 12.0 / n; short += 1 if k.short else 0
				if l.over == "": l.morning(); talk += l.talk
				if i == 0 and l.day == 7:
					var c := Ledger.new(book); ok(c.unpack(l.pack()) and c.pack() == l.pack(), how + ": the books can be put away and taken out again unchanged")
			ends[l.over] = ends.get(l.over, 0) + 1; purse += l.purse / 12.0 / n
		got[how] = ends
		print("%-9s %s  purse by week %s  talk %.0f  fines %.0fs  short %.2f  old blocks %.1f  thin counters %d" % [how, ends, weeks.map(func(x): return "%.0fs" % x), talk / n / 24, fines, short / float(n), again / float(n), bare])
	var share := func(h: String, e: String) -> float: return got[h].get(e, 0) / float(n)
	ok(share.call("plain", "season") > 0.85, "a sober printer who picks well keeps the shop")
	ok(share.call("canny", "season") > 0.9, "a canny one does too")
	ok(share.call("hot", "arrested") > 0.8, "one who only prints the hottest is arrested")
	ok(share.call("careless", "bailiffs") > 0.15 and share.call("careless", "bailiffs") < 0.7, "a careless sober one is in danger of the bailiffs")
	print("TRADE: all well" if fails == 0 else "TRADE: %d wrong" % fails); quit(fails)
