class_name Ledger
extends RefCounted
## The books of the shop: purse, paper and ink, the town's talk, the shop's name, what each customer thinks of you,
## who is at the counter this morning, the apprentice, the stories, the law. No screens here, only rules;
## all money is in pence (12 a shilling, 240 a pound). Days count from 0.

const WEEKS := 4
const DAYS := 6                # Monday to Saturday; shut on the Sabbath
const RENT := 288              # 24s, every Saturday night
const START := {purse = 120, paper = 4, ink = 3}
const GOODS := [["paper", 1, 12, "A ream of paper"], ["paper", 6, 60, "Six reams"], ["ink", 1, 8, "A pot of ink"], ["ink", 4, 28, "Four pots"]]
const TRUST := 36              # Ezra Pell lets the purse go this far below nothing, so that nobody is ever stuck
const PAY := {base = 14.0, share = 0.15, hot = 0.8, liked = 1.15, disliked = 0.65, top = 150.0}   # two sheets a day have to feed the shop
const PRINT := {clean = 1.0, pale = 0.85, spoiled = 0.5}
const BOY := {pay = 0.85, clean = 0.60, pale = 0.33}   # the apprentice's rough work, and his luck
const TALK := {cool = 9, still = 4, stages = [40, 60, 80], names = ["Quiet", "Talked of", "Enquiries", "Warrant"], clear = 60, arrest = 100, days = 3, back = 3, fine = 36}
const BURN := {cost = 48, talk = 15}
const NAME := {start = 25, pious = -4, plain = -1, sensational = 5, inflammatory = 10, crouch = 2, clean = 4, full = 30.0, bonus = 0.4, stages = [[0, "Godly"], [20, "Respectable"], [40, "Talked about"], [60, "Disreputable"], [80, "Notorious"]]}
const MOODS := [[8, "Loyal"], [6, "Friendly"], [4, "Content"], [2, "Cool"], [0, "Angry"]]
const CELLAR := {pay = 24, raid = 0.04, by_talk = 0.002, hot = 2, hot_raid = 0.04, suspect = 0.05, boy = 0.02}
const LUCK := {chance = 0.25, cursed = 0.5}
const WORLD := {weight = {"plain": 1, "sensational": 2, "inflammatory": 3}, fade = 0.85, chance = 0.5, rest = 3, wanted = 5}
const HEADS := {sheets = "Sheets sold", stock = "Paper and ink", fines = "Fines", burned = "Sheets burned", cellar = "Amos Tench, for the cellar", luck = "Good and bad fortune", world = "What your sheets did in the world", story = "Other dealings", rent = "Rent"}
const VERSION := 2
const KEEP := ["day", "purse", "paper", "ink", "talk", "name", "goodwill", "gone", "offers", "seen", "shelf", "warrant", "hot", "arrears", "week", "weeks", "burned", "printed", "clean", "by_boy", "over", "why", "night", "told", "last_hot",
	"flags", "heard", "known", "shield", "wanted", "tones", "last_sheet", "fired", "finished", "season"]

var book := {}
var tales := {}
var rng := RandomNumberGenerator.new()
var day := 0
var purse: int = START.purse
var paper: int = START.paper
var ink: int = START.ink
var talk := 0
var name := NAME.start
var goodwill := {}
var gone := []
var offers := []               # [{id, until, came}]: until is the last morning each will still be there
var seen := {}                 # order: the day it last came in
var shelf := {}                # blocks already cut
var warrant := -1              # the morning it is served, or -1
var hot := []                  # [{day, title, fined}]: inflammatory sheets the law may trace
var arrears := 0
var week := {}                 # what came in and went out this week, by heading: {in: {}, out: {}}
var season := {}               # and since the beginning
var weeks := []
var burned := -1
var printed := 0
var clean := 0
var by_boy := 0
var over := ""                 # arrested, bailiffs, season
var why := ""                  # how you were taken: warrant, meter, raid
var night := ""                # how last night went
var told := 0                  # how far up the talk Mr Hale last spoke of
var last_hot := -9
var flags := {}                # what has happened in the stories: {name: the day it did}
var heard := []                # stories already told
var known := []                # customers you have printed for
var shield := false            # Mr Sparrow's favour
var wanted := {}               # a kind of news the town is hungry for: {tone: last day}
var tones := {}                # how much of each kind you have put into the world
var last_sheet := {}           # {tone: [title, customer]}
var fired := {}                # {tone: day its last consequence came}
var finished := []             # orders that come only once, and have been printed
# only for today, never kept
var you := ""                  # why you cannot print, or "" if you still can
var boy := ""                  # the same for the apprentice
var said := []                 # what has just happened, in short words

