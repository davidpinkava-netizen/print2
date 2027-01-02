shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// Boxwood cut in depth: the lines of the picture stand up, black on top, and the waste sinks between them.
uniform sampler2D art : filter_linear_mipmap, hint_default_white, repeat_disable;
uniform sampler2D relief : filter_linear_mipmap, hint_default_white, repeat_disable;
uniform vec2 size_cm = vec2(20.0);   // the whole picture
uniform float depth_cm = 0.5;
varying vec3 vo; varying vec3 vn; varying vec3 en; varying vec3 eye; varying vec3 candle;
void vertex() {
	vo = VERTEX; vn = NORMAL; en = MODELVIEW_NORMAL_MATRIX * NORMAL; mat4 back = inverse(MODEL_MATRIX);
	eye = (back * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz; candle = (back * vec4(lamp, 1.0)).xyz;
}
float black(vec2 u) { return smoothstep(0.38, 0.62, 1.0 - textureLod(art, vec2(1.0 - u.x, u.y), 0.0).r); }
float high(vec2 u) { return max(textureLod(relief, vec2(1.0 - u.x, u.y), 0.0).r * 0.8, step(0.5, black(u))); }
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE), a;
	if (abs(vn.y) < 0.6) {
		a = engrave(vo, vn, facing(en, VERTEX, VIEW_MATRIX), UV, l * 0.6, VIEWPORT_SIZE, VERTEX.z);
	} else {
		vec3 d = normalize(vo - eye); vec2 run = d.xz / max(-d.y, 0.12) * depth_cm / size_cm;
		float t0 = 0.0, t1 = 1.0;
		for (int i = 0; i <= 30; i++) { float t = float(i) / 30.0; if (high(UV + run * t) >= 1.0 - t) { t1 = t; break; } t0 = t; }
		if (t1 > 0.0) for (int i = 0; i < 5; i++) { float t = (t0 + t1) * 0.5; if (high(UV + run * t) >= 1.0 - t) t1 = t; else t0 = t; }
		vec2 u = UV + run * t1; float h = 1.0 - t1;
		vec3 to = normalize(candle - vo); vec2 way = to.xz / max(to.y, 0.35) * depth_cm / size_cm; float shade = 0.0;
		if (t1 > 0.03) for (int i = 1; i <= 8; i++) { float s = float(i) / 8.0 * (1.0 - h); shade = max(shade, smoothstep(0.1, 0.3, high(u + way * s) - h - s)); }
		float big = 1.0 / max(length(dFdx(vo)) * 100.0, 1e-5) / max(VIEWPORT_SIZE.y / 720.0, 1.0);   // px to a cm
		float near = smoothstep(18.0, 40.0, big);
		float ground = engrave(vo, vn, 1.0, UV, mix(0.95, 0.34, shade * near), VIEWPORT_SIZE, VERTEX.z);
		float wall = smoothstep(0.80, 0.86, h) * (1.0 - step(t1, 0.03));
		float seen = smoothstep(0.30, 0.62, 1.0 - texture(art, vec2(1.0 - UV.x, UV.y), -0.4).r);   // from afar: just the drawing
		a = t1 < 0.03 ? 0.0 : mix(ground, ground * 0.4, wall);
		a = mix(max(1.0 - seen, 0.0) * mix(1.0, ground, 0.6), a, near);
	}
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, max(l, 0.35));
}
