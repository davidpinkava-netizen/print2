class_name Box
extends RefCounted
## The box of designs: the pieces a figure picture is put together from, Hans Brandt's stock of them, what a picture shows and is
## worth, and the picture itself as a grey image. The rules and numbers are the web game's (prototype2.html, "the figure: a body and
## its plugs"); the pieces come from data/designs.json. No screens here. What the shop owns is kept in the ledger.
## A picture (pic) is {base, head, scene, side1 to side4, decor, decor2, layout, border, inner}: piece ids. "none" pieces are blank.

const SIDE := ["side1", "side2", "side3", "side4"]
const DECOR := ["decor", "decor2"]
const KINDS := [["base", "Figures"], ["head", "Heads"], ["held", "Symbols"], ["feet", "Creatures"], ["decor", "Decorations"], ["scene", "Backgrounds"], ["border", "Borders"]]
const KIND_WORD := {base = "A figure", head = "A head", held = "A symbol", feet = "A creature", decor = "A decoration", scene = "A background", border = "A border"}
const HIGH := [12.0, 150.0]
const GROUND := 284.0
const SCENE_GAP := 8.0
const EMPTY_W := 60.0          # an empty box, while composing
const DOT := 2.4               # dots of the finished image to the unit; the picture is 300 units high
const TALL := 300.0
const TONE_FITS := {"witchcraft": ["witchcraft"], "wonder": ["wonder"], "scandal": ["scandal"], "political": ["political"], "pious": ["pious", "zealous"], "zealous": ["zealous", "pious", "political"], "plain": []}
const DEVILS_KIN := ["witch", "familiar", "devil"]
const MOOD_ASKS := {uncanny = ["witch", "devil", "familiar"], grim = ["death", "hanging", "gallows"]}
const SHOWY := 2
const PROPER := ["Robin", "Nonsuch", "Doctor", "Northampton", "Dee", "Wantley", "More", "London", "Kent", "Hackney", "Bankside", "Prince", "King", "Parliament"]
const SAYS := {"plain": "nothing extra on it", "just right": "the extras suit the subject: sells a little better", "lurid": "hot pieces nobody asked for: it sells, but it makes talk, and honest folk mind",
	"overblown": "too much on it: the extras past %d sell nothing, and the rest a little less", "confusing": "out of place here, so they sell nothing, the sheet sells less, and the customer will like you less",
	"witchery": "imps and familiars enough for a coven: it sells better, and the town talks of nothing else", "a menagerie": "strange beasts enough for a fair: it sells better, and people talk"}

static var data := {}          # designs.json, read once
static var body_of := {}       # a figure's own head comes with it: {head: figure}
static var pictures := {}      # pieces already taken off the disk
static var tiles := {}
var d: Dictionary
var P: Dictionary
var home: WeakRef
var l: Ledger:
	get: return home.get_ref()

var open := false               # while composing, the empty boxes are shown too
var open_scene := false
func _init(of: Ledger) -> void:
	home = weakref(of)
	if data.is_empty():
		data = JSON.parse_string(FileAccess.get_file_as_string("res://data/designs.json")); Bench.seat(data.parts)
		for id in data.parts: var n: String = data.parts[id].get("natural", ""); if data.parts[id].slot == "base" and data.parts.has(n): body_of[n] = id
	d = data; P = data.parts

# ---------- words ----------

func tag_name(t: String) -> String: return d.tagNames.get(t, t)
func bare(t: String) -> String:
	var n := tag_name(t)
	for a in ["a ", "an ", "the "]: if n.begins_with(a): return n.substr(a.length())
	return n
static func lc(s: String) -> String: return s if s.split(" ")[0].trim_suffix(",").trim_suffix("’s") in PROPER else s[0].to_lower() + s.substr(1)
static func list(xs: Array) -> String: return "".join(xs) if xs.size() < 2 else ", ".join(xs.slice(0, -1)) + " and " + xs[-1]
func called(id: String) -> String: return lc(P[id].name)
## Names may hold commas (a wolf, leaping), so they are parted by more.
func names(ids: Array) -> String: var n := ids.map(called); return "".join(n) if n.size() < 2 else "; ".join(n.slice(0, -1)) + " and " + n[-1]
## The first few by name, and the rest by number.
func few(ids: Array, n := 3) -> String: return names(ids) if ids.size() <= n else "; ".join(ids.slice(0, n - 1).map(called)) + " and %d more" % (ids.size() - n + 1)
func ask_text(o: Dictionary) -> String: return " and ".join(o.ask.map(tag_name))
func near_text(n: Dictionary) -> String: return tag_name(n.by) + " for " + tag_name(n.tag)
func with_head(id: String) -> String: return called(id) + (", with its own head" if body_of.get(P[id].get("natural", ""), "") == id else "")
static func hundred(x: float) -> String: return "%d in the hundred" % int(round(x * 100))
static func sgn(n: int) -> String: return "+%d" % n if n > 0 else ("−%d" % -n if n < 0 else "0")

# ---------- what is yours ----------

func owns(id: String) -> bool: return id in l.parts
func blank(id: String) -> bool: return P[id].none
func gain(id: String, how: String) -> void:
	if not owns(id): l.parts.append(id)
	l.got[id] = [how, l.day]
	var n: String = P[id].get("natural", ""); if P[id].slot == "base" and body_of.get(n, "") == id and not owns(n): gain(n, how)
## The jobs in hand that want a picture: those promised, and the one on the table.
func jobs() -> Array:
	var ids: Array = l.promised.map(func(q): return q.id); if l.desk != "" and not l.desk in ids: ids.append(l.desk)
	return ids.map(l.order).filter(func(o): return o.get("ask", []).size() > 0)
## With you on approval: a piece that stands in a picture you are putting together, and is not yours yet.
func trying(id: String) -> bool:
	for k in l.designs: if id in l.designs[k].values() and not owns(id) and not blank(id): return true
	return false
func seen(id: String) -> bool: return owns(id) or P[id].get("onShow", false) or (trying(id) and not body_of.has(id))
## A head not yet yours comes with its figure.
func set_id(id: String) -> String: return body_of[id] if body_of.has(id) and not owns(id) else id
func of_kind(slot: String) -> Array: return P.keys().filter(func(id): return P[id].slot == slot and not P[id].get("retired", false))
func none_of(slot: String) -> String: return {scene = "noscene", held = "noheld", feet = "nofeet", decor = "nodecor", border = "noborder"}[slot]

