class_name DreamLook
extends RefCounted
## How the dreams look. Every scene of every dream has its own set, kept in data/dream.json; the dream passes softly from one to the next.
## Altered in the dream suite (dream_suite.gd). A new dream is a new line in DREAMS, and its scenes begin as the dials say.

const DREAMS := [["devil", "The Devil’s dream", [["street", "The street"], ["face", "The look back"], ["last", "The last stretch"], ["shop", "The barred door"], ["press", "From behind the press"]]]]
const INDOORS := ["shop", "press"]
## page, name, words, least, most, as it begins, and where it can be seen: "" everywhere, "out" in the street, "in" in the shop
const DIALS := [
	["Film", "dark", "Darkness", 0.0, 2.0, 1.0, ""], ["Film", "edges", "Dark round the edges", 0.0, 2.0, 1.0, ""], ["Film", "contrast", "Contrast", 0.6, 1.6, 1.0, ""],
	["Film", "grain", "Film grain", 0.0, 3.0, 1.15, ""], ["Film", "size", "Size of the grain", 0.5, 3.0, 1.0, ""], ["Film", "flick", "The light flickers", 0.0, 4.0, 1.0, ""],
	["Eye", "blur", "Motion blur", 0.0, 2.5, 1.0, ""], ["Eye", "ghost", "Ghosting", 0.0, 1.0, 0.28, ""], ["Eye", "last_", "Ghosts linger", 0.04, 0.8, 0.20, ""], ["Eye", "focus", "Out of focus", 0.0, 2.5, 1.0, ""],
	["Eye", "wave", "Waves", 0.0, 3.0, 0.7, ""], ["Eye", "wave_fast", "Waves move", 0.0, 3.0, 1.0, ""], ["Eye", "wave_long", "Waves, length", 0.4, 3.0, 1.0, ""],
	["Light", "shade", "His shadow, how black", 0.0, 1.0, 0.85, ""], ["Light", "long", "His shadow, how long", 0.4, 2.0, 1.0, "out"], ["Light", "moon", "Moonlight", 0.0, 2.0, 1.0, "out"], ["Light", "own", "Light about you", 0.0, 2.5, 1.0, "out"],
	["Light", "candle", "The candle", 0.0, 2.0, 1.0, "in"], ["Light", "fog", "Fog, far off", 0.0, 3.0, 1.0, "out"], ["Light", "low", "Fog on the stones", 0.0, 1.08, 1.0, "out"], ["Light", "deep", "Fog, how deep", 0.3, 3.0, 1.0, "out"],
	["Colours", "sat", "Strength of colour", 0.0, 2.0, 1.0, ""], ["Colours", "hue", "Colours turned", -180.0, 180.0, 0.0, ""], ["Colours", "tint", "Dyed in the two colours", 0.0, 1.0, 0.0, ""], ["Colours", "mist", "Fog takes its colour", 0.0, 1.0, 0.0, "out"],
	# the end of the dream, when he has come up to you: colours, then the picture turned inside out, then black
	["Trip", "end_at", "Begins sooner or later", -3.0, 3.0, 0.0, "end"], ["Trip", "end_long", "Colours, how long", 0.0, 12.0, 3.6, "end"], ["Trip", "end_psy", "Colours, strength", 0.0, 1.0, 0.85, "end"], ["Trip", "end_which", "Which colours", 0.0, 1.0, 0.0, "end"], ["Trip", "end_sat", "How gaudy", 0.0, 1.5, 0.9, "end"],
	["Trip", "end_fast", "They flow, how fast", 0.0, 3.0, 0.8, "end"], ["Trip", "end_bands", "Bands in the shading", 0.0, 6.0, 1.6, "end"], ["Trip", "end_rings", "Rings round him", 0.0, 5.0, 1.2, "end"], ["Trip", "end_melt", "The picture melts", 0.0, 3.0, 1.0, "end"], ["Trip", "end_echo", "Echoes of itself", 0.0, 1.0, 0.45, "end"],
	["Dark", "inv_long", "Inside out, how long", 0.0, 8.0, 2.0, "end"], ["Dark", "inv", "Inside out, how far", 0.0, 1.0, 1.0, "end"], ["Dark", "inv_soft", "How slowly it turns", 0.1, 5.0, 1.4, "end"], ["Dark", "inv_col", "Colours left in it", 0.0, 1.0, 0.35, "end"], ["Dark", "inv_lit", "How bright it is", 0.1, 1.0, 0.75, "end"],
	["Dark", "blk_long", "Until it is black", 0.1, 8.0, 1.6, "end"], ["Dark", "blk_rim", "Black from the rim in", 0.0, 1.0, 0.6, "end"]]
const ENDING := ["Trip", "Dark"]
const COLOURS := [["pale", "The light", "e8dfc4", ""], ["deep_", "The dark", "0b0d12", ""], ["mist_", "The fog", "8a917c", "out"]]
const FILE := "res://data/dream.json"
const KEPT := "user://type-high-dream.json"

static var sets := {}            # dream -> scene -> settings
static var now := {}             # what is before the eye
static var scene := ""; static var phase := 0.0; static var trail: SubViewport; static var fresh := true

static func begun() -> Dictionary:
	var o := {}
	for q in DIALS: o[q[1]] = float(q[5])
	for q in COLOURS: o[q[0]] = Color(q[2])
	return o
## The game's own, as kept with it.
static func made() -> Dictionary:
	var o := {}
	for d in DREAMS:
		o[d[0]] = {}
		for s in d[2]: o[d[0]][s[0]] = begun()
	if FileAccess.file_exists(FILE): read(JSON.parse_string(FileAccess.get_file_as_string(FILE)), o)
	return o
