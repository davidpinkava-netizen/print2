class_name Inks
extends RefCounted
## The colours the shop is printed in: five inks, a new set every week. Every shader of the room reads them from here,
## and the cards and bars take the darkest and the palest.

const WEEKS := [
	{name = "Frost and candle", dark = "16232a", ground = "a9bbbd", mid = "f1b0a7", high = "fbf1b3", fleck = "7d2a22"},
	{name = "Verdigris", dark = "11241f", ground = "9dbaa3", mid = "efb98c", high = "faf0c2", fleck = "8c3d1c"},
	{name = "Plum", dark = "221a2e", ground = "b0a8c0", mid = "ef9f92", high = "fae6a6", fleck = "8a2440"},
	{name = "Smoke and straw", dark = "291b12", ground = "c5b48f", mid = "e2875c", high = "fcedb0", fleck = "8e2b12"},
	{name = "River and brass", dark = "0c2530", ground = "86aeb2", mid = "e6b04a", high = "f9f0cc", fleck = "a8461c"},
	{name = "Ember", dark = "260e12", ground = "c08f86", mid = "e4573c", high = "f8dfa2", fleck = "b81d18"}]
const DREAM := {name = "The Devil’s night", dark = "0c0b13", ground = "64727e", mid = "d9402c", high = "f4e4b4", fleck = "b3201a"}

static func vec(s: String) -> Vector3: var c := Color(s); return Vector3(c.r, c.g, c.b)
static func give(k: String, v) -> void: RenderingServer.global_shader_parameter_set(k, v)

static func fill(p: Dictionary) -> void:
	for k in ["dark", "ground", "mid", "high", "fleck"]: give("p_" + k, vec(p[k]))

static func of_week(n: int) -> Dictionary: return WEEKS[posmod(n, WEEKS.size())]
static func ink(p: Dictionary) -> Color: return Color(p.dark)
## The cards: the palest ink, let down with a little of the ground so that it is easy on the eye.
static func paper(p: Dictionary) -> Color: return Color(p.high).lerp(Color("f4efe4"), 0.45)