# ---------- Hans Brandt ----------

func strong(id: String) -> bool: return P[id].heat >= d.figure.strongHeat and l.week_no() + 1 < d.figure.strongFromWeek
func is_scene(o: Dictionary) -> bool: return o.kind == "Scene"
func mood_of(id: String) -> String: return P[id].get("mood", "grim" if P[id].slot == "scene" and "gallows" in P[id].tags else "")
## A piece cut for one kind of job only, and backgrounds of witchcraft or of death only where such things are asked for.
func piece_for(o: Dictionary, id: String) -> bool:
	var m := mood_of(id); var only: String = P[id].get("onlyFor", "")
	return (only == "" or only in o.ask) and (m == "" or MOOD_ASKS[m].any(func(a): return a in o.ask))
func in_stock(id: String) -> bool:
	var p: Dictionary = P[id]
	if p.get("retired", false) or p.none or (p.get("exclusive", false) and not id in l.shown) or owns(id) or body_of.has(id): return false
	var js := jobs()
	if p.slot == "scene" and not js.any(is_scene): return false
	if (p.has("onlyFor") or mood_of(id) != "") and not js.any(func(o): return piece_for(o, id)): return false
	if strong(id): return js.any(func(o): return o.ask.any(func(t): return t in p.tags and not P.keys().any(func(j): return j != id and t in P[j].tags and not P[j].get("retired", false) and not P[j].get("exclusive", false) and not P[j].none and not strong(j) and piece_for(o, j))))
	return true
func week_hash(id: String) -> int:
	var h := (l.week_no() + 1) * 7919
	for c in id.to_ascii_buffer(): h = (h * 31 + c) & 0xffffffff
	return h
func answers(id: String) -> bool: return jobs().any(func(o): return o.ask.any(func(t): return t in P[id].tags) and piece_for(o, id))
## What he has to show of one kind: at most 24, up to 8 of them answering a job in hand, the same all week, in order of name.
func stock_in(slot: String) -> Array:
	var all := of_kind(slot).filter(in_stock); all.sort_custom(func(a, b): return week_hash(a) < week_hash(b))
	var want := []
	for o in jobs(): for t in o.ask: for id in all.filter(func(x): return t in P[x].tags and piece_for(o, x)).slice(0, 2): if not id in want: want.append(id)
	for id in all: if want.size() < 8 and not id in want and answers(id): want.append(id)
	var rest := all.filter(func(x): return not x in want); var kept := rest.filter(seen)
	var out: Array = want + kept + rest.filter(func(x): return not x in kept).slice(0, maxi(0, 24 - want.size() - kept.size()))
	out.sort_custom(func(a, b): return P[a].name.naturalnocasecmp_to(P[b].name) < 0); return out

func first_off() -> float: return d.brandtFirst if l.brandt_first else 1.0
func bag_cost(id: String) -> int: return int(round(P[id].cost * d.figure.offerMarkup))
func cost(id: String) -> int: return bag_cost(id) if P[id].get("exclusive", false) else int(round(P[id].cost * first_off()))
## Why he will not sell it today, or "".
func cant_buy(id: String) -> String:
	id = set_id(id)
	if P[id].get("exclusive", false): return "" if l.purse >= bag_cost(id) else ("coin only, and your purse is empty" if l.purse <= 0 else "coin only, and it is more than your purse")
	if l.brandt_left() <= 0: return "Hans Brandt cuts two a day, and has both your orders"
	return "" if l.can_pay(cost(id)) else "nobody will lend you that"
func buy(id: String) -> void:
	id = set_id(id)
	if owns(id) or cant_buy(id) != "": return
	l.pay("blocks", -cost(id)); l.brandt_cut(); if not P[id].get("exclusive", false): l.brandt_first = false
	gain(id, "bought")

func ask_weight(id: String) -> float: return l.book.orders.reduce(func(a, o): return a + (o.weight if o.ask.any(func(t): return t in P[id].tags) else 0), 0.0)
func asked_how(id: String) -> String: var w := ask_weight(id); return "Often asked for" if w >= 5 else ("Asked for now and then" if w > 2 else ("Seldom asked for" if w > 0 else "No job asks for it"))

## Saturday night, Hans Brandt comes round with his bag: three pieces, his own designs first, those he has not yet shown before those he has.
func saturday_bag() -> Array:
	var pool := []
	for s in ["base", "head", "held", "feet", "decor", "border"]: pool.append_array(of_kind(s).filter(func(id): return bag_cost(id) > 0 and P[id].sell > 0 and not P[id].none and not P[id].has("onlyFor") and not seen(id) and not body_of.has(id)))
	if pool.is_empty(): return []
	var w := {}; for id in pool: w[id] = ask_weight(id) + l.rng.randf() * 0.5
	var ranked := pool.duplicate(); ranked.sort_custom(func(a, b): return w[a] < w[b])
	var top := ranked.slice(0, maxi(6, ceili(ranked.size() / 3.0)))
	var rare: Array = top + pool.filter(func(id): return (strong(id) or P[id].get("exclusive", false)) and not id in top)
	var own: Array = mixed(rare.filter(func(id): return P[id].get("exclusive", false))); var pick := []
	var others := func(id: String) -> bool: return pick.all(func(p): return P[p].slot != P[id].slot)   # one of a kind, while there is a choice
	for g in [own.filter(func(id): return not id in l.shown), own.filter(func(id): return id in l.shown), mixed(rare)]:
		for id in g: if pick.size() < 3 and not id in pick and others.call(id): pick.append(id)
		for id in g: if pick.size() < 3 and not id in pick: pick.append(id)
	for id in pick: if P[id].get("exclusive", false) and not id in l.shown: l.shown.append(id)
	return pick
func mixed(xs: Array) -> Array:
	var r := {}; var out := xs.duplicate()
	for x in xs: r[x] = l.rng.randf()
	out.sort_custom(func(a, b): return r[a] < r[b]); return out
