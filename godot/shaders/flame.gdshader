shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// Fire as an engraver would cut it: a handful of tongues, each a curling blade that sways, stretches and tears off at the tip,
// light at the root and dark along the edge, with a few cuts following its curl.
uniform float burn = 1.0;
varying vec2 p;   // across, -1 to 1, and up, 0 to 1
void vertex() { p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y); }
void fragment() {
	float t = breath * 0.9 + seed * 7.0, best = -1.0, across = 0.0, along = 0.0;
	for (int i = 0; i < 7; i++) {
		float n = float(i), r = r2(vec2(n, seed * 10.0)), r3 = r2(vec2(seed * 13.0, n + 4.0)), beat = ns(vec2(t * (0.7 + 0.5 * r), n * 3.7 + seed));
		float mid = (n - 3.0) * 0.235 + (r - 0.5) * 0.12, tall = (0.38 + 0.62 * r3) * (1.0 - 0.45 * abs(mid)) * (0.62 + 0.62 * beat) * burn, h = p.y / max(tall, 0.02);
		if (h >= 1.0) continue;
		float curl = (sin(h * 4.2 - t * 1.9 + n * 1.9) * 0.085 + sin(h * 8.0 - t * 3.1 + n) * 0.022) * h * (1.2 + tall) - mid * 0.35 * h * h;
		float wide = (0.17 + 0.07 * r) * pow(1.0 - h, 0.75) * (0.62 + 0.9 * sqrt(h) * (1.0 - h * 0.5)), x = (p.x - mid - curl) / max(wide, 0.001), in_ = 1.0 - abs(x);
		if (in_ > 0.0 && in_ * (1.15 - h) > best) { best = in_ * (1.15 - h); across = x; along = h; }
	}
	if (best < 0.0 || burn < 0.12) discard;
	float sp = r2(floor(FRAGCOORD.xy / max(VIEWPORT_SIZE.y / 720.0, 1.0) * 1.4)), hot = best + (sp - 0.5) * 0.08;
	vec3 c = hot > 0.50 ? mix(k_flame, vec3(1.0), 0.55) : hot > 0.20 ? k_flame : mix(k_flame, k_wood_lit, 0.75);
	float run = across * 3.2, w = max(fwidth(run), 0.001), cut = abs(fract(run) - 0.5);
	if (w < 0.6 && hot < 0.72 && along > 0.10 + 0.3 * sp * 0.4) c = mix(c, mix(k_wood_lit, k_ink, 0.45), (1.0 - smoothstep(0.05, 0.05 + w, cut)) * 0.75);
	if (1.0 - abs(across) < 0.10) c = mix(k_wood_lit, k_ink, 0.25);
	ALBEDO = c;
}
