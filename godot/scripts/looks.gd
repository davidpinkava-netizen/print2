class_name Looks
extends RefCounted
## The two looks the designer made, blue and red, as one set of controls, so that each is a starting point for the other.
## One look serves by day and one at night; the shaders read whatever lies between them. See suite.gd for the panel.

const COLOURS := [   # name, words, blue, red
	["ink", "The lines", "06192f", "110f0d"], ["deep", "Deepest shade", "092685", "0f0e1d"],
	["wood_lit", "Wood, lit", "f9fbfb", "b06e5e"], ["wood_half", "Wood, half-lit", "80959f", "703732"], ["wood_dim", "Wood, dim", "8095a7", "411c1a"],
	["ash", "Veins, grey", "8095a7", "807070"], ["gold", "Veins, warm", "f9fbfb", "cf9a6c"],
	["wall", "Plaster", "f9fbfb", "c6b9bb"], ["wall_half", "Plaster, a little shaded", "c4cfd7", "8f7274"], ["wall_dim", "Plaster in shade", "8095a7", "411c1a"], ["stain", "Stains", "a5b4be", "bab085"], ["blush", "Second stains", "c4ced4", "e6c3c3"],
	["paper_a", "Sheets, first", "f9fbfb", "e6c3c3"], ["paper_b", "Sheets, second", "f9fbfb", "e6ab78"], ["paper_c", "Sheets, third", "f9fbfb", "f9f2de"], ["paper_d", "Sheets, fourth", "f9fbfb", "c6b9bb"],
	["shine", "Window and sun", "f9fbfb", "fcf9ee"], ["flame", "Candlelight", "c4d8e8", "e8a05c"], ["fleck", "Paper flecks", "ccd9e0", "d9ccb4"],
	["metal", "Type, lit", "e2e8ea", "cdc6ca"], ["metal_dim", "Type, dim", "8c9eab", "7c7074"], ["box", "Boxwood", "f9fbfb", "eccb98"],
	["brick", "Brick", "f9fbfb", "b06e5e"], ["brick_dark", "Brick, burnt dark", "80959f", "703732"], ["mortar", "Mortar", "a9b8c1", "835b5a"], ["fire", "Fire", "c4d8e8", "e8a05c"], ["fire_deep", "Fire, its edges", "f9fbfb", "b06e5e"], ["ember", "Embers", "5f7f96", "8e2a18"], ["ember_hot", "Embers, hottest", "c4d8e8", "c8703c"]]
