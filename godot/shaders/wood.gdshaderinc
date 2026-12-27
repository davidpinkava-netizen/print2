// The woodcut look. An ordinary grey render of the room (lit_tex) says how much
// light falls on each point; these lines, fixed to the object, say it in ink and paper.
uniform sampler2D lit_tex : hint_default_white, filter_linear;
uniform vec3 ink : source_color = vec3(0.2, 0.188, 0.173);
uniform vec3 paper : source_color = vec3(0.941, 0.922, 0.882);
uniform float tone = 1.0;
uniform float gap = 5.0;
uniform float ang = 0.6;
uniform float wob = 0.35;
uniform float glow = 0.0;

float h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float ns(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
float tri(float c) { return abs(fract(c) - 0.5) * 2.0; }
float hatch(vec2 p, float a, vec2 pdx, vec2 pdy) {
	vec2 d = vec2(cos(a), sin(a));
	float c = dot(p, d);
	float w = max(length(vec2(dot(pdx, d), dot(pdy, d))), 1e-6);
	float l = log2(1.0 / (w * gap));
	float lo = floor(l), fr = smoothstep(0.25, 0.75, l - lo), f = exp2(lo);
	float n = ns(p * f * 0.22) * wob * 2.4;
	return mix(tri(c * f + n), tri(c * f * 2.0 + n * 2.0), fr);
}
float cut_line(float s, float k) { return smoothstep(1.0 - k - 0.16, 1.0 - k + 0.16, s); }
// 1 = bare paper, 0 = ink
float engrave(vec3 vo, vec3 no, float light) {
	vec3 an = abs(no);
	vec2 p = (an.x > an.y && an.x > an.z) ? vo.zy : (an.y > an.z ? vo.xz : vo.xy);
	p *= 100.0;
	vec2 a1 = dFdx(p), a2 = dFdy(p);
	float t = 1.0 - exp(-2.3 * light * light * tone) + glow;
	float s1 = hatch(p, ang, a1, a2), s2 = hatch(p, ang + 1.25, a1, a2);
	float lit = cut_line(s1, smoothstep(0.04, 0.80, t) * 1.17);
	lit *= max(cut_line(s2, smoothstep(0.02, 0.50, t) * 1.17), smoothstep(0.50, 0.56, t));
	return lit * smoothstep(0.02, 0.05, t);
}
