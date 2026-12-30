shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// Flames, each on one flat sheet: the hearth's a filmed fire, a candle's drawn, and both cut to three tones as by a threshold,
// then smudged. Every dial is on the panel's page Flames.
global uniform float k_fl_smudge; global uniform float k_fl_draw; global uniform float k_fl_ghost; global uniform float k_fl_trail; global uniform float k_fl_size; global uniform float k_fl_full; global uniform float k_fl_white; global uniform float k_fl_speck; global uniform float k_fl_glow; global uniform float k_fl_clear;
uniform float burn = 1.0; uniform bool taper = false; uniform sampler2D strip : filter_linear, repeat_disable, hint_default_black;   // laid out by tools/flames.py
varying vec2 p;   // cm from the root of the flame
void vertex() {
	p = VERTEX.xy * 100.0;
	POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (taper) {   // it turns to the eye
		vec3 o = MODEL_MATRIX[3].xyz, to = CAMERA_POSITION_WORLD - o; vec3 over_ = normalize(vec3(to.z, 0.0, -to.x) + vec3(1e-5, 0.0, 0.0)), n = normalize(to), up = normalize(mix(vec3(0.0, 1.0, 0.0), cross(n, over_), 0.6));
		POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + over_ * VERTEX.x + up * VERTEX.y + n * 0.02, 1.0);
	}
}
// One picture of the strip: 48, 8 by 6. The picture is 46 cm by 38.
float still(vec2 u, float f) { f = mod(floor(f), 48.0); return textureLod(strip, (clamp(u, 0.01, 0.99) + vec2(mod(f, 8.0), floor(f / 8.0))) / vec2(8.0, 6.0), 0.0).r * smoothstep(1.0, 0.97, u.y); }
// How hot it is at a place, some pictures ago. 0 is outside the flame.
float heat(vec2 q, float ago) {
	if (!taper) return still(vec2(q.x / 46.0 + 0.5, 1.0 - q.y / (38.0 * k_fl_size * max(burn, 0.2))), wick * 8.333 - ago);
	float t = (wick - ago * 0.12) * 0.67 + seed * 7.0, tall = 7.4 * k_fl_size * burn * (1.0 + 0.45 * (ns(vec2(t * 0.9, seed)) - 0.5)), h = q.y / tall, up = max(h, 0.0);
	float x = q.x - (ns(vec2(t * 0.7, seed + 3.0)) - 0.5) * 2.6 * up * up - (ns(vec2(t * 1.9 - h * 1.6, seed + 8.0)) - 0.5) * 0.9 * up;
	float w = 1.75 * mix(1.0, k_fl_size, 0.4) * pow(clamp(h + 0.04, 0.0, 1.0), 0.42) * pow(clamp(1.0 - h, 0.0, 1.0), 0.80) + 0.001;
	return h > -0.03 && h < 1.0 ? clamp(1.0 - abs(x / w), 0.0, 1.0) * 0.9 + 0.15 * smoothstep(0.0, 0.1, 1.0 - abs(x / w)) : 0.0;
}
// Softened, and drawn out upward.
float smear(vec2 q, float ago) {
	float r = (taper ? 0.16 : 0.74) * k_fl_smudge, l = (taper ? 0.55 : 2.2) * k_fl_draw;
	if (r + l < 0.01) return heat(q, ago);
	float e = heat(q, ago) * 0.30 + (heat(q + vec2(r, 0.0), ago) + heat(q - vec2(r, 0.0), ago) + heat(q + vec2(0.0, r), ago) + heat(q - vec2(0.0, r), ago)) * 0.115;
	return e + heat(q - vec2(0.0, r + l * 0.5), ago) * 0.13 + heat(q - vec2(0.0, r + l), ago) * 0.11;
}
void fragment() {
	float sp = r2(floor(FRAGCOORD.xy / max(VIEWPORT_SIZE.y / 720.0, 1.0) * 1.4));
	vec3 dark = mix(deeper(k_fire_deep), k_ink, 0.15), mid = mix(k_fire, deeper(k_fire), 0.75), white = mix(k_fire, vec3(1.0), 0.85), c, ember = mix(deeper(k_fire_deep), mid, 0.45);
	float e = smear(p, 0.0), k = exp2((0.5 - k_fl_full) * 2.4), w = max(fwidth(e), 0.004) + k_fl_smudge * 0.085; e += (sp - 0.5) * 0.30 * k_fl_speck * step(0.02, e);
	float t1 = 0.20 * k, t2 = 0.31 * k, t3 = 0.50 * k * exp2((0.5 - k_fl_white) * 2.4);
	c = mix(dark, mid, smoothstep(-w, w, e - t2)); c = mix(c, white, smoothstep(-w, w, e - t3) * step(0.001, k_fl_white)); float a = smoothstep(-w, w, e - t1);
	if (taper) c = mix(c, k_deep, step(-0.2, p.y) * (1.0 - smoothstep(1.0, 1.25, p.y)) * (1.0 - smoothstep(0.09, 0.14, abs(p.x - 0.05 * p.y))));
	a *= 1.0 - 0.8 * k_fl_clear;
	if (k_fl_ghost > 0.005) {   // where the flame was a moment ago: fainter and higher the older it is
		float g = 0.0;
		for (int i = 1; i <= 3; i++) { float n = float(i) * (1.0 + 3.0 * k_fl_trail); g = max(g, smoothstep(t1 - w, t2 + w, heat(p - vec2(0.0, n * (taper ? 0.10 : 0.35)), n)) * (1.0 - 0.27 * float(i))); }
		g *= k_fl_ghost * 0.75 * (1.0 - a); c = mix(ember, c, a / max(a + g, 0.001)); a += g;
	}
	if (k_fl_glow > 0.005) {   // lost in the room, in specks if the flame has them
		vec2 q = taper ? (p - vec2(0.0, 3.0)) * vec2(1.0, 0.8) / 19.0 : (p - vec2(0.0, 9.0)) * vec2(0.9, 1.0) / 32.0; float g = max(1.0 - length(q), 0.0); g = g * g * g * (taper ? 1.0 : burn) * k_fl_glow * 0.85 * (1.0 + 0.5 * (ns(vec2(wick * 1.3, seed)) - 0.5));
		g = mix(g, step(sp, g) * 0.7, clamp(k_fl_speck, 0.0, 1.0)) * (1.0 - a); c = mix(mix(k_fire, k_fire_deep, 0.3), c, a / max(a + g, 0.001)); a += g;
	}
	if (!taper) a *= 1.0 - smoothstep(19.0, 21.0, p.y) * (1.0 - smoothstep(12.6, 13.6, abs(p.x + 3.0))) * (1.0 - smoothstep(42.0, 44.0, p.y));   // none burns inside the kettle
	if (a < 0.01) discard;
	ALBEDO = c; ALPHA = min(a, 1.0);
}