## Bought on Saturday night, so it belongs to the week just closed: report is that week's.
func buy_bag(id: String, report: Dictionary) -> void:
	var c := bag_cost(id); if owns(id) or l.purse < c: return
	l.pay("blocks", -c); l.week.out.blocks = int(l.week.out.get("blocks", 0)) - c; if l.week.out.blocks <= 0: l.week.out.erase("blocks")
	if not report.is_empty(): report.out.blocks = int(report.out.get("blocks", 0)) + c; report.purse = l.purse
	gain(id, "brandt")
## A piece found in somebody's old box: anything small he does not call his own. "" if you have them all.
func gift() -> String:
	var pool := P.keys().filter(func(id): return not owns(id) and not P[id].slot in ["base", "scene"] and not P[id].none and not P[id].get("exclusive", false) and not P[id].get("retired", false))
	if pool.is_empty(): return ""
	var id: String = pool[l.rng.randi() % pool.size()]; gain(id, "gift"); return id

# ---------- how the picture is laid out ----------

func layout_of(pic: Dictionary) -> Dictionary:
	for x in d.layouts: if x.id == pic.get("layout", ""): return x
	return d.layouts[0]
static func kind_of(k: String) -> String: return "decor" if k.begins_with("decor") else "side"
func scene_of(pic: Dictionary) -> String: var s: String = pic.get("scene", ""); return s if s != "" and P.has(s) and not P[s].none else ""
func box_on(k: String, pic: Dictionary) -> bool: return scene_of(pic) == "" or k in d.sceneBoxes
func item_keys(pic: Dictionary, kinds: Array = SIDE + DECOR) -> Array: return kinds.filter(func(k): return P.has(pic.get(k, "")) and not blank(pic[k]) and box_on(k, pic))
func is_high(pic: Dictionary, k: String) -> bool: return layout_of(pic).columns.any(func(c): return c is Array and c.size() > 1 and c[0] == k)
func free_box(pic: Dictionary, id: String) -> String:
	var full := item_keys(pic); var free := (DECOR if P[id].slot == "decor" else SIDE).filter(func(k): return box_on(k, pic) and not k in full)
	for k in free: if is_high(pic, k) == (P[id].slot == "held"): return k
	return free[0] if free.size() else ""
func tidy(pic: Dictionary) -> void:
	var shut := (SIDE + DECOR).filter(func(k): return not box_on(k, pic)) if scene_of(pic) != "" else []
	var old: Array = ["held", "feet"] + shut; var loose := old.map(func(k): return pic.get(k, "")).filter(func(id): return P.has(id) and not blank(id))
	for k in old: pic.erase(k)
	for id in loose:
		if item_keys(pic).any(func(k): return pic[k] == id): continue
		var k := free_box(pic, id); if k != "": pic[k] = id
	if not P.has(pic.get("decor", "")): pic.decor = "nodecor"
func put(pic: Dictionary, k: String, id: String) -> void:
	if blank(id): take_out(pic, k); return
	for x in (DECOR if kind_of(k) == "decor" else SIDE): if x != k and pic.get(x, "") == id: take_out(pic, x)
	pic[k] = id
func take_out(pic: Dictionary, k: String) -> void:
	if k == "decor": pic.decor = "nodecor"
	else: pic.erase(k)

func piece_size(pic: Dictionary, k: String, room: float) -> Vector2:
	var p: Dictionary = P[pic[k]]; var c: Dictionary = p.at; var dec := kind_of(k) == "decor"; var size: float = c.get("size", 120.0 if dec else 50.0)
	var s := minf(minf(d.boxes.decor[0] / c.w, d.boxes.decor[1] / c.h), size / c.h) if dec else minf(minf((d.heldMaxW if p.slot == "held" else d.sideMaxW) / c.w, room / c.h), size / c.h)
	return Vector2(c.w, c.h) * s
func is_whole(pic: Dictionary) -> bool: return P[pic.base].get("whole", false)
func head_scale(pic: Dictionary) -> float:
	var b: Dictionary = P[pic.base]
	return (b.at.face if b.get("natural", "") == pic.head else b.get("headFace", d.headFace)) / P[pic.head].at.face
## Where the figure's own ink runs across its panel, 200 wide.
func fig_ink(pic: Dictionary) -> Array:
	var b: Dictionary = P[pic.base].at; var a: float = b.x; var z: float = b.x + b.w
	if not is_whole(pic) and P.has(pic.get("head", "")): var h: Dictionary = P[pic.head].at; var s := head_scale(pic); var hx: float = b.chin[0] - h.ax * s; a = minf(a, hx); z = maxf(z, hx + h.w * s)
	return [maxf(0.0, a), minf(200.0, z)]
## Columns either side of the figure, set tight: {panel, w, items, boxes, ink}.
func geometry(pic: Dictionary) -> Dictionary:
	var ink := fig_ink(pic); var full := item_keys(pic); var out := {panel = 0.0, w = 0.0, items = {}, boxes = {}, ink = ink}; var x := 0.0; var gap: float = d.gap
	for col in layout_of(pic).columns:
		if col is String: out.panel = x - ink[0]; x = out.panel + ink[1] + gap; continue
		var cw := 0.0; var keys: Array = col.filter(func(k): return box_on(k, pic)); var two: bool = col.size() > 1
		var room := func(k: String) -> float: return d.boxes.decor[1] if kind_of(k) == "decor" else (GROUND - HIGH[0] if not col.any(func(y): return y != k and y in full) else (HIGH[1] - HIGH[0] if col[0] == k else GROUND - HIGH[1] - 6.0))
		for k in keys: cw = maxf(cw, piece_size(pic, k, room.call(k)).x if k in full else (EMPTY_W if open else 0.0))
		if cw == 0.0: continue
		for k in keys:
			var high: bool = two and col[0] == k; var y0: float = HIGH[0] if not two or high else HIGH[1] + 6.0
			var b := Rect2(x, GROUND - d.boxes.decor[1], cw, d.boxes.decor[1]) if kind_of(k) == "decor" else Rect2(x, y0, cw, (HIGH[1] if high else GROUND) - y0)
			if k in full:
				var sz := piece_size(pic, k, room.call(k)); var y := b.position.y + (b.size.y - sz.y) / 2.0 if high else GROUND - sz.y
				if kind_of(k) != "decor" and sz.y > b.size.y: y = GROUND - sz.y; var t := minf(b.position.y, y); b = Rect2(x, t, cw, GROUND - t)   # too tall for its box: it stands on the ground
				out.items[k] = Rect2(x + (cw - sz.x) / 2.0, y, sz.x, sz.y)
			out.boxes[k] = b
		x += cw + gap
	out.w = x - gap; return out
