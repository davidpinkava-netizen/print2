class_name Ledger
extends RefCounted
## Every rule of the shop, as the web game has them (prototype2.html and data/type-high-content.js, which hold the reasons):
## money, debt, paper and ink, orders and their days, the three pairs of hands, blocks, books, the town's talk, the shop's name,
## goodwill, the stories, the law. No screens here. All money is in pence (12 a shilling, 240 a pound). Days count from 0.

const WEEKS := 6
const DAYS := 6                # Monday to Saturday; shut on the Sabbath
const LAST := WEEKS * DAYS - 1
const RENT := 288              # 24s, every Saturday night
const START := {purse = 120, paper = 4, ink = 3}
const DEBT := {interest = 0.1, limit = 240}   # Old Mother Gilby lends; past this on a Saturday night, the bailiffs come
const GOODS := [["paper", 1, 12, "A ream of paper"], ["paper", 6, 60, "Six reams"], ["ink", 1, 8, "A pot of ink"], ["ink", 4, 28, "Four pots"]]
const STANDING_MAX := 12
const OFFERS := 3
const PRINT := {clean = 1.0, pale = 0.85, spoiled = 0.5}
const HANDS := ["you", "boy", "jm"]
const HAND := {you = "you", boy = "the apprentice", jm = "the journeyman"}
const WORK := {you = {pay = 1.0}, boy = {pay = 0.85, clean = 0.60, pale = 0.33}, jm = {pay = 0.95, clean = 0.80, pale = 0.17}}
const NEW_TYPE := {boy = {clean = 0.72, pale = 0.25}, jm = {clean = 0.88, pale = 0.11}}   # their luck with a new fount
const WAGE := 24
const BLOCK := {cost = 144, first = 0.5, wearing = 6, worn = 8, less = 0.04}   # a block from Hans Brandt; your own bench cuts one a day for nothing
const STALE := {days = 6, free = 1, per = 0.1, most = 0.3}                      # a picture the town has seen too often
const AGAIN := {pay = 0.6, heat = 0.5, after = 2, show = 2}                     # reprints
const BOOK := {chance = 0.4, late = 0.8, sour = -2}
const TALK := {cool = 6, still = 4, stages = [40, 60, 80], names = ["Quiet", "Talked of", "Enquiries", "Warrant"], clear = 60, arrest = 100, days = 3, back = 3, fine = 36}
const BURN := {cost = 48, talk = 15}
const NAME := {start = 25, pious = -4, plain = 0, sensational = 5, inflammatory = 10, crouch = 4, clean = 6, full = 30.0, bonus = 0.4, stages = [[0, "Godly"], [20, "Respectable"], [40, "Talked about"], [60, "Disreputable"], [80, "Notorious"]]}
const MOODS := [[8, "Loyal"], [6, "Friendly"], [4, "Content"], [2, "Cool"], [0, "Angry"]]
const CELLAR := {pay = 24, raid = 0.04, by_talk = 0.002, hot = 2, hot_raid = 0.04, suspect = 0.05, boy = 0.02}
const LUCK := {chance = 0.25, cursed = 0.5}
const WORLD := {weight = {"plain": 1, "sensational": 2, "inflammatory": 3}, fade = 0.85, chance = 0.5, rest = 3, wanted = 5}
const HEADS := {sheets = "Sheets sold", stock = "Paper and ink", blocks = "Blocks from Hans Brandt", gear = "Improvements to the shop", wages = "Wages to the journeyman", fines = "Fines for inflammatory sheets", burned = "Sheets burned", cellar = "Amos Tench, for the cellar",
	luck = "Good and bad fortune", world = "What your sheets did in the world", story = "Other dealings", rent = "Rent to the landlord", interest = "Mother Gilby’s interest"}
const VERSION := 4
const KEEP := ["day", "purse", "paper", "ink", "talk", "name", "goodwill", "gone", "offers", "promised", "running", "on_book", "shelf", "runs", "warrant", "hot", "week", "season", "burned", "log", "over", "why", "night", "told", "last_hot", "hot_day",
	"flags", "heard", "known", "met", "shield", "wanted", "tones", "last_sheet", "fired", "finished", "used", "idle", "tied", "cut_day", "brandt_day", "brandt_cuts", "brandt_first", "gear", "jm", "jm_leaving", "wages", "standing", "notes", "name0", "parts", "got", "shown", "found", "designs", "desk", "last_border", "last_inner"]

