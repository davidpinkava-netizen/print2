shader_type canvas_item;
// The sheet the dream is made of, over the whole screen: its words melt and run together into other words, and it is torn in half from the head down.
#include "stock.gdshaderinc"
#include "cardpaper.gdshaderinc"
float h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float ns(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
#include "print.gdshaderinc"
uniform sampler2D art2 : filter_linear_mipmap, hint_default_white;
uniform vec2 screen = vec2(1280.0, 720.0);
uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0);   // where the sheet is, in points
uniform float there = 0.0;    // how much of it is seen
uniform float gloom = 0.0;    // how dark it is about it
uniform float melt = 0.0;     // 0 the old words, 1 the new
uniform float tear = 0.0;
uniform float saturation = 1.0; uniform float contrast = 1.0; uniform float bright = 0.0; uniform float warmth = 0.0; uniform float hue = 0.0; uniform float c_take = 0.0;   // the film that lies over the cards, see over.gdshader
vec3 film(vec3 c) {
	vec3 t = c; float a = radians(hue), s = sin(a), k = cos(a); vec3 w = vec3(0.57735); t = t * k + cross(w, t) * s + w * dot(w, t) * (1.0 - k);
	t = mix(vec3(dot(t, vec3(0.3, 0.59, 0.11))), t, saturation); t = (t - 0.5) * contrast + 0.5 + bright; t *= 1.0 + warmth * vec3(0.16, 0.02, -0.20); return clamp(mix(c, t, c_take), 0.0, 1.0);
}

uniform vec4 pic_old = vec4(0.0); uniform vec4 pic_new = vec4(0.0);   // where the woodcut stands on the page, before and after: it only moves over, and does not melt
const vec2 PAGE = vec2(34.0 / 29.0, 45.0 / 39.6);
bool within(vec2 q, vec4 r) { return q.x > r.x && q.y > r.y && q.x < r.x + r.z && q.y < r.y + r.w; }
float other(vec2 uv) {
	vec2 q = (uv - 0.5) * vec2(34.0 / 29.0, 45.0 / 39.6) + 0.5;
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) return 1.0;
	return smoothstep(0.12, 0.80, texture(art2, q).r);
}
uniform sampler2D pool : filter_linear, hint_default_black; uniform float liquid = 0.0;   // the loose ink, see Threshold.gather()
void fragment() {
	vec2 px = UV * screen; vec4 c = vec4(0.0, 0.0, 0.0, gloom);
	float late = smoothstep(0.42, 1.0, tear); late *= late;
	for (int k = 0; k < 2; k++) {
		float s = k == 0 ? -1.0 : 1.0; vec2 q = (px - rect.xy) / rect.zw;
		float ope = pow(max(0.0, tear * 2.4 - q.y), 1.7) * 0.16 * step(0.0001, tear) + late * 1.5;   // it opens from the head, and then the halves go their ways
		vec2 uv = vec2(q.x - s * ope, q.y - late * (0.10 + 0.10 * float(k)) + s * (q.x - 0.5) * ope * 0.30);
		float line = 0.5 + 0.10 * (ns(vec2(uv.y * 2.3, 4.0)) - 0.5) + 0.034 * (ns(vec2(uv.y * 13.0, 9.0)) - 0.5) + 0.010 * (ns(vec2(uv.y * 80.0, 2.0)) - 0.5);
		float in_ = s * (uv.x - line); if (tear > 0.0 && in_ < 0.0 || tear <= 0.0 && k == 1) continue;
		if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) continue;
		vec2 size = floor(rect.zw / screen.y * 720.0 + 0.5); float d; vec3 paper = card_paper(uv * size, size, vec2(311.0, 127.0), d);
		float b = 1.0, shine_ = 0.0, damp_ = 0.0;
		if (melt <= 0.0) b = printed(uv);
		else if (melt >= 1.0) b = other(uv);
		else {   // the ink swells, comes loose and draws together into beads; they run, and spread out again into the new words
			float f = texture(pool, uv).r, w_ = max(fwidth(f) * 0.8, 0.02), ink_ = smoothstep(0.5 - w_, 0.5 + w_, f), old_ = 1.0 - smoothstep(0.03, 0.09, melt), new_ = smoothstep(0.93, 0.99, melt); vec2 q0 = (uv - 0.5) * PAGE + 0.5;
			if (liquid < 0.5) { ink_ = 0.0; old_ = 1.0 - smoothstep(0.1, 0.5, melt); new_ = smoothstep(0.5, 0.9, melt); }
			if (!within(q0 - shift, pic_old) && old_ > 0.0) ink_ = max(ink_ * min(2.0 * (1.0 - old_), 1.0), (1.0 - printed(uv)) * min(2.0 * old_, 1.0));
			if (!within(q0, pic_new) && new_ > 0.0) ink_ = max(ink_ * min(2.0 * (1.0 - new_), 1.0), (1.0 - other(uv)) * min(2.0 * new_, 1.0));
			b = 1.0 - ink_; vec2 e_ = 2.0 / rect.zw; vec2 g_ = vec2(texture(pool, uv + vec2(e_.x, 0.0)).r - texture(pool, uv - vec2(e_.x, 0.0)).r, texture(pool, uv + vec2(0.0, e_.y)).r - texture(pool, uv - vec2(0.0, e_.y)).r);
			float run_ = smoothstep(0.03, 0.15, melt) * (1.0 - smoothstep(0.85, 0.97, melt)); shine_ = run_ * ink_ * smoothstep(0.06, 0.20, dot(g_, normalize(vec2(1.0, 1.4)))) * (1.0 - smoothstep(0.86, 0.99, f)) * smoothstep(0.55, 0.70, f); damp_ = run_ * smoothstep(0.10, 0.5, f) * 0.10;
			vec4 r = mix(pic_old, pic_new, smoothstep(0.15, 0.85, melt)); vec2 q_ = (uv - 0.5) * PAGE + 0.5;
			if (within(q_, r)) b = min(b, printed((pic_old.xy + (q_ - r.xy) / r.zw * pic_old.zw + shift - 0.5) / PAGE + 0.5));
		}
		vec3 col = mix(ui_ink * (1.0 + 0.10 * clamp(dot(fibres(px), vec3(1.0)) * 14.0, -1.0, 1.0)), paper * (1.0 - damp_), b); col = mix(col, paper * 1.05, shine_ * 0.75);
		if (tear > 0.0 && ope > 0.0) {   // the pale inside of the paper, and its fibres
			float raw = (s < 0.0 ? 0.013 : 0.004) * (0.35 + 1.3 * ns(vec2(uv.y * 34.0, 5.0))) * smoothstep(0.0, 0.02, ope);
			col = mix(col, ui_paper * (1.22 + 0.25 * (ns(uv * vec2(900.0, 260.0)) - 0.5)), 1.0 - smoothstep(raw * 0.8, raw, in_));
			col *= 1.0 - 0.28 * smoothstep(0.10, 0.0, in_) * smoothstep(raw, raw + 0.004, in_) * min(1.0, ope * 5.0);   // it curls away from the light
		}
		col = film(col) * mix(0.80, 0.92, melt); float a = there * smoothstep(-0.5, 0.5, u_c_ragged > 0.0 ? d : 1.0); c = vec4(mix(c.rgb * c.a, col, a) / max(c.a + a - c.a * a, 0.001), c.a + a - c.a * a);
	}
	COLOR = c;
}