func fig_x(pic: Dictionary) -> float: var s := scene_of(pic); return P[s].at.w + SCENE_GAP if s != "" else (200.0 + SCENE_GAP if open_scene else 0.0)

# ---------- what it shows, and what it is worth ----------

func ids_of(pic: Dictionary) -> Array:
	var out := [pic.get("scene", ""), pic.get("base", "")]; if not is_whole(pic): out.append(pic.get("head", ""))
	return (out + item_keys(pic).map(func(k): return pic[k])).filter(func(id): return P.has(id))
func tags_of(pic: Dictionary) -> Dictionary:
	var t := {}
	for id in ids_of(pic): for g in P[id].tags: t[g] = true
	return t
func subject_of(o: Dictionary) -> String:
	if o.subject != "": return o.subject
	for a in o.ask: if not a in d.accuracy.settings: return a
	return o.ask[0]
## How true the picture is to the order. A near thing (a wolf for a dog) is half a miss.
func fit(o: Dictionary, pic: Dictionary) -> Dictionary:
	var tags := tags_of(pic); var ex: String = l.book.people[o.from].exact; var subj := subject_of(o); var out := {fit = 1.0, missing = [], near = [], subject = subj, exact = ex}
	for a in o.ask:
		if tags.has(a): continue
		var m: float = d.accuracy["subject" if a == subj else "other"][ex]; var by := ""
		for x in d.accuracy.near.get(a, []): if by == "" and tags.has(x): by = x
		if by != "": out.near.append({tag = a, by = by}); out.fit *= (1.0 + m) / 2.0
		else: out.missing.append(a); out.fit *= m
	return out
func stand_ins(o: Dictionary, pic: Dictionary) -> Dictionary:
	var m := {}
	for n in fit(o, pic).near: m[n.by] = n.tag
	return m
func pic_heat(pic: Dictionary) -> int: return int(ids_of(pic).reduce(func(a, id): return a + P[id].heat, 0.0))
## The figure wearing its own head (1), another's (-1), or nothing to match (0).
func own_head(pic: Dictionary) -> int:
	var n: String = P[pic.base].get("natural", ""); if n == "" or not P.has(pic.get("head", "")): return 0
	return 1 if pic.head == n else -1
func pic_sell(pic: Dictionary) -> float: return ids_of(pic).reduce(func(a, id): return a + P[id].sell, 0.0) + (d.figure.matchBonus if own_head(pic) == 1 else 0.0)
## Pieces nobody asked for that are there to make talk or to sell, and any symbol nobody asked for.
func padding(o: Dictionary, pic: Dictionary) -> Array:
	var st := stand_ins(o, pic)
	return ids_of(pic).filter(func(id): return id != pic.base and not blank(id) and not P[id].tags.any(func(g): return g in o.ask or st.has(g)) and (P[id].heat > 0 or P[id].sell > 0 or P[id].slot == "held"))
func lurid_heat(o: Dictionary, pic: Dictionary) -> int:
	var st := stand_ins(o, pic)
	return int(ids_of(pic).filter(func(id): return not P[id].tags.any(func(g): return g in o.ask or st.has(g))).reduce(func(a, id): return a + maxf(0, P[id].heat), 0.0))
## Pictures that go together: one piece for each tag, all different. The first that fits. {combo, ids} or {}.
func secret_of(pic: Dictionary) -> Dictionary:
	var ids := []; for id in ids_of(pic): if not id in ids: ids.append(id)
	for c in d.judge.secret: var used := []; if match_up(c.needs, 0, ids, used): return {combo = c, ids = used}
	return {}
func match_up(needs: Array, k: int, ids: Array, used: Array) -> bool:
	if k == needs.size(): return true
	for id in ids:
		if id in used or not needs[k] in P[id].tags: continue
		used.append(id); if match_up(needs, k + 1, ids, used): return true
		used.pop_back()
	return false

## The picture judged as a whole against the sheet's subject: {v, sell, why, heat, secret}.
func judge(o: Dictionary, t: Dictionary, pic: Dictionary) -> Dictionary:
	var J: Dictionary = d.judge; var fits := {}
	for x in [t] + o.texts: for f in TONE_FITS.get(x.tone if x.tone != "" else "plain", []): fits[f] = true
	var real := func(id): return P.has(id) and not blank(id)
	var figure: Array = [pic.base, pic.get("head", "")].filter(real); var items: Array = item_keys(pic).map(func(k): return pic[k]); var all: Array = figure + items
	var covered := {}; var asked := {}; var st := stand_ins(o, pic)   # a second familiar is an extra
	for i in all.size():
		var g: Array = P[all[i]].tags.map(func(g): return g if g in o.ask else st.get(g, "")).filter(func(g): return g != "" and not covered.has(g))
		if g.size(): asked[i] = true; for x in g: covered[x] = true
	var secret := secret_of(pic); var devilish: bool = o.ask.any(func(g): return g in DEVILS_KIN); var out := []; var extras := []
	for i in all.size():
		var id: String = all[i]; if asked.has(i): continue
		if i >= figure.size(): extras.append(id)
		if P[id].tone != "" and not fits.has(P[id].tone) and not (devilish and P[id].tags.any(func(g): return g in DEVILS_KIN)) and not (not secret.is_empty() and id in secret.ids) and not id in out: out.append(id)
	var hot := extras.filter(func(id): return P[id].heat > 0); var heat: float = hot.reduce(func(a, id): return a + P[id].heat, 0.0); var sell := pic_sell(pic)
	if out.is_empty():
		for c in J.combos:
			if not o.ask.any(func(g): return g in c.asks) and not o.texts.any(func(x): return x.tone in c.tones): continue
			var why: Array = all.filter(func(id): return not P[id].slot in ["base", "head"] and (P[id].tags.any(func(g): return g in c.tags) or (P[id].tone in c.tones and P[id].slot == "feet")))
			if why.size() >= c.min: return {v = c.name, sell = sell + c.sell, why = why, heat = int(c.heat), secret = false}
		if not secret.is_empty(): return {v = secret.combo.name, sell = sell + secret.combo.sell, why = secret.ids, heat = int(secret.combo.heat), secret = true}
	var v := "plain"; var why := []
	var worth := func(ids: Array) -> float: return ids.reduce(func(a, id): return a + P[id].sell, 0.0)
	if out.size(): v = "confusing"; why = out; sell -= worth.call(out) + J.outCut * out.size()
	elif extras.size() > J.most:
		v = "overblown"; why = extras; var by := extras.duplicate(); by.sort_custom(func(a, b): return P[a].sell > P[b].sell); sell -= worth.call(by.slice(int(J.most))) + J.overCut
	elif heat >= J.luridHeat or (heat > 0 and t.tone in ["plain", "pious"]): v = "lurid"; why = hot
	elif extras.size(): v = "just right"; why = extras; sell += J.right
	return {v = v, sell = maxf(sell, -0.5), why = why, heat = 0, secret = false}