const DIALS := [   # page, name, words, least, most, blue, red
	["Light", "light", "Brightness of the room", -0.4, 0.4, 0.0, 0.0], ["Light", "deep_at", "How far the dark spreads", 0.0, 0.9, 0.40, 0.39], ["Light", "half_at", "Half-light begins", 0.1, 1.0, 0.42, 0.62], ["Light", "lit_at", "Full light begins", 0.2, 1.2, 0.69, 0.74],
	["Light", "wall_half_at", "Plaster begins to shade", 0.0, 1.0, 0.60, 0.62], ["Light", "wall_at", "Plaster falls into shade", 0.0, 1.0, 0.44, 0.46], ["Light", "wall_soft", "Plaster shades softly", 0.0, 1.0, 0.6, 0.6], ["Light", "sun", "Sunlight", 0.0, 1.0, 1.0, 1.0], ["Light", "under", "Undersides darken", 0.0, 1.0, 0.38, 0.38], ["Light", "away", "Far corners darken", 0.0, 1.0, 0.20, 0.20],
	["Tints", "cast", "How much altogether", 0.0, 1.5, 0.0, 0.0], ["Tints", "cast_cold", "Cold from the windows", 0.0, 2.0, 1.0, 1.0], ["Tints", "cast_warm", "Warm from the flames", 0.0, 2.0, 1.0, 1.0], ["Tints", "cast_back", "Back from the floor", 0.0, 2.0, 1.0, 1.0], ["Tints", "cast_glaze", "Windows in the polish", 0.0, 2.0, 1.0, 1.0],
	["Air", "candle", "Candlelight", 0.0, 1.5, 0.4, 0.35], ["Flames", "flicker", "Flames flicker", 0.0, 3.0, 1.0, 1.0], ["Flames", "flicker_fast", "How fast they flicker", 0.0, 2.0, 0.5, 0.5], ["Air", "firelight", "Firelight", 0.0, 2.0, 1.0, 1.0], ["Air", "fire_far", "How far it reaches", 0.4, 2.5, 1.0, 1.0], ["Air", "ray", "Ray of sunlight", 0.0, 2.0, 0.7, 0.7], ["Air", "dust", "Dust in the sun", 0.0, 1.0, 1.0, 1.0],
	["Flames", "fl_smudge", "Smudge", 0.0, 2.0, 1.0, 1.0], ["Flames", "fl_ember", "Embers glow", 0.0, 1.5, 0.7, 0.7], ["Flames", "fl_draw", "Drawn out upward", 0.0, 2.0, 0.6, 0.6], ["Flames", "fl_ghost", "Ghosting", 0.0, 1.0, 0.35, 0.35], ["Flames", "fl_trail", "Ghosts lag behind", 0.0, 1.0, 0.3, 0.3], ["Flames", "fl_size", "Size of the flames", 0.4, 1.8, 1.0, 1.0], ["Flames", "fl_full", "Fullness", 0.0, 1.0, 0.5, 0.5], ["Flames", "fl_white", "White heart", 0.0, 1.0, 0.5, 0.5], ["Flames", "fl_clear", "See-through", 0.0, 1.0, 0.08, 0.08], ["Flames", "fl_speck", "Specks", 0.0, 1.0, 0.1, 0.1], ["Flames", "fl_glow", "Glow round them", 0.0, 1.0, 0.2, 0.45],
	["Lines", "weight", "Weight", 0.2, 0.9, 0.48, 0.53], ["Lines", "scratch", "Dark wood, scratched", 0.0, 0.3, 0.0, 0.09], ["Lines", "soft", "Softness", 0.02, 0.5, 0.16, 0.12], ["Lines", "gap", "Space between", 0.6, 3.0, 1.0, 1.0], ["Lines", "bite", "Broken by the acid", 0.0, 1.6, 0.62, 0.55], ["Lines", "bite_size", "Size of the breaks", 0.3, 4.0, 1.0, 1.0], ["Lines", "deep_lines", "Lines in the dark", 0.0, 1.0, 0.60, 0.0],
	["Texture", "ragged", "Ragged edges", 0.0, 4.0, 1.0, 1.0], ["Texture", "deep_much", "Colour in the dark", 0.0, 1.0, 0.78, 0.26], ["Texture", "deep_patch", "Dark colour in patches", 0.0, 1.0, 0.0, 1.0], ["Texture", "ages", "Each wood its own age", 0.0, 1.0, 0.0, 0.0], ["Texture", "sheen", "Sheen on the wood", 0.0, 1.0, 0.0, 0.0], ["Texture", "wear", "Old wood: tones, grime, shine", 0.0, 1.5, 1.0, 1.0], ["Texture", "lift", "Floor, back wall lighter", 0.0, 1.0, 0.0, 0.0], ["Texture", "veins", "Veins in the wood", 0.0, 1.5, 0.0, 0.5],
	["Texture", "stains", "Stains on the plaster", 0.0, 1.6, 0.0, 0.9], ["Texture", "blotch", "Blotches on paper", 0.0, 1.5, 0.0, 0.55], ["Texture", "flecks", "Flecks in the white", 0.0, 1.0, 0.7, 0.0], ["Texture", "speck", "Speckled ink", 0.0, 1.0, 0.16, 0.05],
	["Air", "dof", "Depth of field", 0.0, 1.0, 0.0, 0.0], ["Film", "saturation", "Saturation", 0.0, 2.0, 1.0, 1.0], ["Film", "contrast", "Contrast", 0.4, 2.0, 1.0, 1.0], ["Film", "bright", "Brightness", -0.4, 0.4, 0.0, 0.0], ["Film", "warmth", "Cold to warm", -1.0, 1.0, 0.0, 0.0], ["Film", "hue", "Turn all colours", -180.0, 180.0, 0.0, 0.0], ["Film", "levels", "Fewer colours", 0.0, 1.0, 0.0, 0.0],
	["Film", "grain", "Film grain", 0.0, 1.0, 0.25, 0.30], ["Film", "grain_size", "Size of the grain", 0.5, 5.0, 1.2, 1.2], ["Film", "grain_fast", "Grain moves", 0.0, 24.0, 12.0, 12.0], ["Film", "halo", "Glow round the light", 0.0, 1.0, 0.0, 0.12], ["Film", "vignette", "Dark towards the edges", 0.0, 1.0, 0.0, 0.15], ["Film", "slip", "Plates out of line", 0.0, 8.0, 0.0, 0.0]]
