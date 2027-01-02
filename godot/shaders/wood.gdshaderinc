// Lines cut as Abraham Bosse cut them: one set of ruled lines that follows the form and swells with the
// shade, and above half dark a second set that stands well across it, so that both can be followed right
// through and only rows of short paper dots are left between them.
// Against moire: every line is fixed to its object, its width and soft edge are worked out in pixels,
// and every second line thins away with distance, so lines never stand closer than `gap` pixels.
uniform sampler2D lit_tex : hint_default_white, filter_linear, repeat_disable;  // r: light, g: outlines, b: creases
global uniform float plates;   // 0: brown ink on old paper. 1: four plates, dark, blue-grey, rose and yellow
global uniform vec3 p_dark; global uniform vec3 p_ground; global uniform vec3 p_mid; global uniform vec3 p_high; global uniform vec3 p_fleck;   // the week's inks, see inks.gd
global uniform float breath;   // seconds, for water and for the grain of the film
global uniform float wick;     // the flames’ own seconds, which the look makes run slower or faster, see plate.gd
global uniform vec4 lean_a; global uniform vec2 lean_b;   // how far each flame leans from its mean just now: four candles, the fifth and the hearth, see Plate.gutter()
global uniform float candles;  // 1: all are lit, 0: only the one on the stone
global uniform float hearth;   // how high the fire in the hearth burns
global uniform vec3 focus;     // where the work is
global uniform float gloom;    // how far the rest of the room sinks into the dark
global uniform float evening;  // 0 by day, 1 at night
// the look in use, see looks.gd
global uniform vec3 k_ink; global uniform vec3 k_deep; global uniform vec3 k_wood_lit; global uniform vec3 k_wood_half; global uniform vec3 k_wood_dim; global uniform vec3 k_ash; global uniform vec3 k_gold; global uniform vec3 k_wall; global uniform vec3 k_wall_dim; global uniform vec3 k_wall_half; global uniform float k_wall_half_at; global uniform vec3 k_stain; global uniform vec3 k_blush; global uniform vec3 k_paper_a; global uniform vec3 k_paper_b; global uniform vec3 k_paper_c; global uniform vec3 k_paper_d; global uniform vec3 k_shine; global uniform vec3 k_flame; global uniform vec3 k_fleck; global uniform vec3 k_metal; global uniform vec3 k_metal_dim; global uniform vec3 k_box; global uniform float k_light; global uniform float k_deep_at; global uniform float k_half_at; global uniform float k_lit_at; global uniform float k_wall_at; global uniform float k_sun; global uniform float k_under; global uniform float k_away; global uniform float k_candle; global uniform float k_flicker; global uniform float k_weight; global uniform float k_scratch; global uniform float k_soft; global uniform float k_gap; global uniform float k_bite; global uniform float k_bite_size; global uniform float k_deep_lines; global uniform float k_ragged; global uniform float k_deep_much; global uniform float k_deep_patch; global uniform float k_veins; global uniform float k_stains; global uniform float k_blotch; global uniform float k_flecks; global uniform float k_speck;
global uniform float k_wall_soft; global uniform vec3 k_brick; global uniform vec3 k_brick_dark; global uniform vec3 k_mortar; global uniform vec3 k_fire; global uniform vec3 k_fire_deep;   // the hearth
global uniform vec3 lamp;      // the candle, in the world: rules which side of a thing is the dark one
uniform sampler2D paper_tex : hint_default_white, filter_linear_mipmap, repeat_enable;  // real paper, from the margins of two of his prints
uniform vec3 ink : source_color = vec3(0.173, 0.145, 0.114);
uniform vec3 paper : source_color = vec3(0.941, 0.922, 0.882);
uniform float tone = 1.0;
uniform float gap = 5.0;       // least px between neighbouring lines at 720 high
uniform float ang = 0.0;       // turn of the first lines on flat, grainless things
uniform float wob = 0.35;      // how far the lines bend with the grain of the wood
uniform float glow = 0.0;
uniform int grain = 3;         // 0 1 2: lines run along x y z; 3: by ang; 4: turned; 5: turned, with staves; 6: floor boards along z; 7: along the piece, by its uv in cm
uniform bool axial = false;    // turned things: lines along the piece first and rings second, else the other way round
uniform bool arcs = false;     // turned things: uv.x is the way along the profile
uniform float turn = 1.05;     // angle between the two sets, radians: 1.05 floors and wood, 1.57 plaster, 0.5 cloth
uniform float lo = 0.13;       // ink where the light is full; below nothing is a bare highlight
uniform float side = 0.28;     // ink added as the surface turns from the candle
uniform float deep = 0.86;     // ink in the deepest shade
uniform float open_at = 0.42;  // light from which a thing counts as fully lit
uniform float cross_from = 0.52; // ink from which the second set is cut
uniform float solid_at = 0.004; // solid ink, only for small dead black things
uniform float cracks = 0.0;    // short thickenings, for plaster
uniform float loose = 1.0;      // wider spacing than the rest, for great lit planes
uniform float smoke = 0.06;     // uneven tone: old plaster, handled wood
uniform bool crossed = true;   // false: one set only
uniform float hand = 0.55;     // 0: ruled by a machine, 1: cut by a hand
uniform bool gentle = true;   // softer edges: two px to each side in place of one
uniform float uneven = 1.0;    // lines set down unevenly by the hand, so that they cannot beat with the screen
uniform float aged = 1.0;      // 1: paper yellowed by time, 0: the paper colour just as given
uniform float laid = 1.0;      // the paper itself
uniform float seed = 0.0;
uniform float wrap = 64.0;     // cm counted in one turn round a turned thing
uniform float pieces = 18.0;   // staves in a cask, or width of a floor board in cm