func secret_named(v: String) -> Dictionary:
	for c in d.judge.secret: if c.name == v: return c
	return {}
func judge_line(j: Dictionary) -> String:
	if j.secret: return names(j.why) + ": " + secret_named(j.v).says
	var s: String = SAYS[j.v] % int(d.judge.most) if j.v == "overblown" else SAYS[j.v]
	return (names(j.why) + ": " if not j.v in ["plain", "just right", "overblown"] else "") + s

## The same, short enough for the bench.
func judge_short(j: Dictionary) -> String:
	if j.secret: var c := secret_named(j.v); return "%s, for %s more%s" % [c.says, hundred(c.sell), ", and %s to the talk" % sgn(int(c.heat)) if c.heat else ""]
	match j.v:
		"just right": return "the extras suit it, for %s more" % hundred(d.judge.right)
		"overblown": return "past %d extras, the rest sell nothing" % int(d.judge.most)
		"lurid": return "%s: nobody asked, and honest folk mind" % few(j.why)
		"confusing": return "%s: out of place. It sells less, and the customer minds" % few(j.why)
		"witchery": return "a whole coven, for %s more, and %s to the talk" % [hundred(combo_named(j.v).sell), sgn(j.heat)]
		"a menagerie": return "a show of strange beasts, for %s more, and %s to the talk" % [hundred(combo_named(j.v).sell), sgn(j.heat)]
	return "nothing extra on it"
func combo_named(v: String) -> Dictionary: return d.judge.combos.filter(func(c): return c.name == v)[0]

## The borders, round the sheet and round the picture: how decorated the more decorated of the two is.
func fancy(pic: Dictionary) -> int:
	var f := 0
	for k in ["border", "inner"]: if P.has(pic.get(k, "")): f = maxi(f, int(P[pic[k]].get("fancy", 0)))
	return f

## What the town knows a picture by, and will tire of: not the body, nor a border.
func known_ids(pic: Dictionary) -> Array: return ids_of(pic).filter(func(id): return id != pic.base and not blank(id))
func seen_before(ids: Array) -> Dictionary:
	var over := []; var cut := 0.0; var recent := l.log.filter(func(x): return x.day > l.day - d.seen.days)
	for id in ids: var n := recent.filter(func(x): return id in x.get("ids", []) or id == x.block).size(); if n > d.seen.free: over.append([id, n]); cut += d.seen.per * (n - d.seen.free)
	return {over = over, cut = minf(d.seen.max, cut)}
func seen_line(over: Array) -> String: return (list if over.size() < 4 else func(a): return ", ".join(a.slice(0, 2)) + " and %d more" % (a.size() - 2)).call(over.map(func(x): return (l.book.blocks[x[0]].name if l.book.blocks.has(x[0]) else called(x[0])) + " (%s)" % Ledger.count(x[1], "sheet")))
## The wood wears: figures, heads, symbols and the rest; borders are cast metal.
func wood(pic: Dictionary) -> Array:
	var out := []
	for id in ids_of(pic): if not blank(id) and not id in out: out.append(id)
	return out
static func key(id: String) -> String: return "piece:" + id
func runs(id: String) -> int: return int(l.runs.get(key(id), 0))
func worn(id: String) -> bool: return runs(id) >= d.wear.worn
func wear_text(id: String) -> String:
	var n := runs(id); var w: int = d.wear.worn
	return "Worn: printed %d times since it was cut, and it prints broken." % n if n >= w else ("Wearing: printed %d times; worn at %d." % [n, w] if n >= d.wear.wearing else ("Printed %s since it was cut; worn at %d." % ["once" if n == 1 else "%d times" % n, w] if n else "Fresh."))
## A worn piece cut afresh by Hans Brandt, at its full price.
func cant_renew(id: String) -> String: return "Hans Brandt cuts two a day, and has both your orders" if l.brandt_left() <= 0 else ("" if l.can_pay(int(P[id].cost)) else "nobody will lend you that")
func renew(id: String) -> void: if cant_renew(id) == "": l.pay("blocks", -int(P[id].cost)); l.brandt_cut(); l.runs[key(id)] = 0

## What still has to be got before it can be printed: figures with their heads, and the borders.
func fresh(o: Dictionary, pic: Dictionary) -> Array:
	var out := []
	for id in (ids_of(pic) if o.ask.size() else []) + [pic.get("border", ""), pic.get("inner", "") if o.ask.size() else ""]:
		if id != "" and not blank(id) and not owns(id) and not set_id(id) in out: out.append(set_id(id))
	return out

