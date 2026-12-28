// Lines cut as Abraham Bosse cut them: one set of ruled lines that follows the form and swells with the
// shade, and above half dark a second set that stands well across it, so that both can be followed right
// through and only rows of short paper dots are left between them.
// Against moire: every line is fixed to its object, its width and soft edge are worked out in pixels,
// and every second line thins away with distance, so lines never stand closer than `gap` pixels.
uniform sampler2D lit_tex : hint_default_white, filter_linear, repeat_disable;  // r: light, g: outlines, b: 0 to 0.6 how hemmed in a place is, 1 creases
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
uniform float laid = 1.0;      // the paper itself
uniform float seed = 0.0;
uniform float wrap = 64.0;     // cm counted in one turn round a turned thing
// ways of cutting, one mixture for each material (Wood.CUT in wood.gd)
uniform float knots = 0.0;     // knots in wood: the lines part round them
uniform float breaks = 0.0;    // light lines lifted here and there, along the grain
uniform float crazed = 0.0;    // scribbled cracks, for plaster
uniform float polish = 0.0;    // a hard bare highlight, for iron
uniform float dots = 0.5;      // flicks and dots between the lines of the half-tones
uniform float twist = 0.0;     // rope: how far the lines wind round it
uniform float pieces = 18.0;   // staves in a cask, or width of a floor board in cm

