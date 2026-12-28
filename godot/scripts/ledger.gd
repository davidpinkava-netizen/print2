class_name Ledger
extends RefCounted
## The books of the shop: purse, paper and ink, the town's talk, the shop's name, what each customer thinks of you,
## who is at the counter this morning, and the law. No screens here, only rules; all money is in pence (12 a shilling, 240 a pound).

const WEEKS := 4
const DAYS := 6                # Monday to Saturday; shut on the Sabbath
const RENT := 288              # 24s, every Saturday night
const START := {purse = 120, paper = 4, ink = 3}
const GOODS := [["paper", 1, 12, "A ream of paper"], ["paper", 6, 60, "Six reams"], ["ink", 1, 8, "A pot of ink"], ["ink", 4, 28, "Four pots"]]
const TRUST := 36              # Ezra Pell lets the purse go this far below nothing, so that nobody is ever stuck
const PAY := {base = 20.0, share = 0.19, hot = 0.95, liked = 1.15, disliked = 0.65}   # one sheet a day has to feed the shop
const PRINT := {clean = 1.0, pale = 0.85, spoiled = 0.5}
const TALK := {cool = 9, still = 4, stages = [40, 60, 80], names = ["Quiet", "Talked of", "Enquiries", "Warrant"], clear = 60, arrest = 100, days = 3, back = 3, fine = 36}
const BURN := {cost = 48, talk = 15}
const NAME := {start = 25, pious = -4, plain = -1, sensational = 5, inflammatory = 10, clean = 4, full = 30.0, bonus = 0.4, stages = [[0, "Godly"], [20, "Respectable"], [40, "Talked about"], [60, "Disreputable"], [80, "Notorious"]]}
const MOODS := [[8, "Loyal"], [6, "Friendly"], [4, "Content"], [2, "Cool"], [0, "Angry"]]
const KEEP := ["day", "purse", "paper", "ink", "talk", "name", "goodwill", "gone", "offers", "seen", "shelf", "warrant", "hot", "arrears", "week", "weeks", "burned", "printed", "clean", "over", "night", "told"]

var book := {}
var rng := RandomNumberGenerator.new()
var day := 0
var purse: int = START.purse
var paper: int = START.paper
var ink: int = START.ink
var talk := 0
var name := NAME.start
var goodwill := {}
var gone := []
var offers := []               # [{id, until}]: the last morning each will still be there
var seen := {}                 # order: the day it last came in
var shelf := {}                # blocks already cut
var warrant := -1              # the morning it is served, or -1
var hot := []                  # [{day, title, fined}]: inflammatory sheets the law may trace
var arrears := 0
var week := {}                 # what came in and went out this week
var weeks := []
var burned := -1
var printed := 0
var clean := 0
var over := ""                 # arrested, bailiffs, season
var night := ""                # how last night went
var told := 0                  # how far up the talk Mr Hale last spoke of

func _init(b: Dictionary) -> void:
	book = b
	for k in book.people: goodwill[k] = 5
	new_week()

func new_week() -> void: week = {sheets = 0, stock = 0, fines = 0, burned = 0}

static func money(d: int) -> String:
	if d < 0: return "−" + money(-d)
	if d == 0: return "nothing"
	var o := []
	if d >= 240: o.append("£%d" % (d / 240))
	if d % 240 >= 12: o.append("%ds" % (d % 240 / 12))
	if d % 12: o.append("%dd" % (d % 12))
	return " ".join(o)

func order(id: String) -> Dictionary: return book.orders.filter(func(o): return o.id == id)[0]
func saturday() -> bool: return day % DAYS == DAYS - 1
func week_no() -> int: return day / DAYS
static func day_name(d: int) -> String: return ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][d % DAYS]
func stage() -> int: return TALK.stages.filter(func(x): return talk >= x).size()
func name_word() -> String: return NAME.stages.filter(func(x): return name >= x[0]).back()[1]
func mood(who: String) -> String: return MOODS.filter(func(x): return goodwill[who] >= x[0])[0][1]

# ---------- what a sheet is worth, and what it does ----------

