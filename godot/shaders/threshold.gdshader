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
// Ink that has come loose hangs down in threads: each column runs its own length, and wanders a little as it goes.
float run(vec2 uv, float loose, bool old) {
	float col = ns(vec2(uv.x * 70.0, 3.0)) * 0.55 + ns(vec2(uv.x * 19.0, 8.0)) * 0.45;
	float wide = loose * loose, len = wide * (0.02 + 0.30 * col * col), ink = 0.0;
	vec2 to = uv + vec2((ns(uv * vec2(9.0, 5.0) + loose * 1.5) - 0.5) * 0.07 * wide + (ns(uv * vec2(34.0, 20.0) - loose) - 0.5) * 0.014 * loose, 0.0);
	for (int i = 0; i < 16; i++) {
		float k = float(i) / 15.0; vec2 at = to - vec2(0.0, len * k);
		if (within((at - 0.5) * PAGE + 0.5 - (old ? shift : vec2(0.0)), old ? pic_old : pic_new)) continue;
		ink = max(ink, (1.0 - (old ? printed(at) : other(at))) * (1.0 - 0.55 * k * k));
	}
	return 1.0 - ink;
}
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
		float b = 1.0;
		if (melt <= 0.0) b = printed(uv);
		else if (melt >= 1.0) b = other(uv);
		else {   // the old runs down till nothing can be read, and out of the same threads the new draws itself together
			float turn = smoothstep(-0.12, 0.12, (melt - 0.5) * 1.3 + (ns(uv * vec2(11.0, 3.0)) - 0.5) * 0.35);
			if (turn < 1.0) b = min(b, 1.0 - (1.0 - run(uv, smoothstep(0.0, 0.62, melt), true)) * (1.0 - turn));
			if (turn > 0.0) b = min(b, 1.0 - (1.0 - run(uv, 1.0 - smoothstep(0.38, 1.0, melt), false)) * turn);
			vec4 r = mix(pic_old, pic_new, smoothstep(0.15, 0.85, melt)); vec2 q_ = (uv - 0.5) * PAGE + 0.5;
			if (within(q_, r)) b = min(b, printed((pic_old.xy + (q_ - r.xy) / r.zw * pic_old.zw + shift - 0.5) / PAGE + 0.5));
		}
		vec3 col = mix(ui_ink * (1.0 + 0.10 * clamp(dot(fibres(px), vec3(1.0)) * 14.0, -1.0, 1.0)), paper, b);
		if (tear > 0.0 && ope > 0.0) {   // the pale inside of the paper, and its fibres
			float raw = (s < 0.0 ? 0.013 : 0.004) * (0.35 + 1.3 * ns(vec2(uv.y * 34.0, 5.0))) * smoothstep(0.0, 0.02, ope);
			col = mix(col, ui_paper * (1.22 + 0.25 * (ns(uv * vec2(900.0, 260.0)) - 0.5)), 1.0 - smoothstep(raw * 0.8, raw, in_));
			col *= 1.0 - 0.28 * smoothstep(0.10, 0.0, in_) * smoothstep(raw, raw + 0.004, in_) * min(1.0, ope * 5.0);   // it curls away from the light
		}
		col = film(col) * mix(0.80, 0.92, melt); float a = there * smoothstep(-0.5, 0.5, u_c_ragged > 0.0 ? d : 1.0); c = vec4(mix(c.rgb * c.a, col, a) / max(c.a + a - c.a * a, 0.001), c.a + a - c.a * a);
	}
	COLOR = c;
}