var book := {}
var tales := {}
var rng := RandomNumberGenerator.new()
var day := 0
var purse: int = START.purse
var paper: int = START.paper
var ink: int = START.ink
var talk := 0
var name := NAME.start
var name0 := NAME.start        # at the start of the week
var goodwill := {}
var gone := []
var offers := []               # [{id, until}]: until is the last morning each will still be there
var promised := []             # [{id, due}]
var running := []              # big pictures still on the press: jobs with the day their last sheets dry
var on_book := {}              # the job on the second press
var shelf := {}                # blocks you have
var runs := {}                 # {block, or piece:id: sheets printed since it was cut}
var warrant := -1              # the morning it is served, or -1
var hot := []                  # [{day, title, fined}]: inflammatory sheets the law may trace
var week := {"in": {}, "out": {}}
var season := {"in": {}, "out": {}}
var burned := -1
var log := []                  # every sheet delivered: {day, id, tier, block, pay, hand, quality, again}
var over := ""                 # arrested, bailiffs, season
var why := ""                  # how you were taken: warrant, meter, raid
var night := ""                # how last night went
var told := 0                  # how far up the talk Mr Hale last spoke of
var last_hot := -99            # last day a sensational or inflammatory sheet went out
var hot_day := -1              # last day something set the town talking
var flags := {}                # what has happened in the stories: {name: the day it did}
var heard := []                # stories already told
var known := []                # customers you have printed for
var met := []                  # people of the stories who have been to the shop
var shield := false            # Mr Sparrow's favour
var wanted := {}               # a kind of news the town is hungry for: {tone: last day}
var tones := {}                # how much of each kind you have put into the world
var last_sheet := {}           # {tone: [title, customer]}
var fired := {}                # {tone or fortune: the day it last came}
var finished := []             # orders and books that come only once, and have been printed
var used := {}                 # {hand: the last day it printed}
var idle := {}                 # {hand: [day, why]}
var tied := {}                 # {hand: [last day, why]}
var cut_day := -1
var brandt_day := -1           # the last day Hans Brandt cut something for you
var brandt_cuts := 1           # how many pieces he cut that day
const BRANDT_A_DAY := 2        # designer, 2026-12-29: one was not enough
var brandt_first := true
var gear := []
var jm := false
var jm_leaving := false
var wages := 0
var standing := {"on": true, "paper": 4, "ink": 3}
var notes := []                # news held over to the morning: [who, words]
var parts := []                # the pieces of figure pictures in your box; the rules for them are in box.gd
var got := {}                  # {piece: [how it came, the day]}
var shown := []                # Hans Brandt's own designs that he has brought on a Saturday: in his stock from then on
var found := []                # pictures that go together, written in the commonplace book
var designs := {}              # {order: the picture begun for it}
var desk := ""                 # the order being set out
var last_border := ""          # the next sheet starts with the borders of the last
var last_inner := ""
var box: Box
var said := []                 # what a choice has just done, in short words; never kept

func _init(b: Dictionary, t: Dictionary = {}) -> void:
	book = b; tales = t if not t.is_empty() else {stories = [], fortunes = [], world = {}, gear = {}}
	for k in book.people: goodwill[k] = 5
	box = Box.new(self); parts = box.d.start.duplicate()

static func money(d: int) -> String:
	if d < 0: return "−" + money(-d)
	if d == 0: return "nothing"
	var o := []
	if d >= 240: o.append("£%d" % (d / 240))
	if d % 240 >= 12: o.append("%ds" % (d % 240 / 12))
	if d % 12: o.append("%dd" % (d % 12))
	return " ".join(o)

## Every penny goes through here, under a heading for the books.
func pay(head: String, d: int) -> void:
	if d == 0: return
	purse += d
	for w in [week, season]: var side: Dictionary = w["in" if d > 0 else "out"]; side[head] = int(side.get(head, 0)) + absi(d)

func can_pay(d: int) -> bool: return purse - d >= -DEBT.limit

func order(id: String) -> Dictionary:
	for o in book.orders + book.books: if o.id == id: return o
	return {}
func text_of(o: Dictionary, tier: String) -> Dictionary: return o.texts.filter(func(t): return t.tier == tier)[0]
func saturday() -> bool: return day % DAYS == DAYS - 1
func week_no() -> int: return day / DAYS
static func day_name(d: int) -> String: return ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][d % DAYS]
## A day to come, as you would say it.
func when(d: int) -> String: return "today" if d <= day else ("tomorrow" if d == day + 1 and d / DAYS == week_no() else ("" if d / DAYS == week_no() else "next ") + day_name(d))
func stage() -> int: return TALK.stages.filter(func(x): return talk >= x).size()
func name_word() -> String: return NAME.stages.filter(func(x): return name >= x[0]).back()[1]
func mood(who: String) -> String: return MOODS.filter(func(x): return goodwill[who] >= x[0])[0][1]
func person(who: String) -> String: return book.people[who].name
static func count(n: int, what: String) -> String: return "no %ss" % what if n < 1 else ("one " + what if n == 1 else "%d %ss" % [n, what])

# ---------- the hands ----------

## Why a hand cannot print today, or "" if it can.
func busy(h: String) -> String:
	if h == "jm" and not jm: return "not hired"
	if tied.has(h) and int(tied[h][0]) >= day and tied[h][2] < day: return tied[h][1]
	if idle.has(h) and int(idle[h][0]) == day: return idle[h][1]
	if used.get(h, -1) == day: return "done for today"
	return ""
func free_hand() -> String:
	for h in ["boy", "jm", "you"]: if busy(h) == "": return h
	return ""
func hands() -> Array: return HANDS.filter(func(h): return h != "jm" or jm)
func luck_of(h: String) -> String:
	var o: Dictionary = NEW_TYPE[h] if "type" in gear else WORK[h]; var r := rng.randf()
	return "clean" if r < o.clean else ("pale" if r < o.clean + o.pale else "spoiled")
func hire() -> void: jm = true; jm_leaving = false; fill(1)
func let_go() -> void:
	if tied.has("jm") and int(tied.jm[0]) > day: jm_leaving = true
	else: jm = false

# ---------- blocks ----------

func can_cut() -> bool: return cut_day != day
func cut(b: String) -> void: cut_day = day; shelf[b] = true; runs[b] = 0
func block_price() -> int: return int(BLOCK.cost * (BLOCK.first if brandt_first else 1.0))
func brandt_left() -> int: return BRANDT_A_DAY - (brandt_cuts if brandt_day == day else 0)
func brandt_cut() -> void: brandt_cuts = brandt_cuts + 1 if brandt_day == day else 1; brandt_day = day
func brandt_says() -> String: return ["He has your two orders for today.", "He has one order of yours, and will cut one more today.", "He cuts two a day to order."][clampi(brandt_left(), 0, 2)]
func can_order() -> bool: return brandt_left() > 0 and can_pay(block_price())
func order_block(b: String) -> void:
	if not can_order(): return
	pay("blocks", -block_price()); brandt_first = false; brandt_cut(); shelf[b] = true; runs[b] = 0
