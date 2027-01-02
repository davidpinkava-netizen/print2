class_name Bench
extends RefCounted
## The cuts you have changed at the block-cutter's bench (bench.html, the web game's woodcut editor: see web/bench.js). The bench keeps
## them in the browser; the workshop reads them when it opens, and every picture is asked for here, so an edited one takes the place of
## the game's own. Nothing edited, nothing changed.

static var cuts := {}          # {cut: Image}
static var heads := {}         # {"story:id": picture} chosen at the bench
static var at := {}            # {piece: where it now sits in a figure}
static var made := {}          # textures already made of them

static func web() -> JavaScriptObject: return JavaScriptBridge.get_interface("typeHighBench") if OS.has_feature("web") else null
static func start() -> void:
	var w := web(); if w: read(str(w.take()))
static func read(s: String) -> void:
	cuts = {}; heads = {}; at = {}; made = {}
	var d = JSON.parse_string(s) if s != "" else null
	if not d is Dictionary: return
	for k in d.get("cuts", {}):
		var t := str(d.cuts[k]); var i := Image.new(); var b := Marshalls.base64_to_raw(t.get_slice(",", 1))
		if (i.load_jpg_from_buffer(b) if t.begins_with("data:image/jpeg") else i.load_png_from_buffer(b)) == OK: i.convert(Image.FORMAT_RGBA8); cuts[k] = i
	heads = d.get("heads", {}); at = d.get("at", {})
## A picture of the game, or what you have made of it.
static func tex(path: String) -> Texture2D:
	var k := path.get_file().get_basename(); var place := path.get_base_dir().get_file()
	if place == "faces": k = "face-" + k
	if not cuts.has(k) or not place in ["blocks", "relief", "pops", "faces"]: return load(path)
	if not made.has(place + k):
		var a: Image = cuts[k]; var i := Image.create(a.get_width(), a.get_height(), false, Image.FORMAT_RGBA8); i.fill(Color.WHITE); i.blend_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO); i.convert(Image.FORMAT_L8)
		if place == "relief": i = relief(i)
		i.generate_mipmaps(); made[place + k] = ImageTexture.create_from_image(i)
	return made[place + k]
## How high the wood stands: the black at full height, the rest sloping away from it.
static func relief(a: Image) -> Image:
	var s := 480.0 / maxi(a.get_width(), a.get_height()); var w := maxi(1, int(a.get_width() * s)); var h := maxi(1, int(a.get_height() * s)); a.resize(w, h, Image.INTERPOLATE_TRILINEAR)
	var soft := a.duplicate() as Image; soft.resize(maxi(1, w / 4), maxi(1, h / 4), Image.INTERPOLATE_BILINEAR); soft.resize(w, h, Image.INTERPOLATE_CUBIC)
	var p := a.get_data(); var q := soft.get_data()
	for n in p.size(): p[n] = maxi(255 - p[n], (255 - q[n]) * 3 / 4)
	return Image.create_from_data(w, h, false, Image.FORMAT_L8, p)
## The pieces of the box sit where the bench has put them, and the stories are headed as you chose.
static func seat(parts: Dictionary) -> void:
	for k in at: if parts.has(k) and parts[k].has("at"): parts[k].at.merge(at[k], true)
static func head(tales: Dictionary) -> void:
	for s in tales.stories: s.art = heads.get("story:" + s.id, s.art)
	for s in tales.fortunes: s.art = heads.get("fortune:" + s.id, s.art)
	for k in tales.world: tales.world[k].art = heads.get("world:" + k, tales.world[k].art)
## To the bench, with this cut on it.
static func open(id := "") -> void:
	var w := web(); if w: w.open(id)