const FILM := ["saturation", "contrast", "bright", "warmth", "hue", "levels", "grain", "grain_size", "grain_fast", "halo", "vignette", "slip"]

## The cards and bars have a look of their own, by day and at night. Name, words, and how it was when they were plain.
const CARD_COLOURS := [
	["card", "Paper", "f6eedb"], ["card_ink", "Words", "191926"], ["card_head", "Headings", "191926"], ["card_btn", "Filled buttons", "191926"], ["card_stain", "Stains", "c9a26a"], ["card_edge", "Worn edges", "7d5a3a"],
	["card_rule", "Ruled line", "191926"], ["card_shade", "Shadow", "191926"], ["bar", "Bars", "191926"], ["bar_words", "Words on the bars", "f6eedb"]]
const CARD_DIALS := [   # page, name, words, least, most, plain
	["Size", "c_size", "Size of cards and bars", 0.6, 1.2, 0.78], ["Size", "c_sheet", "Size of the sheets", 0.4, 1.0, 1.0],
	["Paper", "c_fibre", "Fibres", 0.0, 4.0, 1.0], ["Paper", "c_laid", "Lines of the mould", 0.0, 1.5, 0.0], ["Paper", "c_stains", "Stains", 0.0, 1.0, 0.0], ["Paper", "c_fox", "Brown spots", 0.0, 1.0, 0.0], ["Paper", "c_grit", "Grit", 0.0, 1.0, 0.0],
	["Paper", "c_light", "Light falls across", 0.0, 2.0, 0.0], ["Paper", "c_fold", "Once folded", 0.0, 1.0, 0.0],
	["Edges", "c_ragged", "Torn edges", 0.0, 1.5, 0.0], ["Edges", "c_worn", "Darkened edges", 0.0, 1.2, 0.0], ["Edges", "c_deep", "How far in", 0.0, 1.0, 0.25], ["Edges", "c_rule", "Ruled line round it", 0.0, 4.0, 0.0], ["Edges", "c_twice", "A second, thin line", 0.0, 1.0, 0.0],
	["Edges", "c_in", "Line from the edge", 2.0, 8.0, 5.0], ["Edges", "c_bar", "Torn edges on the bars", 0.0, 1.5, 0.0],
	["Shadow", "c_drop", "Length", 0.0, 26.0, 8.0], ["Shadow", "c_hatch", "Space between strokes", 2.5, 12.0, 5.0], ["Shadow", "c_stroke", "Weight of the strokes", 0.3, 3.0, 1.3], ["Shadow", "c_soft", "Soft shadow", 0.0, 1.0, 0.0],
	["Print", "c_wear", "Worn ink", 0.0, 1.0, 0.0], ["Print", "c_slip", "Plates out of line", 0.0, 3.0, 0.0], ["Print", "c_grain", "Film grain", 0.0, 1.0, 0.0], ["Print", "c_take", "Takes the room’s colours", 0.0, 1.0, 0.0]]
