shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// Flames, on one flat sheet each: a candle's (it turns to the eye) or the hearth's. style: 1 woodcut, 2 engraved, 3 painted, 4 painted, then printed.
uniform float burn = 1.0; uniform bool taper = false; uniform int style = 1; uniform float smudge = 0.0;   // 0 crisp .. 1 well smeared
 uniform sampler2D strip : filter_linear, repeat_disable, hint_default_black;   // made by tools/flames.py
varying vec2 p;   // hearth: across -1 to 1, up 0 to 1. candle: cm from the root of the flame
void vertex() {
	p = taper ? VERTEX.xy * 100.0 : vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (taper) {
		vec3 o = MODEL_MATRIX[3].xyz, to = CAMERA_POSITION_WORLD - o; vec3 over_ = normalize(vec3(to.z, 0.0, -to.x) + vec3(1e-5, 0.0, 0.0)), n = normalize(to), up = normalize(mix(vec3(0.0, 1.0, 0.0), cross(n, over_), 0.6));
		POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + over_ * VERTEX.x + up * VERTEX.y + n * 0.02, 1.0);
	}
}
float fbm(vec2 q) { return ns(q) * 0.56 + ns(q * 2.1 + 9.0) * 0.29 + ns(q * 4.3 + 3.0) * 0.15; }
// One picture of the strip: a filmed fire, 48 pictures, 8 by 6.
float still(vec2 u, float f) { f = mod(floor(f), 48.0); return textureLod(strip, (clamp(u, 0.01, 0.99) + vec2(mod(f, 8.0), floor(f / 8.0))) / vec2(8.0, 6.0), 0.0).r; }
// The same, smudged: the picture softened, drawn out upward, with a trace of the one before it still wet.
float smear(vec2 u, float f) {
	if (smudge <= 0.0) return still(u, f);
	float r = 0.016 * smudge, e = still(u, f) * 0.28;
	e += (still(u + vec2(r, 0.0), f) + still(u - vec2(r, 0.0), f) + still(u + vec2(0.0, r * 1.2), f)) * 0.14 + (still(u + vec2(r, r) * 0.8, f) + still(u + vec2(-r, r) * 0.8, f)) * 0.09 + still(u + vec2(0.0, r * 2.6), f) * 0.12;
	return mix(e, still(u + vec2(0.0, r), f - 1.0), 0.32 * smudge * (1.0 - 0.6 * fract(f)));
}
void fragment() {
	float t = wick + seed * 7.0, sp = r2(floor(FRAGCOORD.xy / max(VIEWPORT_SIZE.y / 720.0, 1.0) * 1.4)), a = 0.0; vec3 c = k_fire, dark = mix(k_fire_deep, k_ink, 0.35), white = mix(k_fire, vec3(1.0), 0.85);
	float d, x, h, glow_ = 0.0, wx = 0.0;   // d: how deep in the flame, 0 at its edge to 1; x: across; h: up
	if (taper) {
		float tall = 7.4 * (1.0 + 0.9 * (ns(vec2(t * 0.9, seed)) - 0.5) * 0.5), hh = p.y / tall; h = hh;
		x = p.x - (ns(vec2(t * 0.7, seed + 3.0)) - 0.5) * 2.6 * hh * hh - (ns(vec2(t * 1.9 - hh * 1.6, seed + 8.0)) - 0.5) * 0.9 * hh;
		float w = 1.75 * pow(clamp(hh + 0.04, 0.0, 1.0), 0.42) * pow(clamp(1.0 - hh, 0.0, 1.0), 0.80) + 0.001; wx = x / w; d = hh > -0.03 && hh < 1.0 ? 1.0 - abs(wx) : -1.0;
		glow_ = exp(-length((p - vec2(0.0, 3.0)) * vec2(1.0, 0.8)) / 5.0) * (1.0 + 1.5 * (ns(vec2(t * 0.9, seed)) - 0.5) * 0.4);
	} else {
		h = p.y; float lift = t * 0.9, bend = (ns(vec2(p.x * 1.6 + seed * 5.0, h * 1.5 - lift * 1.1)) - 0.5) * 1.1 * h + (ns(vec2(p.x * 4.0 + seed * 3.0, h * 4.0 - lift * 2.0)) - 0.5) * 0.30 * h; x = p.x + bend; wx = x * 4.0;
		// tongues: each place across has its own height, which leaps and sinks; the tips lean where the draught takes them
		float n0 = ns(vec2(x * 4.4 + seed * 9.0, lift * 0.55)), n2 = ns(vec2(x * 9.5 + seed * 4.0, lift * 1.1)), tall = (1.0 - 0.72 * x * x) * (0.12 + 1.25 * n0 * n0 + 0.34 * n2) * burn;
		d = (1.0 - h / max(tall, 0.02)) * 0.85 - max(fbm(vec2(x * 6.0, h * 2.6 - lift * 2.4)) - 0.52, 0.0) * 2.4 * h; d *= smoothstep(1.0, 0.86, abs(p.x));
	}
	if (style >= 5) {   // a filmed fire cut to hard shapes, as by a threshold; what is left is clear. 5: three tones, 6: one
		float e = taper ? clamp(d, 0.0, 1.0) * 0.8 : smear(vec2(p.x * 0.5 + 0.5, 1.0 - p.y / max(burn, 0.2)), wick * 12.5);
		float w = max(fwidth(e), 0.004) + smudge * (taper ? 0.05 : 0.085) * (0.75 + 0.5 * sp), t1 = taper ? 0.05 : 0.20, t2 = taper ? 0.16 : 0.31, t3 = taper ? 0.34 : 0.50;
		if (style == 6) { c = white; a = smoothstep(-w, w, e - t2); }
		else { c = mix(dark, k_fire, smoothstep(-w, w, e - t2)); c = mix(c, white, smoothstep(-w, w, e - t3)); a = smoothstep(-w, w, e - t1); }
		if (taper) c = mix(c, k_deep, step(0.0, d) * step(h, 0.16) * step(abs(p.x), 0.07));
		ALBEDO = c; ALPHA = a * (1.0 - 0.10 * smudge);
	} else {
	if (style == 1) {   // woodcut: flat shapes inside one thick cut line
		float px = max(fwidth(d), 0.001), rim = taper ? 0.24 : 0.17; if (d < 0.0) discard;
		c = d > rim * 2.6 ? white : k_fire; float vein = abs(fract(wx * (taper ? 0.9 : 1.1) + 0.5) - 0.5); if (d > rim * 1.3 && d < 0.95 && h > 0.12 && vein < 0.05) c = k_fire_deep;
		c = mix(k_ink, c, smoothstep(rim - px, rim + px, d)); a = 1.0;
	} else if (style == 2) {   // engraved: nothing but lines that run with the flame, and rays about a candle
		float run = wx * (taper ? 3.6 : 4.2), w = max(fwidth(run), 0.001), line = abs(fract(run) - 0.5) * 2.0, thick = 0.62 * (1.0 - smoothstep(0.0, 0.75, d));
		if (d > 0.0) { c = mix(white, dark, 1.0 - smoothstep(thick, thick + w * 2.0, line)); if (d < 0.05) c = dark; a = 1.0; }
		else if (taper) { vec2 e = p - vec2(0.0, 3.0); float r = length(e), an = atan(e.x, e.y) / 6.2832 * 56.0, id = floor(an), from = 5.6 + 1.2 * r2(vec2(id, 1.0)), to = 7.6 + 5.0 * r2(vec2(id, floor(t * 0.7 + r2(vec2(id, 5.0)))));
			a = step(from, r) * step(r, to) * step(-1.5, e.y) * (1.0 - smoothstep(0.02, 0.07, abs(fract(an) - 0.5) * (r / 10.0))) * 0.85; c = white; }
	} else {
		float e = clamp(taper ? d : d * 0.78, 0.0, 1.0); if (style == 4) e += (sp - 0.5) * 0.16 * step(0.0, d);
		if (style == 3) { c = mix(dark, k_fire, smoothstep(0.02, 0.30, e)); c = mix(c, white, smoothstep(0.25, 0.70, e)); a = smoothstep(0.0, taper ? 0.30 : 0.22, d); }
		else { c = e > 0.40 ? white : e > 0.17 ? k_fire : dark; a = step(0.03, e) * step(0.0, d); }
		if (taper) {   // the dark about the wick, and a glow that is lost in the room
			float root = smoothstep(0.24, 0.02, h) * step(0.0, d); c = mix(c, mix(k_deep, k_fire_deep, 0.4), style == 3 ? root * 0.75 : step(0.5 + (sp - 0.5) * 0.4, root) * 0.75);
			float g = glow_ * 0.62; if (style == 4) g = step(sp, g * 0.9) * 0.55; if (a < 0.999) { c = mix(mix(k_fire, k_fire_deep, 0.3), c, a); a = max(a, g); }
		}
	}
	if (taper && h > -0.16 && h < 0.17 && abs(p.x - h * 0.5) < 0.17) { c = k_ink; a = 1.0; }   // the wick
	if (a < 0.01) discard;
	ALBEDO = c; ALPHA = a;
	}
}
