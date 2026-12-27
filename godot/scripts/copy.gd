class_name Copy
extends Node
## Lays out the page as it should print. The word the player sets by hand goes in as set, faults and all.

signal ready_art(tex: ImageTexture)
const SIZE := Vector2i(1024, 1400)
const VERSE := [
	["The Devil walked at Islington,", "As tall as any steeple;", "Three honest men did see him plain,", "And sober, honest people."],
	["His feet were cloven like a goat,", "His breath was burning sulphur,", "And where he trod the ground is scorched,", "And all the ponds are fouler."]]
var vp: SubViewport
var line: Label
var roman: Font = preload("res://fonts/IMFellEnglish.ttf")
var ital: Font = preload("res://fonts/IMFellEnglish-Italic.ttf")

static func long_s(t: String) -> String:
	var o := ""
	for i in t.length():
		var last := i == t.length() - 1 or not t[i + 1].to_lower() != t[i + 1].to_upper()
		o += "ſ" if t[i] == "s" and not last else t[i]
	return o

func _ready() -> void:
	vp = SubViewport.new()
	vp.size = SIZE
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)
	var bg := ColorRect.new()
	bg.color = Color.WHITE
	bg.size = SIZE
	vp.add_child(bg)
	put("STRANGE", 118, 26)
	line = put("", 168, 140)
	put(long_s("The Devil seene againe at Islington, tall as a steeple,"), 42, 330, ital)
	put(long_s("by three honest Witnesses."), 42, 380, ital)
	rule(448)
	var pic := TextureRect.new()
	pic.texture = preload("res://art/devil.png")
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.position = Vector2(212, 464)
	pic.size = Vector2(600, 520)
	vp.add_child(pic)
	rule(1000)
	for c in 2:
		for i in 4:
			var l := put(long_s(VERSE[c][i]), 33, 1024 + i * 52, roman, HORIZONTAL_ALIGNMENT_LEFT)
			l.position.x = 24 + c * 508 + (i % 2) * 24
	rule(1254)
	put(long_s("London, Printed for T. Ward, and are to be sold"), 34, 1268, ital)
	put(long_s("at his shop in Pye-corner. 1647."), 34, 1312, ital)

func put(t: String, size: int, y: float, f: Font = roman, al := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color.BLACK)
	l.position = Vector2(0, y)
	l.size = Vector2(SIZE.x, size * 1.2)
	l.horizontal_alignment = al
	vp.add_child(l)
	return l

func rule(y: float) -> void:
	var r := ColorRect.new()
	r.color = Color.BLACK
	r.position = Vector2(24, y)
	r.size = Vector2(976, 5)
	vp.add_child(r)

func set_line(t: String) -> void:
	line.text = t
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var im := vp.get_texture().get_image()
	im.convert(Image.FORMAT_L8)
	im.generate_mipmaps()
	ready_art.emit(ImageTexture.create_from_image(im))