const CARD_FILM := ["c_wear", "c_slip", "c_grain", "c_take"]
const CARD_STYLES := {   # what each changes from the plain
	plain = {},
	worn = {card_head = "8c3a24", card_rule = "8c3a24", c_fibre = 1.7, c_laid = 0.5, c_stains = 0.42, c_fox = 0.45, c_grit = 0.18, c_light = 0.8, c_ragged = 0.45, c_worn = 0.5, c_deep = 0.3, c_bar = 0.45, c_drop = 11.0, c_hatch = 4.2, c_soft = 0.35, c_wear = 0.16, c_slip = 0.35, c_grain = 0.12},
	redletter = {card = "f3e9d2", card_ink = "17141a", card_head = "b32a17", card_btn = "b32a17", card_rule = "b32a17", card_shade = "17141a", bar = "17141a", bar_words = "f3e9d2", c_fibre = 1.4, c_laid = 0.7, c_stains = 0.15, c_worn = 0.2, c_rule = 1.6, c_twice = 1.0, c_in = 4.0, c_drop = 9.0, c_wear = 0.4, c_slip = 0.5, c_grain = 0.1},
	candlelit = {card = "ecd9ae", card_ink = "2a140d", card_head = "85290f", card_btn = "3a170d", card_stain = "b9813f", card_edge = "5a2a12", card_rule = "85290f", card_shade = "120503", bar = "190906", bar_words = "ecd9ae",
		c_fibre = 1.6, c_laid = 0.4, c_stains = 0.4, c_fox = 0.4, c_grit = 0.18, c_light = 1.5, c_ragged = 0.45, c_worn = 0.85, c_deep = 0.55, c_bar = 0.45, c_drop = 12.0, c_hatch = 4.0, c_stroke = 1.6, c_soft = 0.7, c_wear = 0.16, c_slip = 0.35, c_grain = 0.16}}
static func cards(style: String) -> Dictionary:
	var d := {}; var s: Dictionary = CARD_STYLES.get(style, {})
	for c in CARD_COLOURS: d[c[0]] = Color(s.get(c[0], c[2]))
	for q in CARD_DIALS: d[q[1]] = float(s.get(q[1], q[5]))
	return d

static var day := start(FIRST)
static var night := start(FIRST, true)
static var film: ShaderMaterial
static var blur := 0.0   # what lies out of focus, see Plate.air()
static var last := {}
static var on := true
static var over: ShaderMaterial
static var in_use := start(FIRST)   # the cards' look at this hour

## Looks kept as files. "saved" is the designer's own as it stood on 30 December 2026, never to be written over; "1647" the colours things may have had then; "oak" near-black oak, after a photograph of old presses.
const FIRST := "oak"   # the standard: what the game opens with
const SINCE := {cast = 1.0}   # what the standard has by day beyond its file: the light has colour. The other looks can have it from the panel
const FILES := {"yours": "look.json", "saved": "look-saved.json", "1647": "look-1647.json", "oak": "look-oak.json"}
## "yours" is what the designer settled on, in data/look.json: the text the panel's "Copy the settings" gives.
static func start(which: String, by_night := false) -> Dictionary:
	if which in FILES:
		var y := start("blue" if by_night else "red", by_night); take(y, JSON.parse_string(FileAccess.get_file_as_string("res://data/" + FILES[which]))["night" if by_night else "day"])
		if which == FIRST and not by_night: y.merge(SINCE, true)
		return y
	var i := 0 if which == "blue" else 1; var d := cards("candlelit" if by_night else "worn")
	for c in COLOURS: d[c[0]] = Color(c[2 + i])
	for s in DIALS: d[s[1]] = float(s[5 + i])
	return d

## Whatever lies between the day's look and the night's goes to the shaders; only what has changed.
## At close work, near 1, what blurs small type is held back.
const ONE := ["c_size", "c_sheet"]   # one size, day and night
const EASED := {dof = 0.35, halo = 0.25, grain = 0.5, slip = 0.25}
static func apply(k: float, near := 0.0) -> void:
	for n in day:
		if n.begins_with("c_") or n.begins_with("card") or n.begins_with("bar"): continue
		var v = lerp(day[n], night[n], k) if k > 0.0 else day[n]
		if near > 0.0 and EASED.has(n): v *= lerpf(1.0, EASED[n], near)
		if last.get(n) == v: continue
		last[n] = v
		if n == "dof": blur = v
		elif n in FILM:
			if film: film.set_shader_parameter(n, v)
			if over: over.set_shader_parameter(n, v)
		elif v is Color: Inks.give("k_" + n, Vector3(v.r, v.g, v.b))
		else: Inks.give("k_" + n, v)