func _init(b: Dictionary, t: Dictionary = {}) -> void:
	book = b; tales = t if not t.is_empty() else {stories = [], fortunes = [], world = {}}
	for k in book.people: goodwill[k] = 5
	week = {"in": {}, "out": {}}; season = {"in": {}, "out": {}}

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

func order(id: String) -> Dictionary: return book.orders.filter(func(o): return o.id == id)[0]
func saturday() -> bool: return day % DAYS == DAYS - 1
func week_no() -> int: return day / DAYS
static func day_name(d: int) -> String: return ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][d % DAYS]
func stage() -> int: return TALK.stages.filter(func(x): return talk >= x).size()
func name_word() -> String: return NAME.stages.filter(func(x): return name >= x[0]).back()[1]
func mood(who: String) -> String: return MOODS.filter(func(x): return goodwill[who] >= x[0])[0][1]
func person(who: String) -> String: return book.people[who].name

# ---------- what a sheet is worth, and what it does ----------

func forecast(o: Dictionary, t: Dictionary, hand := "you") -> Dictionary:
	var p: Dictionary = book.people[o.from]
	var liked: bool = t.tier in p.likes; var disliked: bool = t.tier in p.dislikes
	var v: float = (PAY.base + PAY.share * minf(o.pay, PAY.top + (o.pay - PAY.top) * 0.4 if o.pay > PAY.top else o.pay)) * p.haggle * (1.0 + (t.mult - 1.0) * PAY.hot) * (1.0 + (goodwill[o.from] - 5) * 0.04)
	if liked: v *= PAY.liked
	if disliked: v *= PAY.disliked
	if p.standing in ["honest", "godly"]: v *= 1.0 + NAME.bonus * clampf((NAME.full - name) / NAME.full, 0, 1)
	if hand == "boy": v *= BOY.pay
	var n: int = NAME[t.tier]
	if t.tier == "plain": n = NAME.pious if t.tone == "pious" else NAME.plain
	n += int(o.get("name", 0)) / 2 + (NAME.crouch if o.from == "crouch" else 0)
	if n < 0 and not mends(): n = 0
	return {pay = int(round(v / 2.0)) * 2, talk = int(t.heat), name = maxi(n, -name), liked = liked, disliked = disliked}

func mends() -> bool: return day - last_hot >= NAME.clean

## The sheet goes to its customer and the money comes in.
func deliver(o: Dictionary, t: Dictionary, quality: String, hand := "you") -> Dictionary:
	var f := forecast(o, t, hand); var was := stage(); var talk0 := talk; var name0 := name
	f.whole = f.pay; f.pay = int(f.pay * PRINT[quality]); f.quality = quality; f.hand = hand; f.order = o; f.text = t
	pay("sheets", f.pay)
	add_talk(f.talk); f.talk = talk - talk0; add_name(f.name); f.name = name - name0
	if t.tier == "inflammatory": hot.append({day = day, title = t.headline, fined = false})
	if t.tier != "plain": last_hot = day
	var p: Dictionary = book.people[o.from]; var because := []
	var g := 1
	if f.liked: g += 1; because.append("likes the words")
	if f.disliked: g -= 3; because.append("dislikes the words")
	if quality == "spoiled": g -= 2; because.append("the print is spoiled")
	if quality == "pale" and p.picky: g -= 1; because.append("the print is pale")
	f.goodwill = g; f.because = because; think(o.from, g)
	printed += 1
	if quality == "clean": clean += 1
	if hand == "boy": by_boy += 1
	shelf[o.block] = true; seen[o.id] = day
	if not o.from in known: known.append(o.from)
	if o.get("once", false): finished.append(o.id)
	if o.get("done", "") != "": flags[o.done] = day
	if t.tone == "witchcraft" and t.tier != "plain": flags.namedWoman = day
	if t.tone != "": tones[t.tone] = float(tones.get(t.tone, 0.0)) + WORLD.weight[t.tier]; last_sheet[t.tone] = [t.headline, o.from]
	offers = offers.filter(func(q): return q.id != o.id)
	f.rose = stage() > was
	return f

