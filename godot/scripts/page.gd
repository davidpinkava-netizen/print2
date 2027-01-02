class_name Page
extends Node
## Sets out one whole sheet: headline, block, words and border, as it should print.

const SIZE := Vector2i(1024, 1400)
const WAYS := [["under", "Under the headline"], ["top", "At the top"], ["beside", "Beside the words"]]
var vp: SubViewport
var roman: Font = preload("res://fonts/IMFellEnglish.ttf")
var ital: Font = preload("res://fonts/IMFellEnglish-Italic.ttf")
var frak: Font = preload("res://fonts/UnifrakturCook.ttf")
var pic_rect := Rect2()      # where the block stands on the page, 0 to 1
var spills := false          # the words did not fit: only for the test

func _ready() -> void:
	vp = SubViewport.new(); vp.size = Vector2i(Vector2(SIZE) * Desk.page()); vp.size_2d_override = SIZE; vp.size_2d_override_stretch = true; vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)

func words(t: String, size: int, f: Font, w: float, al := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = Copy.long_s(t)
	l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color.BLACK)
	l.add_theme_constant_override("line_spacing", -int(size * 0.12))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.horizontal_alignment = al
	l.custom_minimum_size.x = w; l.size = Vector2(w, 10)
	vp.add_child(l)
	return l

## The widest single piece of the text that may not be broken: a word, or a whole line of verse.
func widest(t: String, f: Font, s: int, by := " ") -> float:
	var w := 0.0
	for q in Copy.long_s(t).replace("-", "- " if by == " " else "-").split(by): w = maxf(w, f.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x)
	return w

func high(l: Label) -> float:
	var f: Font = l.get_theme_font("font"); var s: int = l.get_theme_font_size("font_size")
	return f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, l.custom_minimum_size.x, s, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND).y - int(s * 0.12) * maxi(0, l.get_line_count() - 1)

func rule(x: float, y: float, w: float) -> void:
	var r := ColorRect.new(); r.color = Color.BLACK; r.position = Vector2(x, y); r.size = Vector2(w, 5); vp.add_child(r)

static func title(t: String) -> String:
	var small := ["of", "the", "a", "an", "and", "in", "at", "to", "by", "from", "for", "on", "with", "or"]
	var o := []
	for w in t.to_lower().split(" "): o.append(w if o.size() and w in small else w.capitalize() if w.length() < 2 else w[0].to_upper() + w.substr(1))
	return " ".join(o)

