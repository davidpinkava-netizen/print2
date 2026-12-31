// What time does to one piece of wood. p: cm along and across a face from its middle; k: which timber, and which face of it.
global uniform float k_wear;
// How the grain runs: long slow waves, and round every knot. Returns how far a line is put out of its way; `knot` is the place in the nearest one, 1 at its rim.
float flow(vec2 p, float k, float hw, out float knot) {
	float f = 4.6 * (ns(vec2(p.x * 0.017 + k * 3.7, p.y * 0.075 + k * 1.3)) - 0.5) + 1.3 * (ns(vec2(p.x * 0.055 + k, p.y * 0.21 + 40.0)) - 0.5);
	knot = 9.0;
	float len = 58.0, cell = floor(p.x / len + 0.5), has = h2(vec2(cell + 13.0, k + 3.0)), big = 0.7 + 0.9 * h2(vec2(cell + 31.0, k + 7.0));
	if (has < 0.30 && hw > 3.5) {
		vec2 c = vec2((cell + (h2(vec2(cell + 5.0, k)) - 0.5) * 0.4) * len, (h2(vec2(cell + 9.0, k + 1.0)) - 0.5) * 1.3 * hw), d = p - c;
		f = mix(f, f - d.y * 0.86, exp(-dot(d / vec2(8.5, 2.9), d / vec2(8.5, 2.9)) / (big * big))); knot = length(d / vec2(1.75, 1.05)) / big;
	}
	return f * min(k_wear, 1.0);
}
// Cracks along the grain, opened by a hundred winters. x: the gap, y: its lower lip, that catches the light.
vec2 shakes(vec2 p, float f, float k, vec2 h, float cm) {
	vec2 o = vec2(0.0); float wide = 5.6, y = p.y + f * 0.8, lane = floor(y / wide);
	for (int i = 0; i < 2; i++) {
		vec2 id = vec2(lane + 21.0 + float(i) * 50.0, k * 1.7 + 2.0); float end_ = step(0.45, h2(id + 1.0)), len = mix(7.0, 34.0, h2(id + 5.0)) * mix(1.0, 1.4, end_), has = step(h2(id + 9.0), 0.50 * k_wear * smoothstep(1.5, 5.0, h.y));
		float x = mix((h2(id + 13.0) - 0.5) * 1.8 * h.x, (h2(id + 13.0) > 0.5 ? 1.0 : -1.0) * h.x, end_), t = 1.0 - pow(abs(p.x - x) / len, 1.6);
		float d = y - (lane + 0.5 + (h2(id + 17.0) - 0.5) * 0.5) * wide - 0.55 * (ns(vec2(p.x * 0.16, id.x)) - 0.5), w = mix(0.12, 0.34, h2(id + 23.0)) * max(t, 0.0) * (0.75 + 0.5 * ns(vec2(p.x * 0.7, id.x)));
		if (has * t > 0.0) { o.x = max(o.x, smoothstep(-0.5, 0.5, (w - abs(d)) / cm + 0.35) * smoothstep(0.0, 0.10, t)); o.y = max(o.y, smoothstep(0.5, -0.5, abs(d + w + 0.16) / cm - 0.6) * smoothstep(0.05, 0.3, t)); }
	}
	return o * (1.0 - smoothstep(0.35, 0.9, cm));
}