## A colour as it comes out of the film, for what is drawn above it: as in film.gdshader.
static func filmed(c: Color) -> Vector3:
	var v := Vector3(c.r, c.g, c.b).rotated(Vector3.ONE.normalized(), deg_to_rad(last.hue)); var grey := v.dot(Vector3(0.3, 0.59, 0.11)); v = (Vector3.ONE * grey).lerp(v, last.saturation)
	v = (v - Vector3.ONE * 0.5) * last.contrast + Vector3.ONE * (0.5 + last.bright); return (v * (Vector3.ONE + last.warmth * Vector3(0.16, 0.02, -0.20))).clamp(Vector3.ZERO, Vector3.ONE)

## The cards likewise. Says whether anything changed, for the words and boxes have then to be coloured again.
static func apply_cards(k: float) -> bool:
	var changed := false
	for n in cards("plain"):
		var v = lerp(day[n], night[n], k) if k > 0.0 else day[n]
		if last.get(n) == v: continue
		last[n] = v; in_use[n] = v; changed = true
		if n in CARD_FILM:
			if over: over.set_shader_parameter(n, v)
		elif n in SENT: Inks.give("u_" + n, Vector3(v.r, v.g, v.b) if v is Color else v)
	return changed
const SENT := ["card_stain", "card_edge", "card_rule", "c_fibre", "c_laid", "c_stains", "c_fox", "c_light", "c_fold", "c_grit", "c_ragged", "c_worn", "c_deep", "c_rule", "c_twice", "c_in", "c_bar"]

static func pack() -> String:
	var out := {}
	for w in [["day", day], ["night", night]]:
		var d := {}; for n in w[1]: d[n] = w[1][n].to_html(false) if w[1][n] is Color else snappedf(w[1][n], 0.001)
		out[w[0]] = d
	return JSON.stringify(out)

## Reads settings back; anything missing or odd keeps the value it has.
static func unpack(s: String) -> bool:
	var j := JSON.new(); if j.parse(s) != OK or not j.data is Dictionary or not (j.data.get("day") is Dictionary or j.data.get("night") is Dictionary): return false
	for w in [["day", day], ["night", night]]:
		var d = j.data.get(w[0]); if not d is Dictionary: continue
		take(w[1], d)
	return true

## The hearth's colours as they were before it had its own: mixed from wood, plaster and candlelight.
static func hearthside(d: Dictionary) -> Dictionary: return {brick = d.wood_lit, brick_dark = d.wood_half, mortar = d.wood_half.lerp(d.wall_half, 0.6), fire = d.flame, fire_deep = d.wood_lit}
static func fuller(c: Color) -> Color: var m := maxf(maxf(c.r, c.g), maxf(c.b, 0.1)); return Color(c.r * c.r / m, c.g * c.g / m, c.b * c.b / m)

static func take(into: Dictionary, d: Dictionary) -> void:
	for c in COLOURS + (CARD_COLOURS if d.has("bar") else []): if d.get(c[0]) is String and Color.html_is_valid(d[c[0]]): into[c[0]] = Color(d[c[0]])   # settings from before the cards had a look of their own know nothing of them
	for q in DIALS + CARD_DIALS: if d.get(q[1]) is float: into[q[1]] = clampf(d[q[1]], q[3], q[4])
	if not d.has("brick") and d.has("wood_lit"): into.merge(hearthside(into), true)   # settings from before the hearth
	if not d.has("ember") and d.has("wood_lit"): into.ember = fuller(fuller(into.fire_deep)); into.ember_hot = fuller(into.fire)   # and from before the embers had colours
	if not d.has("ember") and d.has("wood_lit") and into.ember.s < 0.5: var turned: bool = into.hue > 90.0; into.ember = Color("1a0d8c" if turned else "8e2a18"); into.ember_hot = Color("6a2cc0" if turned else "c8703c")   # a pale fire leaves red embers all the same