func add_talk(n: int) -> void: talk = clampi(talk + n, 0, 100)
func add_name(n: int) -> void: name = clampi(name + n, 0, 100)
func think(who: String, n: int) -> void: goodwill[who] = clampi(goodwill[who] + n, 0, 10)

func short_of(reams := 1, pots := 1) -> String: return "" if paper >= reams and ink >= pots else ("paper or ink" if paper < reams and ink < pots else ("paper" if paper < reams else "ink"))
func use_stock() -> void: paper -= 1; ink -= 1
func can_buy(i: int) -> bool: return purse - GOODS[i][2] >= (-TRUST if GOODS[i][1] == 1 else 0)
func buy(i: int) -> void:
	if not can_buy(i): return
	pay("stock", -GOODS[i][2])
	if GOODS[i][0] == "paper": paper += GOODS[i][1]
	else: ink += GOODS[i][1]
func can_burn() -> bool: return talk >= TALK.stages[0] and burned != day and purse >= BURN.cost
func burn() -> void:
	if can_burn(): burned = day; pay("burned", -BURN.cost); add_talk(-BURN.talk)

## The apprentice's luck with a sheet.
func boy_prints() -> String:
	var r := rng.randf(); return "clean" if r < BOY.clean else ("pale" if r < BOY.clean + BOY.pale else "spoiled")

# ---------- the stories ----------

func has_flag(f: String) -> bool: return flags.has(f)

func story_ok(s: Dictionary) -> bool:
	var w: Dictionary = s.when
	if s.id in heard or (s.who != "" and s.who != "hale" and s.who in gone) or day < w.get("dayFrom", 0): return false
	if not w.get("flags", []).all(has_flag) or w.get("notFlags", []).any(has_flag): return false
	if w.has("after") and not (has_flag(w.after.flag) and day - int(flags[w.after.flag]) >= w.after.days): return false
	return w.get("known", []).all(func(k): return k in known)

func pick_story() -> Dictionary:
	for s in tales.stories:
		if not story_ok(s) or rng.randf() >= s.when.get("chance", 1.0): continue
		if s.who != "" and book.people[s.who].standing in ["honest", "godly"] and not s.who in known and rng.randf() >= pull(s.who): continue   # an honest man will not come to a notorious shop
		heard.append(s.id); return s
	return {}

## Choices this shop could make at all; the ones it cannot make today say why (cant).
func choices(s: Dictionary) -> Array: return s.get("choices", []).filter(func(c): return c.if.get("flags", []).all(has_flag) and not c.if.get("notFlags", []).any(has_flag))
func cant(s: Dictionary, c: Dictionary) -> String:
	if s.choices.size() == 1: return ""
	var cost: int = maxi(int(c.if.get("purse", 0)), -int(c.effect.get("purse", 0)))
	if cost > maxi(purse, 0): return "The purse can’t cover it"
	if c.effect.has("print"):
		if boy != "" and you != "": return "Nobody is free to print it today"
		var x := short_of(int(c.effect.print.paper), int(c.effect.print.ink)); if x != "": return "You have no %s" % x.replace(" or ", " and no ")
	return ""

