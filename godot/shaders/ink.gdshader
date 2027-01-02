shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "mirror.gdshaderinc"
#include "cast.gdshaderinc"
// Printer's ink is lampblack in boiled oil: thick as treacle and blacker than anything about it. What one sees of it is its skin,
// where the candle and the windows run along every lump. `pool`: it lies on the slab, thick in its corner, worked out thin where the
// balls take it up; else it covers some rounded thing.
uniform bool pool = false;
uniform vec3 prints[6];      // where a ball has just been: x, z in cm on the slab, and how fresh
varying vec3 vo;
varying vec3 at;
varying vec3 no;
float blob(vec2 p, vec2 c, float r) { return 1.0 - length(p - c) / r; }
float join(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (a - b) / k, 0.0, 1.0); return mix(b, a, h) + k * h * (1.0 - h); }
// how thick it lies, in cm; below 0 there is none
float thick(vec2 p) {
	vec2 w = p + 1.7 * vec2(ns(p * 0.32 + 3.0) - 0.5, ns(p * 0.32 + 40.0) - 0.5) * 2.0;
	float a = blob(w * vec2(1.0, 1.08), vec2(-10.0, -8.0), 6.0), b = blob(w * vec2(0.82, 1.0), vec2(0.5, 0.4), 11.8), c = blob(w, vec2(9.0, 6.4), 5.0);
	float d = join(join(a, b, 0.30), c, 0.22);
	d = max(d, max(blob(w, vec2(14.0, -3.0), 1.1), max(blob(w, vec2(12.4, 11.6), 0.8), max(blob(w, vec2(-13.0, 4.0), 1.2), blob(w, vec2(6.4, -12.4), 0.9)))) * 0.35);
	float h = 0.22 * sqrt(max(d, 0.0)) - step(d, 0.0) * 0.05 * min(-d * 8.0, 1.0);
	h += 0.75 * smoothstep(0.0, 0.8, a) * step(0.0, d);                                                       // the store of it in the corner
	h += step(0.03, h) * (0.34 * (ns(p * 0.42 + 7.0) - 0.5) + 0.12 * (ns(p * vec2(1.3, 0.7) + 20.0) - 0.5));   // it never settles quite flat
	for (int i = 0; i < 6; i++) {
		float e = length(p - prints[i].xy) / 4.6, f = prints[i].z;
		h += step(0.0, d) * f * (smoothstep(0.75, 1.0, e) * (1.0 - smoothstep(1.0, 1.25, e)) * 0.16 + (1.0 - smoothstep(0.8, 1.0, e)) * (0.16 * (ns(p * 3.1 + float(i)) - 0.5) - 0.05));   // squeezed up round it, and drawn into little peaks
	}
	return h;
}
void vertex() {
	vo = VERTEX * 100.0; if (pool) VERTEX.y += max(thick(vo.xz), 0.0) * 0.01;
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; no = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE), px = max(VIEWPORT_SIZE.y / 720.0, 1.0), h = 0.4; vec2 q = FRAGCOORD.xy / px, p = vo.xz; vec3 n = normalize(no);
	vec3 way = normalize(at - CAMERA_POSITION_WORLD);
	if (pool) {
		h = thick(p); if (h < 0.0) {   // rubbed out to nothing: a dry film, broken by the grain of the stone
			float worn = ns(p * vec2(1.1, 2.0) + 11.0) * 0.55 + ns(p * vec2(4.2, 5.0)) * 0.45, edge_ = 1.0 + h / 0.05;
			if (edge_ * 0.95 < worn + 0.10) discard;
		}
		float e = 0.12; n = normalize(vec3(-(thick(p + vec2(e, 0.0)) - thick(p - vec2(e, 0.0))) / (2.0 * e), 1.0, -(thick(p + vec2(0.0, e)) - thick(p - vec2(0.0, e))) / (2.0 * e)));
		n = normalize(mat3(MODEL_MATRIX) * n);
	} else { if (dot(n, way) > 0.0) n = -n; n = normalize(n + 0.22 * (vec3(ns(vo.xz * 0.9 + vo.y), ns(vo.xy * 0.9 + 9.0), ns(vo.zy * 0.9 + 21.0)) - 0.5)); }
	vec3 r = reflect(way, n); float flame, seen = room_seen(at, r, flame), light = clamp(l * 1.2, 0.0, 1.0);
	float skin = 0.55 + 0.45 * pow(1.0 - clamp(-dot(way, n), 0.0, 1.0), 2.5), bite = (ns(q * 0.75 / k_bite_size) * 0.6 + r2(floor(q * 1.4 / k_bite_size)) * 0.4 - 0.5) * k_bite;
	// the nearest light catches every slope that is turned to it
	vec3 to = normalize(lamp - at); float near_ = max(dot(r, to), 0.0), pane_ = max(dot(r, normalize(vec3(-0.4, 1.68, -1.42) - at)), 0.0), day = 1.0 - evening;
	float shine = pow(near_, 26.0) * 0.75 + pow(near_, 5.0) * 0.26 + (pow(pane_, 22.0) * 0.65 + pow(pane_, 5.0) * 0.24) * day;
	if (pool) shine += 0.34 * smoothstep(0.04, 0.42, dot(n.xz, normalize(to.xz))) + 0.42 * smoothstep(0.30, 0.62, dot(n.xz, normalize(to.xz)));   // every lump has a lit side, from wherever one looks
	float v = (seen * skin * 0.9 + shine) * (0.70 + 0.30 * light) * smoothstep(-0.01, 0.05, h);
	float run = p.x * 0.5 + p.y * 0.86 + (pool ? h * 9.0 : vo.y * 1.4), w = max(length(vec2(dFdx(run), dFdy(run))), 1e-6), wa = max(length(dFdx(p)), length(dFdy(p))), m = max(gap * px * (plates > 1.5 ? k_gap : 1.0), 2.0) * 0.9;
	float bare = 1.0 - cuts(run, p.x, wa, w, clamp(0.99 - 1.5 * v, 0.0, 1.0), m), bright = smoothstep(0.52, 0.60, v + bite * 0.14);
	if (plates > 1.5) {
		vec3 c = mix(k_ink * 0.75, mix(k_deep, k_wall_dim, 0.45 + 0.4 * v), bare * smoothstep(0.05, 0.16, v)); c = mix(c, mix(k_wall_half, k_shine, smoothstep(0.62, 0.95, v)), bright);
		ALBEDO = mix(cast(c, at, n, way, l, bare, 0.0, 0.8), k_flame, flame * 0.9);
	} else ALBEDO = sheet(max(bare * smoothstep(0.08, 0.2, v) * 0.7, bright), FRAGCOORD.xy, VIEWPORT_SIZE, at, light, flame, 0.0);
}
