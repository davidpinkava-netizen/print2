shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "street.gdshaderinc"
// The Devil's hide: black, and the light gouged out of it in tapering strokes that run with the hair, as in the woodcut.
uniform float worn = 0.0;    // a pale or spoiled print: pieces of him are missing
uniform sampler2D lines_tex : filter_linear, repeat_disable; uniform float traced_ = 1.0; uniform float traced_fat_ = 0.5; varying vec3 cut_;   // the white lines of the woodcut itself, laid on him from the side
uniform float veiled_ = 0.0;   // looked back at on the run he has neither eyes nor lines until he is upon you
uniform float head_white_ = 0.0;   // on his head nothing is white but the eyes
uniform float clay = 0.0;    // 1: only the shape, in plain clay
uniform float hair_ = 1.0; uniform float many_ = 0.5; uniform float broad_ = 0.6; uniform float long_ = 0.7; uniform float bend_ = 0.35; uniform float fine_ = 0.25; uniform float scales_ = 0.5; uniform float black_ = 0.6; uniform float eyes_lit_ = 1.0;
uniform vec3 moon = vec3(0.0);   // where the moon stands, if there is one: it lies along his edges when it is behind him
uniform float least = 0.0;      // how much of the hair is seen however dark it is
varying vec3 vn; varying vec3 en; varying vec3 at_; varying vec4 what; varying float low_; varying flat float kind_;   // flat: from face to pelt it must not run through scales, horn and eye, or a row of teeth is seen across his neck
void vertex() { VERTEX += normalize(TANGENT) * UV2.x * (hair_ - 1.0); low_ = VERTEX.y; vn = NORMAL; en = MODELVIEW_NORMAL_MATRIX * NORMAL; at_ = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; what = COLOR; kind_ = COLOR.r; cut_ = CUSTOM0.xyz; }
// one layer of gouges: `lane` cm apart, `len` cm long; much: how many there are, wide: how wide they are cut. They swell in the middle and run out to nothing
float gouge(vec2 q, float lane, float len, float much, float wide, float s) {
	q.y += (ns(q * vec2(1.1 / len, 0.05) + s) - 0.5) * lane * 1.9 + (ns(q * vec2(2.6 / len, 0.11) + s + 30.0) - 0.5) * lane * 0.5;
	float px = max(length(fwidth(q)) * 0.75, 1e-4), best = 0.0, row = floor(q.y / lane);
	for (int i = -1; i <= 1; i++) {
		float r = row + float(i), u = q.x / len + h2(vec2(r, s)) * 3.0, n = floor(u), a = h2(vec2(r * 3.1 + s, n)), t = (fract(u) - 0.5) / (0.22 + 0.27 * h2(vec2(n, r + s)));
		float w = lane * 0.5 * wide * (0.45 + 0.55 * h2(vec2(n + 7.0, r))) * smoothstep(a - 0.10, a + 0.10, much) * pow(max(1.0 - t * t, 0.0), 0.8) * (0.8 + 0.4 * t);
		best = max(best, clamp((w - abs(q.y - (r + 0.5 + (a - 0.5) * 0.6) * lane)) / px + 0.5, 0.0, 1.0) * smoothstep(0.02, 0.10, w));
	}
	return mix(best, much * wide * 0.5, smoothstep(lane * 0.35, lane * 0.9, px));   // too far off to be told apart
}
void fragment() {
	float kind = floor(kind_ * 8.0 + 0.5), shut = what.b, l = lit(SCREEN_UV, VIEWPORT_SIZE) * mix(1.0, 0.62, shut);
	vec3 n = normalize(vn), way = normalize(at_ - CAMERA_POSITION_WORLD); float rim = pow(1.0 - abs(normalize(en).z), 2.5);
	float back = 0.0; if (dot(moon, moon) > 0.1) { vec3 m = normalize(moon); back = smoothstep(0.62, 0.90, 1.0 - abs(normalize(en).z)) * smoothstep(-0.25, 0.45, dot(n, m)) * (0.35 + 0.65 * smoothstep(-0.2, 0.8, dot(way, m))) * (1.0 - 0.7 * shut); l = max(l, 0.75 * back); }
	l = max(l, least * (0.55 + 0.45 * n.y) * (1.0 - 0.6 * shut));
	vec2 q = UV + what.g * vec2(37.0, 91.0);
	bool lock = kind > 3.5 && kind < 4.5, face = kind > 4.5 && kind < 5.5, line = kind > 5.5; float t_ = UV.x, round_ = UV.y;
	float hole = ns(UV * 0.35 + what.g * 50.0) * 0.6 + ns(UV * 0.08 + 9.0) * 0.4; if (hole > 1.0 - worn) discard;
	float d = clamp((l - 0.10) * 1.25, 0.0, 1.0), a; vec3 pale = mix(k_wall_dim, k_wall_half, smoothstep(0.12, 0.55, l)); pale = mix(pale, mix(k_wall, k_flame, 0.35), smoothstep(0.50, 0.95, l)); vec3 dark_ = mix(mix(k_wood_dim, k_ink, 0.6), mix(k_ink, k_deep, 0.35) * 0.8, smoothstep(0.0, 0.6, black_));
	if (line) {   // a white line of the cut itself
		a = smoothstep(0.02, 0.22, d + back) * (0.55 + 0.45 * d);
	} else if (lock) {   // one stroke of the gouge runs along a lock, on the side the light comes from; most locks have one, some a hair-line beside it
		float px = max(fwidth(round_), 1e-4), h = h2(vec2(what.g, 3.0)), o = 0.25 + bend_ * 0.16 * (h > 0.18 ? 1.0 : -1.0), from_ = 0.06 + 0.25 * h2(vec2(what.g, 5.0)) * (1.0 - long_), to_ = from_ + mix(0.45, 0.92, long_) * (0.75 + 0.25 * h2(vec2(what.g, 9.0)));
		float u = clamp((t_ - from_) / (to_ - from_), 0.0, 1.0), body_ = pow(4.0 * u * (1.0 - u), 0.7), has = step(h2(vec2(what.g, 7.0)), many_ * 1.1), w = 0.105 * broad_ * 1.6 * body_ * has * smoothstep(0.02, 0.35, d + back);
		a = clamp((w - abs(round_ - o - 0.03 * sin(u * 6.0 + h * 9.0))) / px + 0.5, 0.0, 1.0) * step(0.004, w);
		float w2 = 0.016 * body_ * step(h2(vec2(what.g, 11.0)), fine_ * 1.6) * smoothstep(0.05, 0.4, d + back); a = max(a, clamp((w2 - abs(round_ - o + 0.13)) / px + 0.5, 0.0, 1.0) * step(0.003, w2) * 0.8);
	} else if (kind < 0.5 || face) {   // the hide under the hair is all black; on the face a few hairs
		a = face ? gouge(q, 2.6, 13.0, fine_ * 0.7 * (0.2 + 1.0 * d), 0.30 * smoothstep(0.0, 0.25, d), 11.0) : 0.0;
		a *= 1.0 - 0.8 * smoothstep(0.55, 0.9, shut);
	} else if (kind < 1.5) {   // the shank of a bird: black, each scute with a thin light edge
		vec2 c = vec2(q.x / 1.7, q.y / 3.6); c.y += 0.5 * mod(floor(c.x), 2.0) + 0.2 * h2(vec2(floor(c.x), 4.0)); vec2 e = fract(c) - 0.5; float px = max(length(fwidth(c)), 1e-4), r = length(vec2(e.x + 0.35, e.y * 0.9)), k = h2(floor(c) + 0.5);
		a = smoothstep(px, 0.0, abs(r - 0.62) - 0.02 - 0.16 * d * k) * smoothstep(0.03, 0.40, d) * (0.45 + 0.55 * k) * scales_ * 2.0 + rim * d * 0.4; a = clamp(a, 0.0, 1.0); a = mix(a, d * 0.35, smoothstep(0.4, 1.0, px));
	} else if (kind < 2.5) {   // horn and claw: like flames, streaked along
		a = max(gouge(q, 2.2, 16.0, 0.25 + 0.5 * d, 0.6 * smoothstep(0.0, 0.3, d), 5.0), (0.16 + 0.60 * d) * smoothstep(-0.2, 0.5, cos(q.x * 2.15)) * smoothstep(19.0, 8.0, q.x)); 
	} else if (kind < 3.5) {   // an eye: it needs no light to be seen. The pupil lies across, as a goat's does
		// cut by hand: every edge wavers, with a nick here and there, each eye in its own way, and none is quite sharp
		vec2 k = UV * vec2(2.3, 3.1) + what.g * vec2(37.0, 91.0); vec2 j_ = vec2(ns(k * 1.7) - 0.5, ns(k * 1.7 + 40.0) - 0.5) * 0.30 + vec2(ns(k * 5.5 + 9.0) - 0.5, ns(k * 5.5 + 70.0) - 0.5) * 0.17; vec2 w_ = UV + j_;
		float slot = max(abs(w_.y) * (2.6 + 1.3 * (ns(vec2(k.x * 3.0, 5.0)) - 0.5)), sqrt(max(1.0 - w_.x * w_.x, 0.0)) * 0.95); vec3 e = mix(k_flame, k_wall_half, 0.35) * mix(0.16, 0.95, smoothstep(0.40, 1.0, w_.x + 0.10 * (ns(k * 9.0) - 0.5))); if (UV.x < 0.0) e *= 0.2;
		ALBEDO = mix(k_ink * 0.4, e, smoothstep(0.36, 0.62, slot)) * eyes_lit_ * mix(1.0, 1.25, step(0.1, dot(moon, moon))); a = -1.0;
	}
	if ((kind < 0.5 || lock) && a > -0.5) {
		vec2 two = texture(lines_tex, cut_.xy).rg; float s_ = two.r, px = max(fwidth(s_), 0.02), t = clamp((s_ - mix(0.70, 0.30, traced_fat_)) / px + 0.5, 0.0, 1.0) * smoothstep(0.0, 0.10, l + back), on_ = traced_ * smoothstep(0.35, 0.65, cut_.z) * smoothstep(0.3, 0.7, two.g);
		a = mix(a, t, on_);
	}
	if (a > -0.5) a *= kind > 0.5 && kind < 1.5 || kind > 1.5 && kind < 2.5 && low_ < 70.0 ? 0.0 : smoothstep(16.0, 44.0, low_);   // his feet and shanks are black through and through
	if (a > -0.5) a *= mix(1.0, head_white_, smoothstep(0.25, 0.65, what.a));
	if (a > -0.5) {
		vec3 c = mix(dark_, pale, a); c = mix(c, dark_ * 0.6, (1.0 - contour(1.0, SCREEN_UV, VIEWPORT_SIZE, vec3(0.0))) * 0.5 * (1.0 - rim));
		ALBEDO = c;
	}
	if (clay > 0.5) { float f_ = clamp(0.30 + 0.70 * smoothstep(0.05, 0.75, l), 0.0, 1.0) * (0.72 + 0.28 * abs(normalize(en).z)) * (1.0 - 0.35 * shut); ALBEDO = (kind > 2.5 && kind < 3.5 ? ALBEDO : mix(k_ink, k_wall_half, f_)); }
	if (out_there(at_)) { float far_ = distance(at_, CAMERA_POSITION_WORLD); ALBEDO = mix(ALBEDO, k_ink * 0.4, veiled_ * smoothstep(1.3, 2.6, far_)); ALBEDO = mix(ALBEDO, night_air(way, normalize(moon_ - CAMERA_POSITION_WORLD), 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y)), murk(far_, way, normalize(moon_ - CAMERA_POSITION_WORLD)) * 0.22) + mix(k_flame, k_wall, 0.3) * halo(CAMERA_POSITION_WORLD, way, far_) * 0.4;  ALBEDO = mix(ALBEDO, fog_lit(at_, way, normalize(moon_ - at_)), low_fog(at_, CAMERA_POSITION_WORLD, far_)); }
}