func worn(b: String) -> bool: return int(runs.get(b, 0)) >= BLOCK.worn
func stale(b: String) -> float:
	var n := log.filter(func(l): return l.block == b and l.day > day - STALE.days).size()
	return minf(STALE.most, STALE.per * maxi(0, n - STALE.free))

func can_get(g: String) -> bool: return not g in gear and can_pay(tales.gear[g].cost)
func get_gear(g: String) -> void:
	if can_get(g): pay("gear", -int(tales.gear[g].cost)); gear.append(g); if g == "loft": fill(1)

# ---------- what a sheet is worth, and what it does ----------

func honour(who: String) -> float: return 1.0 + NAME.bonus * clampf((NAME.full - name) / NAME.full, 0, 1) if book.people[who].standing in ["honest", "godly"] else 1.0
func pay_of(o: Dictionary) -> float: return o.pay * book.people[o.from].haggle * (1.0 + (goodwill[o.from] - 5) * 0.04) * honour(o.from)
func mends() -> bool: return day - last_hot >= NAME.clean

## pic is what box.weigh says of the picture: {fit, sell, heat, mood, because, seen, tones}. Without it, a picture is taken to fit.
func forecast(o: Dictionary, t: Dictionary, hand := "you", pic := {}) -> Dictionary:
	var p: Dictionary = book.people[o.from]; var is_book: bool = o.get("book", false)
	if pic.is_empty() and o.block != "": pic = {sell = -BLOCK.less if worn(o.block) else 0.0, seen = {cut = stale(o.block)}}
	var v: float = pay_of(o) * t.mult * pic.get("fit", 1.0) * (1.0 + pic.get("sell", 0.0)) * (1.0 - pic.get("seen", {}).get("cut", 0.0)) * WORK[hand].pay
	var n: int = NAME.pious if t.tier == "plain" and t.heat < 0 else NAME[t.tier]
	n = (n + int(o.get("name", 0)) + (NAME.crouch if o.from == "crouch" else 0)) * (2 if is_book else 1)
	if n < 0 and not mends(): n = 0
	return {pay = int(round(v)), talk = int(t.heat) + int(pic.get("heat", 0)), name = maxi(n, -name), liked = t.tier in p.likes, disliked = t.tier in p.dislikes}

func lacks(o: Dictionary) -> String:
	var a: bool = paper < o.paper; var b: bool = ink < o.ink
	return "" if not a and not b else ("paper and ink" if a and b else ("paper" if a else "ink"))

## Work begins. A day's work is delivered at once and its account returned; a longer one stays on the press, and {} comes back.
func start(o: Dictionary, t: Dictionary, hand: String, quality: String, more := {}) -> Dictionary:
	var due: int = day + int(o.due) - 1
	for q in promised: if q.id == o.id: due = q.due
	offers = offers.filter(func(q): return q.id != o.id); promised = promised.filter(func(q): return q.id != o.id)
	used[hand] = day; paper -= int(o.paper); ink -= int(o.ink)
	var j := {id = o.id, tier = t.tier, hand = hand, quality = quality, start = day, done = day + int(o.days) - 1, due = due, pic = more.get("pic", {}), way = more.get("way", "under"), border = more.get("border", "")}
	if more.has("design") and not o.get("book", false):   # the picture is judged as it stands on the day it is printed
		j.design = more.design.duplicate(); j.border = j.design.get("border", ""); j.pic = whole(box.weigh(o, t, j.design)); last_border = j.border
		if o.ask.size(): last_inner = j.design.get("inner", "")
		if j.pic.has("judge") and j.pic.judge.secret and not j.pic.judge.v in found: found.append(j.pic.judge.v); j.combo = j.pic.judge.v
	designs.erase(o.id); desk = ""
	if o.days <= 1: return settle(j)
	tied[hand] = [j.done, "busy until %s" % day_name(j.done), day]
	if o.get("book", false): on_book = j
	else: running.append(j)
	return {}

