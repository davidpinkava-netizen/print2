// Lines cut as Abraham Bosse cut them: one set of ruled lines that follows the form and swells with the
// shade, and above half dark a second set that stands well across it, so that both can be followed right
// through and only rows of short paper dots are left between them.
// Against moire: every line is fixed to its object, its width and soft edge are worked out in pixels,
// and every second line thins away with distance, so lines never stand closer than `gap` pixels.
uniform sampler2D lit_tex : hint_default_white, filter_linear, repeat_disable;  // r: light, g: outlines, b: creases
global uniform float plates;   // 0: brown ink on old paper. 1: four plates, dark, blue-grey, rose and yellow
global uniform vec3 p_dark; global uniform vec3 p_ground; global uniform vec3 p_mid; global uniform vec3 p_high; global uniform vec3 p_fleck;   // the week's inks, see inks.gd
global uniform float breath;   // seconds, for the flames
global uniform float candles;  // 1: all are lit, 0: only the one on the stone
global uniform vec3 focus;     // where the work is
global uniform float gloom;    // how far the rest of the room sinks into the dark
global uniform float evening;  // 0 by day, 1 at night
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
float engrave(vec3 vo, vec3 no, float nl, vec2 uv, float light, vec2 vp, float z) {
	vec3 an = abs(no) * vec3(1.0, 1.04, 1.02), v = vo * 100.0;
	float px = max(vp.y / 720.0, 1.0), m = max(gap * px, 2.0) * loose;   // never closer than the screen can truly show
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
	float way = bow + (round_ || grain == 7 ? 0.0 : seed * 3.7 + shift);
	float c0 = dot(p, d0) + way, c1 = dot(p, d1) + way;
	float a0 = dot(p, vec2(-d0.y, d0.x)), a1 = dot(p, vec2(-d1.y, d1.x));
	vec2 b0 = vec2(dFdx(bow), dFdy(bow));
	float wa = max(length(gx), length(gy));
	float w0 = length(vec2(dot(gx, d0), dot(gy, d0)) + b0), w1 = length(vec2(dot(gx, d1), dot(gy, d1)) + b0);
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
const vec3 CANDLES[5] = vec3[5](vec3(-0.49, 1.51, 0.24), vec3(1.80, 1.11, -0.72), vec3(1.96, 0.93, 0.90), vec3(-0.62, 0.855, 1.52), vec3(0.60, 0.95, 2.62));
float heat(vec3 at, float l) {
	if (plates > 1.5) return 0.0;
	float h = 0.0;
	for (int i = 0; i < 5; i++) {
		float n = float(i) * 2.1, r = 1.0 + 0.055 * sin(breath * 1.3 + n) + 0.035 * sin(breath * 3.1 + n * 1.7) + 0.02 * sin(breath * 7.9 + n * 3.0);
		float d = distance(at, CANDLES[i]) / r; h += (exp(-d * d * 7.0) * 0.75 + exp(-d * 1.9) * 0.34) * (i == 2 ? 1.0 : candles);
	}
	return h * smoothstep(0.02, 0.45, l);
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
// On trial, after two pictures by the designer (docs/workshop/designer-*.jpg): plates 2 is the blue one, 3 the red.
// Few flat colours that meet at hard, broken edges; bitten lines; true white, and shade as one solid shape.
float r2(vec2 k) { return fract(sin(dot(k, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 trial(float b, float nap, vec2 q, vec3 v, float light, float warm, float far) {
	if (plates > 8.5) return vec3(light, warm, b);   // for looking at what comes in
	float sp = r2(floor(q * 1.4)), bite = ns(q * 0.75) * 0.6 + sp * 0.4 - 0.5, rag = ns(q * 0.45 + 31.0) - 0.5;
	float big = ns(v.xy * 0.05 + v.z * 0.043 + 7.0), mid = ns(v.xy * 0.16 + v.z * 0.13 + 50.0);
	bool boards = far > 2.0 && far < 5.0, wall = cracks > 0.05 && tone > 0.8 && !boards, sheet_ = far > 5.0, pale = (tone >= 1.35 && glow < 0.4) || sheet_, shine = glow > 0.4 && tone < 2.0;
	float l = light + rag * 0.10;
	bool sunny = warm > 0.12 && !sheet_;
	if (plates < 2.5) {
		vec3 white = vec3(0.976, 0.984, 0.984), slate = vec3(0.500, 0.585, 0.655), navy = vec3(0.024, 0.098, 0.184), ultra = vec3(0.035, 0.150, 0.520);
		float fleck = ns(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * q * vec2(0.22, 1.1));
		white = mix(white, vec3(0.80, 0.85, 0.88), step(0.80, fleck) * 0.7);
		b = smoothstep(0.32, 0.64, b + bite * 0.62);
		if (shine || sunny) return mix(navy, white, b);
		if (pale) return mix(navy, l > 0.40 ? white : slate, b);
		if (wall) return mix(l > 0.44 ? navy : ultra, l > 0.44 ? white : slate, b);
		float t = boards ? l + 0.02 : l;
		if (t > 0.69) return mix(navy, white, b);
		if (t > 0.40) return mix(navy, slate * (0.92 + 0.16 * sp), b);
		return mix(mix(navy, ultra, step(0.22, sp)), slate, step(0.74, sp * 0.50 + b * 0.62));    // the deepest shade is the bluest
	}
	vec3 soot = vec3(0.066, 0.058, 0.050), oakd = vec3(0.255, 0.110, 0.100), oakm = vec3(0.440, 0.215, 0.195), oakl = vec3(0.690, 0.430, 0.370), ash = vec3(0.50, 0.44, 0.44);
	vec3 lilac = vec3(0.775, 0.725, 0.735), khaki = vec3(0.730, 0.690, 0.520), pink = vec3(0.900, 0.765, 0.765), peach = vec3(0.900, 0.670, 0.470), cream = vec3(0.975, 0.950, 0.870);
	if (shine) return mix(soot, vec3(0.99, 0.985, 0.95), smoothstep(0.3, 0.6, b + bite * 0.4));
	if (pale) {
		float lot = fract(far);
		vec3 c = !sheet_ ? (mid + rag * 0.3 > 0.66 ? pink : cream) : lot < 0.45 ? pink : lot < 0.68 ? peach : lot < 0.86 ? cream : lilac;
		if (sheet_) c = mix(c, lot < 0.45 ? lilac : pink, step(0.69, mid + rag * 0.22));
		if (l < 0.42) c *= vec3(0.62, 0.55, 0.55);
		return mix(soot, c, smoothstep(0.30, 0.62, b + bite * 0.35));
	}
	if (wall) {
		vec3 c = big + rag * 0.14 > 0.72 ? khaki : mid + rag * 0.25 > 0.84 ? pink : lilac;
		if (sunny) c = cream; else if (l < 0.46) c = oakd;
		return mix(soot, c, smoothstep(0.40, 0.66, b + bite * 0.45));
	}
	if (sunny) return mix(soot, mid + rag * 0.3 > 0.68 ? pink : cream, smoothstep(0.3, 0.55, b + bite * 0.4));
	// oak: the light lines are scratched out of the black, in red-brown, with ashen and peach-coloured strokes among them
	float t = boards ? l + 0.05 : l, stroke = ns(q * vec2(0.10, 0.10) + 60.0) + rag * 0.5 + bite * 0.35;
	vec3 c = t < 0.62 ? oakd : t < 0.74 ? oakm : oakl;
	if (stroke > 0.74 && t > 0.48) c = t < 0.72 ? ash * 0.62 : ash;
	else if (stroke < 0.20 && t > 0.70) c = peach * 0.9;
	soot = mix(soot, vec3(0.070, 0.066, 0.150), step(0.72, big + bite * 0.25) * step(t, 0.30));   // a breath of indigo in the deepest shade
	return mix(soot, c, smoothstep(0.50, 0.74, b + bite * 0.60) * smoothstep(0.30, 0.48, t + bite * 0.12));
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
	if (plates > 1.5) return trial(b, nap, q, v, light, warm, far);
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