float h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float ns(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
// Ink cover of a line w px wide whose middle is d px away, spread over its neighbours in a tent one px to each side.
// The width of the tent matters: whatever its place between the pixels, a line then has the same ink in all. With any
// other width, upright and level lines grow darker and lighter as they step from pixel to pixel, and shimmer.
float soft(float d, float w) {
	if (gentle) {   // a cubic spline keeps the ink constant too, and leaves far less of the beat between lines and pixels
		vec2 e = vec2(d + w * 0.5, d - w * 0.5), a = min(abs(e), 2.0), t = 2.0 - a;
		vec2 far = t * t * t * t / 24.0, near = 0.5 - (a * 2.0 / 3.0 - a * a * a / 3.0 + a * a * a * a / 8.0);
		vec2 tail = mix(near, far, step(1.0, a)), c = mix(tail, 1.0 - tail, step(0.0, e));
		return c.x - c.y;
	}
	vec2 x = clamp(vec2(d + w * 0.5, d - w * 0.5), -1.0, 1.0), y = 0.5 + x - 0.5 * x * abs(x);
	return y.x - y.y;
}
float dark(float l) { return 1.0 - exp(-1.9 * l * l * tone); }   // 0 ink to 1 paper
// One set of lines. c runs across them in cm, w is cm to a pixel, k the share of ink wanted, m the least px between lines.
float cuts(float c, float along, float wa, float w, float k, float m) {
	if (k < -0.02) return 0.0;
	float l = log2(1.0 / (max(w, 1e-7) * m * 0.8));
	float base = floor(l), fr = l - base, f = exp2(base);
	float s = m * 0.8 * exp2(fr);                       // px between the finest lines, m*0.8 to m*1.6
	float half_in = smoothstep(0.322, 0.60, fr);       // the in-between lines come only when s has passed m
	float pitch = 2.0 * s / (1.0 + half_in);
	float few = 1.0 - smoothstep(0.35, 0.75, k * pitch); // too light for every line: leave out each second one, whole
	float mid = hand * (1.0 - smoothstep(0.5, 1.6, wa));
	float u = c * f, cover = 0.0;
	// the nearest lasting line and the nearest in-between one; each keeps its place and its lot at every distance
	for (int n = 0; n < 2; n++) {
		float i = n == 0 ? floor(u * 0.5 + 0.5) * 2.0 : floor(u * 0.5) * 2.0 + 1.0;
		float id = floor(h2(vec2(i / f, 5.0)) * 977.0);
		// the hand's life: a long slow waver, a little more or less weight. It rests where it would be finer than the screen
		float slow = ns(vec2(along * 0.045 + id, id)) - 0.5, quick = ns(vec2(along * 0.31 + id * 1.7, id + 31.0)) - 0.5;
		float off = m / s * (mid * (slow * 0.34 + quick * 0.09) + (hand * 0.14 + uneven * 0.55) * (h2(vec2(id, 9.0)) - 0.5));
		float kk = k + (h2(vec2(id, 3.0)) - 0.5) * 0.10 * hand + quick * 0.07 * mid;       // no two lines end at quite the same place
		float mine = 1.0 - few * (n == 1 ? 1.0 : (1.0 - half_in) * step(1.5, mod(i + 0.5, 4.0)));
		if (n == 1) {
			float late = 0.322 + 0.12 * h2(vec2(i / f, 11.0));  // an in-between line starts at its own place, drawn out to a point
			mine *= mix(smoothstep(late, late + 0.16, fr), half_in, smoothstep(0.3, 0.5, k));
		}
		// a light line is thin, never grey; a heavy one always leaves a thread of paper; each ends in a point
		float we = clamp(kk * pitch * (1.0 + mid * (slow * 0.30 + quick * 0.24)), 1.15, max(pitch - 0.9, 1.15));
		we *= mine * clamp(kk / 0.05, 0.0, 1.0);
		we *= smoothstep(0.2, 0.75, we);                          // the point is black to its very end
		cover += soft(abs(u - i - off) * s, we);
	}
	return min(cover, 1.0);
}
// The light that rules how deep the graver goes, taken over a small ring so that at the hard edge of a
// shadow a line swells, and a crossing line ends, within about its own spacing.
float lit(vec2 suv, vec2 vp) {
	vec2 k = max(vp.y / 720.0, 1.0) / vp;
	float s = texture(lit_tex, suv).r * 0.2;
	s += (texture(lit_tex, suv + k * vec2(0.4, 0.9)).r + texture(lit_tex, suv - k * vec2(0.4, 0.9)).r + texture(lit_tex, suv + k * vec2(0.9, -0.4)).r + texture(lit_tex, suv - k * vec2(0.9, -0.4)).r) * 0.12;
	s += (texture(lit_tex, suv + k * vec2(1.9, 0.8)).r + texture(lit_tex, suv - k * vec2(1.9, 0.8)).r + texture(lit_tex, suv + k * vec2(-0.8, 1.9)).r + texture(lit_tex, suv - k * vec2(-0.8, 1.9)).r) * 0.08;
	return s;
}
// How squarely a surface faces the candle: n its normal, at its place, both seen from the eye
float facing(vec3 n, vec3 at, mat4 view) {
	n = normalize(n);
	if (dot(n, normalize(at)) > 0.35) n = -n;      // the inside of an open thing
	vec3 to = normalize((view * vec4(lamp, 1.0)).xyz - at);
	// round things are modelled from the upper left as well, so that each has its light and its dark side even
	// when the candle stands behind our shoulder
	if (grain == 4 || grain == 5 || grain == 7) to = normalize(to + vec3(-0.85, 0.60, -0.25));
	return dot(n, to);
}
// share of ink wanted for a light t on a surface that faces the candle by nl
float want(float t, float nl) {
	float full = min(lo + side * (1.0 - smoothstep(-0.15, 0.96, nl)), deep);
	return mix(deep, full, smoothstep(0.08, 1.0, t / open_at)) - glow;
}
// 1 = bare paper, 0 = ink. vo in metres, nl from facing(), uv in cm where a thing has it, vp the screen, z the depth of the point
uniform float marbled = 0.0;   // above 0 the lines run in waves and eddies, as the veins of marble do
float veins(vec2 a) { a += 26.0 * vec2(ns(a * 0.024 + 5.0) - 0.5, ns(a * 0.024 + 47.0) - 0.5) + 7.0 * vec2(ns(a * 0.09 + 15.0) - 0.5, ns(a * 0.09 + 77.0) - 0.5); return 34.0 * ns(a * 0.034) + 9.0 * ns(a * 0.10 + 31.0) + 1.6 * ns(a * 0.30 + 63.0); }
// own: x bends the lines (cm) and y deepens them, as the grain of one timber asks; z = 1: an end, where the lines are its year rings and x says how far out
float engrave(vec3 vo, vec3 no, float nl, vec2 uv, float light, vec2 vp, float z, vec3 own) {
	vec3 an = abs(no) * vec3(1.0, 1.04, 1.02), v = vo * 100.0;
	float px = max(vp.y / 720.0, 1.0), m = max(gap * px * (plates > 1.5 ? k_gap : 1.0), 2.0) * loose;   // never closer than the screen can truly show
	float t = dark(light);
	float d = want(t, nl) + hand * (ns(v.xy * 0.021 + v.z * 0.017 + seed) - 0.5) * smoke;
	d -= 0.62 * clamp(light - 1.0, 0.0, 1.0);     // where the sun falls the plate is left bare
	if (grain < 3 && uv.x > 5.0) d -= 0.62;       // the worn edge of a timber is left to catch the light
	vec2 p, d0 = vec2(1.0, 0.0), d1 = vec2(cos(turn), sin(turn)), gx, gy;
	float joint = 0.0, shift = 0.0;
	bool round_ = grain == 4 || grain == 5;
	if (round_ && (arcs || an.y < 0.85)) {
		float r2 = max(dot(v.xz, v.xz), 1e-4), kk = wrap / 6.2831853;
		p = vec2(arcs ? uv.x : v.y, atan(v.z, v.x) * kk);
		vec3 vx = dFdx(v), vy = dFdy(v);
		gx = vec2(dFdx(p.x), (v.x * vx.z - v.z * vx.x) / r2 * kk);
		gy = vec2(dFdy(p.x), (v.x * vy.z - v.z * vy.x) / r2 * kk);
		d0 = axial ? vec2(0.0, 1.0) : vec2(1.0, 0.0); d1 = d0.yx;
		if (grain == 5) {   // a joint between staves is one of the same lines, cut deeper
			float st = wrap / pieces, w = max(length(vec2(gx.y, gy.y)), 1e-6), q = p.y / st;
			d += hand * (h2(vec2(floor(q), 5.0)) - 0.5) * 0.14;
			joint = soft(abs(q - floor(q + 0.5)) * st / w, 1.3 * px) * smoothstep(5.0, 11.0, st / w / px);
		}
	} else {
		int face = (an.x > an.y && an.x > an.z) ? 0 : (an.y > an.z ? 1 : 2);
		p = grain == 7 ? uv : (face == 0 ? v.zy : (face == 1 ? v.xz : v.xy));
		if (grain == 6) {
			float w = max(length(vec2(dFdx(p.x), dFdy(p.x))), 1e-6), wz = max(length(vec2(dFdx(p.y), dFdy(p.y))), 1e-6);
			float q = p.x / pieces, id = floor(q);
			joint = soft(abs(q - floor(q + 0.5)) * pieces / w, 1.1 * px) * smoothstep(6.0, 14.0, pieces / w / px);
			float len = 190.0, e = (p.y + h2(vec2(id, 7.0)) * len) / len;
			joint = max(joint, soft(abs(e - floor(e + 0.5)) * len / wz, 1.1 * px) * smoothstep(6.0, 14.0, pieces / w / px));
			d += (h2(vec2(id, 3.0)) - 0.5) * 0.12;
			shift = hand * ((h2(vec2(id, 21.0)) - 0.5) * 9.0 + p.y * (h2(vec2(id, 23.0)) - 0.5) * 0.05);   // every board is cut by itself
		} else if (grain == 7) { d0 = vec2(0.0, 1.0); d1 = vec2(sin(turn), cos(turn)); }
		else if (grain == 3) { d0 = vec2(sin(ang), cos(ang)); d1 = vec2(sin(ang + turn), cos(ang + turn)); }
		else if (grain < 3 && grain != face && ((face == 0 && grain == 2) || (face != 0 && grain == 0))) { d0 = d0.yx; d1 = d1.yx; }
		gx = dFdx(p); gy = dFdy(p);
	}
	if (cracks > 0.0) d += cracks * smoothstep(0.90, 0.96, ns(p * vec2(0.13, 0.36) + seed)) * (1.0 - smoothstep(0.4, 1.2, length(gx)));
	// the lines bend a little with the grain, slowly enough that the spacing barely changes
	float bow = round_ || grain == 7 ? 0.0 : wob * (sin(dot(v, vec3(0.031, 0.043, 0.036)) + seed) * 1.5 + sin(dot(v, vec3(0.074, -0.061, 0.069)) + 1.7 * seed) * 0.4);
	if (own.z < 0.5) bow += own.x;
	if (marbled > 0.0) bow += marbled * veins(vec2(dot(p, vec2(d0.y, d0.x)), dot(p, d0)));
	float way = bow + (round_ || grain == 7 ? 0.0 : seed * 3.7 + shift);
	float c0 = dot(p, d0) + way, c1 = dot(p, d1) + way;
	float a0 = dot(p, vec2(-d0.y, d0.x)), a1 = dot(p, vec2(-d1.y, d1.x));
	vec2 b0 = vec2(dFdx(bow), dFdy(bow)); d += own.y;
	float wa = max(length(gx), length(gy));
	float w0 = length(vec2(dot(gx, d0), dot(gy, d0)) + b0), w1 = length(vec2(dot(gx, d1), dot(gy, d1)) + b0);
	if (own.z > 0.5) { c0 = own.x; w0 = length(vec2(dFdx(own.x), dFdy(own.x))); }
	// up to `cross_from` one set does all the work by swelling; past it the second takes most of what is still wanted
	float k0 = crossed ? min(d, cross_from + (d - cross_from) * 0.22) : d;
	float cover = cuts(c0, a0, wa, w0, k0, m);
	if (crossed && d > cross_from - 0.02) cover = max(cover, cuts(c1, a1, wa, w1, d > cross_from ? 1.0 - (1.0 - d) / (1.0 - k0) : d - cross_from, m));
	float bare = 1.0 - cover;
	// where the depth runs away faster than lines can be ruled, bare paper or solid ink
	float run = length(vec2(dFdx(z), dFdy(z))) / max(abs(z), 1e-4) * m;
	bare = mix(bare, 1.0 - smoothstep(0.55, 0.65, d), smoothstep(0.10, 0.20, run));
	bare *= smoothstep(solid_at * 0.5, solid_at, t + glow);
	return bare * (1.0 - joint);
}
float engrave(vec3 vo, vec3 no, float nl, vec2 uv, float light, vec2 vp, float z) { return engrave(vo, no, nl, uv, light, vp, z, vec3(0.0)); }
// contours over everything: one thin stroke, 1 px towards the light and 1.5 px away from it. Between two
// planes that both carry lines there is none, the change of hatch makes the edge.
float contour(float bare, vec2 suv, vec2 vp, vec3 vo) {
	vec3 v = vo * 100.0;
	float px = max(vp.y / 720.0, 1.0);
	vec2 o = 0.62 / vp;
	vec4 e = (texture(lit_tex, suv + o) + texture(lit_tex, suv - o) + texture(lit_tex, suv + vec2(o.x, -o.y)) + texture(lit_tex, suv + vec2(-o.x, o.y))) * 0.25;
	if (max(e.g, e.b) < 0.02) return bare;
	vec2 r = 3.0 * px / vp;
	float a = texture(lit_tex, suv + vec2(r.x, 0.0)).r, b = texture(lit_tex, suv - vec2(r.x, 0.0)).r, c = texture(lit_tex, suv + vec2(0.0, r.y)).r, d = texture(lit_tex, suv - vec2(0.0, r.y)).r;
	float tm = dark(max(max(a, b), max(c, d))), tl = dark(min(min(a, b), min(c, d)));
	float shade = 1.0 - smoothstep(0.08, 0.45, tl), meet = smoothstep(0.10, 0.28, tm - tl);
	float line = smoothstep(mix(0.22, 0.08, shade), mix(0.80, 0.70, shade), e.g) * mix(0.86, 1.0, shade);
	float fold = smoothstep(0.40, 0.90, e.b) * 0.8 * (1.0 - meet) * (1.0 - shade) * (1.0 - smoothstep(0.05, 0.25, lo + side));
	return bare * (1.0 - max(line, fold));
}
// The impression: damp paper pressed into the grooves of a wiped copper plate.
// The paper keeps its place on the screen; whatever belongs to the ink goes with the thing that is drawn.
// How much warm light falls at a place in the room: round every candle, which breathes, and round the lamp one works by.
const vec3 CANDLES[5] = vec3[5](vec3(-0.49, 1.51, 0.24), vec3(1.80, 1.11, -0.72), vec3(1.96, 0.93, 0.90), vec3(0.30, 0.855, 2.58), vec3(-1.02, 0.95, 2.62));
float heat(vec3 at, float l) {
	float h = 0.0;
	for (int i = 0; i < 5; i++) {
		float r = 1.0 + (i < 4 ? lean_a[i] : lean_b.x);
		float d = distance(at, CANDLES[i]) / r; h += (exp(-d * d * 7.0) * 0.75 + exp(-d * 1.9) * 0.34) * (i == 2 ? 1.0 : candles);
	}
	float f = distance(at, vec3(-4.58, 0.46, 0.43)) / (1.0 + lean_b.y);
	h += (exp(-f * f * 2.4) * 0.90 + exp(-f * 1.5) * 0.46) * hearth * step(at.x, -2.31);
	return h * smoothstep(0.02, 0.45, l);
}
float r2(vec2 k) { return fract(sin(dot(k, vec2(12.9898, 78.233))) * 43758.5453); }
// Masonry, cast iron and ash are not ruled but pecked with the point of the graver: dots and short flicks, thicker in the shade,
// which keep their place on the thing and are never finer than the screen can show.
float pecks(vec2 q, float d) {
	vec2 id = floor(q - 0.5); float best = 1.0;   // the four nearest are enough
	for (int i = 0; i < 4; i++) { float x = float(i & 1), y = float(i >> 1);
		vec2 c = id + vec2(x, y), h = vec2(r2(c + 3.7), r2(c + 11.3)), e = q - c - 0.25 - 0.5 * h; float an = h.x * 3.1; e = vec2(e.x * cos(an) + e.y * sin(an), e.y * cos(an) - e.x * sin(an)); e.x *= 0.45 + 0.5 * h.y;
		best = min(best, length(e) - d * (0.42 + 0.42 * r2(c + 23.0)));
	}
	return best;
}
float pecked(vec3 v, vec3 no, float d) {
	vec3 an = abs(no); vec2 p = an.x > an.y && an.x > an.z ? v.zy : an.y > an.z ? v.xz : v.xy; float w = max(length(vec2(length(dFdx(p)), length(dFdy(p)))), 1e-4);
	float lv = log2(max(w * 2.5, 0.30)), s = exp2(floor(lv)), f = smoothstep(0.25, 0.75, fract(lv)); d = clamp(d, 0.0, 0.86);
	return smoothstep(-0.10, 0.16, pecks(r2(floor(p / s * 0.5) + 5.0) < f ? p / s * 0.5 + 31.0 : p / s, d));   // one size gives way to the next patch by patch
}
vec3 sooty() { return mix(k_brick_dark * 0.20 + k_ink * 0.12, mix(k_ink, k_deep, 0.45), evening); }
vec3 deeper(vec3 c) { return c * c / max(max(c.r, c.g), max(c.b, 0.1)); }   // the same colour, fuller
// What stands out from the iron plate behind the fire.
float raised(vec3 v) { return smoothstep(1.55, 1.95, v.x + 261.4 - 0.05 * (v.y - 6.0)) * step(v.x, -252.0); }
// How black the chimney's mouth has smoked a place: a plume up the front, and all of the throat; about the coals it is burnt clean.
float smoked(vec3 v) {
	if (v.x > -150.0 || abs(v.z + 37.0) > 130.0) return 0.0;
	float run = (ns(v.zy * 0.055 + v.x * 0.04) - 0.5) * 0.45 + (ns(v.zy * vec2(0.21, 0.09) + 40.0) - 0.5) * 0.25;
	if (v.x > -197.5) { vec2 o = vec2(max(abs(v.z + 37.0) - 60.0, 0.0), max(v.y - 100.0, 0.0) * 0.50); return clamp(1.0 - length(o) / 26.0 + run, 0.0, 1.0) * smoothstep(10.0, 60.0, v.y) * 0.80; }
	return clamp(smoothstep(34.0, 104.0, v.y) * 0.85 + 0.22 + run * 0.8, 0.0, 0.93);
}
global uniform vec3 k_ember; global uniform vec3 k_ember_hot; global uniform float k_fl_ember;
// The graver's lines on a brick: fine and close, along its own length on most, aslant on some, and crossed where it is dark, so that no
// two neighbours run together as the grain of a board would. p: along the brick and across it in cm; one: which brick. They never crowd
// closer than the screen shows, and pass from one fineness to the next without a jump.
float ruled_(vec2 p, float way, float one, float wide, float px) {
	vec2 q = vec2(p.x * cos(way) + p.y * sin(way), p.y * cos(way) - p.x * sin(way)); q.y += (ns(vec2(q.x * 0.22, q.y * 0.3) + one * 91.0) - 0.5) * 0.28 + one * 3.0;
	float o = max(log2(3.1 * px / 0.42), 0.0), s = 0.42 * exp2(floor(o)), f = smoothstep(0.55, 1.0, fract(o)), a = abs(fract(q.y / s) - 0.5) * s, b = abs(fract(q.y / (s * 2.0) + 0.25) - 0.5) * s * 2.0;
	float la = 1.0 - smoothstep(s * wide - px * 0.5, s * wide + px * 0.5, a), lb = 1.0 - smoothstep(s * wide * 2.0 - px * 0.5, s * wide * 2.0 + px * 0.5, b);
	return mix(la, lb, f) * smoothstep(0.14, 0.22, ns(vec2(q.x * 0.30 + floor(q.y / s) * 7.3, floor(q.y / s) * 3.1 + one * 17.0)));
}
float struck(vec2 p, float l, float one) {
	float px = max(max(fwidth(p.x), fwidth(p.y)), 0.0001), slope = fract(one * 7.31), way = slope < 0.70 ? 0.02 : slope < 0.86 ? 0.62 : -0.62, dark_ = 1.0 - clamp(l * 1.3, 0.0, 1.0);
	return max(ruled_(p, way, one, mix(0.13, 0.25, dark_), px), ruled_(p, way + 1.05, one + 0.37, 0.15, px) * step(0.62, fract(one * 3.77) * 0.6 + dark_ * 0.55));
}
// The same, coarser, as a mason leaves a stone.
float chipped(vec2 p, float l) {
	float px = max(max(fwidth(p.x), fwidth(p.y)), 0.0001), row = floor(p.y / 6.0), one = r2(vec2(row, seed * 3.0 + 1.0));
	float way = one < 0.66 ? 0.03 : one < 0.84 ? 0.50 : -0.50; vec2 q = vec2(p.x * cos(way) + p.y * sin(way), p.y * cos(way) - p.x * sin(way)); q.y += (ns(q * vec2(0.35, 0.2) + seed) - 0.5) * 0.5;
	float s = 0.85 * exp2(max(ceil(log2(4.2 * px / 0.85)), 0.0)), d = abs(fract(q.y / s) - 0.5) * s, wide = s * mix(0.30, 0.13, clamp(l * 1.4, 0.0, 1.0));
	float broken_ = ns(vec2(q.x * 0.55 + floor(q.y / s) * 7.3, floor(q.y / s) * 3.1 + seed));
	return (1.0 - smoothstep(wide - px * 0.5, wide + px * 0.5, d)) * smoothstep(0.24, 0.32, broken_);
}
// Burning sea-coal: black facets, grey with ash above, and the fire within that shows below and between.
vec3 coals(vec3 v, vec3 n, float l, float b, vec2 q) {
	vec3 o = (v - vec3(-229.0, 36.0, -37.0)) / vec3(19.0, 17.0, 33.0); float in_ = 1.0 - length(o), bit = (ns(q * 0.5) - 0.5) * 0.10 + (r2(floor(q * 1.4)) - 0.5) * 0.07;
	float nz = ns(v.zy * 0.30 + v.x * 0.23) * 0.65 + ns(v.xz * 0.85 + v.y * 0.6) * 0.35, live = ns(vec2(wick * 0.35 + v.z * 0.05, v.y * 0.06 + v.x * 0.05));
	float t = in_ > -0.6 ? 0.20 + 0.42 * smoothstep(-0.25, 0.45, in_) + 0.85 * (nz - 0.5) - 0.34 * n.y + 0.30 * (live - 0.5) + bit : 0.0; t = t * mix(0.92, 1.0, hearth) + (k_fl_ember - 1.0) * 0.22;
	float lift = 0.5 + 0.5 * n.y; vec3 c = mix(k_ink * 0.55, mix(k_ink, k_metal_dim, 0.55), clamp(l * 0.7 + 0.25 * lift - 0.15 + bit, 0.0, 1.0));
	if (in_ > -0.6 && n.y > 0.35 && nz + bit > 0.52) c = mix(c, k_ash, 0.55);
	c = mix(c, mix(k_ink, k_deep, 0.5) + c * 0.22, evening * (1.0 - smoothstep(0.2, 0.9, hearth)));   // no candle reaches the ash: what shows at night is the glow
	float glow_ = mix(0.55, 1.0, min(k_fl_ember, 1.0)) * mix(0.80, 1.0, hearth); vec3 red = k_ember * glow_, gold = mix(k_ember * 1.35, k_ember_hot, smoothstep(0.1, 0.9, hearth)) * glow_; c = mix(c, red * 0.62, smoothstep(0.35, 0.39, t)); c = mix(c, red * 1.15, smoothstep(0.43, 0.48, t)); c = mix(c, mix(red, gold, 0.6) * 1.15, smoothstep(0.52, 0.57, t)); c = mix(c, gold * 1.15, smoothstep(0.62, 0.67, t)); c = mix(c, mix(k_ember_hot, vec3(1.0), 0.45), smoothstep(0.80, 0.86, t) * smoothstep(0.2, 0.8, hearth));
	return mix(k_ink * mix(0.6, 1.0, evening), c, mix(b, 1.0, smoothstep(0.45, 0.6, t) * 0.8));
}
// The light of the hearth in the room behind, from where the fire burns: it warms what is turned to it, in three steps, throws
// the shadow of the bars over the stones and of the kettle up the wall, and is never still. Laid over the finished colour.
global uniform float k_firelight; global uniform float k_fire_far;
vec3 firelit(vec3 c, float b, vec3 at, vec3 n, vec2 fc, float high, float takes) {
	if (at.x < -2.31) { vec3 night_ = mix(k_ink, k_deep, 0.5); c = mix(c, night_ * mix(0.22, 0.62, smoothstep(0.0, 0.10, dot(c, vec3(0.34)))) + c * 0.34, evening * (1.0 - smoothstep(0.2, 0.9, hearth))); }   // the fire gone down, the room sinks with it, but no deeper than the shop's own dark
	if (at.x > -2.31 || hearth * k_firelight < 0.01) return c;
	vec3 f = vec3(-4.66, 0.52, 0.43), v = f - at; float r = length(v), leap = 1.0 + 2.2 * lean_b.y;
	float g = max(dot(n, v / r) + 0.22, 0.0) / 1.22 / (1.0 + pow(r / (0.62 * k_fire_far), 2.2)) * 1.5 * hearth * k_firelight * leap * takes;
	vec3 pot = vec3(-4.76, 0.745, 0.46); float own = distance(at, pot);
	if (own > 0.19) { float t = clamp(dot(pot - at, v) / (r * r), 0.0, 1.0); g *= mix(0.18, 1.0, smoothstep(0.10, 0.21, distance(at + v * t, pot))); }
	if (at.x > -4.49) {   // through the bars
		float t = (f.x + 0.14 - f.x) / (at.x - f.x); vec3 w = mix(vec3(f.x, 0.38, f.z + lean_b.y * 0.08), at, t); float s = abs(fract((w.z - 0.17) / 0.052) - 0.5), soft_ = 0.05 + 0.10 * clamp(r - 0.3, 0.0, 1.0);
		float behind = smoothstep(0.50 - 0.16 - soft_, 0.50 - 0.16 + soft_, s) * step(w.y, 0.47) * step(0.22, w.y); g *= 1.0 - 0.62 * behind * (1.0 - smoothstep(0.9, 1.7, r)); if (w.y < 0.22) g *= 0.35;
	}
	float px = max(high / 720.0, 1.0), sp = r2(floor(fc / px * 1.4)), e = g * (0.90 + 0.2 * sp) + (ns(fc / px * 0.45 + 31.0) - 0.5) * 0.05, w = 0.05;
	vec3 hot = k_fire * k_fire / max(max(k_fire.r, k_fire.g), max(k_fire.b, 0.1)), low = k_fire_deep * k_fire_deep / max(max(k_fire_deep.r, k_fire_deep.g), max(k_fire_deep.b, 0.1)), ember = mix(low, hot, 0.35);   // deeper than the flame itself
	float s1 = smoothstep(0.10 - w, 0.10 + w, e), s2 = smoothstep(0.27 - w, 0.27 + w, e); vec3 x = low * 0.30 * s1; x = mix(x, ember * 0.46, s2); x = mix(x, mix(hot, k_fire, 0.5) * 0.60, smoothstep(0.58 - w, 0.58 + w, e));
	x *= (0.30 + 0.70 * b) * (0.72 + 0.7 * dot(c, vec3(0.3, 0.6, 0.1)));
	c *= mix(vec3(1.0), hot / max(max(hot.r, hot.g), max(hot.b, 0.1)), 0.55 * s1 + 0.35 * s2);   // and what is cold in the shade gives way to it
	return 1.0 - (1.0 - c) * (1.0 - x);
}
// How far a place lies from the work, so that the eye is led to it.
float remote(vec3 at) { return smoothstep(0.7, 3.1, distance(at, focus)) * gloom; }
// Four plates printed one over another. Where one gives way to the next it breaks up into specks, as an aquatint does.
vec3 four(float b, float nap, float cloud, vec2 q, vec3 v, float light, float dens, float warm, float far) {
	vec2 k = floor(q * 1.5); float sp = fract(sin(dot(k, vec2(12.9898, 78.233))) * 43758.5453);
	float g = (sp - 0.5) * 0.62 + nap * 0.13 + (ns(v.xy * 0.22 + v.z * 0.19) - 0.5) * 0.34;
	float wide = ns(v.xy * 0.045 + v.z * 0.037 + 3.0), pale = smoothstep(1.35, 2.0, tone);
	float t = warm + 0.20 * pale + 0.12 * smoothstep(0.55, 1.0, light) + 0.16 * smoothstep(0.45, 0.8, wide) + step(tone > 2.0 ? 0.9 : 0.5, glow) * smoothstep(0.35, 0.8, light + b * 0.8) * 0.75;
	t -= far * 0.22 + evening * 0.10;
	float rose = smoothstep(-0.05, 0.05, t + g * 0.42 - 0.40), yel = smoothstep(-0.05, 0.05, t + g * 0.42 - 0.76), hot = smoothstep(-0.05, 0.05, t + g * 0.3 - 1.25);
	float lit_up = smoothstep(0.08, 0.85, light) * (1.0 - 0.62 * dens) * (1.0 - 0.52 * far) * (1.0 - 0.45 * evening);
	vec3 pa = mix(mix(p_dark, p_ground, 0.40), p_ground, lit_up) * (1.0 + cloud * 0.07 + nap * 0.03);
	pa = mix(pa, p_mid, rose); pa = mix(pa, p_high, yel); pa = mix(pa, mix(p_high, vec3(1.0), 0.6), hot);
	float red = smoothstep(-0.04, 0.04, t * 1.15 + g * 0.62 - 0.40) * step(0.12, tone);
	vec3 nk = mix(p_dark, p_fleck, red * 0.85 * (1.0 - 0.9 * pale)); nk = mix(nk, mix(p_fleck, p_high, 0.36), smoothstep(-0.04, 0.04, t + g * 0.4 - 0.92) * 0.8 * step(tone, 1.3) * step(0.12, tone));
	b = clamp(b + step(0.93, sp) * 0.30 * (1.0 - b), 0.0, 1.0);      // the dark plate is specked with the ground beneath it
	vec3 c = mix(nk, pa, b);
	// the grain of a film: other grains at every frame, twelve in a second, strongest in the half-lights
	vec2 fr = floor(q * 1.25) + floor(breath * 12.0) * vec2(17.13, 9.71);
	float gr = fract(sin(dot(fr, vec2(39.346, 11.135))) * 24634.63) + fract(sin(dot(fr, vec2(73.156, 52.235))) * 18634.21) - 1.0, y = dot(c, vec3(0.3, 0.6, 0.1));
	return c + gr * 0.050 * (0.35 + 2.6 * y * (1.0 - y));
}
// After two pictures by the designer (docs/workshop/designer-*.jpg): few flat colours that meet at hard, broken edges, bitten
// lines, true white, and shade as one solid shape. kind says what a thing is: 0 wood, 3 the boarded wall (its fraction is the
// candlelight that falls there), 10 a sheet (its fraction is the sheet's own lot), 20 metal, 21 boxwood, 22 old sheet lead, 23 wrought iron, 24 used type.
// Past a border of the light, softly: a thing that is carried from light to shade goes over by degrees and never flashes.
// The stones under the fire: how black they are with soot, most beneath the grate and in the joints, and trodden forward; and
// where fine ash has drifted over them.
float foul(vec3 v) { float d = length((v.xz - vec2(-226.0, -37.0)) / vec2(46.0, 62.0)); return clamp(1.15 - d + (ns(v.xz * 0.07) - 0.5) * 0.7 + (ns(v.xz * vec2(0.10, 0.35) + 20.0) - 0.5) * 0.35, 0.0, 1.0); }
float strewn(vec3 v) { float d = length((v.xz - vec2(-216.0, -37.0)) / vec2(30.0, 44.0)); return (0.35 + 0.5 * (1.0 - smoothstep(0.4, 1.5, d))) * step(v.x, -165.0) + (ns(v.xz * 0.12 + 9.0) - 0.5) * 0.75 + (ns(v.xz * 0.42 + 3.0) - 0.5) * 0.35; }
// Its tooling: the mason's strokes, slantwise across the bed and straight down the face, broken like those on a brick.
float tooled(vec3 v, vec3 n, float l) { vec2 p = abs(n.y) > 0.5 ? vec2(v.z * 0.82 + v.x * 0.57, v.x * 0.82 - v.z * 0.57) : vec2(v.y, v.z); return chipped(p * vec2(0.55, 0.9), l); }
float past(float border, float l) { return smoothstep(border - 0.045, border + 0.045, l); }
// No window reaches the boarded wall behind the press: white linen and paper sink into its gloom too, until one steps up to them.
float dusky(vec3 at, vec3 eye) { return 0.62 * (1.0 - smoothstep(-2.0, -1.0, at.x)) * step(-2.32, at.x) * (1.0 - smoothstep(2.05, 2.4, at.z)) * smoothstep(1.2, 2.4, distance(at, eye)); }
float stroke_of(vec2 q) { return ns(q * vec2(0.12, 0.5) + 60.0); }
vec3 look(float b, vec2 q, vec3 v, float light, float warm, float kind) {
	float sp = r2(floor(q * 1.4)), bite = (ns(q * 0.75 / k_bite_size) * 0.6 + r2(floor(q * 1.4 / k_bite_size)) * 0.4 - 0.5) * k_bite, rag = (ns(q * 0.45 + 31.0) - 0.5) * k_ragged;
	float big = ns(v.xy * 0.05 + v.z * 0.043 + 7.0), mid = ns(v.xy * 0.16 + v.z * 0.13 + 50.0);
	bool on_paper = kind > 9.5 && kind < 11.0, metal = kind > 19.5 && kind < 20.5, box = kind > 20.5 && kind < 21.5, sheet_lead = kind > 21.5 && kind < 22.5, wrought = kind > 22.5 && kind < 23.5, used = kind > 23.5 && kind < 24.5, boards = kind > 2.5 && kind < 4.0;
	bool thing = on_paper || metal || box || sheet_lead || wrought || used, wall = cracks > 0.05 && tone > 0.8 && !boards && !thing, pale = !metal && !box && !sheet_lead && !wrought && !used && ((tone >= 1.35 && glow < 0.4) || on_paper), shines = glow > 0.4 && tone < 2.0 && !thing;
	float fire = thing ? 0.0 : fract(kind) * k_candle, l = light + k_light + rag * 0.10 + fire * 0.30;
	bool sunny = warm > 0.12 && !thing && k_sun > 0.0; bool wooden = !thing && !pale && !wall && glow < 0.4 && (kind < 4.0 || (kind > 26.99 && kind < 28.99)); float sun_ = wooden && sunny ? smoothstep(0.12, 0.62, warm) : 0.0; sunny = sunny && !wooden && sp <= k_sun;   // on wood the sun is a wash of light with the lines seen through it, elsewhere a scatter of it
	float w0 = k_weight - k_soft, w1 = k_weight + k_soft + 0.002, cut = smoothstep(w0, w1, b + bite);
	float fk = step(1.0 - 0.28 * k_flecks, ns(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * q * vec2(0.22, 1.1))) * step(0.01, k_flecks) * 0.75, dot_ = 1.0 + (sp - 0.5) * k_speck * 1.2;
	vec3 white = mix(k_shine, k_fleck, fk);
	if (glow > 3.5) return mix(k_flame, vec3(1.0), 0.55);   // a flame is never the colour of the window
	if (shines) return mix(k_ink, white, cut);
	if (sunny) return mix(k_ink, mix(white, k_paper_a, step(1.1 - 0.41 * k_blotch, mid + rag * 0.3)), smoothstep(w0 - 0.08, w1 - 0.08, b + bite));
	vec3 c;
	if (kind > 25.99 && kind < 26.99) return ns(v.xy * 0.5 + v.z * 0.4 + wick * vec2(0.3, -1.6)) + bite * 0.2 > 0.70 ? mix(k_fire, k_fire_deep, 0.6) : k_fire;   // fire and embers
	if ((kind > 24.99 && kind < 25.99) || (kind > 28.99 && kind < 29.99)) {   // brick: a course of long sides, a course of ends, in pale mortar
		vec3 n = abs(cross(dFdx(v), dFdy(v))); vec2 p = n.y > n.x && n.y > n.z ? v.xz : n.x > n.z ? v.zy : v.xy; p.y += 198.0; p.x += 400.0 + (ns(p * 0.08) - 0.5) * 0.9; p.y += (ns(p.yx * 0.05 + 3.0) - 0.5) * 1.1;
		float row = floor(p.y / 6.0), wd = mod(row, 2.0) < 0.5 ? 22.6 : 11.3, x = p.x / wd + (mod(row, 2.0) < 0.5 ? 0.25 : 0.0), id = floor(x);
		vec2 e = vec2((0.5 - abs(fract(x) - 0.5)) * wd, (0.5 - abs(fract(p.y / 6.0) - 0.5)) * 6.0); float px = max(length(fwidth(p)), 0.001), lot = r2(vec2(id, row)), smoky = 0.0, smoke_ = smoked(v);
		float joint = 1.0 - smoothstep(0.36, 0.36 + max(px, 0.22), min(e.x, e.y) + rag * 0.4), low = l + fire * 0.4;
		vec3 a = lot < 0.40 ? mix(k_brick, k_brick_dark, 0.45) : lot < 0.72 ? k_brick : lot < 0.90 ? mix(k_brick, k_blush, 0.22) : k_brick_dark; a = mix(a, k_brick_dark, step(0.60, mid + rag * 0.4) * 0.5);
		c = mix(a, k_mortar, joint); c = mix(c, k_ink, 0.60 * step(0.80, smoky + (big - 0.5) * 0.9 + bite * 0.12) + 0.24 * step(0.42, smoky + (big - 0.5) * 0.9 + bite * 0.12));
		if (kind > 28.99) {   // a single brick, burnt as its seed says; or bare mortar
			a = seed < 0.5 ? mix(k_brick, k_brick_dark, 0.45) : seed < 1.5 ? k_brick : seed < 2.5 ? mix(k_brick, k_blush, 0.22) : k_brick_dark; bool lime = tone > 1.2 || (tone < 0.5 && seed == 0.0 && lo > 0.3); c = lime ? (mid + rag * 0.5 > 0.5 ? mix(k_mortar, k_wall_half, 0.15) : mix(k_mortar, k_brick_dark, 0.267)) : mix(a, k_ink, 0.45 * step(0.63, mid + rag * 0.4));
			if (!lime && ns(p * 0.9 + seed * 7.0) + rag * 0.4 > 0.86) c = mix(c, k_wall_half, 0.35);   // lime smeared over the edges
			c = mix(c, k_ink, (lime ? 0.5 : 1.0) * (0.50 * step(0.86, smoky + (big - 0.5) * 0.9 + bite * 0.12) + 0.20 * step(0.55, smoky + (big - 0.5) * 0.9 + bite * 0.12)));
			c = mix(c, c * (0.82 + 0.36 * r2(floor(v.zy * vec2(0.05, 0.16)) + seed)), 0.8); if (!lime && ns(v.zy * 0.55 + v.x * 0.5 + 77.0) > 0.80) c *= 0.72;   // burnt unevenly, and pitted
		}
		if (low < k_lit_at) c = mix(c, v.x < -150.0 ? mix(k_ink, sooty(), 0.7) : k_ink, low < k_half_at * 0.6 ? 0.62 : 0.34);
		if (fire + rag * 0.12 > 0.34) c = mix(c, k_fire, joint > 0.5 ? 0.6 : 0.34);
		float so = smoke_ + (sp - 0.5) * 0.10 + bite * 0.10; c = mix(c, sooty(), 0.42 * smoothstep(0.20, 0.34, so) + 0.30 * smoothstep(0.48, 0.60, so) + 0.18 * smoothstep(0.74, 0.84, so));
		return mix(mix(mix(k_ink, k_deep, step(1.0 - k_deep_much, sp) * 0.6), sooty() * 0.7, step(v.x, -197.5)), c * dot_, smoothstep(w0 - 0.10, w1 - 0.10, b + bite * 0.5));
	}
	if (kind > 29.99 && kind < 30.99) {   // hearthstone
		c = l + fire * 0.5 > 0.42 ? mix(k_wall_half, k_ash, 0.35) : l > 0.2 ? mix(k_wall_dim, k_ash, 0.25) : mix(k_wall_dim, k_ink, 0.4); if (mid + rag * 0.3 > 0.68) c = mix(c, k_ink, 0.28);
		if (fire + rag * 0.12 > 0.42) c = mix(c, k_fire, 0.16); return mix(k_ink, c * dot_, cut);
	}
	if (kind > 35.99 && kind < 36.99) {   // cast iron, blackened, worn bright where it stands out
		c = mix(mix(k_ink, sooty(), 0.6), mix(k_metal_dim, k_ink, 0.52), past(0.24, l) * 0.6 + past(0.50, l) * 0.4); if (mid + rag * 0.4 > 0.70) c = mix(c, k_brick_dark, 0.30); float up_ = raised(v); c = mix(c * 0.62, mix(c, k_metal_dim, 0.26), up_); cut = mix(cut, 1.0, up_ * 0.2); return mix(sooty() * 0.5, c * dot_, cut);
	}
	if (kind > 37.99 && kind < 38.99) {   // ash: soft, pale, with cinders in it
		c = mix(mix(k_wall_dim, k_ash, 0.5), mix(k_wall_half, k_ash, 0.45), past(0.22, l)); float ci = ns(v.xz * 0.9 + v.y); c = mix(c, k_ink, ci > 0.80 ? 0.65 : ci > 0.66 ? 0.22 : 0.0); return mix(mix(k_ink, c, 0.45), c * dot_, cut);
	}
	if (kind > 30.99 && kind < 31.99) {   // Purbeck marble: grey, clouded, full of small shells; pale veins; worn, inky, scratched by the irons
		vec2 u = v.xz + v.y * 0.7, w = u + 17.0 * vec2(ns(u * 0.050 + 3.0) - 0.5, ns(u * 0.050 + 81.0) - 0.5) + 4.5 * vec2(ns(u * 0.21 + 13.0) - 0.5, ns(u * 0.21 + 91.0) - 0.5);
		float cloud = ns(w * 0.055 + 3.0) + rag * 0.15, r1 = abs(ns(w * vec2(0.030, 0.052) + 40.0) - 0.5), r3 = abs(ns(w * vec2(0.085, 0.060) + 9.0) - 0.5), body = ns(w * 0.12 + 60.0);
		c = l > 0.46 ? mix(k_wall_half, k_ash, 0.42) : l > 0.22 ? mix(k_wall_dim, k_ash, 0.40) : mix(k_wall_dim, k_ink, 0.40);
		c = mix(c, k_ink, cloud > 0.62 ? 0.34 : cloud > 0.44 ? 0.18 : 0.04);
		float ve = max(1.0 - smoothstep(0.006 + 0.030 * body, 0.012 + 0.034 * body, r1 + rag * 0.010), 0.75 * (1.0 - smoothstep(0.004 + 0.010 * body, 0.012 + 0.012 * body, r3 + rag * 0.008)) * step(0.45, body));   // pale veins, thick and thin, that fork and die away
		if (ns(u * 0.10 + 71.0) + rag * 0.30 + bite * 0.06 > 0.98) c = mix(c, k_ink, 0.42);
		return mix(mix(mix(k_ink, c, 0.30), c * dot_, cut), (l > 0.30 ? k_wall : mix(k_wall_half, k_wall_dim, 0.5)) * dot_, ve * (l > 0.46 ? 0.62 : 0.50));
	}
	if (kind > 31.99 && kind < 32.99) {   // parchment and coarse brown paper: greasy, handled, with the ghosts of old ink
		float st = ns(v.xz * 0.075 + v.y * 0.06 + seed * 13.0) + rag * 0.35, gh = ns(v.xz * vec2(0.20, 0.9) + 9.0) * step(0.56, ns(v.xz * 0.09 + 27.0)); c = mix(k_paper_d, k_box, 0.30);
		c = mix(c, k_wood_half, st > 0.72 ? 0.46 : st > 0.52 ? 0.24 : 0.10); if (gh + bite * 0.06 > 0.62) c = mix(c, k_ink, 0.26); if (tone < 0.5) c = mix(c, k_ink, 0.40);
		c = mix(c, k_ink, 0.60 - 0.28 * past(0.20, l) - 0.32 * past(0.42, l)); return mix(k_ink, c * dot_, cut);
	}
	if (kind > 32.99 && kind < 33.99) {   // tanned leather, dark, rubbed at the edges
		c = mix(k_wood_half, k_ink, 0.72 - 0.20 * past(0.22, l) - 0.22 * past(0.46, l)); if (stroke_of(q) + rag * 0.5 + bite * 0.5 > 0.92) c = mix(c, k_ash, l > 0.4 ? 0.45 : 0.2);
		return mix(k_ink, c * dot_, cut);
	}
	if (kind > 33.99 && kind < 34.99) {   // ink: thick, black, and wet
		c = mix(k_ink, k_deep, 0.20); if (l > 0.26 && ns(v.xz * vec2(0.22, 0.75) + v.y * 0.5 + 5.0) + bite * 0.12 > 0.80) c = mix(c, k_metal, l > 0.45 ? 0.62 : 0.30); return c;
	}
	if (kind > 34.99 && kind < 35.99) {   // the sheepskin of an ink ball: pale, and black with ink from below
		float in_ = ns(vec2(atan(v.z, v.x) * 2.2 + seed * 9.0, v.y * 0.45)) * 0.7 + rag * 0.3 + bite * 0.08 + 1.05 - v.y * 0.155;
		c = mix(k_paper_d, k_ash, 0.25); c = mix(c, k_ink, 0.55 - 0.25 * past(0.24, l) - 0.26 * past(0.46, l)); c = mix(c, k_ink, in_ > 0.98 ? 0.94 : in_ > 0.74 ? 0.55 : in_ > 0.56 ? 0.22 : 0.0); return mix(k_ink, c * dot_, cut);
	}
	float shade = 0.0;
	if (metal) c = mix(k_metal_dim, k_metal, past(0.45, l));
	else if (used) c = mix(mix(k_metal_dim, k_ink, 0.12), mix(k_metal, k_metal_dim, big > 0.52 ? 0.42 : 0.12), past(0.45, l));
	else if (wrought) c = mix(k_metal_dim, k_ink, 0.75 - 0.25 * past(0.30, l) - 0.32 * past(0.62, l));
	else if (sheet_lead) {   // dull, and stained by all that has stood in it
		c = mix(mix(k_metal_dim, k_ink, 0.35), mix(k_metal, k_metal_dim, 0.55), past(0.45, l));
		float st = ns(v.xz * 0.07 + v.y * 0.05 + 11.0) + rag * 0.35 + bite * 0.10; c = mix(c, k_ink, st > 0.74 ? 0.55 : st > 0.60 ? 0.24 : 0.0);
	}
	else if (box) c = mix(mix(k_ink, k_box, 0.62), k_box, past(0.30, l));
	else if (pale) {
		float lot = fract(kind), blot = step(1.1 - 0.41 * k_blotch, mid + rag * 0.25);
		c = !on_paper ? mix(k_paper_c, k_paper_a, blot) : lot < 0.45 ? k_paper_a : lot < 0.68 ? k_paper_b : lot < 0.86 ? k_paper_c : k_paper_d;
		if (on_paper) c = mix(c, lot < 0.45 ? k_paper_d : k_paper_a, blot);
		c = mix(c, k_fleck, fk);
		c = mix(c, k_deep, 0.42 * (1.0 - (on_paper ? smoothstep(k_deep_at - 0.12, k_deep_at + 0.16, l) : past(k_deep_at + 0.02, l))));
	} else if (wall) {
		c = big + rag * 0.14 > 1.0 - 0.28 * k_stains ? k_stain : mid + rag * 0.25 > 1.1 - 0.26 * k_stains ? k_blush : k_wall;
		c = mix(c, k_fleck, fk); // full light, a little in shade, in shade: how softly one runs into the next is the look's to say, and the grain breaks it up
		float s = 0.004 + 0.26 * k_wall_soft, g = l + (sp - 0.5) * 0.35 * s + (big - 0.5) * 0.35 * s;
		c = mix(mix(k_wall_half, c, 0.12), c, smoothstep(k_wall_half_at - s, k_wall_half_at + s, g)); shade = 1.0 - smoothstep(k_wall_at - 1.5 * s, k_wall_at + s, g); c = mix(c, mix(k_wall_dim, k_wall_half, 0.65 * k_wall_soft), shade);   // and the softer, the less deep
	}
	if (thing || pale || wall) {
		if (fire + rag * 0.12 > 0.40) c = mix(c, k_flame, 0.7);
		vec3 line = wall ? mix(mix(k_ink, mix(k_ink, k_deep, step(1.0 - k_deep_much, sp)), shade), c, 0.55 * k_wall_soft) : k_ink; if (wall) cut = smoothstep(w0, w1, b + bite * (1.0 - 0.4 * k_wall_soft) + 0.25 * k_wall_soft);   // on soft plaster the lines are lighter too
		return mix(line, c * dot_, cut);
	}
	// wood: the light lines are scratched out of the dark
	float t = boards ? l + 0.04 : l, stroke = ns(q * 0.10 + 60.0) + rag * 0.5 + bite * 0.58;
	c = mix(mix(k_wood_dim, k_wood_half, past(k_half_at, t)), k_wood_lit, past(k_lit_at, t));
	if (stroke > 1.15 - 0.41 * k_veins && t > k_deep_at + 0.08) c = mix(c, k_ash, t < k_lit_at ? 0.35 : 0.85); else if (stroke < 0.40 * k_veins - 0.20 && t > k_lit_at - 0.04) c = k_gold;
	if (kind > 27.99 && kind < 28.99) { float s_ = smoothstep(134.0, 114.0, v.y) * smoothstep(74.0, 24.0, abs(v.z + 37.0)) + (mid - 0.5) * 0.8 + bite * 0.1; if (s_ > 0.62) c = mix(c, k_ink, 0.72); else if (s_ > 0.34) c = mix(c, k_ink, 0.34); }   // the beam over the fire
	if (kind > 26.99 && kind < 27.99) {   // the floor of the shop: ink dropped by the ink table, boards worn pale where people stand, nails in pairs
		vec2 w = v.xz + vec2(54.0, 60.0); float near = 1.0 - smoothstep(20.0, 95.0, length((w - vec2(-20.0, 108.0)) * vec2(1.0, 1.3)));
		float worn = max(1.0 - smoothstep(10.0, 48.0, length((w - vec2(205.0, 185.0)) * vec2(0.8, 1.3))), 1.0 - smoothstep(10.0, 52.0, length((w - vec2(70.0, 40.0)) * vec2(1.4, 0.7)))), sp2 = ns(w * 0.20 + 3.0) * 0.7 + ns(w * 0.62) * 0.3;
		if (worn + (stroke - 0.5) * 0.9 > 0.62 && t > k_half_at) c = mix(c, k_ash, 0.45);
		if (abs(v.x) < 290.0 && sp2 > 1.02 - 0.43 * near && near > 0.0) c = mix(k_ink, k_deep, 0.25);
		vec2 nl = vec2(abs(fract(w.x / 26.0) - 0.5) * 26.0 - 6.0, (fract(w.y / 74.0) - 0.5) * 74.0); if (length(nl) < 0.75) c = k_ink;
	}
	float glow_ = smoothstep(0.05, 0.62, fire + (sp - 0.5) * 0.06); glow_ *= mix(1.0, 0.5, smoothstep(0.25, 0.40, dot(c, vec3(0.3, 0.59, 0.11))));   // a candle warms the wood by and by, and never paints over it: the lines and the grain are seen through its light
	c = c * (1.0 + 1.3 * glow_) + k_flame * k_flame * mix(0.52, 0.22, smoothstep(0.02, 0.30, dot(c, vec3(0.3, 0.59, 0.11)))) * glow_;   // the darker the wood, the more it needs to show it
	c = mix(c, mix(white, clamp(c * 3.4, vec3(0.0), vec3(1.0)), 0.55) * (0.74 + 0.22 * smoothstep(0.30, 0.75, stroke)), sun_ * clamp(0.40 + 0.75 * k_sun, 0.0, 0.92));
	c = mix(k_ink, c * dot_, smoothstep(w0 + k_scratch, w1 + k_scratch, b + bite));
	vec3 dk = mix(k_ink, k_deep, step(1.0 - k_deep_much, mix(sp, clamp((big - 0.2) / 0.6, 0.0, 1.0) + bite * 0.4, k_deep_patch)));   // the deepest shade has a colour of its own
	dk = mix(dk, k_wood_dim, step(1.1 - 0.6 * k_deep_lines, sp * 0.50 + b * 0.62));
	return mix(dk, c, step(k_deep_at, t + bite * 0.12));
}
vec3 sheet(float bare, vec2 fc, vec2 vp, vec3 vo, float light, float warm, float far) {
	float px = max(vp.y / 720.0, 1.0), real = laid;
	vec3 grain3 = (texture(paper_tex, fc / (1024.0 * mix(0.62, 0.9, clamp(px - 1.0, 0.0, 1.0)))).rgb - 0.502) * 0.25;   // how far the paper is from its own mean
	float nap = clamp(dot(grain3, vec3(1.0)) * 14.0, -1.0, 1.0);      // high fibres light, hollows dark
	vec2 q = fc / px;
	float cloud = ns(q * 0.011 + 4.0) * 0.6 + ns(q * 0.037 + 9.0) * 0.4 - 0.5;
	vec3 pa = paper * mix(vec3(1.0), vec3(0.985, 0.962, 0.925), real * aged) * (1.0 + real * (grain3 * 2.1 + cloud * vec3(0.016, 0.022, 0.034)));
	float dens = 1.0 - clamp(dark(light) * 1.8, 0.0, 1.0);             // how closely the plate is cut here
	vec3 v = vo * 100.0;
	// the film the hand leaves on the copper, thicker where the cutting is close, and the oil that creeps out of it
	pa *= mix(vec3(1.0), vec3(0.90, 0.875, 0.83), real * (0.10 + 0.75 * dens) * (0.75 + 0.5 * ns(v.xy * 0.03 + v.z * 0.027)));
	// an impression is never even: here the plate was wiped a little harder
	float starve = smoothstep(0.52, 0.80, ns(v.xy * vec2(0.021, 0.027) + v.z * 0.023 + 20.0)) * real;
	// ink creeps along the fibres: the edge of a line is moved, never its middle
	float edge = bare * (1.0 - bare) * 4.0;
	float b = bare + real * edge * nap * 0.24;
	if (plates > 1.5) return look(b, q, v, light, warm, far);
	if (plates > 0.5) return four(b, nap, cloud, q, v, light, dens, warm, far);
	// the ink itself: black where it lies thick, brown where thin, broken by the highest fibres where it was starved
	float thick = 1.0 - b;
	float bald = clamp((nap - mix(0.62, 0.10, starve)) * 0.9, 0.0, 0.55) * real;
	vec3 nk = mix(ink * 0.92, mix(ink, paper, 0.30), real * clamp(0.10 + 0.22 * starve - nap * 0.05, 0.0, 1.0) * 0.55);
	nk = mix(nk, pa * 0.92, bald * (0.35 + 0.65 * starve));
	vec3 c = mix(nk, pa, clamp(b, 0.0, 1.0));
	// ink from a groove stands up from the paper: a ridge, lit from the upper left
	vec2 slope = vec2(dFdx(bare), -dFdy(bare));
	float ridge = clamp(dot(slope, vec2(-0.7071, 0.7071)), -0.5, 0.5) * smoothstep(1.2, 2.2, px * 1.4) * real;
	c *= 1.0 + ridge * mix(0.10, 0.55, thick);
	return c;
}
vec3 sheet(float bare, vec2 fc, vec2 vp, vec3 vo, float light) { return sheet(bare, fc, vp, vo, light, 0.22 * light, 0.0); }
