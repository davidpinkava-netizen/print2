class_name Looks
extends RefCounted
## The two looks the designer made, blue and red, as one set of controls, so that each is a starting point for the other.
## One look serves by day and one at night; the shaders read whatever lies between them. See suite.gd for the panel.

const COLOURS := [   # name, words, blue, red
	["ink", "The lines", "06192f", "110f0d"], ["deep", "Deepest shade", "092685", "0f0e1d"],
	["wood_lit", "Wood, lit", "f9fbfb", "b06e5e"], ["wood_half", "Wood, half-lit", "80959f", "703732"], ["wood_dim", "Wood, dim", "8095a7", "411c1a"],
	["ash", "Veins, grey", "8095a7", "807070"], ["gold", "Veins, warm", "f9fbfb", "cf9a6c"],
	["wall", "Plaster", "f9fbfb", "c6b9bb"], ["wall_dim", "Plaster in shade", "8095a7", "411c1a"], ["stain", "Stains", "a5b4be", "bab085"], ["blush", "Second stains", "c4ced4", "e6c3c3"],
	["paper_a", "Sheets, first", "f9fbfb", "e6c3c3"], ["paper_b", "Sheets, second", "f9fbfb", "e6ab78"], ["paper_c", "Sheets, third", "f9fbfb", "f9f2de"], ["paper_d", "Sheets, fourth", "f9fbfb", "c6b9bb"],
	["shine", "Window and sun", "f9fbfb", "fcf9ee"], ["flame", "Candlelight", "c4d8e8", "e8a05c"], ["fleck", "Paper flecks", "ccd9e0", "d9ccb4"],
	["metal", "Type, lit", "e2e8ea", "cdc6ca"], ["metal_dim", "Type, dim", "8c9eab", "7c7074"], ["box", "Boxwood", "f9fbfb", "eccb98"],
	["card", "Cards", "f4f7f8", "f6eedb"], ["card_ink", "Words and bars", "0a2140", "1d1513"]]
const DIALS := [   # page, name, words, least, most, blue, red
	["Light", "light", "Brightness of the room", -0.4, 0.4, 0.0, 0.0], ["Light", "deep_at", "How far the dark spreads", 0.0, 0.9, 0.40, 0.39], ["Light", "half_at", "Half-light begins", 0.1, 1.0, 0.42, 0.62], ["Light", "lit_at", "Full light begins", 0.2, 1.2, 0.69, 0.74],
	["Light", "wall_at", "Plaster falls into shade", 0.0, 1.0, 0.44, 0.46], ["Light", "sun", "Sunlight", 0.0, 1.0, 1.0, 1.0], ["Light", "under", "Undersides darken", 0.0, 1.0, 0.38, 0.38], ["Light", "away", "Far corners darken", 0.0, 1.0, 0.20, 0.20],
	["Light", "candle", "Candlelight", 0.0, 1.5, 0.4, 0.35], ["Light", "flicker", "Candles breathe", 0.0, 3.0, 1.0, 1.0], ["Light", "dust", "Dust in the sun", 0.0, 1.0, 1.0, 1.0],
	["Lines", "weight", "Weight", 0.2, 0.9, 0.48, 0.53], ["Lines", "scratch", "Dark wood, scratched", 0.0, 0.3, 0.0, 0.09], ["Lines", "soft", "Softness", 0.02, 0.5, 0.16, 0.12], ["Lines", "gap", "Space between", 0.6, 3.0, 1.0, 1.0], ["Lines", "bite", "Broken by the acid", 0.0, 1.6, 0.62, 0.55], ["Lines", "bite_size", "Size of the breaks", 0.3, 4.0, 1.0, 1.0], ["Lines", "deep_lines", "Lines in the dark", 0.0, 1.0, 0.60, 0.0],
	["Texture", "ragged", "Ragged edges", 0.0, 4.0, 1.0, 1.0], ["Texture", "deep_much", "Colour in the dark", 0.0, 1.0, 0.78, 0.26], ["Texture", "deep_patch", "Dark colour in patches", 0.0, 1.0, 0.0, 1.0], ["Texture", "veins", "Veins in the wood", 0.0, 1.5, 0.0, 0.5],
	["Texture", "stains", "Stains on the plaster", 0.0, 1.6, 0.0, 0.9], ["Texture", "blotch", "Blotches on paper", 0.0, 1.5, 0.0, 0.55], ["Texture", "flecks", "Flecks in the white", 0.0, 1.0, 0.7, 0.0], ["Texture", "speck", "Speckled ink", 0.0, 1.0, 0.16, 0.05],
	["Film", "saturation", "Saturation", 0.0, 2.0, 1.0, 1.0], ["Film", "contrast", "Contrast", 0.4, 2.0, 1.0, 1.0], ["Film", "bright", "Brightness", -0.4, 0.4, 0.0, 0.0], ["Film", "warmth", "Cold to warm", -1.0, 1.0, 0.0, 0.0], ["Film", "hue", "Turn all colours", -180.0, 180.0, 0.0, 0.0], ["Film", "levels", "Fewer colours", 0.0, 1.0, 0.0, 0.0],
	["Film", "grain", "Film grain", 0.0, 1.0, 0.25, 0.30], ["Film", "grain_size", "Size of the grain", 0.5, 5.0, 1.2, 1.2], ["Film", "grain_fast", "Grain moves", 0.0, 24.0, 12.0, 12.0], ["Film", "halo", "Glow round the light", 0.0, 1.0, 0.0, 0.12], ["Film", "vignette", "Dark towards the edges", 0.0, 1.0, 0.0, 0.15], ["Film", "slip", "Plates out of line", 0.0, 8.0, 0.0, 0.0]]
const FILM := ["saturation", "contrast", "bright", "warmth", "hue", "levels", "grain", "grain_size", "grain_fast", "halo", "vignette", "slip"]

static var day := start("yours")
static var night := start("yours", true)
static var film: ShaderMaterial
static var last := {}
static var on := true

## "yours" is what the designer settled on, in data/look.json: the text the panel's "Copy the settings" gives.
static func start(which: String, by_night := false) -> Dictionary:
	if which == "yours":
		var y := start("blue" if by_night else "red"); take(y, JSON.parse_string(FileAccess.get_file_as_string("res://data/look.json"))["night" if by_night else "day"]); return y
	var i := 0 if which == "blue" else 1; var d := {}
	for c in COLOURS: d[c[0]] = Color(c[2 + i])
	for s in DIALS: d[s[1]] = float(s[5 + i])
	return d

## Whatever lies between the day's look and the night's goes to the shaders; only what has changed.
## At close work, near 1, what blurs small type is held back.
const EASED := {halo = 0.25, grain = 0.5, slip = 0.25}
static func apply(k: float, near := 0.0) -> void:
	for n in day:
		var v = lerp(day[n], night[n], k) if k > 0.0 else day[n]
		if near > 0.0 and EASED.has(n): v *= lerpf(1.0, EASED[n], near)
		if last.get(n) == v: continue
		last[n] = v
		if n in FILM:
			if film: film.set_shader_parameter(n, v)
		elif v is Color: Inks.give("k_" + n, Vector3(v.r, v.g, v.b))
		else: Inks.give("k_" + n, v)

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

static func take(into: Dictionary, d: Dictionary) -> void:
	for c in COLOURS: if d.get(c[0]) is String and Color.html_is_valid(d[c[0]]): into[c[0]] = Color(d[c[0]])
	for q in DIALS: if d.get(q[1]) is float: into[q[1]] = clampf(d[q[1]], q[3], q[4])