## The sheet goes to its customer and the money comes in.
func settle(j: Dictionary) -> Dictionary:
	var o := order(j.id); var t := text_of(o, j.tier); var is_book: bool = o.get("book", false); var times := 2 if is_book else 1
	var f := forecast(o, t, j.hand, j.pic); var was := stage(); var talk0 := talk; var name0_ := name; var was_word := name_word()
	var late: bool = j.done > j.due
	f.whole = f.pay; f.pay = int(f.pay * PRINT[j.quality] * (BOOK.late if late else 1.0)); f.late = late; f.job = j; f.order = o; f.text = t; f.hand = j.hand; f.quality = j.quality
	pay("sheets", f.pay)
	add_talk(f.talk); f.talk = talk - talk0; f.tried = f.name; add_name(f.name); f.name = name - name0_
	if t.tier == "inflammatory": hot.append({day = day, title = t.headline, fined = false})
	if (t.tier != "plain" and t.heat > 0) or j.pic.get("heat", 0) >= 3: hot_day = day
	if t.tier != "plain": last_hot = day
	var p: Dictionary = book.people[o.from]; var because: Array = j.pic.get("because", []).duplicate()
	var g: int = 1 + int(j.pic.get("mood", 0))
	if f.liked: g += 1; because.append("likes the %s words" % t.tier)
	if f.disliked: g -= 2; because.append("dislikes the %s words" % t.tier)
	if j.quality == "spoiled": g -= 1; because.append("the print is spoiled")
	if late: g += BOOK.sour; because.append("it came late")
	var g0: int = goodwill[o.from]; think(o.from, g); f.goodwill = goodwill[o.from] - g0; f.because = because
	log.append({day = day, id = o.id, tier = t.tier, block = o.block, pay = f.pay, hand = j.hand, quality = j.quality, again = -1, ids = j.pic.get("ids", []), base = j.pic.get("base", ""), pic = j.get("design", {}), book = is_book, way = j.get("way", "under"), border = j.get("border", "")})
	if o.block != "": runs[o.block] = int(runs.get(o.block, 0)) + 1
	for w in j.pic.get("wood", []): runs[Box.key(w)] = box.runs(w) + 1
	if not o.from in known: known.append(o.from)
	if o.get("once", false) or is_book: finished.append(o.id)
	if o.get("done", "") != "": flags[o.done] = day
	if t.tone == "witchcraft" and t.tier != "plain": flags.namedWoman = day
	if tales.world.has(t.tone): tones[t.tone] = float(tones.get(t.tone, 0.0)) + WORLD.weight[t.tier] * times; last_sheet[t.tone] = [t.headline, o.from]
	for k in j.pic.get("tones", []): if tales.world.has(k): tones[k] = float(tones.get(k, 0.0)) + 1.0; last_sheet[k] = [t.headline, o.from]
	if name_word() != was_word: notes.append(["", "The trade has a new word for your shop: %s. %s" % [name_word().to_lower(), "Some customers will think twice; others will come because of it." if name > name0_ else "Honest customers will come more readily."]])
	if goodwill[o.from] == 0: leave(o.from); notes.append([o.from, "%s will not deal with you again." % person(o.from)])
	f.rose = stage() > was; f.purse = purse; f.talk_now = talk; f.mood = mood(o.from); f.name_word = name_word()
	if talk >= TALK.arrest: var s := taken("meter"); if s != "": notes.append(["sparrow", s])
	return f

func add_talk(n: int) -> void: talk = clampi(talk + n, 0, 100)
func add_name(n: int) -> void: name = clampi(name + n, 0, 100)
func think(who: String, n: int) -> void: goodwill[who] = clampi(goodwill[who] + n, 0, 10)

func can_buy(i: int) -> bool: return can_pay(GOODS[i][2])
func buy(i: int) -> void:
	if not can_buy(i): return
	pay("stock", -GOODS[i][2])
	if GOODS[i][0] == "paper": paper += GOODS[i][1]
	else: ink += GOODS[i][1]
## What it costs to have Pell's boy fetch what an order is short of.
## What a job uses up, at Ezra Pell’s price for one.
static func worth(o: Dictionary) -> int: return int(o.paper) * GOODS[0][2] + int(o.ink) * GOODS[2][2]
func fetch_cost(p: int, k: int) -> int: return maxi(0, p - paper) * GOODS[0][2] + maxi(0, k - ink) * GOODS[2][2]
func fetch(p: int, k: int) -> void: var c := fetch_cost(p, k); pay("stock", -c); paper = maxi(paper, p); ink = maxi(ink, k)
func can_burn() -> bool: return talk >= TALK.stages[0] and burned != day and can_pay(BURN.cost)
func burn() -> void:
	if can_burn(): burned = day; pay("burned", -BURN.cost); add_talk(-BURN.talk)

## Old sheets of a kind the town is hungry for again: no customer, no cutting, a day's work for one hand.
func reprints() -> Array:
	var out := []; var had := []
	var l := log.filter(func(x): return not x.book and x.again < 0 and wanted.get(text_of(order(x.id), x.tier).tone, -1) >= day and day - x.day >= AGAIN.after); l.sort_custom(func(a, b): return a.pay > b.pay)
	for x in l: if not x.id + x.tier in had and out.size() < AGAIN.show: had.append(x.id + x.tier); out.append(x)
	return out
func reprint(l: Dictionary, h: String) -> int:
	var o := order(l.id); var t := text_of(o, l.tier); paper -= int(o.paper); ink -= int(o.ink); used[h] = day; l.again = day
	var v := int(l.pay * AGAIN.pay); pay("sheets", v); add_talk(int(t.heat * AGAIN.heat))
	if t.tier != "plain" and t.heat > 0: hot_day = day; last_hot = day
	if talk >= TALK.arrest: var s := taken("meter"); if s != "": notes.append(["sparrow", s])
	return v

# ---------- offers ----------

func has(id: String) -> bool: return offers.any(func(q): return q.id == id) or promised.any(func(q): return q.id == id) or running.any(func(q): return q.id == id)
func offer(id: String) -> void:
	if has(id): return
	var o := order(id); offers.append({id = id, until = day + maxi(1, maxi(int(o.get("wait", 0)), int(book.people[o.from].patience))) - 1})
func due_of(o: Dictionary) -> int: return mini(LAST, day + maxi(1, int(o.due) + int(book.people[o.from].shift)) - 1)
func promise(id: String) -> void:
	offers = offers.filter(func(q): return q.id != id); promised.append({id = id, due = due_of(order(id))})
func refuse(id: String) -> void:
	offers = offers.filter(func(q): return q.id != id); think(order(id).from, -1)

func available(o: Dictionary) -> bool:
	return (o.get("needs", "") == "" or has_flag(o.needs)) and not o.id in finished and week_no() + 1 >= o.week and week_no() + 1 <= o.last and (not book.people[o.from].story or o.from in met) and not o.from in gone