float h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float ns(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
// ink cover of a line w px wide whose middle is d px away: a box one and a quarter px wide run over it
float soft(float d, float w) {
	return max(min(d + 0.62, w * 0.5) - max(d - 0.62, -w * 0.5), 0.0) / 1.24;
}
float dark(float l) { return 1.0 - exp(-1.9 * l * l * tone); }   // 0 ink to 1 paper
// What the grey picture shows round one point of the screen. All its neighbours are fetched here, once.
struct Seen {
	vec2 uv;       // the point itself
	vec2 step_;    // one pixel to the right and one along dFdy, in uv
	float light;   // a little smoothed
	float hi;      // lightest and darkest of four places three pixels away
	float lo;
	float slim;    // the lighter side of the narrower way across: high in a thin dark strip
	float edge;    // outline
	float fold;    // square crease
	float hem;     // 0 open, 1 hemmed in: where things touch
};
vec4 pic(vec2 uv) { return textureLod(lit_tex, uv, 0.0); }
Seen look(vec2 suv, vec2 vp) {
	Seen s; s.uv = suv; s.step_ = vec2(dFdx(suv.x), dFdy(suv.y));
	float px = max(vp.y / 720.0, 1.0);
	vec2 o = 0.62 / vp, r = 3.0 * px / vp;
	vec4 e = (pic(suv + o) + pic(suv - o) + pic(suv + vec2(o.x, -o.y)) + pic(suv + vec2(-o.x, o.y))) * 0.25;
	vec4 a = pic(suv + vec2(r.x, 0.0)), b = pic(suv - vec2(r.x, 0.0)), c = pic(suv + vec2(0.0, r.y)), d = pic(suv - vec2(0.0, r.y));
	s.light = e.r;
	s.hi = max(max(a.r, b.r), max(c.r, d.r)); s.lo = min(min(a.r, b.r), min(c.r, d.r));
	s.slim = max(min(a.r, b.r), min(c.r, d.r));
	s.edge = e.g; s.fold = smoothstep(0.62, 0.95, e.b);
	// the least of five, so that a crease, which is thin, is never taken for a hemmed-in place
	s.hem = clamp(min(e.b, min(min(a.b, b.b), min(c.b, d.b))) / 0.6, 0.0, 1.0);
	return s;
}
// share of ink wanted for a light l. q: ink in full light, ink in the shade, unevenness of the place; lim: least and most light
float want(float l, vec3 q, vec2 lim) {
	return mix(q.y, q.x, smoothstep(0.08, 1.0, dark(clamp(l, lim.x, lim.y)) / open_at)) + q.z - glow;
}
// what of it falls to one set: up to `cross_from` the first does all by swelling; past it the second takes most of the rest
// swap: near the edge of a shadow, and in a narrow one, the set that runs along it leads, whichever that is.
float part(float d, int set, float swap) {
	if (!crossed) return d;
	float k0 = min(d, cross_from + (d - cross_from) * 0.24);
	float k1 = d > cross_from ? 1.0 - (1.0 - d) / (1.0 - k0) : d - cross_from;
	return set == 0 ? mix(k0, k1, swap) : mix(k1, k0, swap);
}
// The ink for one line at one place: what is wanted at the line's own middle, or, if the shade begins a little
// further on along it, a point drawn out from there. So a shadow ends as he ends it: lines beside its edge are
// whole, lines across it run out, each at a length of its own. A line never reaches over an outline.
float drawn(vec2 at, vec2 way, vec2 thick, vec3 q, vec2 lim, int set, float swap) {
	float k = part(want(pic(at).r, q, lim), set, swap), best = k;
	vec2 open_ = vec2(1.0);
	for (int j = 1; j < 9; j++) {
		if (j == 4 && (set == 1 || k > 0.08)) break;
		vec4 f = pic(at + way * float(j)), g = pic(at - way * float(j));
		// it must be dark a little further on too: a cord's thin shadow draws out no points
		vec2 both = max(vec2(f.r, g.r), vec2(pic(at + way * float(j) + thick).r, pic(at - way * float(j) - thick).r));
		open_ *= 1.0 - smoothstep(vec2(0.0), vec2(0.14), vec2(f.g, g.g));
		vec2 d = vec2(want(both.x, q, lim), want(both.y, q, lim));
		// after the point, on bare paper, the first set runs on thin for a while, as his wall lines do, and is lost
		if (j < 4) d = vec2(part(d.x, set, swap), part(d.y, set, swap)) * (1.0 - float(j) * 0.29);
		else d = min(d - 0.4, vec2(0.17 - 0.028 * float(j - 4)));
		d = mix(vec2(k), d, open_);
		best = max(best, max(d.x, d.y));
	}
	return best;
}
// One set of lines. c runs across them in cm, g is its slope on the screen (cm to a pixel), m the least px between lines.
float cuts(float c, float along, float wa, vec2 g, int set, vec3 q, vec2 lim, vec2 suv, vec2 step_, float m, float swap) {
	float w = max(length(g), 1e-7);
	float l = log2(1.0 / (w * m * 0.8));
	float base = floor(l), fr = l - base, f = exp2(base);
	float s = m * 0.8 * exp2(fr);                       // px between the finest lines, m*0.8 to m*1.6
	float half_in = smoothstep(0.322, 0.60, fr);       // the in-between lines come only when s has passed m
	float pitch = 2.0 * s / (1.0 + half_in);
	float mid = hand * (1.0 - smoothstep(0.5, 1.6, wa));
	float u = c * f, cover = 0.0;
	float near = floor(u + 0.5), lot = h2(vec2(near / f, 17.0));
	vec2 dir = g / w;
	vec2 at = suv + dir * clamp((near - u) * s, -s, s) * step_;
	vec2 way = vec2(-dir.y, dir.x) * step_ * s;
	float k = drawn(at, way * mix(0.12, 0.42, lot * lot), way * 1.3, q, lim, set, swap);
	if (k < -0.02) return 0.0;
	float few = 1.0 - smoothstep(0.35, 0.75, k * pitch); // too light for every line: leave out each second one, whole
	// the nearest lasting line and the nearest in-between one; each keeps its place and its lot at every distance
	for (int n = 0; n < 2; n++) {
		float i = n == 0 ? floor(u * 0.5 + 0.5) * 2.0 : floor(u * 0.5) * 2.0 + 1.0;
		float id = floor(h2(vec2(i / f, 5.0)) * 977.0);
		// the hand's life: a long slow waver, a little more or less weight. It rests where it would be finer than the screen
		float slow = ns(vec2(along * 0.045 + id, id)) - 0.5, quick = ns(vec2(along * 0.31 + id * 1.7, id + 31.0)) - 0.5;
		float off = m / s * (mid * (slow * 0.34 + quick * 0.09) + hand * (h2(vec2(id, 9.0)) - 0.5) * 0.14);
		float kk = k + (h2(vec2(id, 3.0)) - 0.5) * 0.10 * hand + quick * 0.07 * mid;       // no two lines end at quite the same place
		kk -= breaks * mid * smoothstep(0.60, 0.78, slow + quick * 0.5 + 0.5) * (1.0 - smoothstep(0.28, 0.42, k));
		float mine = 1.0 - few * (n == 1 ? 1.0 : (1.0 - half_in) * step(1.5, mod(i + 0.5, 4.0)));
		if (n == 1) {
			float late = 0.322 + 0.12 * h2(vec2(i / f, 11.0));  // an in-between line starts at its own place, drawn out to a point
			mine *= mix(smoothstep(late, late + 0.16, fr), half_in, smoothstep(0.3, 0.5, k));
			if (set == 0 && dots > 0.0) {
				// before that it shows, in the half-tones, as a few flicks and dots: they belong to the line, and grow into it
				float cell = along * f * 0.42 + id, j = floor(cell), lot2 = h2(vec2(j, id + 3.0));
				float tone_ = smoothstep(0.16, 0.26, k) * (1.0 - smoothstep(0.46, 0.54, k));
				float long_ = mix(0.10, 0.46, smoothstep(0.26, 0.44, k) * h2(vec2(j, id + 7.0)));
				float there = step(lot2, dots * smoothstep(0.35, 0.65, ns(vec2(along * 0.05 + id * 0.13, c * 0.09))));
				float flick = there * tone_ * smoothstep(0.02, 0.20, fr) * (1.0 - smoothstep(long_ * 0.3, long_, abs(cell - j - 0.5)));
				mine = max(mine, flick * 0.75);
			}
		}
		// a light line is thin, never grey; a heavy one always leaves a thread of paper; each ends in a point
		float we = clamp(kk * pitch * (1.0 + mid * (slow * 0.30 + quick * 0.24)), 1.15, max(pitch - 0.9, 1.15));
		we *= mine * clamp(kk / 0.05, 0.0, 1.0);
		we *= smoothstep(0.2, 0.75, we);                          // the point is black to its very end
		cover += soft(abs(u - i - off) * s, we);
	}
	return min(cover, 1.0);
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
// 1 = bare paper, 0 = ink. vo in metres, nl from facing(), uv in cm where a thing has it, vp the screen, z the depth of the
// point, e from look(), lim the least and the most light it may have
float engrave(vec3 vo, vec3 no, float nl, vec2 uv, vec2 vp, float z, Seen e, vec2 lim) {
	vec3 an = abs(no) * vec3(1.0, 1.04, 1.02), v = vo * 100.0;
	float px = max(vp.y / 720.0, 1.0), m = max(gap * px, 2.9) * loose;   // never closer than the screen can truly show
	// The run of tones. In the light: `lo`, and `side` as a face turns away. In the shade: a face that is turned from the
	// candle is one set of thick lines, a shadow thrown on a thing is lightly crossed, and where things touch the
	// crossing closes up. The far side of a round thing gets a little light back from the room.
	float away = 1.0 - smoothstep(-0.30, 0.20, nl);
	vec3 q;
	q.x = min(lo + side * (1.0 - smoothstep(-0.15, 0.96, nl)), deep) - polish * smoothstep(0.86, 0.96, nl) + 0.10 * e.hem * step(0.0, lo);
	q.y = clamp(deep - 0.14 - 0.12 * away + 0.32 * e.hem, min(lo, deep), 0.93);
	if (grain == 4 || grain == 5 || grain == 7) { float back = smoothstep(-0.35, -0.85, nl); q.x -= 0.14 * side * back; q.y -= 0.08 * back; }
	q.z = hand * (ns(v.xy * 0.021 + v.z * 0.017 + seed) - 0.5) * smoke;
	float t = dark(clamp(e.light, lim.x, lim.y)), joint = 0.0, shift = 0.0;
	bool worn = grain < 3 && uv.x > 5.0;
	if (worn) q -= vec3(0.62, 0.50, 0.0);       // the worn edge of a timber is left to catch the light
	vec2 p, d0 = vec2(1.0, 0.0), d1 = vec2(cos(turn), sin(turn)), gx, gy;
	bool round_ = grain == 4 || grain == 5;
	if (round_ && (arcs || an.y < 0.85)) {
		float r2 = max(dot(v.xz, v.xz), 1e-4), kk = wrap / 6.2831853;
		p = vec2(arcs ? uv.x : v.y, atan(v.z, v.x) * kk);
		vec3 vx = dFdx(v), vy = dFdy(v);
		gx = vec2(dFdx(p.x), (v.x * vx.z - v.z * vx.x) / r2 * kk);
		gy = vec2(dFdy(p.x), (v.x * vy.z - v.z * vy.x) / r2 * kk);
		d0 = axial ? vec2(0.0, 1.0) : vec2(1.0, 0.0); d1 = d0.yx;
		if (grain == 5) {   // a joint between staves is one of the same lines, cut deeper
			float st = wrap / pieces, w = max(length(vec2(gx.y, gy.y)), 1e-6), r = p.y / st;
			q.z += hand * (h2(vec2(floor(r), 5.0)) - 0.5) * 0.14;
			joint = soft(abs(r - floor(r + 0.5)) * st / w, 1.3 * px) * smoothstep(5.0, 11.0, st / w / px);
		}
	} else {
		int face = (an.x > an.y && an.x > an.z) ? 0 : (an.y > an.z ? 1 : 2);
		p = grain == 7 ? uv : (face == 0 ? v.zy : (face == 1 ? v.xz : v.xy));
		if (grain == 6) {
			float w = max(length(vec2(dFdx(p.x), dFdy(p.x))), 1e-6), wz = max(length(vec2(dFdx(p.y), dFdy(p.y))), 1e-6);
			float r = p.x / pieces, id = floor(r);
			joint = soft(abs(r - floor(r + 0.5)) * pieces / w, 1.1 * px) * smoothstep(6.0, 14.0, pieces / w / px);
			float len = 190.0, n = (p.y + h2(vec2(id, 7.0)) * len) / len;
			joint = max(joint, soft(abs(n - floor(n + 0.5)) * len / wz, 1.1 * px) * smoothstep(6.0, 14.0, pieces / w / px));
			q.z += (h2(vec2(id, 3.0)) - 0.5) * 0.12;
			shift = hand * ((h2(vec2(id, 21.0)) - 0.5) * 9.0 + p.y * (h2(vec2(id, 23.0)) - 0.5) * 0.05);   // every board is cut by itself
		} else if (grain == 7) { d0 = vec2(twist, 1.0); d1 = vec2(sin(turn), cos(turn)); }
		else if (grain == 3) { d0 = vec2(sin(ang), cos(ang)); d1 = vec2(sin(ang + turn), cos(ang + turn)); }
		else if (grain < 3 && grain != face && ((face == 0 && grain == 2) || (face != 0 && grain == 0))) { d0 = d0.yx; d1 = d1.yx; }
		gx = dFdx(p); gy = dFdy(p);
	}
	float wa = max(length(gx), length(gy)), close = 1.0 - smoothstep(0.35, 0.9, wa * px);   // 1 where a centimetre can still be seen
	if (cracks > 0.0) q.z += cracks * smoothstep(0.90, 0.96, ns(p * vec2(0.13, 0.36) + seed)) * (1.0 - smoothstep(0.4, 1.2, length(gx)));
	if (crazed > 0.0) {   // a crack wanders where two slow swells of the wall are level, and only in some places
		vec2 r = p + seed * 7.0;
		float n = ns(r * vec2(0.031, 0.024)) + 0.22 * ns(r * 0.13 + 7.0) + 0.05 * ns(r * 0.47 + 3.0) - 0.635;
		float some = smoothstep(0.70, 0.84, ns(r * 0.017 + 40.0)) * crazed;
		float thick = some * mix(0.7, 1.5, ns(r * 0.21)) * px * (1.0 - smoothstep(0.5, 1.0, wa * px));
		joint = max(joint, soft(abs(n) / max(length(vec2(dFdx(n), dFdy(n))), 1e-6), thick) * smoothstep(0.3, 0.8, thick));
	}
	// the lines bend a little with the grain, slowly enough that the spacing barely changes
	float bow = round_ || grain == 7 ? 0.0 : wob * (sin(dot(v, vec3(0.031, 0.043, 0.036)) + seed) * 1.5 + sin(dot(v, vec3(0.074, -0.061, 0.069)) + 1.7 * seed) * 0.4);
	float a0 = dot(p, vec2(-d0.y, d0.x)), a1 = dot(p, vec2(-d1.y, d1.x));
	if (knots > 0.0 && (grain < 3 || grain == 6) && !worn) {
		// one in some of the cells along a piece: the grain opens like an eye, with a dark heart in it
		float len = 47.0, row = grain == 6 ? floor(p.x / pieces) : 0.0, id = floor(a0 / len + 0.37);
		vec2 lot = vec2(h2(vec2(id + seed, row + 3.0)), h2(vec2(id + 11.0, row + seed + 5.0)));
		float r = mix(0.9, 1.7, lot.y), c = dot(p, d0) - (grain == 6 ? (row + 0.3 + 0.4 * lot.x) * pieces : (lot.x - 0.5) * 4.0);
		float a = a0 - (id - 0.37 + 0.3 + 0.4 * lot.y) * len, far = (a * a * 0.16 + c * c) / (r * r);
		float on = step(fract(lot.x * 7.0 + lot.y * 3.0), knots) * close;
		bow -= on * c / (1.0 + far) * smoothstep(40.0, 12.0, far);
		float n = sqrt(a * a * 0.45 + c * c) / r, wn = wa / r;
		joint = max(joint, on * max(1.0 - smoothstep(0.26 - wn, 0.26 + wn, n), soft(abs(n - 0.62) / wn, 1.0 * px) * smoothstep(-0.3, 0.1, c + a * 0.3)));
	}
	float way = bow + (round_ || grain == 7 ? 0.0 : seed * 3.7 + shift);
	vec2 b0 = vec2(dFdx(bow), dFdy(bow));
	vec2 g0 = vec2(dot(gx, d0), dot(gy, d0)), g1 = vec2(dot(gx, d1), dot(gy, d1));
	if (length(b0) < 0.7 * min(length(g0), length(g1))) { g0 += b0; g1 += b0; }
	float d = want(e.light, q, lim), swap = 0.0;
	if (crossed) {   // which of the two sets runs across the nearest edge of a shadow?
		vec2 r0 = vec2(-g0.y, g0.x) / max(length(g0), 1e-7) * e.step_ * m, r1 = vec2(-g1.y, g1.x) / max(length(g1), 1e-7) * e.step_ * m;
		vec2 o = vec2(0.0);
		for (int j = 1; j < 4; j++) {
			float n = float(j) * 0.7;
			o.x += max(abs(want(pic(e.uv + r0 * n).r, q, lim) - d), abs(want(pic(e.uv - r0 * n).r, q, lim) - d));
			o.y += max(abs(want(pic(e.uv + r1 * n).r, q, lim) - d), abs(want(pic(e.uv - r1 * n).r, q, lim) - d));
		}
		swap = clamp((o.x - o.y * 1.3) * 0.9, 0.0, 0.85);
	}
	float cover = cuts(dot(p, d0) + way, a0, wa, g0, 0, q, lim, e.uv, e.step_, m, swap);
	if (crossed) cover = max(cover, cuts(dot(p, d1) + way, a1, wa, g1, 1, q, lim, e.uv, e.step_, m, swap));
	// a shadow too thin to hold lines, as of a cord, is one stroke
	float slim = want(e.slim, q, lim);
	cover = max(cover, smoothstep(0.45, 0.58, d) * smoothstep(0.16, 0.30, d - slim) * (1.0 - smoothstep(0.02, 0.2, e.edge)));
	float bare = 1.0 - cover;
	// where the depth runs away faster than lines can be ruled, bare paper or solid ink
	float run = length(vec2(dFdx(z), dFdy(z))) / max(abs(z), 1e-4) * m;
	bare = mix(bare, 1.0 - smoothstep(0.50, 0.60, d), smoothstep(0.10, 0.20, run));
	bare *= smoothstep(solid_at * 0.5, solid_at, t + glow);
	return bare * (1.0 - joint);
}
// contours over everything: one thin stroke, 1 px towards the light and 1.5 px away from it. Between two
// planes that both carry lines there is none, the change of hatch makes the edge. Between two dark things
// there is a thread of bare paper instead, so that they part.
float contour(float bare, Seen e) {
	if (max(e.edge, e.fold) < 0.02) return bare;
	float tm = dark(e.hi), tl = dark(e.lo);
	float shade = 1.0 - smoothstep(0.08, 0.45, tl), meet = smoothstep(0.10, 0.28, tm - tl);
	float line = smoothstep(mix(0.17, 0.08, shade), mix(0.64, 0.66, shade), e.edge) * mix(0.86, 1.0, shade);
	float fold = smoothstep(0.40, 0.90, e.fold) * 0.8 * (1.0 - meet) * (1.0 - shade) * (1.0 - smoothstep(0.05, 0.25, lo + side));
	float both = 1.0 - smoothstep(0.16, 0.30, tm);
	return mix(bare * (1.0 - max(line * (1.0 - both), fold)), 1.0, both * smoothstep(0.10, 0.45, e.edge));
}
// The impression: damp paper pressed into the grooves of a wiped copper plate.
// The paper keeps its place on the screen; whatever belongs to the ink goes with the thing that is drawn.
vec3 sheet(float bare, vec2 fc, vec2 vp, vec3 vo, float light) {
	float px = max(vp.y / 720.0, 1.0), real = laid;
	vec3 grain3 = (texture(paper_tex, fc / (1024.0 * mix(0.62, 0.9, clamp(px - 1.0, 0.0, 1.0)))).rgb - 0.502) * 0.25;   // how far the paper is from its own mean
	float nap = clamp(dot(grain3, vec3(1.0)) * 14.0, -1.0, 1.0);      // high fibres light, hollows dark
	vec2 q = fc / px;
	float cloud = ns(q * 0.011 + 4.0) * 0.6 + ns(q * 0.037 + 9.0) * 0.4 - 0.5;
	vec3 pa = paper * mix(vec3(1.0), vec3(0.985, 0.962, 0.925), real) * (1.0 + real * (grain3 * 2.1 + cloud * vec3(0.016, 0.022, 0.034)));
	float dens = 1.0 - clamp(dark(light) * 1.8, 0.0, 1.0);             // how closely the plate is cut here
	vec3 v = vo * 100.0;
	// the film the hand leaves on the copper, thicker where the cutting is close, and the oil that creeps out of it
	pa *= mix(vec3(1.0), vec3(0.90, 0.875, 0.83), real * (0.10 + 0.75 * dens) * (0.75 + 0.5 * ns(v.xy * 0.03 + v.z * 0.027)));
	// an impression is never even: here the plate was wiped a little harder
	float starve = smoothstep(0.52, 0.80, ns(v.xy * vec2(0.021, 0.027) + v.z * 0.023 + 20.0)) * real;
	// ink creeps along the fibres: the edge of a line is moved, never its middle
	float edge = bare * (1.0 - bare) * 4.0;
	float b = bare + real * edge * nap * 0.24;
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
