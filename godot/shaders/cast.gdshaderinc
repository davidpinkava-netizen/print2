// The colour of the light itself. Cold day comes in by the three windows and lies on every face turned to them; the flames and the
// hearth warm what is near; the boards throw brown light up, the patch of sun warm light round it, and the pale walls a little cream.
// It dyes what is already drawn: no line is moved by it. Include after wood.gdshaderinc. The page "Tints" of the panel rules it.
global uniform float sun;          // 1 by day, see bright() in wood.gdshader
global uniform float k_cast;       // how much of all this there is; 0: none
global uniform float k_cast_cold;  // the windows
global uniform float k_cast_warm;  // candles and hearth
global uniform float k_cast_back;  // what floor, walls and sun patch throw back
global uniform float k_cast_glaze; // the windows seen cold in old polish
const vec3 PANES[3] = { vec3(3.36, 1.91, 1.72), vec3(1.13, 1.79, -1.40), vec3(-0.40, 1.68, -1.40) };
const vec3 GREYS = vec3(0.30, 0.59, 0.11);
float falls(vec3 p, vec3 n, vec3 src, float wide, float reach) { vec3 d = src - p; float r = max(length(d), 0.001); return clamp((dot(n, d / r) + wide) / (1.0 + wide), 0.0, 1.0) / (1.0 + r * r / (reach * reach)); }
float pane_in(vec3 p, vec3 r, vec3 c, bool side_, vec2 half_) {   // a window seen in a dull polish
	float k = side_ ? (c.x - p.x) / (abs(r.x) < 1e-4 ? 1e-4 : r.x) : (c.z - p.z) / (abs(r.z) < 1e-4 ? 1e-4 : r.z); if (k < 0.0) return 0.0;
	vec3 h = p + r * k - c; float b = 0.10 + 0.16 * k; vec2 w = abs(vec2(side_ ? h.z : h.x, h.y)), e = 1.0 - smoothstep(half_ - b * 0.5, half_ + b, w); return e.x * e.y;
}
// c: the colour as drawn; p, n: where it is and which way it faces, in the room; way: from the eye; l: the light there, 0 to 1;
// line: 0 in a cut line, 1 between; polish: 1 for wood and iron; takes: how far this stuff is dyed
vec3 cast(vec3 c, vec3 p, vec3 n, vec3 way, float l, float line, float polish, float takes) {
	float much = k_cast * takes; if (much < 0.004) return c;
	float day = 1.0 - evening, open_ = 0.30 + 0.70 * smoothstep(0.05, 0.5, l);
	float cold = (day * (1.5 * falls(p, n, PANES[0], 0.35, 1.9) + 1.1 * falls(p, n, PANES[1], 0.35, 1.3) + 0.8 * falls(p, n, PANES[2], 0.35, 1.2)) * open_ + 0.10 * day) * k_cast_cold;
	float hot = 0.0; for (int i = 0; i < 5; i++) hot += falls(p, n, CANDLES[i] + vec3(0.0, 0.05, 0.0), 0.25, 0.55) * (i == 2 ? 1.0 : candles);
	hot = (0.60 * hot + 0.45 * falls(p, n, lamp, 0.25, 0.75)) * smoothstep(0.02, 0.5, l) * k_cast_warm;
	float red = 0.8 * falls(p, n, vec3(-2.35, 0.8, 0.43), 0.2, 0.9) * hearth * k_cast_warm;
	float low = (0.10 + 0.40 * max(-n.y, 0.0) + 0.16 * (1.0 - abs(n.y))) * exp(-max(p.y, 0.0) * 0.9) * k_cast_back;
	float patch_ = 1.1 * sun * falls(p, n, vec3(1.5, 0.02, 1.0), 0.3, 0.8) * step(0.03, p.y) * k_cast_back;
	vec3 warm_ = k_flame / max(dot(k_flame, GREYS), 0.05), red_ = k_fire_deep / max(dot(k_fire_deep, GREYS), 0.05);   // of the look's own flames
	vec3 li = vec3(0.62, 0.86, 1.28) * cold + warm_ * warm_ * warm_ * hot + red_ * red_ * red + vec3(1.30, 0.93, 0.66) * low + vec3(1.42, 1.02, 0.62) * patch_ + vec3(1.10, 1.01, 0.86) * (0.16 + 0.10 * max(n.y, 0.0));
	float y = dot(li, GREYS), pale = smoothstep(0.25, 0.70, dot(c, GREYS)); vec3 tint = li / max(y, 1e-3);
	vec3 o = c * max(mix(vec3(1.0), tint, much * mix(1.0, 0.62, pale)), vec3(0.0)) * mix(1.0, clamp(0.62 + 0.62 * y, 0.6, 1.45), much * mix(0.75, 0.35, pale));
	if (polish > 0.0) {
		vec3 r = reflect(way, n); float f = 0.10 + 0.90 * pow(1.0 - min(abs(dot(n, way)), 1.0), 3.0), near_ = distance(lamp, p);
		float g = day * k_cast_cold * (pane_in(p, r, PANES[0], true, vec2(0.40, 0.34)) + 0.8 * pane_in(p, r, PANES[1], false, vec2(0.42)) + 0.7 * pane_in(p, r, PANES[2], false, vec2(0.38)) + 0.20 * max(n.y, 0.0));
		float gc = pow(max(dot(r, (lamp - p) / max(near_, 0.001)), 0.0), 22.0) * 0.6 / (0.5 + near_) * k_cast_warm;
		o += much * polish * k_cast_glaze * mix(0.40, 1.0, line) * open_ * (vec3(0.50, 0.66, 0.86) * g * f * 0.75 + k_flame * gc * (0.12 + f) * 0.8);
	}
	float pu = max(min(o.r, o.b) - max(o.g, min(c.r, c.b)), 0.0) * (1.0 - pale) * min(much, 1.0); o.b -= pu * 0.35;   // red light and blue meet in brown, not in purple
	return mix(c, o, max(pale, smoothstep(0.05, 0.11, dot(c, GREYS))));   // the deepest shade stays as it is: the film rounds dark colours to a few steps, and a breath of light there breaks into red and green patches
}