func fill(extra := 0) -> void:
	var most := OFFERS + (1 if jm else 0) + (1 if "loft" in gear else 0); var n := offers.filter(func(q): return not order(q.id).get("book", false)).size()
	if extra: most = n + extra
	elif day == 0 and log.is_empty() and offers.is_empty(): for o in book.orders: if o.first: offer(o.id); n += 1
	var early: bool = week_no() + 1 <= box.d.early.weeks   # in the first week, what your box can already show comes more often
	while n < most:
		var there := offers + promised + running; var who := there.map(func(q): return order(q.id).from); var cuts := there.map(func(q): return order(q.id).block)
		var all: Array = book.orders.filter(func(o): return not has(o.id) and available(o) and pull(o.from) > 0.0 and o.weight > 0)
		var fresh: Array = all.filter(func(o): return not log.any(func(l): return l.id == o.id))
		var pool: Array = fresh if fresh.size() else all
		var apart: Array = pool.filter(func(o): return not o.from in who and (o.block == "" or not o.block in cuts))   # not two from one customer, while there is a choice
		pool = apart if apart.size() else pool; var less := figures_less(pool)
		var o := draw(pool, func(o): return (less if o.ask.size() and not book.people[o.from].story else 1.0) * pull(o.from) * o.weight * maxi(1, goodwill[o.from]) * (2.0 if o.texts.any(func(t): return wanted.get(t.tone, -1) >= day) else 1.0) * (box.d.early.covered if early and covered(o) else 1.0), func(_x): pass)
		if o.is_empty(): break
		offer(o.id); n += 1
	if extra: return
	if "bookpress" in gear and on_book.is_empty() and not (offers + promised).any(func(q): return order(q.id).get("book", false)) and rng.randf() < BOOK.chance:
		var pool: Array = book.books.filter(func(b): return not b.story and available(b) and pull(b.from) > 0.0)
		if pool.size(): offer(pool[rng.randi() % pool.size()].id)

## Two offers in three want a whole block and one in three a figure, whatever happens to be left to choose from: how much less, or more,
## the figure jobs count for. The stories' own jobs stand outside this.
func figures_less(pool: Array) -> float:
	var sum := [0.0, 0.0]
	for o in pool: if not book.people[o.from].story: sum[int(o.ask.size() > 0)] += pull(o.from) * o.weight * maxi(1, goodwill[o.from])
	return sum[0] / (2.0 * sum[1]) if sum[0] > 0.0 and sum[1] > 0.0 else 1.0

## Whether something in your box shows each thing an order asks for.
func covered(o: Dictionary) -> bool: return o.ask.all(func(t): return parts.any(func(id): return t in box.P[id].tags))

## How likely a customer is to try your shop: the sober ones shun a bad name, and the others come for it.
func pull(who: String) -> float:
	match book.people[who].standing:
		"honest": return clampf((70.0 - name) / 40.0, 0.0, 1.0)
		"shady": return clampf((name - 40.0) / 30.0, 0.0, 1.0)
		"godly": return clampf((15.0 - name) / 10.0, 0.0, 1.0)
	return 1.0

# ---------- the stories ----------

func has_flag(f: String) -> bool: return flags.has(f)

func story_ok(s: Dictionary) -> bool:
	var w: Dictionary = s.when
	if s.id in heard or (s.who != "" and s.who != "hale" and s.who in gone) or (s.when.has("own") and not s.when.own in gear) or day < w.get("dayFrom", 0): return false
	if not w.get("flags", []).all(has_flag) or w.get("notFlags", []).any(has_flag): return false
	if w.has("after") and not (has_flag(w.after.flag) and day - int(flags[w.after.flag]) >= w.after.days): return false
	return w.get("known", []).all(func(k): return k in known)

func pick_story() -> Dictionary:
	for s in tales.stories:
		if not story_ok(s) or rng.randf() >= s.when.get("chance", 1.0): continue
		if s.who != "" and book.people[s.who].standing in ["honest", "godly"] and not s.who in met and rng.randf() >= pull(s.who): continue   # an honest man will not come to a notorious shop
		heard.append(s.id); return s
	return {}

## Choices this shop could make at all; the ones it cannot make today say why (cant).
func choices(s: Dictionary) -> Array: return s.get("choices", []).filter(func(c): return c.if.get("flags", []).all(has_flag) and not c.if.get("notFlags", []).any(has_flag))
func cant(s: Dictionary, c: Dictionary) -> String:
	var e: Dictionary = c.effect
	if int(c.if.get("purse", 0)) > 0 and not can_pay(int(c.if.purse)): return "Mother Gilby will lend no more"
	if e.has("print"):
		if free_hand() == "": return "Nobody is free to print it today"
		if not can_pay(fetch_cost(int(e.print.paper), int(e.print.ink)) - int(e.get("purse", 0))): return "You can’t pay for the paper and ink"
	return ""
## What the purse cannot cover is borrowed, and said beforehand.
func on_credit(c: Dictionary) -> String:
	var after := purse + int(c.effect.get("purse", 0)); if c.effect.has("print"): after -= fetch_cost(int(c.effect.print.paper), int(c.effect.print.ink))
	return "You would owe Mother Gilby %s." % money(-after) if after < 0 and after < purse else ""

