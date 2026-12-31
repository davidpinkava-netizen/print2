shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "cast.gdshaderinc"
varying vec3 room_at; varying vec3 room_n;   // for the colour of the light
// A cut block as it is before the ink: the lines of the picture stand up, pale on top, and between them the wood goes down
// into the shade. Ink blackens the tops alone.
uniform sampler2D art : filter_linear_mipmap, hint_default_white, repeat_disable;
uniform sampler2D ink_map : filter_linear, repeat_disable, hint_default_black;
uniform vec2 size_cm = vec2(20.0);     // the whole picture
uniform vec2 page_cm = vec2(29.0, 39.6);
uniform float depth_cm = 0.9;
uniform float drawn = 0.0;            // 1: not cut yet, only drawn on the pale wood in ink
varying vec3 vo;
varying vec3 vn;
varying vec3 en;
varying vec3 eye;
varying vec3 candle;
void vertex() { room_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; room_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vo = VERTEX; vn = NORMAL; en = MODELVIEW_NORMAL_MATRIX * NORMAL;
	mat4 back = inverse(MODEL_MATRIX);
	eye = (back * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	candle = (back * vec4(lamp, 1.0)).xyz;
}
float dens(vec2 u, float lod) { return 1.0 - textureLod(art, vec2(1.0 - u.x, u.y), lod).r; }
float black(vec2 u, float lod) { return smoothstep(0.34, 0.60, dens(u, lod)); }
// the waste slopes away from a line, and keeps the marks of the gouge
float high(vec2 u, float lod) {
	float near = clamp(dens(u, 3.0) * 0.55 + dens(u, 4.5) * 0.45, 0.0, 1.0);
	vec2 c = u * size_cm;
	float gouge = abs(sin(c.x * 4.2 + sin(c.y * 0.9) * 1.6)) * 0.10 * (1.0 - near);
	return max(near * 0.62 + gouge, step(0.5, black(u, lod)));
}
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE), px = max(VIEWPORT_SIZE.y / 720.0, 1.0), a;
	if (abs(vn.y) < 0.6) a = engrave(vo, vn, facing(en, VERTEX, VIEW_MATRIX), UV, l * 0.5, VIEWPORT_SIZE, VERTEX.z);
	else if (drawn > 0.5) {
		vec2 tex = vec2(textureSize(art, 0));
		float lod = max(log2(max(length(dFdx(UV) * tex), length(dFdy(UV) * tex))), 0.0) + 0.5;
		a = max(engrave(vo, vn, 1.0, UV, max(l, 0.7) * 1.4, VIEWPORT_SIZE, VERTEX.z), 0.75) * (1.0 - smoothstep(0.08, 0.42, dens(UV, lod)));   // a piece not yours is lent out half as dark
	} else {
		vec2 tex = vec2(textureSize(art, 0));
		float lod = max(log2(max(length(dFdx(UV) * tex), length(dFdy(UV) * tex))) - 0.6, 0.0);
		vec3 d = normalize(vo - eye);
		vec2 run = d.xz / max(-d.y, 0.12) * depth_cm / size_cm;
		float t0 = 0.0, t1 = 1.0;
		for (int i = 0; i <= 28; i++) { float t = float(i) / 28.0; if (high(UV + run * t, lod) >= 1.0 - t) { t1 = t; break; } t0 = t; }
		if (t1 > 0.0) for (int i = 0; i < 5; i++) { float t = (t0 + t1) * 0.5; if (high(UV + run * t, lod) >= 1.0 - t) t1 = t; else t0 = t; }
		vec2 u = UV + run * t1;
		float h = 1.0 - t1, top = black(UV, lod);
		vec3 to = normalize(candle - vo);
		vec2 way = to.xz / max(to.y, 0.35) * depth_cm / size_cm;
		float shade = 0.0;
		for (int i = 1; i <= 8; i++) { float s = float(i) / 8.0 * (1.0 - h); shade = max(shade, smoothstep(0.10, 0.30, high(u + way * s, lod) - h - s)); }
		float close = smoothstep(0.02, 0.45, dens(u, 3.6));                  // deep among the lines little light comes in
		float ground = engrave(vo, vn, 1.0, UV, min(l, 0.5) * mix(0.36, 0.16, max(shade * 0.8, close)), VIEWPORT_SIZE, VERTEX.z);
		float wall = step(0.03, t1) * smoothstep(0.66, 0.74, h);              // the steep side of a line: solid ink
		float hollow = min(ground, 1.0 - wall) * (1.0 - 0.85 * smoothstep(0.35, 0.8, close));
		float ik = texture(ink_map, vec2(0.5 - vo.x * 100.0 / page_cm.x, 0.5 + vo.z * 100.0 / page_cm.y)).r * 2.0;
		float bare = smoothstep(ik - 0.12, ik + 0.12, ns(vo.xz * 900.0) * 0.8 + 0.12);
		float face = engrave(vo, vn, 1.0, UV, max(l, 0.55) * 1.4, VIEWPORT_SIZE, VERTEX.z);
		float inked = smoothstep(0.15, 0.7, ik);
		a = mix(mix(hollow, max(hollow, engrave(vo, vn, 1.0, UV, max(l, 0.6), VIEWPORT_SIZE, VERTEX.z)), inked), face * bare, top);   // once the tops are black the hollow gives way, so that the picture reads
	}
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, max(l, 0.35), 0.30 + 0.34 * l, plates > 1.5 ? 21.0 : 0.0);   // boxwood is a warm wood
	if (plates > 1.5) { vec3 way = normalize(room_at - CAMERA_POSITION_WORLD), n = normalize(room_n); n *= -sign(dot(n, way)); ALBEDO = cast(ALBEDO, room_at, n, way, l, a, 0.0, 0.7); }
}