## All of it: how well the picture answers, what it adds to the sale and the talk, and what the customer makes of it.
func weigh(o: Dictionary, t: Dictionary, pic: Dictionary) -> Dictionary:
	var bd: String = pic.get("border", ""); var out := {fit = 1.0, sell = 0.0, heat = 0, mood = 0, because = [], tones = [], ids = [], wood = [], seen = {over = [], cut = 0.0}, worn = []}
	if o.ask.is_empty():
		if bd != "": out.sell += P[bd].sell
		if o.block != "": out.seen = {over = [[o.block, 0]] if l.stale(o.block) > 0 else [], cut = l.stale(o.block)}; if l.worn(o.block): out.worn = [o.block]; out.sell -= d.wear.cut
		return out
	var inn: String = pic.get("inner", ""); var c: Dictionary = l.book.people[o.from]; var g: Dictionary = d.goodwill; out.merge(fit(o, pic), true); var j := judge(o, t, pic); out.judge = j
	out.sell = j.sell + (P[bd].sell if bd != "" else 0.0) + (P[inn].sell / 2.0 if inn != "" else 0.0); out.heat = pic_heat(pic) + int(j.heat)
	out.ids = known_ids(pic); out.wood = wood(pic); out.seen = seen_before(out.ids); out.worn = out.wood.filter(func(id): return owns(id) and worn(id)); out.sell -= d.wear.cut * out.worn.size()
	out.tones = ids_of(pic).map(func(id): return P[id].tone).filter(func(x): return x != ""); out.base = pic.base
	var mind := func(n: int, why: String) -> void: out.mood += n; out.because.append(why)
	if out.missing.size(): mind.call(int(g.pickyPicture if c.picky else g.wrongPicture), "the picture shows no " + " or ".join(out.missing.map(bare)))
	elif out.near.size() and out.exact == "strict": mind.call(int(g.wrongPicture), "won’t take " + " or ".join(out.near.map(near_text)))
	if lurid_heat(o, pic) > 0 and c.standing == "honest": mind.call(int(d.figure.luridDislike), "finds the picture lurid")
	if j.v == "confusing": mind.call(int(g.padded), "finds the picture confusing: %s %s no business there" % [few(j.why), "have" if j.why.size() > 1 else "has"])
	var pad := padding(o, pic)
	if c.picky and pad.size(): mind.call(int(g.padded), "minds %s, not asked for" % few(pad))
	if c.picky and own_head(pic) == -1: mind.call(int(g.padded), "minds %s on %s" % [called(pic.head), called(pic.base)])
	var trees := item_keys(pic, DECOR).size() > 0
	if c.decor and trees: mind.call(int(g.liked), "likes the decoration")
	elif c.borders == "plain" and trees: mind.call(int(g.padded), "minds the decoration: likes things plain")
	if c.borders == "fancy" and fancy(pic) >= SHOWY: mind.call(int(g.liked), "likes the border")
	if c.borders == "plain" and fancy(pic) >= SHOWY: mind.call(int(g.padded), "minds the showy border")
	elif c.borders == "plain" and inn in ["", "noborder"]: mind.call(int(g.liked), "likes the plain rule round the picture" if inn != "" else "likes the picture plain, with no border round it")
	return out
## Which body last served somebody else, and when, or "".
func body_before(base: String, from: String) -> String:
	for i in range(l.log.size() - 2, -1, -1):
		var e: Dictionary = l.log[i]; if e.get("base", "") != base or l.order(e.id).from == from: continue
		var w := l.week_no() - int(e.day) / Ledger.DAYS
		return ("this very morning" if e.day == l.day else "earlier this week") if w == 0 else ("last week" if w == 1 else "%d weeks ago" % w)
	return ""

# ---------- a first try at it ----------

func sex_of(id: String) -> String:
	if not P.has(id): return ""
	var t: Array = P[id].tags
	return P[id].get("sex", "devil" if "devil" in t else ("f" if "woman" in t else ("m" if "man" in t or "clergy" in t else "")))
func head_fits(base: String, head: String) -> bool: var a := sex_of(base); var b := sex_of(head); return a == "" or b == "" or a == b
## A figure not yet yours wears its own head; another takes off a head that is not yours.
func wear_head(pic: Dictionary) -> void:
	var nat: String = P[pic.base].get("natural", "")
	if body_of.get(nat, "") == pic.base and not owns(pic.base): pic.head = nat; return
	if P.has(pic.get("head", "")) and ((body_of.has(pic.head) and not owns(pic.head)) or not head_fits(pic.base, pic.head)):
		var mine := of_kind("head").filter(func(id): return owns(id) and head_fits(pic.base, id))
		pic.head = nat if nat != "" and owns(nat) else (mine[0] if mine.size() else (nat if nat != "" else pic.head))
func first_try(o: Dictionary) -> Dictionary:
	var pic := {}; var want := {}; for a in o.ask: want[a] = true
	for sl in d.slots:
		var own := of_kind(sl).filter(func(id): return owns(id) and piece_for(o, id) and (sl != "head" or head_fits(pic.base, id)))
		var best: String = own[0] if own.size() else ""; var score := -1
		for id in own:
			var gain_: int = P[id].tags.filter(func(g): return want.has(g)).size(); var sc := gain_ * 10
			if sl == "head" and P[pic.base].get("natural", "") == id: sc += 2
			if sl == "head" and P[id].heat > 0 and gain_ == 0: sc -= 3
			if sl in ["held", "feet", "decor", "scene"] and blank(id): sc += 1
			if sc > score: score = sc; best = id
		if best == "": continue
		pic[sl] = best
		if sl != "head" or not is_whole(pic): for g in P[best].tags: want.erase(g)
	if not is_scene(o): pic.scene = "noscene"
	tidy(pic); wear_head(pic); return pic
## The picture for an order: the one begun for it, or a first try, with the borders of the last sheet.
func design(o: Dictionary) -> Dictionary:
	if not l.designs.has(o.id):
		var pic := first_try(o) if o.ask.size() else {}
		pic.border = l.last_border if l.last_border == "" or owns(l.last_border) else ""
		if o.ask.size(): pic.inner = l.last_inner if l.last_inner == "" or owns(l.last_inner) else ""
		l.designs[o.id] = pic
	return l.designs[o.id]
## Every piece that could be shown for an order in one place: yours, then those on approval and in his stock.
func pieces_for(o: Dictionary, slot: String, pic: Dictionary) -> Array:
	var ok := func(id: String) -> bool: return (slot != "head" or head_fits(pic.base, id)) and (slot == "border" or piece_for(o, id) or id in pic.values())
	var mine := of_kind(slot).filter(func(id): return owns(id) and not blank(id) and ok.call(id)); mine.sort_custom(func(a, b): return P[a].name.naturalnocasecmp_to(P[b].name) < 0)
	return mine + of_kind(slot).filter(func(id): return not owns(id) and not blank(id) and P[id].get("onShow", false)) + stock_in(slot).filter(func(id): return not P[id].get("onShow", false) and ok.call(id))