## What a choice, a fortune or a sheet does. Returns the words that follow; the short tally of it is left in `said`.
func apply(e: Dictionary, head := "story") -> String:
	said = []
	var worked: bool = not e.has("unless") or rng.randf() < e.unless.chance
	var then: String = e.get("then", "")
	if e.has("print"): paper -= int(e.print.paper); ink -= int(e.print.ink); if boy == "": boy = "at the press with that sheet"; said.append("The apprentice prints it.")
	else: you = "You have printed today already"; said.append("You print it yourself.")
	if e.has("purse") and (worked or e.purse < 0):
		var d := int(e.purse); if d < 0: d = -mini(-d, maxi(purse, 0))
		pay(head, d); if d: said.append(("%s comes in." if d > 0 else "It costs you %s.") % money(absi(d)))
	if e.has("paperHalf"): var l := paper - paper / 2; paper -= l; if l: said.append("You lose %s." % count(l, "ream"))
	for k in ["paper", "ink"]:
		if e.has(k): var a: int = get(k); set(k, maxi(0, a + int(e[k]))); var d: int = get(k) - a; if d: said.append("%s %s." % ["You gain" if d > 0 else "You lose", count(absi(d), "ream" if k == "paper" else "pot")])
	if e.has("heat"): var a := talk; add_talk(int(e.heat)); if talk != a: said.append("The talk goes %s to %d." % ["up" if talk > a else "down", talk])
	if e.has("rep"):
		var a := name; if e.rep > 0 or mends(): add_name(int(e.rep))
		said.append("Your name is the worse for it." if name > a else ("Your name is the better for it." if name < a else ("Your name is no better: the trade remembers your last hot sheet." if e.rep < 0 and not mends() else "")))
	if e.has("rest"):
		var w: String = e.get("why", "ill today" if e.rest.size() == 1 else "")
		if "appr" in e.rest: boy = w if w != "" else "idle: the press is broken"
		if "you" in e.rest: you = "The press is broken today"
	if e.has("demand"): wanted[e.demand] = day + WORLD.wanted; said.append("The town wants more of it.")
	for f in e.get("flag", []): flags[f] = day
	for f in e.get("unflag", []): flags.erase(f)
	for k in e.get("goodwill", {}): think(k, int(e.goodwill[k]))
	if e.has("honest"): for k in goodwill: if book.people[k].standing == "honest" and not k in gone: think(k, int(e.honest))
	for k in e.get("gone", []): leave(k); said.append("%s is gone for good." % person(k))
	if e.has("offer"): offer(e.offer, true)
	if e.has("shield"): shield = true; said.append("Mr Sparrow owes you a favour: once, Mr Hale will not take you.")
	said = said.filter(func(x): return x != "")
	if e.has("risk") and rng.randf() < e.risk:
		taken("raid")
		if over != "": return "You talk fast, but not well enough. Mr Hale’s men go down the cellar steps with their lanterns, and come up with Tench’s forme."
	if not worked: var first := said.duplicate(); var t := apply(e.unless.effect, head); said = first + said; return t if t != "" else then
	return then

static func count(n: int, what: String) -> String: return "no %ss" % what if n < 1 else ("one " + what if n == 1 else "%d %ss" % [n, what])

func leave(who: String) -> void:
	if who in gone: return
	gone.append(who); offers = offers.filter(func(q): return order(q.id).from != who)

## Mr Hale comes for you. Mr Sparrow's favour, if you have it, stops him once. Returns what is said if it does.
func taken(how: String) -> String:
	if not shield: over = "arrested"; why = how; return ""
	shield = false; warrant = -1; talk = mini(talk, TALK.stages[2] - 10)
	return {raid = "Mr Hale’s men come down your cellar steps, and go up them again empty-handed.", meter = "Mr Hale comes to take you, warrant or no warrant, and goes away again without you.",
		warrant = "Mr Hale comes with the warrant, and goes away again without serving it."}[how] + " A word from Mr Sparrow of the Committee has reached the magistrate. That favour is spent; the next time, nobody will stop him."

# ---------- the end of a day ----------