static func read(from, into: Dictionary) -> bool:
	if not from is Dictionary or not from.get("dreams") is Dictionary: return false
	var any := false
	for d in into: for s in into[d]:
		var got = from.dreams.get(d, {}).get(s) if from.dreams.get(d) is Dictionary else null
		if not got is Dictionary: continue
		any = true
		for q in DIALS: if got.get(q[1]) is float: into[d][s][q[1]] = clampf(got[q[1]], q[3], q[4])
		for q in COLOURS: if got.get(q[0]) is String and Color.html_is_valid(got[q[0]]): into[d][s][q[0]] = Color(got[q[0]])
	return any
static func pack() -> String:
	var o := {}
	for d in sets:
		o[d] = {}
		for s in sets[d]:
			o[d][s] = {}
			for k in sets[d][s]: var v = sets[d][s][k]; o[d][s][k] = v.to_html(false) if v is Color else snappedf(v, 0.001)
	return JSON.stringify({dreams = o})
static func start() -> void:
	if sets.is_empty(): sets = made(); recall()
static func stamp() -> String: return FileAccess.get_file_as_string(FILE).md5_text() if FileAccess.file_exists(FILE) else ""
## What was altered in the suite stays in the browser, until the game has newer settings of its own.
static func keep() -> void:
	var t := JSON.stringify({now = JSON.parse_string(pack()), made = stamp()})
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighDream")
		if w: w.put(t)
		return
	var f := FileAccess.open(KEPT, FileAccess.WRITE)
	if f: f.store_string(t)
static func recall() -> void:
	var t := ""
	if OS.has_feature("web"):
		var w = JavaScriptBridge.get_interface("typeHighDream")
		if w: t = str(w.take())
	elif FileAccess.file_exists(KEPT): t = FileAccess.get_file_as_string(KEPT)
	var o = JSON.parse_string(t) if t != "" else null
	if o is Dictionary and o.get("made", "") == stamp(): read(o.get("now"), sets)
static func of(d: String, s: String) -> Dictionary: start(); return sets[d][s]

## Passes on towards the look of a scene; at once if dt is negative.
static func step(d: String, s: String, dt: float) -> void:
	var to := of(d, s)
	if now.is_empty() or dt < 0.0: now = to.duplicate()
	else:
		var k := 1.0 - exp(-dt * (7.0 if s == "face" else 2.2))
		for n in to: now[n] = now[n].lerp(to[n], k) if to[n] is Color else lerpf(now[n], to[n], k)
	scene = s; phase += absf(dt) * now.wave_fast; put(absf(dt))
static func put(dt: float) -> void:
	Inks.give("dream_fog", Vector4(now.fog * thick, now.low, now.deep, now.mist)); Inks.give("dream_mist", Vector3(now.mist_.r, now.mist_.g, now.mist_.b))
	var f := Looks.film
	if f:
		for n in ["dark", "edges", "contrast", "grain", "size", "flick", "sat", "hue", "tint", "wave", "wave_long"]: f.set_shader_parameter("d_" + n, now[n])
		f.set_shader_parameter("d_pale", Vector3(now.pale.r, now.pale.g, now.pale.b)); f.set_shader_parameter("d_deep", Vector3(now.deep_.r, now.deep_.g, now.deep_.b)); f.set_shader_parameter("d_phase", phase)
	if trail:
		var on: bool = now.ghost > 0.01; var want := Vector2i(trail.get_parent().get_window().size) / 2
		if on and trail.size != want: trail.size = want; fresh = true
		trail.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
		(trail.get_child(0) as ColorRect).material.set_shader_parameter("take", 1.0 if fresh else 1.0 - exp(-maxf(dt, 0.001) / now.last_)); fresh = not on
		if f: f.set_shader_parameter("d_ghost", now.ghost if on else 0.0)
## The end: how far into the colours, into the picture turned inside out, and into the black; all from 0 to 1.
static var flow := 0.0
static var thick := 1.0   # how much heavier the fog is for a while: on the run, when you look back
static func trip(psy: float, inside: float, black: float, dt: float) -> void:
	var q := of("devil", "press"); var f := Looks.film; if f == null: return
	flow += dt * q.end_fast * 0.35; f.set_shader_parameter("e_flow", flow); f.set_shader_parameter("e_psy", psy * q.end_psy * lerpf(1.0, q.inv_col, inside)); f.set_shader_parameter("e_melt", psy * q.end_melt); f.set_shader_parameter("e_echo", psy * q.end_echo * (1.0 - smoothstep(0.0, 0.25, inside)))
	f.set_shader_parameter("e_inv", inside * q.inv); f.set_shader_parameter("e_black", black)
	for n in ["end_which", "end_sat", "end_bands", "end_rings", "inv_lit", "blk_rim"]: f.set_shader_parameter(n, q[n])
static func leave() -> void:
	trip(0.0, 0.0, 0.0, 0.0); thick = 1.0; now = {}; fresh = true; Inks.give("dream_fog", Vector4(1, 1, 1, 0))
	if trail: trail.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if Looks.film: Looks.film.set_shader_parameter("d_ghost", 0.0)

## What was on the screen, sinking into what was there before: read by the film for its ghosts.
static func hang_trail(on: Node) -> void:
	trail = SubViewport.new(); trail.disable_3d = true; trail.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER; trail.render_target_update_mode = SubViewport.UPDATE_DISABLED; trail.size = Vector2i(640, 360); on.add_child(trail)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); var m := ShaderMaterial.new(); m.shader = preload("res://shaders/trail.gdshader"); m.set_shader_parameter("seen", on.get_viewport().get_texture()); r.material = m; trail.add_child(r)
	Looks.film.set_shader_parameter("trail", trail.get_texture())