## A head that shows what is wanted, and comes only with a figure he has in stock: {head, base}, or {}.
func by_its_head(tag: String, base: String) -> Dictionary:
	for h in body_of: if tag in P[h].tags and head_fits(base, h) and not owns(h) and in_stock(body_of[h]): return {head = h, base = body_of[h]}
	return {}
## Where to look for the first thing still wanted.
func look_in(o: Dictionary, pic: Dictionary) -> String:
	for t in fit(o, pic).missing: for sl in d.slots.filter(func(s): return s != "scene" or is_scene(o)): if pieces_for(o, sl, pic).any(func(id): return t in P[id].tags and piece_for(o, id)): return sl
	return "base"

# ---------- the picture as an image ----------

static var thumbs := {}
## The piece at the size of a thumbnail, for the box and the stock.
static func thumb(id: String) -> Texture2D:
	if not thumbs.has(id):
		var i: Image = figure(id) if data.parts[id].slot == "base" else image(id).duplicate(); var k := minf(1.0, (520.0 if data.parts[id].slot in ["base", "scene"] else 300.0) / maxi(i.get_width(), i.get_height())); i.resize(maxi(1, int(i.get_width() * k)), maxi(1, int(i.get_height() * k)), Image.INTERPOLATE_TRILINEAR if k < 0.5 else Image.INTERPOLATE_BILINEAR); i.generate_mipmaps(); thumbs[id] = ImageTexture.create_from_image(i)
	return thumbs[id]
## A figure as it is shown in the box and the stock: with its own head on, as it would be printed.
static func figure(id: String) -> Image:
	var b: Dictionary = data.parts[id]; var body := image(id); var n: String = b.get("natural", "")
	if n == "" or b.get("whole", false) or not data.parts.has(n) or not b.at.has("chin"): return body.duplicate()
	var h: Dictionary = data.parts[n].at; var k: float = b.at.face / h.face; var s: float = body.get_width() / b.at.w   # dots to the unit, as the body has them
	var at := Vector2(b.at.chin[0] - b.at.x - h.ax * k, b.at.chin[1] - b.at.y - h.ay * k) * s; var size := Vector2(h.w, h.h) * k * s
	var all := Rect2(Vector2.ZERO, body.get_size()).merge(Rect2(at, size)); var out := Image.create(ceili(all.size.x), ceili(all.size.y), false, Image.FORMAT_RGBA8); out.fill(Color(1, 1, 1, 0))
	var head := image(n).duplicate() as Image; head.resize(maxi(1, roundi(size.x)), maxi(1, roundi(size.y)), Image.INTERPOLATE_LANCZOS)
	out.blend_rect(body, Rect2i(Vector2i.ZERO, body.get_size()), Vector2i(-all.position)); out.blend_rect(head, Rect2i(Vector2i.ZERO, head.get_size()), Vector2i(at - all.position)); return out
static func image(id: String) -> Image:
	if not pictures.has(id):
		var i: Image = Bench.cuts[id].duplicate() if Bench.cuts.has(id) else load("res://art/parts/%s.png" % id).get_image()
		if i.is_compressed(): i.decompress()
		if i.has_mipmaps(): i.clear_mipmaps()
		i.convert(Image.FORMAT_RGBA8); pictures[id] = i
	return pictures[id]
## White specks laid over a piece: for one not yet yours all over it, for a worn one where the wood has broken.
static func specks(kind: String) -> Image:
	if not tiles.has(kind):
		var n := 1024; var b := PackedByteArray(); b.resize(n * n); b.fill(0); var s := 256; var f := FastNoiseLite.new(); f.seed = 11; f.frequency = 0.23; f.fractal_octaves = 2; var small := PackedByteArray(); small.resize(s * s)
		for y in s: for x in s: small[y * s + x] = (0 if (x % 4 < 2) == (y % 4 < 2) else 255) if kind == "ghost" else (255 if f.get_noise_2d(x, y) > 0.3 else 0)
		var im := Image.create_from_data(s, s, false, Image.FORMAT_L8, small); var big := Image.create(n, n, false, Image.FORMAT_L8)
		for y in 4: for x in 4: big.blit_rect(im, Rect2i(0, 0, s, s), Vector2i(x * s, y * s))
		var la := PackedByteArray(); la.resize(n * n * 2); la.fill(255); var src := big.get_data(); for i in n * n: la[i * 2 + 1] = src[i]
		big = Image.create_from_data(n, n, false, Image.FORMAT_LA8, la); big.convert(Image.FORMAT_RGBA8); tiles[kind] = big
	return tiles[kind]

func lay(on: Image, id: String, r: Rect2, k: float) -> void:
	var a := image(id); var size := Vector2i(maxi(1, int(round(r.size.x * k))), maxi(1, int(round(r.size.y * k)))); var at := Vector2i((r.position * k).round())
	if (a.get_size() - size).length_squared() > 2: a = a.duplicate(); a.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS if size.x > a.get_width() / 2 else Image.INTERPOLATE_TRILINEAR)
	var all := Rect2i(Vector2i.ZERO, a.get_size()); on.blend_rect(a, all, at)
	if not owns(id): on.blend_rect_mask(specks("ghost").get_region(all), a, all, at)
	elif worn(id): on.blend_rect_mask(specks("worn").get_region(all), a, all, at)