## What a choice, a fortune or a sheet does. Returns the words that follow; the short tally of it is left in `said`.
func apply(e: Dictionary, head := "story") -> String:
	said = []
	var worked: bool = not e.has("unless") or rng.randf() < e.unless.chance
	var then: String = e.get("then", "")
	if e.has("print"):
		var c := fetch_cost(int(e.print.paper), int(e.print.ink)); if c: fetch(int(e.print.paper), int(e.print.ink)); said.append("Ezra Pell’s boy fetches what you were short of, for %s." % money(c))
		var h := free_hand(); paper -= int(e.print.paper); ink -= int(e.print.ink); used[h] = day; said.append({you = "You print it yourself.", boy = "The apprentice prints it.", jm = "The journeyman prints it."}[h])
	if e.has("purse") and (worked or e.purse < 0):
		var d := int(e.purse)
		pay(head, d); if d: said.append(("%s comes in." if d > 0 else "It costs you %s.") % money(absi(d)))
	if e.has("paperHalf"): var l := paper - paper / 2; paper -= l; if l: said.append("You lose %s." % count(l, "ream"))
	for k in ["paper", "ink"]:
		if e.has(k): var a: int = get(k); set(k, maxi(0, a + int(e[k]))); var d: int = get(k) - a; if d: said.append("%s %s." % ["You gain" if d > 0 else "You lose", count(absi(d), "ream" if k == "paper" else "pot")])
	if e.has("heat"): var a := talk; add_talk(int(e.heat)); if talk != a: said.append("The talk goes %s to %d." % ["up" if talk > a else "down", talk])
	if e.has("rep"):
		var a := name; if e.rep > 0 or mends(): add_name(int(e.rep))
		said.append("Your name is the worse for it." if name > a else ("Your name is the better for it." if name < a else ("Your name is no better: the trade remembers your last hot sheet." if e.rep < 0 and not mends() else "")))
	if e.has("rest"):
		var w: String = e.get("why", "ill today" if e.rest.size() == 1 else "idle, for the press is broken")
		for x in e.rest:
			var h: String = {you = "you", appr = "boy", jm = "jm"}[x]
			if tied.has(h) and int(tied[h][0]) >= day:
				var on_b: bool = not on_book.is_empty() and on_book.hand == h
				if on_b and e.has("mainPress"): continue
				tied[h][0] += 1; for j in ([on_book] if on_b else running): if j.hand == h: j.done += 1; said.append("The work on the press will be a day later.")
			else: idle[h] = [day, w]
	if e.has("bookDelay") and not on_book.is_empty(): on_book.done += 1; tied[on_book.hand][0] += 1
	if e.has("demand"): wanted[e.demand] = day + WORLD.wanted; said.append("The town wants more of it.")
	for f in e.get("flag", []): flags[f] = day
	for f in e.get("unflag", []): flags.erase(f)
	for k in e.get("goodwill", {}): think(k, int(e.goodwill[k]))
	if e.has("honest"): for k in goodwill: if book.people[k].standing == "honest" and not k in gone: think(k, int(e.honest))
	for k in e.get("gone", []): leave(k); said.append("%s is gone for good." % person(k))
	for k in e.get("meet", []): if not k in met: met.append(k)
	for k in ["offer", "book"]: if e.has(k): offer(e[k]); said.append("There is a new order at the counter." if k == "offer" else "There is a book offered at the counter.")
	if e.has("part"): var id: String = box.gift(); said.append("In your box of designs now: %s." % Box.lc(box.P[id].name) if id != "" else "There is nothing in it that you don’t have.")
	if e.has("shield"): shield = true; said.append("Mr Sparrow owes you a favour: once, Mr Hale will not take you.")
	said = said.filter(func(x): return x != "")
	if e.has("risk") and rng.randf() < e.risk:
		taken("raid")
		if over != "": return "You talk fast, but not well enough. Mr Hale’s men go down the cellar steps with their lanterns, and come up with Tench’s forme."
	if not worked: var first := said.duplicate(); var t := apply(e.unless.effect, head); said = first + said; return t if t != "" else then
	return then

func leave(who: String) -> void:
	if who in gone: return
	gone.append(who); offers = offers.filter(func(q): return order(q.id).from != who); promised = promised.filter(func(q): return order(q.id).from != who)

## Mr Hale comes for you. Mr Sparrow's favour, if you have it, stops him once. Returns what is said if it does.
func taken(how: String) -> String:
	if not shield: over = "arrested"; why = how; return ""
	shield = false; warrant = -1; talk = mini(talk, TALK.stages[2] - 10)
	return {raid = "Mr Hale’s men come down your cellar steps, and go up them again empty-handed.", meter = "Mr Hale comes to take you, warrant or no warrant, and goes away again without you.",
		warrant = "Mr Hale comes with the warrant, and goes away again without serving it."}[how] + " A word from Mr Sparrow of the Committee has reached the magistrate. That favour is spent; the next time, nobody will stop him."

# ---------- the end of a day ----------

## Closing up: long work that dries tonight is delivered, Tench's press earns and may be found, and on a Saturday everybody is paid.
## Returns {done: [accounts], report: {} or the week's}.
func close() -> Dictionary:
	var out := {done = [], report = {}}
	if not on_book.is_empty() and (on_book.done <= day or day >= LAST): var j := on_book; on_book = {}; tied.erase(j.hand); out.done.append(settle(j))
	for j in running.filter(func(j): return j.done <= day or day >= LAST): out.done.append(settle(j))
	running = running.filter(func(j): return not (j.done <= day or day >= LAST))
	if over != "": return out
	if has_flag("secret"):
		var h := has_flag("hotSecret")
		pay("cellar", CELLAR.pay * (CELLAR.hot if h else 1))
		if rng.randf() < CELLAR.raid + talk * CELLAR.by_talk + (CELLAR.hot_raid if h else 0.0) + (CELLAR.suspect if has_flag("sparrowSuspects") else 0.0) + (CELLAR.boy if has_flag("apprTalks") else 0.0): flags.raidNow = day
	if jm: wages += WAGE
	if jm and jm_leaving and not (tied.has("jm") and int(tied.jm[0]) > day): jm = false; jm_leaving = false; notes.append(["", "His work done, the journeyman takes his coat and goes to try another shop."])
	if saturday():
		pay("rent", -RENT); if wages: pay("wages", -wages); wages = 0
		if purse < 0: pay("interest", -ceili(-purse * DEBT.interest))
		if purse < -DEBT.limit: over = "bailiffs"
		out.report = week.duplicate(true); out.report.merge({purse = purse, week = week_no() + 1, name = name_word(), better = name - name0, talk = talk, sheets = log.filter(func(l): return int(l.day) / DAYS == week_no())})
		week = {"in": {}, "out": {}}; name0 = name
	if over == "" and day >= LAST: over = "season"
	return out