func set_out(o: Dictionary, text: Dictionary, way: String, border: String, tex: Texture2D = null, measure := false) -> ImageTexture:   # measure: only where things stand, no picture of it
	for c in vp.get_children(): c.free()
	var bg := ColorRect.new(); bg.color = Color.WHITE; bg.size = SIZE; vp.add_child(bg)
	if border != "":
		var b := TextureRect.new(); b.texture = load("res://art/borders/%s.png" % border); b.size = SIZE; vp.add_child(b)
	var m := 26.0 if border == "" else 62.0
	var w := SIZE.x - 2 * m
	if tex == null: tex = Bench.tex("res://art/blocks/%s.png" % o.block) if o.block != "" else preload("res://art/paper.png")
	var ratio := float(tex.get_width()) / tex.get_height()
	var black: bool = o.kind in ["Ballad", "Godly ballad", "Proclamation"]
	var head: String = title(text.headline) if black else text.headline
	# the headline as large as three lines allow
	var hs := 196 if o.get("bare", false) else 150 if head.length() < 20 else (122 if head.length() < 34 else 98)
	while widest(head, frak if black else roman, hs) > w - 16: hs -= 2
	var hl := words(head, hs, frak if black else roman, w)
	var gist := words(text.gist, 44, ital, w - 60)
	var foot := words("London, Printed for %s, 1647." % String(people_name(o)), 34, ital, w)
	var verse: Array = text.verse
	var half := ceili(verse.size() / 2.0)
	var cols: Array[Label] = []
	var side := way == "beside"
	var gap := 22.0
	var top := m
	var bottom := SIZE.y - m - high(foot)
	foot.position = Vector2(m, bottom)
	if o.get("bare", false): foot.visible = false   # only the headline and the picture are left on it
	else: rule(m, bottom - 12, w)
	bottom -= 12 + gap
	if side:
		hl.position = Vector2(m, top); top += high(hl) + gap
		rule(m, top, w); top += 5 + gap
		var pw := w * 0.52
		var ph := minf(pw / ratio, bottom - top); pw = ph * ratio
		var tx := m + pw + 34; var tw := w - pw - 34
		# the words are set as large as the column will take
		var gs := 50 if verse.size() else 66; var vs := 40; var y := 0.0; var v: Label
		while true:
			for l in [gist, v]: if l: l.free()
			v = null
			gist = words(text.gist, gs, ital, tw, HORIZONTAL_ALIGNMENT_LEFT); gist.position = Vector2(tx, top)
			y = top + high(gist) + gap * 1.5
			if verse.size():
				v = words("\n".join(verse), vs, roman, tw, HORIZONTAL_ALIGNMENT_LEFT); v.position = Vector2(tx, y); y += high(v)
			if y <= bottom or gs <= 34: break
			gs -= 2; vs = maxi(30, vs - 1)
		spills = y > bottom
		var py := top + maxf(0.0, (minf(maxf(y, top + ph), bottom) - top - ph) * 0.5)
		place(tex, Rect2(m, py, pw, ph))
		# what is left under the picture is shared out above and below, so the page stands in the middle
		var spare := bottom - maxf(y, py + ph)
		if spare > 120:
			for c in vp.get_children():
				if c is Label and c != foot or c is TextureRect and c.size != Vector2(SIZE) or c is ColorRect and c.size.y == 5 and c.position.y < bottom: c.position.y += spare * 0.36
			pic_rect.position.y += spare * 0.36 / SIZE.y
	else:
		var need := high(hl) + high(gist) + 3 * gap
		if verse.size():
			var vs := 36
			while vs > 28 and widest("\n".join(verse), roman, vs, "\n") > w / 2 - 16: vs -= 1
			for i in 2:
				var v := words("\n".join(verse.slice(i * half, (i + 1) * half)), vs, roman, w / 2 - 14, HORIZONTAL_ALIGNMENT_LEFT); cols.append(v)
			need += maxf(high(cols[0]), high(cols[1])) + gap + 5
		var room := bottom - top - need
		var ph := minf(w / ratio, room); var pw := ph * ratio
		spills = room < 240
		var air := maxf(0.0, room - ph) / 4.0    # what the picture leaves over goes between the parts
		var y := top + air
		if way == "top": place(tex, Rect2(SIZE.x / 2.0 - pw / 2, y, pw, ph)); y += ph + gap + air
		hl.position = Vector2(m, y); y += high(hl) + gap * 0.5
		gist.position = Vector2(m + 30, y); y += high(gist) + gap + air
		if way == "under": place(tex, Rect2(SIZE.x / 2.0 - pw / 2, y, pw, ph)); y += ph + gap + air
		if verse.size():
			rule(m, y, w); y += 5 + gap * 0.6
			for i in 2: cols[i].position = Vector2(m + 8 + i * (w / 2 + 6), y)
	if measure: return null
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var blind := DisplayServer.get_name() == "headless"   # a test played without a screen draws nothing
	for i in 2:
		if blind: await get_tree().process_frame
		else: await RenderingServer.frame_post_draw
	var im: Image = null if blind else vp.get_texture().get_image()
	if blind: im = Image.create(64, 88, false, Image.FORMAT_L8)
	im.convert(Image.FORMAT_L8); im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

func people_name(o: Dictionary) -> String: return {"tobias": "T. Ward", "rowe": "A. Rowe", "kit": "C. Barlow", "sly": "N. S.", "clerk": "the Commons", "hobbes": "Hobbes", "pye": "G. Pye", "fenner": "Fenner"}.get(o.from, "the Author")

func place(tex: Texture2D, r: Rect2) -> void:
	var p := TextureRect.new(); p.texture = tex
	p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_SCALE
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.position = r.position; p.size = r.size; vp.add_child(p)
	pic_rect = Rect2(r.position / Vector2(SIZE), r.size / Vector2(SIZE))

## What a compositor would send back: words that leave the page or its border, or that run into something. Empty if all is well.
func misfits() -> String:
	var m := 26.0
	for c in vp.get_children(): if c is TextureRect and c.size == Vector2(SIZE): m = 58.0
	var all := Rect2(m, m - 14, SIZE.x - 2 * m, SIZE.y - 2 * m + 28); var out := ""; var got := []
	for c in vp.get_children():
		if c is Label:
			var f: Font = c.get_theme_font("font"); var s: int = c.get_theme_font_size("font_size"); var wide: float = c.custom_minimum_size.x
			var r := Rect2(c.position, Vector2(wide, c.get_combined_minimum_size().y)); var long := widest(c.text, f, s)
			if long > wide + 1: out += "a word %.0f too wide; " % (long - wide)
			if not all.encloses(r): out += "'%s' off the page %s; " % [c.text.left(14), r]
			got.append([r, c.text.left(14)])
	got.append([Rect2(pic_rect.position * Vector2(SIZE), pic_rect.size * Vector2(SIZE)), "picture"])
	var least := 150 if pic_rect.size.x * SIZE.x > 2.4 * pic_rect.size.y * SIZE.y else 200   # a long, low picture of many pieces is smaller beside the words
	if pic_rect.size.y * SIZE.y < least: out += "picture only %.0f high; " % (pic_rect.size.y * SIZE.y)
	for i in got.size():
		for j in i:
			var x: Rect2 = got[i][0].intersection(got[j][0])
			if x.size.x > 2 and x.size.y > 9: out += "%s over %s by %.0f; " % [got[i][1], got[j][1], x.size.y]
	return out