## Night: Tench's press in the cellar earns, and may be found.
func evening() -> void:
	if not has_flag("secret"): return
	var h := has_flag("hotSecret")
	pay("cellar", CELLAR.pay * (CELLAR.hot if h else 1))
	if rng.randf() < CELLAR.raid + talk * CELLAR.by_talk + (CELLAR.hot_raid if h else 0.0) + (CELLAR.suspect if has_flag("sparrowSuspects") else 0.0) + (CELLAR.boy if has_flag("apprTalks") else 0.0): flags.raidNow = day

## Saturday night: the landlord. Short once, it is added to the next; short twice, the bailiffs.
func reckon() -> Dictionary:
	var due := RENT + arrears; var r := week.duplicate(true); r.rent = RENT; r.arrears = arrears; r.before = purse
	if purse >= due: arrears = 0; pay("rent", -due)
	elif arrears > 0: over = "bailiffs"
	else: arrears = due - maxi(purse, 0); pay("rent", -maxi(purse, 0))
	r.short = arrears; r.left = purse; weeks.append({short = arrears}); week = {"in": {}, "out": {}}
	if over == "" and day >= WEEKS * DAYS - 1: over = "season" if arrears == 0 else "bailiffs"
	return r

# ---------- the morning ----------

## A new day: your sheets do their work in the world, the talk cools, the law may call, new orders and stories come in.
## Returns the news: [{who, title, text, art, tally, tale}]; one with a tale waits for your choice.
func morning() -> Array:
	day += 1; you = ""; boy = ""; said = []
	var news := []; var note := func(who: String, text: String) -> void: news.append({who = who, title = "", text = text, art = "", tally = [], tale = {}})
	if talk >= TALK.arrest:
		var s := taken("meter"); if over != "": return news
		note.call("sparrow", s)
	var w := world_turns(); if not w.is_empty(): news.append(w)
	var before := stage()
	add_talk(-TALK.cool - (TALK.still if last_hot < day - 1 else 0))
	if stage() > told: note.call("hale", ["", "News of your sheets is getting about. People ask at the stalls who printed them.",
		"Officers of the law are asking questions, and Mr Hale has been seen at the stalls in Paul’s Churchyard. From now on he can trace your inflammatory sheets, and fine you 3s for each.", ""][stage()] if stage() < 3 else "")
	told = stage()
	if warrant >= 0:
		if talk < TALK.clear: warrant = -1; note.call("hale", "“Not today,” says Mr Hale, and puts the warrant back in his coat. “Keep it so.”")
		elif day >= warrant:
			var s := taken("warrant"); if over != "": return news
			note.call("sparrow", s)
		else: note.call("hale", "The warrant stands. Bring the talk below %d by %s morning, or Mr Hale will serve it. It is at %d." % [TALK.clear, day_name(warrant), talk])
	elif talk >= TALK.stages[2]:
		warrant = day + TALK.days
		note.call("hale", "The magistrate has signed a warrant. You have until %s morning to bring the talk below %d, or Mr Hale will serve it. It is at %d. Print something sober, print nothing, or burn what you have." % [day_name(warrant), TALK.clear, talk])
	if talk >= TALK.stages[1]:
		var found := hot.filter(func(h): return not h.fined and h.day >= day - TALK.back)
		if found.size():
			for h in found: h.fined = true
			var f := mini(maxi(purse, 0), int(TALK.fine) * found.size()); pay("fines", -f)
			note.call("hale", "Mr Hale has asked at the stalls who printed %s. He traced %s to you. %s" % [" and ".join(found.map(func(h): return "“%s”" % Page.title(h.title))), "it" if found.size() == 1 else "them", "The fine is %s." % money(f) if f else "There is nothing in your purse for him to take."])
	hot = hot.filter(func(h): return h.day >= day - 6)
	for q in offers.filter(func(q): return q.until < day):
		var who: String = order(q.id).from; think(who, -1); note.call(who, "%s got tired of waiting, and took the work to another shop." % person(who))
	offers = offers.filter(func(q): return q.until >= day)
	for who in goodwill:
		if goodwill[who] == 0 and not who in gone and book.orders.any(func(o): return o.from == who): leave(who); note.call(who, "%s will not deal with you again." % person(who))
	fill()
	var s := pick_story()
	if s.is_empty() or s.id != "raid":
		var e := pick_fortune()
		if not e.is_empty():
			if e.choices.is_empty(): apply(e.effect, "luck"); news.append({who = "", title = e.title, text = e.text, art = e.art, tally = said.duplicate(), tale = {}})
			else: news.append({who = "", title = e.title, text = e.text, art = e.art, tally = [], tale = e})
	if not s.is_empty(): news.append({who = s.who, title = s.title, text = s.text, art = s.art, tally = [], tale = s})
	return news.filter(func(n): return n.text != "")

