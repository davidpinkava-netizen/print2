// Lines cut like a burin or a knife cuts them. Widths are counted in pixels, a line either has a body or is not cut at all.
uniform sampler2D lit_tex : hint_default_white, filter_linear;
uniform vec3 ink : source_color = vec3(0.2, 0.188, 0.173);
uniform vec3 paper : source_color = vec3(0.941, 0.922, 0.882);
uniform float tone = 1.0;
uniform float gap = 7.0;      // px between lines at 720 high
uniform float ang = 0.6;
uniform float wob = 0.35;
uniform float glow = 0.0;
uniform int grain = 3;        // 0 1 2: lines run along x y z; 3: by ang; 4: rings round y
uniform float open_at = 0.72; // lighter than this is bare paper
uniform float solid_at = 0.12;// darker than this is solid ink
uniform float cross_at = 0.36;
uniform float seed = 0.0;

float h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float ns(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
// ink cover of one family of lines; q.x runs across the lines, q.y along them; k = share of ink wanted
float cuts(vec2 q, float k, float wobble, float gp) {
	float w = max(length(vec2(dFdx(q.x), dFdy(q.x))), 1e-6);
	float l = log2(1.0 / (w * gp));
	float lo = floor(l), fr = smoothstep(0.1, 0.9, l - lo), f = exp2(lo);
	float c = q.x + (ns(q * vec2(0.09, 0.022)) - 0.5) * wobble * 7.0;
	float u = c * f * 2.0, i = floor(u + 0.5);
	float du = max(length(vec2(dFdx(c), dFdy(c))) * f * 2.0, 1e-6);
	float dist = abs(u - i) / du;                 // px to the middle of the line
	float s = 1.0 / du;                           // px between fine lines
	float we = k * 2.0 * s / (1.0 + fr);
	if (mod(i, 2.0) > 0.5) we *= fr;
	we += (ns(vec2(i * 7.3 + lo, q.y * f * 0.35)) - 0.5) * 1.7;   // the hand swells and lifts
	return clamp(we * 0.5 - dist + 0.5, 0.0, 1.0) * smoothstep(0.75, 1.15, we);
}
// 1 = bare paper, 0 = ink
float engrave(vec3 vo, vec3 no, float light) {
	vec3 an = abs(no);
	vec3 v = vo * 100.0;
	vec2 q;
	if (grain == 4) {
		float r = length(v.xz);
		q = an.y > 0.85 ? vec2(r, atan(v.z, v.x) * r) : vec2(v.y, atan(v.z, v.x) * 4.0);
	} else if (grain == 5) {
		float r = length(v.xz);
		q = an.y > 0.85 ? v.xz : vec2(atan(v.z, v.x) * 22.0, v.y);
	} else {
		int face = (an.x > an.y && an.x > an.z) ? 0 : (an.y > an.z ? 1 : 2);
		vec2 p = face == 0 ? v.zy : (face == 1 ? v.xz : v.xy);
		if (grain == 3) { float a = ang; q = vec2(dot(p, vec2(cos(a), sin(a))), dot(p, vec2(-sin(a), cos(a)))); }
		else if (grain == face) q = vec2(length(p + vec2(3.0, 5.0)), 0.0);          // end grain
		else q = ((face == 0 && grain == 2) || (face != 0 && grain == 0)) ? p.yx : p;
	}
	q += vec2(seed * 3.7, seed * 41.0);
	float t = 1.0 - exp(-1.9 * light * light * tone) + glow;
	float g = gap * float(textureSize(lit_tex, 0).y) / 720.0;
	float a = 0.0;
	if (t < open_at) a = cuts(q, mix(0.60, 0.13, clamp((t - solid_at) / (open_at - solid_at), 0.0, 1.0)), wob, g);
	if (t < cross_at) a = max(a, cuts(vec2(q.x * 0.42 + q.y * 0.91, q.x * 0.91 - q.y * 0.42), mix(0.55, 0.10, clamp((t - solid_at) / (cross_at - solid_at), 0.0, 1.0)), wob * 0.3, g));
	return 1.0 - max(a, 1.0 - smoothstep(solid_at, solid_at + 0.015, t));
}