func forecast(o: Dictionary, t: Dictionary) -> Dictionary:
	var p: Dictionary = book.people[o.from]
	var liked: bool = t.tier in p.likes; var disliked: bool = t.tier in p.dislikes
	var worth: float = minf(o.pay, 150.0) if o.id == "wf-devils" else float(o.pay)   # it can come on the first morning, and must not pay the whole week
	var v: float = (PAY.base + PAY.share * worth) * p.haggle * (1.0 + (t.mult - 1.0) * PAY.hot) * (1.0 + (goodwill[o.from] - 5) * 0.04)
	if liked: v *= PAY.liked
	if disliked: v *= PAY.disliked
	if p.standing in ["honest", "godly"]: v *= 1.0 + NAME.bonus * clampf((NAME.full - name) / NAME.full, 0, 1)
	var n: int = NAME[t.tier]
	if t.tier == "plain":
		n = (NAME.pious if t.tone == "pious" else NAME.plain) if days_clean() >= NAME.clean else 0
	return {pay = int(round(v / 2.0)) * 2, talk = int(t.heat), name = maxi(n, -name), liked = liked, disliked = disliked}

var last_hot := -9
func days_clean() -> int: return day - last_hot

## The sheet goes to its customer and the money comes in.
func deliver(o: Dictionary, t: Dictionary, quality: String) -> Dictionary:
	var f := forecast(o, t); var was := stage()
	f.pay = int(f.pay * PRINT[quality])
	purse += f.pay; week.sheets += f.pay
	add_talk(f.talk); name = clampi(name + f.name, 0, 100)
	if t.tier == "inflammatory": hot.append({day = day, title = t.headline, fined = false})
	if t.tier != "plain": last_hot = day
	var p: Dictionary = book.people[o.from]
	var g := 1 + (1 if f.liked else (-3 if f.disliked else 0)) + (-2 if quality == "spoiled" else (-1 if quality == "pale" and p.picky else 0))
	f.goodwill = g; think(o.from, g)
	printed += 1
	if quality == "clean": clean += 1
	shelf[o.block] = true; seen[o.id] = day
	offers = offers.filter(func(q): return q.id != o.id)
	f.rose = stage() > was
	return f

func add_talk(n: int) -> void: talk = clampi(talk + n, 0, 100)
func think(who: String, n: int) -> void: goodwill[who] = clampi(goodwill[who] + n, 0, 10)

func short_of() -> String: return "" if paper > 0 and ink > 0 else ("paper or ink" if paper < 1 and ink < 1 else ("paper" if paper < 1 else "ink"))
func use_stock() -> void: paper -= 1; ink -= 1
func can_buy(i: int) -> bool: return purse - GOODS[i][2] >= (-TRUST if GOODS[i][1] == 1 else 0)
func buy(i: int) -> void:
	if not can_buy(i): return
	purse -= GOODS[i][2]; week.stock += GOODS[i][2]
	if GOODS[i][0] == "paper": paper += GOODS[i][1]
	else: ink += GOODS[i][1]
func can_burn() -> bool: return talk >= TALK.stages[0] and burned != day and purse >= BURN.cost
func burn() -> void:
	if can_burn(): burned = day; purse -= BURN.cost; week.burned += BURN.cost; add_talk(-BURN.talk)

# ---------- the end of a day ----------

## Saturday night: the landlord. Short once, it is added to the next; short twice, the bailiffs.
func reckon() -> Dictionary:
	var due := RENT + arrears; var r := week.duplicate(); r.rent = RENT; r.arrears = arrears; r.before = purse
	if purse >= due: purse -= due; arrears = 0
	elif arrears > 0: over = "bailiffs"
	else: arrears = due - maxi(purse, 0); purse = mini(purse, 0)
	r.short = arrears; r.left = purse; weeks.append(r); new_week()
	if over == "" and day >= WEEKS * DAYS - 1: over = "season" if arrears == 0 else "bailiffs"
	return r

# ---------- the morning ----------