func frame_width(id: String) -> float: return 0.0 if id == "" else (13.0 if id == "noborder" else maxf(4, round(P[id].at.size * 0.7)) * 1.304)
## The whole picture, black on white, with the border round it if there is one.
func compose(pic: Dictionary, dot := DOT) -> Image:
	var g := geometry(pic); var fx := fig_x(pic); var t := frame_width(pic.get("inner", "")); var pad := t + (4.0 if t > 0 else 0.0); var w: float = fx + g.w
	var k := minf(dot, 1600.0 / (w + 2 * pad)); var im := Image.create(int(round((w + 2 * pad) * k)), int(round((TALL + 2 * pad) * k)), false, Image.FORMAT_RGBA8); im.fill(Color.WHITE)
	var off := Vector2(pad, pad); var sc := scene_of(pic)
	if sc != "": var a := image(sc); var room := Vector2(P[sc].at.w, TALL); var s := minf(room.x / a.get_width(), room.y / a.get_height()); var sz := Vector2(a.get_size()) * s; lay(im, sc, Rect2(off + (room - sz) / 2.0, sz), k)
	var b: Dictionary = P[pic.base].at; var o := off + Vector2(fx + g.panel, 0); lay(im, pic.base, Rect2(o + Vector2(b.x, b.y), Vector2(b.w, b.h)), k)
	if not is_whole(pic) and P.has(pic.get("head", "")): var h: Dictionary = P[pic.head].at; var s := head_scale(pic); lay(im, pic.head, Rect2(o + Vector2(b.chin[0] - h.ax * s, b.chin[1] - h.ay * s), Vector2(h.w, h.h) * s), k)
	for i in item_keys(pic, DECOR) + item_keys(pic, SIDE): var r: Rect2 = g.items[i]; lay(im, pic[i], Rect2(off + Vector2(fx, 0) + r.position, r.size), k)
	if t > 0: edge(im, pic.inner, int(round(t * k)))
	im.convert(Image.FORMAT_L8); return im

## A border laid along the four edges, in whole repeats, as the web lays it: a rule mitred at the corners, an ornament set upright in each.
func edge(im: Image, id: String, t: int) -> void:
	var a: Image = image(id).duplicate(); a.resize(maxi(1, int(round(a.get_width() * float(t) / a.get_height()))), t, Image.INTERPOLATE_LANCZOS); var mitre: bool = id == "noborder" or P[id].at.corner == "mitre"
	for turn in 4:
		var n := im.get_width() if turn % 2 == 0 else im.get_height(); var from := 0 if mitre else t; var inner := n - 2 * from; var strip := Image.create(n, t, false, Image.FORMAT_RGBA8); strip.fill(Color.WHITE); var reps := maxi(1, int(round(float(inner) / a.get_width())))
		for i in reps:
			var x0 := from + int(round(i * float(inner) / reps)); var x1 := from + int(round((i + 1) * float(inner) / reps)); var q: Image = a.duplicate(); q.resize(maxi(1, x1 - x0), t, Image.INTERPOLATE_LANCZOS); strip.blend_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x0, 0))
		if not mitre:
			var one := int(a.get_width() / P[id].at.each); var c := a.get_region(Rect2i(0, 0, one, t)); var s := minf(1.0, float(t) / one); if s < 1.0: c.resize(maxi(1, int(one * s)), maxi(1, int(t * s)), Image.INTERPOLATE_LANCZOS)
			for x in ([0, n - t] if turn % 2 == 0 else []): strip.blend_rect(c, Rect2i(Vector2i.ZERO, c.get_size()), Vector2i(x + (t - c.get_width()) / 2, (t - c.get_height()) / 2))
			strip = strip.get_region(Rect2i(0, 0, n, t) if turn % 2 == 0 else Rect2i(t, 0, n - 2 * t, t))
		if turn == 2: strip.rotate_180()
		elif turn: strip.rotate_90(CLOCKWISE if turn == 1 else COUNTERCLOCKWISE)
		var at := [Vector2i.ZERO, Vector2i(im.get_width() - t, 0), Vector2i(0, im.get_height() - t), Vector2i.ZERO][turn] as Vector2i; if not mitre and turn % 2: at.y += t
		if not mitre: im.blit_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), at); continue
		for y in t:   # cut on the slant at each end
			var r := [Rect2i(y, y, n - 2 * y, 1), Rect2i(t - 1 - y, y, 1, n - 2 * y), Rect2i(y, t - 1 - y, n - 2 * y, 1), Rect2i(y, y, 1, n - 2 * y)][turn] as Rect2i; if r.size.x > 0 and r.size.y > 0: im.blit_rect(strip, r, at + r.position)

var last_pic := ""
var last_tex: ImageTexture
## The picture an order prints: its block, or the design made for it. The page, the bench and the forme all take it from here.
func cut_picture(o: Dictionary, pic: Dictionary) -> Texture2D:
	if o.block != "": return Bench.tex("res://art/blocks/%s.png" % o.block)
	if o.get("ask", []).is_empty() or not P.has(pic.get("base", "")): return null   # none wanted, or none set down for it
	var sig := str([open, open_scene, pic, ids_of(pic).map(func(id): return [owns(id), worn(id)])])
	if sig != last_pic: var im := compose(pic); im.generate_mipmaps(); last_tex = ImageTexture.create_from_image(im); last_pic = sig
	return last_tex
## How high the cut wood stands, quickly reckoned: full height under the black, sloping away from it into the waste.
func relief(o: Dictionary, pic: Dictionary) -> Texture2D:
	if o.block != "": return Bench.tex("res://art/relief/%s.png" % o.block)
	var a: Image = cut_picture(o, pic).get_image(); a.clear_mipmaps(); a.convert(Image.FORMAT_L8); var s := 400.0 / maxi(a.get_width(), a.get_height()); a.resize(int(a.get_width() * s), int(a.get_height() * s), Image.INTERPOLATE_TRILINEAR)
	var w := a.get_width(); var h := a.get_height(); var b := a.get_data(); var far := PackedFloat32Array(); far.resize(w * h)
	for i in w * h: far[i] = 0.0 if b[i] < 128 else 40.0
	for y in h: for x in w: var i := y * w + x; far[i] = minf(far[i], minf(far[i - 1] + 1.0 if x else 40.0, far[i - w] + 1.0 if y else 40.0))
	for y in range(h - 1, -1, -1): for x in range(w - 1, -1, -1): var i := y * w + x; far[i] = minf(far[i], minf(far[i + 1] + 1.0 if x < w - 1 else 40.0, far[i + w] + 1.0 if y < h - 1 else 40.0))
	for i in w * h: b[i] = int(255 * clampf(exp(-far[i] * 0.72) + absf(sin(i % w / 3.4)) * clampf((far[i] - 4.0) / 9.0, 0, 1) * 0.16, 0, 1))
	return ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_L8, b))
