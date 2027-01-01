class_name Moves
## The moments out of which a movement is made: how he comes from behind the press. They are altered in the suite "Moves" (move_suite.gd);
## "Copy the settings" gives the text that is kept in data/moves.json. Without it he moves as Refuge.KEYS has it.
const FILE := "res://data/moves.json"; const KEPT := "user://type-high-moves.json"
static var keys := []
static func made() -> Array:
	var o := Refuge.KEYS.duplicate(true)
	if FileAccess.file_exists(FILE): var got := read(JSON.parse_string(FileAccess.get_file_as_string(FILE))); if got: o = got
	return o
static func start() -> void:
	if keys.is_empty(): keys = made(); recall()
static func stamp() -> String: return (FileAccess.get_file_as_string(FILE) if FileAccess.file_exists(FILE) else str(Refuge.KEYS)).md5_text()
## The moments told in a text, or nothing if it is none. Each is told by name, so that a number may be added to them later.
static func read(from) -> Array:
	if not from is Dictionary or not from.get("moves") is Dictionary or not from.moves.get("emerge") is Array: return []
	var o := []
	for q in from.moves.emerge:
		if not q is Dictionary or not q.has("when"): return []
		var near: Array = Refuge.KEYS[0]; for k in Refuge.KEYS: if k[0] <= float(q.when) + 0.01: near = k
		var r := []; for i in Refuge.HOW.size(): r.append(float(q.get(Refuge.HOW[i], near[i])))
		o.append(r)
	o.sort_custom(func(a, b): return a[0] < b[0]); var apart := []   # two moments at one time would leave him nowhere
	for r in o: if apart.is_empty() or r[0] - apart[-1][0] > 0.05: apart.append(r)
	return apart if apart.size() > 3 else []
static func pack() -> String:
	var o := []
	for r in keys:
		var q := {}; for i in Refuge.HOW.size(): q[Refuge.HOW[i]] = snappedf(r[i], 0.01)
		o.append(q)
	return JSON.stringify({moves = {emerge = o}}, "", false)
static func keep() -> void:
	var t := JSON.stringify({now = JSON.parse_string(pack()), made = stamp()})
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighMoves")
		if w: w.put(t)
		return
	var f := FileAccess.open(KEPT, FileAccess.WRITE)
	if f: f.store_string(t)
static func recall() -> void:
	var t := ""
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighMoves")
		if w: t = str(w.take())
	elif FileAccess.file_exists(KEPT): t = FileAccess.get_file_as_string(KEPT)
	var o = JSON.parse_string(t) if t != "" else null
	if o is Dictionary and o.get("made", "") == stamp(): var got := read(o.get("now")); if got: keys = got