# ---------- the morning ----------

## A new day: your sheets do their work in the world, the talk cools, the law may call, new orders and stories come in.
## Returns the news: [{who, title, text, art, tally, tale}]; one with a tale waits for your choice.
func morning() -> Array:
	day += 1; said = []; desk = ""
	var news := []; var note := func(who: String, text: String) -> void: news.append({who = who, title = "", text = text, art = "", tally = [], tale = {}})
	for n in notes: note.call(n[0], n[1])
	notes = []
	if day % DAYS == 0 and week_no() < tales.colours.size(): var c: Dictionary = tales.colours[week_no()]; news.append({who = "pell", title = "", text = "Ezra Pell’s cart is at the door with the week’s goods: %s for ink, and %s for paper. Everything you print this week will be in them." % [c.inkName, c.paperName], art = "popwagon", tally = [], tale = {}})
	var w := world_turns(); if not w.is_empty(): news.append(w)
	if standing.on: restock(note)
	add_talk(-TALK.cool - (TALK.still if hot_day < day - 1 else 0))
	if stage() > told: for k in range(told + 1, stage() + 1): note.call("hale", ["", "News of your sheets is getting about. People ask at the stalls who printed them.",
		"Officers of the law are asking questions, and Mr Hale has been seen at the stalls in Paul’s Churchyard. From now on he can trace your inflammatory sheets, and fine you 3s for each.", ""][k])
	told = stage()
	if day % DAYS >= DAYS - 2 and purse < RENT + wages + (WAGE * (DAYS - day % DAYS) if jm else 0):
		var due := RENT + wages + (WAGE * (DAYS - day % DAYS) if jm else 0)
		note.call("gilby", "%s the rent%s to %s, and there is %s in the purse. Old Mother Gilby lends the rest at 10 in the hundred a week, but owe her more than £1 on a Saturday night and the bailiffs come." % ["Tonight" if saturday() else "Tomorrow night", " and wages come" if due > RENT else " comes", money(due), "only " + money(purse) if purse > 0 else "nothing"])
	for q in promised.filter(func(q): return q.due < day): var o := order(q.id); think(o.from, -2); note.call(o.from, "%s waited in vain for the sheet you promised, and tells anyone who’ll listen." % person(o.from))
	promised = promised.filter(func(q): return q.due >= day)
	if warrant >= 0:
		if talk < TALK.clear: warrant = -1; note.call("hale", "“Not today,” says Mr Hale, and puts the warrant back in his coat. “Keep it so.”")
		elif day >= warrant:
			var s := taken("warrant"); if over != "": return news
			note.call("sparrow", s)
		else: note.call("hale", "The warrant stands. Bring the talk below %d by %s morning, or Mr Hale will serve it. It is at %d." % [TALK.clear, day_name(warrant), talk])
	elif talk >= TALK.stages[2]:
		warrant = day + TALK.days
		note.call("hale", "The magistrate has signed a warrant. You have until %s morning to bring the talk below %d, or Mr Hale will serve it. It is at %d. Print something godly, take nothing hot, burn what you have." % [day_name(warrant), TALK.clear, talk])
	if talk >= TALK.stages[1]:
		var found := hot.filter(func(h): return not h.fined and h.day > day - TALK.back)
		if found.size():
			for h in found: h.fined = true
			var f := int(TALK.fine) * found.size(); pay("fines", -f)
			note.call("hale", "Mr Hale’s men find copies of %s at a stall in Paul’s Churchyard and trace %s to your press. The fine is %s." % [" and ".join(found.map(func(h): return "“%s”" % Page.title(h.title))), "it" if found.size() == 1 else "them", money(f)])
	hot = hot.filter(func(h): return h.day >= day - 6)
	for q in offers.filter(func(q): return q.until < day):
		var who: String = order(q.id).from; think(who, -1); note.call(who, "%s gave up waiting for an answer, and took the work elsewhere." % person(who))
	offers = offers.filter(func(q): return q.until >= day)
	for who in goodwill:
		if goodwill[who] == 0 and not who in gone and book.orders.any(func(o): return o.from == who): leave(who); note.call(who, "%s will not deal with you again." % person(who))
	fill()
	for k in designs.keys(): if not has(k): designs.erase(k)
	var e := pick_fortune()
	if not e.is_empty():
		if e.choices.is_empty(): apply(e.effect, "luck"); news.append({who = "", title = e.title, text = e.text, art = e.art, tally = said.duplicate(), tale = {}})
		else: news.append({who = "", title = e.title, text = e.text, art = e.art, tally = [], tale = e})
	var s := pick_story()
	if not s.is_empty(): news.append({who = s.who, title = s.title, text = s.text, art = s.art, tally = [], tale = s})
	return news.filter(func(n): return n.text != "")