func pick_fortune() -> Dictionary:
	var cursed := has_flag("cursed")
	if tales.fortunes.is_empty() or rng.randf() >= (LUCK.cursed if cursed else LUCK.chance): return {}
	return draw(tales.fortunes.filter(func(e): return (not cursed or e.bad) and not e.id in fired), func(e): return e.weight, func(e): fired[e.id] = day)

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

## How likely a customer is to try your shop: the sober ones shun a bad name, and the others come for it.
func pull(who: String) -> float:
	match book.people[who].standing:
		"honest": return clampf((75.0 - name) / 45.0, 0.0, 1.0)
		"godly": return clampf((45.0 - name) / 25.0, 0.0, 1.0)
		"shady": return clampf((name - 25.0) / 30.0, 0.0, 1.0)
	return 0.8

func fill() -> void:
	for rested in [99, 9, 4, 0]:     # first what never came, then what has had time to be forgotten
		while offers.size() < 3:
			var who := offers.map(func(q): return order(q.id).from); var cuts := offers.map(func(q): return order(q.id).block)
			var lure := func(o: Dictionary) -> float: return pull(o.from) * o.get("weight", 1.0) * (0.5 + goodwill[o.from] / 10.0) * (2.0 if o.texts.any(func(t): return wanted.get(t.tone, -1) >= day) else 1.0)
			var pool: Array = book.orders.filter(func(o): return not o.from in who and not o.block in cuts and not o.from in gone and not o.id in finished and (o.get("needs", "") == "" or has_flag(o.needs)) and day - seen.get(o.id, -999) > rested and pull(o.from) > 0.0)
			var o := draw(pool, lure, func(x): offer(x.id))
			if o.is_empty(): break
		if offers.size() >= 3: break

func has(id: String) -> bool: return offers.any(func(q): return q.id == id)
## Puts an order on the counter. One that a story brings may be a fourth; past that, the newest of the others goes elsewhere.
func offer(id: String, told_ := false) -> void:
	if has(id): return
	var o := order(id); var waits: int = maxi(int(o.get("wait", 0)), int(book.people[o.from].patience))
	if told_ and offers.size() >= 4: offers.remove_at(offers.size() - 1)
	offers.append({id = id, until = day + maxi(1, waits)}); seen[id] = day

# ---------- keeping your place ----------

func pack() -> String:
	var d := {v = VERSION}
	for k in KEEP: d[k] = get(k)
	return JSON.stringify(d)
func unpack(s: String) -> bool:
	if s == "": return false
	var d = JSON.parse_string(s)
	if not d is Dictionary or d.get("v") != VERSION: return false
	for k in KEEP:
		if not d.has(k): return false
		var x = get(k)
		set(k, int(d[k]) if x is int else whole(d[k]))
	for k in tones: tones[k] = float(tones[k])
	return offers.all(func(q): return book.orders.any(func(o): return o.id == q.id))

## A saved game comes back with every number a fraction: the whole ones are made whole again.
static func whole(x):
	if x is float and x == floorf(x): return int(x)
	if x is Array: return x.map(whole)
	if x is Dictionary: for k in x: x[k] = whole(x[k])
	return x
