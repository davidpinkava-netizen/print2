// Lines cut as Abraham Bosse cut them: single ruled lines that swell with the shade, a second set
// crossing at a narrow angle to make lozenges, a third only in the deepest shade.
// Against moire: every line is fixed to its object, its width and soft edge are worked out in pixels,
// and every second line thins away with distance, so lines never stand closer than `gap` pixels.
uniform sampler2D lit_tex : hint_default_white, filter_linear, repeat_disable;  // r: light, g: contours, b: blackness beside a contour
uniform vec3 ink : source_color = vec3(0.2, 0.188, 0.173);
uniform vec3 paper : source_color = vec3(0.941, 0.922, 0.882);
uniform float tone = 1.0;
uniform float gap = 5.0;       // least px between neighbouring lines at 720 high
uniform float ang = 0.0;       // turn of the first lines on flat, grainless things
uniform float wob = 0.35;      // unsteadiness of the hand
uniform float glow = 0.0;
uniform int grain = 3;         // 0 1 2: lines run along x y z; 3: by ang; 4: rings round y; 5: rings and staves; 6: floor boards along z
uniform float open_at = 0.60;  // lighter than this is bare paper
uniform float cross_at = 0.40; // darker than this takes the second lines
uniform float third_at = 0.055; // and the third
uniform float solid_at = 0.025; // solid ink
uniform bool crossed = false;  // false: one set of lines that only swells (Bosse's workshops of 1642); true: lozenges (the shepherd)
uniform float single_at = 1.0; // with one set: where bare paper begins. Above 1 nothing is ever quite bare
uniform float seed = 0.0;
uniform float wrap = 64.0;     // cm that the crossing line climbs in one turn round a turned thing
uniform float pieces = 18.0;   // staves in a cask, or width of a floor board in cm
const float CROSS = 0.62;      // angle between first and second lines, radians
// share of ink where each set begins, and in the deepest shade
const vec2 SINGLE = vec2(0.12, 0.90);
const vec2 FIRST = vec2(0.115, 0.50);
const vec2 SECOND = vec2(0.10, 0.46);
const vec2 THIRD = vec2(0.12, 0.36);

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
float dark(float l) { return 1.0 - exp(-1.9 * l * l * tone) + glow; }   // 0 ink to 1 paper
const float SWELL = 1.7;       // above 1 the single set keeps thin in the lights and swells late
float grade(float t, float from, vec2 share) {
	float d = clamp((from - t) / (from - solid_at), 0.0, 1.0);
	return t > from ? 0.0 : mix(share.x, share.y, crossed ? d : pow(d, SWELL));
}
// One set of lines. c runs across them in cm, w is cm to a pixel, t the light, m the least px between lines.
// The set starts where the light falls below `from` and swells from share.x to share.y of ink.
float cuts(float c, float w, float t, float from, vec2 share, float m) {
	if (t > from + 0.02) return 0.0;
	float l = log2(1.0 / (max(w, 1e-7) * m * 0.8));
	float lo = floor(l), fr = l - lo, f = exp2(lo);
	float s = m * 0.8 * exp2(fr);                       // px between the finest lines, m*0.8 to m*1.6
	float half_in = smoothstep(0.322, 0.80, fr);       // the in-between lines come only when s has passed m
	float u = c * f, cover = 0.0;
	// the nearest lasting line and the nearest in-between one; each keeps its place and its lot at every distance
	for (int n = 0; n < 2; n++) {
		float i = n == 0 ? floor(u * 0.5 + 0.5) * 2.0 : floor(u * 0.5) * 2.0 + 1.0;
		float tt = t + (h2(vec2(i / f, 3.0)) - 0.5) * 0.04;    // not every line ends at the same place
		float k = grade(tt, from, share), mine = 1.0;
		if (n == 1) {
			float late = 0.322 + 0.26 * h2(vec2(i / f, 11.0));  // an in-between line starts at its own place, drawn out to a point
			mine = mix(smoothstep(late, late + 0.22, fr), half_in, smoothstep(0.3, 0.5, k));
		}
		float we = max(k * 2.0 * s / (1.0 + half_in), m * 0.23) * mine;
		we *= clamp((from - tt) / 0.025, 0.0, 1.0);             // and each ends in a point
		// where only a thread of paper would be left, close it
		float left = s * 2.0 / (1.0 + half_in) - we;
		if (n == 0) we += (crossed ? 1.0 - smoothstep(0.5, 1.3, left) : 1.0 - smoothstep(0.1, 0.4, left)) * 2.0;
		cover += soft(abs(u - i) * s, we) * smoothstep(0.65, 1.0, we);
	}
	return min(cover, 1.0);
}
// light, taken a little wide so that the edges of shadows are not ragged
float lit(vec2 suv, vec2 vp) {
	vec2 a = vec2(0.6, 1.5) * max(vp.y / 720.0, 1.0) / vp, b = vec2(1.5, -0.6) * max(vp.y / 720.0, 1.0) / vp;
	return (texture(lit_tex, suv + a).r + texture(lit_tex, suv - a).r + texture(lit_tex, suv + b).r + texture(lit_tex, suv - b).r) * 0.25;
}
// 1 = bare paper, 0 = ink. vo in metres, uv and vp the screen, z the depth of the point
float engrave(vec3 vo, vec3 no, float light, vec2 vp, float z) {
	vec3 an = abs(no), v = vo * 100.0;
	float px = max(vp.y / 720.0, 1.0), m = gap * px;
	float t = dark(light);
	vec2 p, d0 = vec2(1.0, 0.0), d1 = vec2(cos(CROSS), sin(CROSS)), d2 = vec2(cos(CROSS), -sin(CROSS));
	vec2 gx, gy;
	float joint = 0.0;
	if (grain >= 4 && grain <= 5 && an.y < 0.85) {
		float r2 = max(dot(v.xz, v.xz), 1e-4), kk = wrap / 6.2831853;
		p = vec2(v.y, atan(v.z, v.x) * kk);
		vec3 vx = dFdx(v), vy = dFdy(v);
		gx = vec2(vx.y, (v.x * vx.z - v.z * vx.x) / r2 * kk);
		gy = vec2(vy.y, (v.x * vy.z - v.z * vy.x) / r2 * kk);
		d1 = vec2(1.0, 1.0); d2 = vec2(1.0, -1.0);
		if (grain == 5) {
			float st = wrap / pieces, w = max(length(vec2(gx.y, gy.y)), 1e-6), q = p.y / st;
			joint = soft(abs(q - floor(q + 0.5)) * st / w, 1.15 * px) * smoothstep(5.0, 11.0, st / w / px);
		}
	} else {
		int face = (an.x > an.y && an.x > an.z) ? 0 : (an.y > an.z ? 1 : 2);
		p = face == 0 ? v.zy : (face == 1 ? v.xz : v.xy);
		if (grain == 6) {
			float w = max(length(vec2(dFdx(p.x), dFdy(p.x))), 1e-6), wz = max(length(vec2(dFdx(p.y), dFdy(p.y))), 1e-6);
			float q = p.x / pieces, id = floor(q);
			joint = soft(abs(q - floor(q + 0.5)) * pieces / w, 1.2 * px) * smoothstep(6.0, 14.0, pieces / w / px);
			float len = 190.0, e = (p.y + h2(vec2(id, 7.0)) * len) / len;
			joint = max(joint, soft(abs(e - floor(e + 0.5)) * len / wz, 1.2 * px) * smoothstep(6.0, 14.0, pieces / w / px));
			t *= 0.92 + 0.16 * h2(vec2(id, 3.0));
		} else if (grain == 3) { float a = ang; d0 = vec2(sin(a), cos(a)); d1 = vec2(sin(a + CROSS), cos(a + CROSS)); d2 = vec2(sin(a - CROSS), cos(a - CROSS)); }
		else if (grain == face) { d0 = vec2(0.6, 0.8); d1 = vec2(0.02, 1.0); d2 = vec2(1.0, 0.02); }  // end grain
		else if (grain < 3 && ((face == 0 && grain == 2) || (face != 0 && grain == 0))) { d0 = d0.yx; d1 = d1.yx; d2 = d2.yx; }
		gx = dFdx(p); gy = dFdy(p);
	}
	if (!crossed && grain == 5 && an.y < 0.85) d0 = vec2(0.0, 1.0);   // along the staves
	if (!crossed && grain == 6) d0 = vec2(0.0, 1.0);                  // level lines across the boards
	// the hand wanders a little; slow enough that the spacing barely changes
	float way = (sin(dot(v, vec3(0.071, 0.093, 0.083)) + seed) + sin(dot(v, vec3(-0.13, 0.057, 0.119)) + seed * 2.0)) * 0.55 * wob + seed * 3.7;
	float c0 = dot(p, d0), c1 = dot(p, d1), c2 = dot(p, d2);
	float w0 = length(vec2(dot(gx, d0), dot(gy, d0))), w1 = length(vec2(dot(gx, d1), dot(gy, d1))), w2 = length(vec2(dot(gx, d2), dot(gy, d2)));
	float bare = 1.0 - (crossed ? cuts(c0 + way, w0, t, open_at, FIRST, m) : cuts(c0 + way, w0, t, single_at, SINGLE, m));
	if (crossed) {
		bare *= 1.0 - cuts(c1 + way, w1, t, cross_at, SECOND, m);
		if (t < third_at + 0.02) bare *= 1.0 - cuts(c2 + way, w2, t, third_at, THIRD, m);
	}
	// where the depth runs away faster than lines can be ruled, bare paper or solid ink
	float run = length(vec2(dFdx(z), dFdy(z))) / max(abs(z), 1e-4) * m;
	float ink_share = !crossed ? grade(t, single_at, SINGLE) : 1.0 - (1.0 - grade(t, open_at, FIRST)) * (1.0 - grade(t, cross_at, SECOND));
	bare = mix(bare, 1.0 - smoothstep(0.50, 0.56, ink_share), smoothstep(0.10, 0.20, run));
	bare *= smoothstep(solid_at, solid_at + 0.012, t);
	return bare * (1.0 - joint * (1.0 - smoothstep(0.9, 1.02, t)) * (crossed ? smoothstep(cross_at * 0.6, cross_at, t) : 1.0));
}
// contours over everything: ink, or a line left white where all round is black
float contour(float bare, vec2 suv, vec2 vp) {
	vec2 o = 0.5 / vp;
	vec4 e = (texture(lit_tex, suv + o) + texture(lit_tex, suv - o) + texture(lit_tex, suv + vec2(o.x, -o.y)) + texture(lit_tex, suv + vec2(-o.x, o.y))) * 0.25;
	if (e.g < 0.004) return bare;
	e.g = min(e.g * 1.3, 1.0);
	float tm = dark(max(max(texture(lit_tex, suv + vec2(4.0, 0.0) / vp).r, texture(lit_tex, suv - vec2(4.0, 0.0) / vp).r), max(texture(lit_tex, suv + vec2(0.0, 4.0) / vp).r, texture(lit_tex, suv - vec2(0.0, 4.0) / vp).r)));
	return mix(bare, 1.0 - smoothstep(solid_at, solid_at + 0.02, tm), e.g);
}