## Pell's standing order: a ream and a pot in turn up to your levels, never on credit.
func restock(note: Callable) -> void:
	var p := 0; var k := 0; var short := false
	while paper + p < standing.paper or ink + k < standing.ink:
		var any := false
		if paper + p < standing.paper: if purse - p * 12 - k * 8 >= 12: p += 1; any = true
		else: short = true
		if ink + k < standing.ink: if purse - p * 12 - k * 8 >= 8: k += 1; any = true
		else: short = true
		if not any: break
	if p + k == 0:
		if short: note.call("pell", "Ezra Pell calls with your standing order, sees the purse, and goes away again.")
		return
	paper += p; ink += k; pay("stock", -(p * 12 + k * 8)); brought = "Pell has brought %s for %s." % [" and ".join(([count(p, "ream")] if p else []) + ([count(k, "pot")] if k else [])), money(p * 12 + k * 8)]
var brought := ""

func pick_fortune() -> Dictionary:
	var cursed := has_flag("cursed")
	if tales.fortunes.is_empty() or rng.randf() >= (LUCK.cursed if cursed else LUCK.chance): return {}
	return draw(tales.fortunes.filter(func(e):
		var n: Dictionary = e.needs
		return (not cursed or e.bad) and day - int(fired.get(e.id, -99)) > 12 and (not n.has("gear") or n.gear in gear) and not n.get("notGear", "") in gear and (not n.has("book") or not on_book.is_empty()) and (not n.has("jm") or jm)),
		func(e): return e.weight, func(e): fired[e.id] = day)

func draw(pool: Array, weigh: Callable, then: Callable) -> Dictionary:
	if pool.is_empty(): return {}
	var sum := 0.0
	for x in pool: sum += weigh.call(x)
	var r := rng.randf() * sum
	for x in pool:
		r -= weigh.call(x)
		if r <= 0.0 or x == pool.back(): then.call(x); return x
	return {}

## What your sheets do out in the world: each adds to the tally of its kind, and a high tally may break out some morning.
func world_turns() -> Dictionary:
	var best := {}
	for k in tones: tones[k] = float(tones[k]) * WORLD.fade
	for k in tales.world:
		if not last_sheet.has(k) or day - int(fired.get(k, -99)) < WORLD.rest: continue
		var ss: Array = tales.world[k].stages.filter(func(s): return tones.get(k, 0.0) >= s.at)
		if ss.is_empty(): continue
		var v: float = tones[k] / tales.world[k].stages[0].at
		if best.is_empty() or v > best.v: best = {v = v, k = k, s = ss.back()}
	if best.is_empty() or rng.randf() >= WORLD.chance: return {}
	fired[best.k] = day; var l: Array = last_sheet[best.k]
	apply(best.s.effect, "world")
	return {who = "", title = best.s.title, text = String(best.s.text).replace("{sheet}", "“%s”" % Page.title(l[0])).replace("{who}", person(l[1])), art = tales.world[best.k].art, tally = said.duplicate(), tale = {}}

# ---------- keeping your place ----------

func pack() -> String:
	var d := {v = VERSION}
	for k in KEEP: d[k] = get(k)
	return JSON.stringify(d)
## The cuts of 1720 and after were put by (2027-01-04): a kept game that has one, or a job for it, finds a cut of the period in its place.
const PERIOD := {"pophearthfire": "bkdoor", "poppipe": "bkpipe", "popbedchamber": "bkfast", "popflying": "bkswim", "popconjurer": "bkhorns", "popbundle": "bkshopwife", "popbsickbed": "bkdeathbed", "popbring": "bkmaypole", "popbwitchbeast": "bkcrones", "popbcircle": "bklambe", "popbcunning": "bkplough", "popbstars": "bkastronomer", "popbupside": "bklantern", "popforge": "bkladle", "poppitchfork": "bkhellmouth", "popchurchdragon": "bkfish", "pophalldragon": "bkhalberds", "popstormship": "bkships", "popseadevil": "bktown", "poproom": "bkscaffold", "popchurch": "bkcounter",
	"wfsabbath": "bksabbath", "wfimps": "bkgifts", "wffeast": "bkfeast", "wfbroom": "bkgoatflight", "wfserpent": "bkserpent"}
const PERIOD_JOB := {"b-hearthfire": "b-door", "b-edchamber": "b-fast", "b-flying": "b-swim", "b-conjurer": "b-horns", "b-undle": "b-shopwife", "b-sickbed": "b-deathbed", "b-ring": "b-maypole", "b-witchbeast": "b-crones", "b-circle": "b-lambe", "b-cunning": "b-plough", "b-stars": "b-astronomer", "b-upside": "b-lantern", "b-forge": "b-ladle", "b-pitchfork": "b-hellmouth", "b-churchdragon": "b-fish", "b-halldragon": "b-halberds", "b-stormship": "b-ships", "b-seadevil": "b-town", "b-room": "b-scaffold", "b-church": "b-counter"}
func unpack(s: String) -> bool:
	if s == "": return false
	for m in [PERIOD, PERIOD_JOB]: for k in m: s = s.replace("\"%s\"" % k, "\"%s\"" % m[k])
	var d = JSON.parse_string(s)
	if not d is Dictionary or d.get("v") != VERSION: return false
	for k in KEEP:
		if not d.has(k): return false
		var x = get(k)
		set(k, whole(d[k]))
	for k in tones: tones[k] = float(tones[k])
	return (offers + promised + running).all(func(q): return not order(q.id).is_empty())

## A saved game comes back with every number a fraction: the whole ones are made whole again.
static func whole(x):
	if x is float and x == floorf(x): return int(x)
	if x is Array: return x.map(whole)
	if x is Dictionary: for k in x: x[k] = whole(x[k])
	return x