## A new day: the talk cools, the law may call, and new orders come in. Returns the news, as [who, words].
func morning() -> Array:
	day += 1
	var was := stage(); var news := []
	if talk >= TALK.arrest: over = "arrested"; return news
	add_talk(-TALK.cool - (TALK.still if last_hot < day - 1 else 0))
	if warrant >= 0:
		if talk < TALK.clear: warrant = -1; news.append(["hale", "“Not today,” says Mr Hale, and puts the warrant back in his coat. “Keep it so.”"])
		elif day >= warrant: over = "arrested"; return news
		else: news.append(["hale", "The warrant stands. Bring the talk below %d by %s morning, or Mr Hale will serve it. It is at %d." % [TALK.clear, day_name(warrant), talk]])
	elif talk >= TALK.stages[2]:
		warrant = day + TALK.days
		news.append(["hale", "The magistrate has signed a warrant. You have until %s morning to bring the talk below %d, or Mr Hale will serve it. It is at %d. Print something sober, print nothing, or burn what you have." % [day_name(warrant), TALK.clear, talk]])
	if talk >= TALK.stages[1]:
		var found := hot.filter(func(h): return not h.fined and h.day >= day - TALK.back)
		if found.size():
			for h in found: h.fined = true
			var f := mini(maxi(purse, 0), int(TALK.fine) * found.size()); purse -= f; week.fines += f
			news.append(["hale", "Mr Hale has asked at the stalls who printed %s. He traced %s to you. %s" % [" and ".join(found.map(func(h): return "“%s”" % Page.title(h.title))), "it" if found.size() == 1 else "them", "The fine is %s." % money(f) if f else "There is nothing in your purse for him to take."]])
	hot = hot.filter(func(h): return h.day >= day - 6)
	for q in offers.filter(func(q): return q.until < day):
		var who: String = order(q.id).from; think(who, -1); news.append([who, "%s got tired of waiting, and took the work to another shop." % book.people[who].name])
	offers = offers.filter(func(q): return q.until >= day)
	for who in goodwill:
		if goodwill[who] == 0 and not who in gone and who in book.orders.map(func(o): return o.from):
			gone.append(who); offers = offers.filter(func(q): return order(q.id).from != who)
			news.append([who, "%s will not deal with you again." % book.people[who].name])
	fill()
	return news

## How likely a customer is to try your shop: the sober ones shun a bad name, and the others come for it.
func pull(who: String) -> float:
	match book.people[who].standing:
		"honest": return clampf((75.0 - name) / 45.0, 0.0, 1.0)
		"godly": return clampf((45.0 - name) / 25.0, 0.0, 1.0)
		"shady": return clampf((name - 25.0) / 30.0, 0.0, 1.0)
	return 0.8 if who != "crouch" else 0.45

func fill() -> void:
	if not "wf-devils" in seen and not has("wf-devils") and not "crouch" in gone and day < 6: offer("wf-devils", 9)   # the sheet with the dream waits a good while
	for rested in [99, 9, 4, 0]:     # first what never came, then what has had time to be forgotten
		while offers.size() < 3:
			var who := offers.map(func(q): return order(q.id).from); var cuts := offers.map(func(q): return order(q.id).block)
			var pool: Array = book.orders.filter(func(o): return not o.from in who and not o.block in cuts and not o.from in gone and day - seen.get(o.id, -999) > rested and pull(o.from) > 0.0 and o.id != "wf-devils")
			if pool.is_empty(): break
			var sum := 0.0
			for o in pool: sum += pull(o.from)
			var r := rng.randf() * sum
			for o in pool:
				r -= pull(o.from)
				if r <= 0.0 or o == pool.back(): offer(o.id, int(book.people[o.from].patience)); break
		if offers.size() >= 3: break

func has(id: String) -> bool: return offers.any(func(q): return q.id == id)
func offer(id: String, waits: int) -> void: offers.append({id = id, until = day + maxi(1, waits)}); seen[id] = day

# ---------- keeping your place ----------

func pack() -> String:
	var d := {v = 1, last_hot = last_hot}
	for k in KEEP: d[k] = get(k)
	return JSON.stringify(d)
func unpack(s: String) -> bool:
	if s == "": return false
	var d = JSON.parse_string(s)
	if not d is Dictionary or d.get("v") != 1: return false
	last_hot = int(d.last_hot)
	for k in KEEP:
		if not d.has(k): return false
		var x = get(k)
		set(k, int(d[k]) if x is int else d[k])
	for k in goodwill: goodwill[k] = int(goodwill[k])
	for q in offers: q.until = int(q.until)
	for k in seen: seen[k] = int(seen[k])
	for h in hot: h.day = int(h.day)
	for w in weeks + [week]: for k in w: w[k] = int(w[k])
	return offers.all(func(q): return book.orders.any(func(o): return o.id == q.id))
