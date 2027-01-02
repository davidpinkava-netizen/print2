// The air of the dream's street, see dream.gd: the night into which it runs out at both ends, and the lanterns hung along it.
global uniform float street;   // 1: we are out there; 2: we are in the shop, and it is seen through the open door. Then way_a tells where the moon is, for `lamp` is the candle
bool out_there(vec3 p) { return street > 1.5 ? p.z > 2.99 : street > 0.5; }
global uniform vec4 way_a; global uniform vec4 way_b; global uniform vec4 way_c;   // the three nearest lanterns: where, and how bright
// Seen from the shop the street soon goes down into a dim mist, and that into the dark higher up: he stands before it as a black shape.
vec3 swallowed(vec3 c, float far, float high) { if (street < 1.5) return c; float left_ = exp(-max(far - 3.6, 0.0) * 0.30); return c * (0.04 + 0.96 * left_) + k_wall * 0.12 * (1.0 - left_) * exp(-max(high, 0.0) * 0.18); }
#define moon_ (street > 1.5 ? way_a.xyz : lamp)
global uniform vec4 dream_fog;   // how much fog far off, on the stones, and how deep; w: how far it takes dream_mist
global uniform vec3 dream_mist;
// What is seen in a direction where there is nothing: level lines, heavier upward, and the moon's haze. `one` is how much of the circle a point of the screen is.
vec3 night_air(vec3 d, vec3 mo, float one) {
	float up = asin(clamp(d.y, -1.0, 1.0)), away = acos(clamp(dot(d, mo), -1.0, 1.0)), to = 0.5 + 0.5 * dot(normalize(d.xz + 1e-5), normalize(mo.xz + 1e-5));
	float cloud = ns(vec2(d.x * 6.0 + d.z * 2.3, up * 17.0 + d.z * 2.0) + 40.0) * 0.6 + ns(vec2(d.x * 13.0 - d.z * 5.0, up * 41.0) + 90.0) * 0.4;
	float glow_ = exp(-away * away * 2.3) * (0.70 + 0.6 * cloud); to *= to; to *= to;
	float k = mix(mix(0.70, 0.34, to), 0.66, smoothstep(0.0, 0.7, up)) + (cloud - 0.5) * 0.45; k = mix(k * smoothstep(0.07, 0.30, away), 0.08, clamp(glow_ * 1.1, 0.0, 1.0));
	float bank = to * exp(-up * up * 9.0) * (0.62 + 0.55 * ns(vec2(atan(d.x, d.z) * 5.0, up * 9.0 + breath * 0.12))); k = mix(k, 0.22, clamp(bank, 0.0, 1.0));   // low down behind him the fog has caught the moon
	float c = up * 600.0 + sin(atan(d.x, d.z) * 9.0) * 1.6, w = 600.0 * one, a = 1.0 - cuts(c, (d.x + d.z * 0.4) * 300.0, w, w, clamp(k, -0.05, 0.8), max(gap * max(1.2 / (one * 720.0), 1.0), 2.0) * 1.7);
	vec3 lit_ = mix(mix(k_ink, k_wall_dim, 0.20 + 0.34 * to), mix(k_wall_half, k_wall, 0.25), clamp(max(glow_ * 1.1 - 0.12, bank * 0.72), 0.0, 1.0));
	lit_ = mix(lit_, dream_mist * (0.35 + 0.9 * max(glow_, bank)), dream_fog.w); return mix(mix(k_ink, k_deep, 0.5), lit_, a);
}
// Towards the moon one sees farther; the other way there is little beyond your own light.
float murk(float far, vec3 way, vec3 mo) { return (1.0 - exp(-far * far * dream_fog.x / mix(150.0, 330.0, smoothstep(-0.3, 0.5, dot(way, mo))))) * min(street, 1.0); }
// The fog lies on the stones, knee-deep and deeper, and moves. How much of it there is between the eye and a place.
float low_fog(vec3 at, vec3 eye, float far) {
	float t = breath * 0.11, n = ns(at.xz * 0.42 + vec2(t, t * 0.6)) * 0.62 + ns(at.xz * 1.15 - vec2(t * 1.4, -t)) * 0.38, top = (0.55 + 2.1 * n) * dream_fog.z;
	return (1.0 - exp(-max(far - 1.2, 0.0) * 0.26)) * smoothstep(top, top * 0.15, at.y) * smoothstep(0.18, 0.64, n) * 0.92 * dream_fog.y * min(street, 1.0);
}
vec3 fog_lit(vec3 at, vec3 way, vec3 mo) { float to = smoothstep(0.0, 0.9, dot(way, mo)); return mix(mix(mix(k_ink, k_wall_dim, 0.62), k_wall_half, 0.34 + 0.45 * to), dream_mist * (0.45 + 0.55 * to), dream_fog.w); }
// The mist takes the light of a lantern, and stands round it.
float halo(vec3 eye, vec3 way, float far) {
	float h = 0.0; vec4 all[3] = vec4[3](way_a, way_b, way_c);
	for (int i = 0; i < 3; i++) { vec3 t = all[i].xyz - eye; float al = clamp(dot(t, way), 0.0, far), r = length(t - way * al); h += all[i].w * (0.55 * exp(-r * 2.6) + 0.20 * exp(-r * 0.8)) * smoothstep(1.0, 3.0, al); }
	return h * min(street, 1.0);
}
float lanterns(vec3 at) {
	float h = 0.0; vec4 all[3] = vec4[3](way_a, way_b, way_c);
	for (int i = 0; i < 3; i++) { float r = distance(at, all[i].xyz); h += all[i].w * (0.75 * exp(-r * r * 2.0) + 0.42 * exp(-r * 0.62)); }
	return h * min(street, 1.0);
}
// Round stones set in the dirt, each cut as a stone: dark in the joints, hatched on the side turned from the light, and shining a little where they are wet. x: how white, y: how it shines
vec2 cobbles(vec2 p, float l, vec3 way, vec3 mo, float m) {
	vec2 g = p / 0.19, wide = fwidth(g), i0 = floor(g), best = vec2(0.0); float f1 = 9.0, f2 = 9.0, id = 0.0, px = max(max(wide.x, wide.y), 1e-4);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = i0 + vec2(float(x), float(y)); vec2 o = c + 0.5 + 0.62 * (vec2(h2(c + 0.5), h2(c + 71.5)) - 0.5); vec2 r = g - o; float q = length(r);
		if (q < f1) { f2 = f1; f1 = q; best = r; id = h2(c + 13.5); } else f2 = min(f2, q);
	}
	float rim_ = f2 - f1, near = 1.0 - smoothstep(0.25, 0.9, px); vec3 n = normalize(vec3(best.x * 1.25, 1.0, best.y * 1.25)); n = normalize(mix(vec3(0.0, 1.0, 0.0), n, near));
	float worn_ = ns(p * 0.55) - 0.5, t = l * (0.80 + 0.35 * worn_ + 0.35 * (id - 0.5) * near) * (0.72 + 1.0 * dot(n.xz, normalize(mo.xz)) * near + 0.12);
	float c_ = (p.x * 0.35 + p.y * 0.94) * 100.0 + best.y * best.y * 9.0 * near, w = length(vec2(dFdx(c_), dFdy(c_)));
	if (w > 4.0) w = length(fwidth(p)) * 70.0;
	float a = 1.0 - cuts(c_, (p.x * 0.94 - p.y * 0.35) * 100.0, w, w, clamp(0.86 - t * 1.25, -0.05, 0.86), m);
	float joint = (1.0 - smoothstep(0.10 - px * 0.6, 0.12 + px * 0.6, rim_ + (id - 0.5) * 0.06)) * mix(0.35, 1.0, near); a *= 1.0 - joint * 0.36;
	vec3 r_ = reflect(way, n); float s = pow(max(dot(r_, mo), 0.0), 26.0) * smoothstep(0.1, 0.4, l); vec4 all[3] = vec4[3](way_a, way_b, way_c);
	vec3 here = vec3(p.x, 0.0, p.y); for (int i = 0; i < 3; i++) { vec3 q = all[i].xyz - here; s += all[i].w * 1.2 * pow(max(dot(r_, normalize(q)), 0.0), 30.0) / (1.0 + 0.10 * dot(q, q)); }
	return vec2(a, s * (1.0 - joint) * (0.4 + 0.6 * ns(p * 1.3 + 7.0)));
}
// Small lozenges of glass held in lead. No two lie quite flat, so each has its own bit of the night in it, and here and there one catches the light.
vec3 quarries(vec3 c, vec2 on, vec3 n, vec3 at, vec3 way, vec3 mo, float l) {
	vec2 g = vec2(on.x / 0.125 + on.y / 0.175, on.x / 0.125 - on.y / 0.175), w = fwidth(g), i = floor(g), f = abs(fract(g) - 0.5); float px = max(max(w.x, w.y), 1e-4), near = 1.0 - smoothstep(0.22, 0.70, px), r1 = h2(i + 3.5), r2_ = h2(i + 41.5);
	float lead = smoothstep(0.445 - px * 0.6, 0.455 + px * 0.6, max(f.x, f.y)) * near;
	vec3 m = normalize(n + 0.16 * vec3(r1 - 0.5, r2_ - 0.5, h2(i + 77.5) - 0.5) * near), r_ = reflect(way, m);
	float s = pow(max(dot(r_, mo), 0.0), 9.0) * 0.55; vec4 all[3] = vec4[3](way_a, way_b, way_c);
	for (int k = 0; k < 3; k++) { vec3 q = all[k].xyz - at; s += all[k].w * 1.5 * pow(max(dot(r_, normalize(q)), 0.0), 60.0) / (1.0 + 0.10 * dot(q, q)); }
	c = mix(mix(k_ink, k_deep, 0.55), c, 0.30) * mix(1.0, 0.55 + 0.95 * r1, near); c += mix(k_wall_dim, k_wall, 0.4) * (0.10 + 0.26 * max(r_.y, 0.0)) * (0.5 + r2_);
	c = mix(c, mix(k_wall, k_flame, clamp(lanterns(at) * 1.2, 0.0, 0.6)), clamp(s, 0.0, 0.85)); return mix(c, mix(k_ink, k_wall_half, clamp(0.10 + l * 1.1, 0.0, 0.8)), lead * 0.9);
}
// Tiles or bricks in their courses, each a little lighter or darker than its neighbour: how much of the colour is left.
float courses(vec2 on, vec2 size, bool brick) {
	vec2 g = on / size; float row = floor(g.y); g.x += mod(row, 2.0) * 0.5 + (h2(vec2(row, 9.0)) - 0.5) * 0.12; vec2 w = fwidth(on / size), f = fract(g); float px = max(max(w.x, w.y), 1e-4), near = 1.0 - smoothstep(0.25, 0.8, px), id = h2(vec2(floor(g.x), row) + 5.5);
	float y_ = brick ? f.y : f.y + 0.10 * (abs(f.x - 0.5) * 2.0) * (id - 0.2), line = max(1.0 - smoothstep(0.12, 0.12 + w.y + 0.04, y_), (1.0 - smoothstep(0.03, 0.03 + w.x + 0.02, min(f.x, 1.0 - f.x))) * 0.8);
	return mix(0.80, (0.72 + 0.50 * id) * (1.0 - 0.62 * line), near);
}
