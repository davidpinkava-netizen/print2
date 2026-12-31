shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "cast.gdshaderinc"
varying vec3 room_at; varying vec3 room_n;   // for the colour of the light
uniform sampler2D art : filter_linear_mipmap, hint_default_white;
uniform sampler2D ink_map : filter_linear, repeat_disable, hint_default_black;
uniform float set_to = 1.0;   // how far down the page the type has been set
uniform vec4 wood_at = vec4(0.0);   // where the picture stands on the page: left, top, right, bottom
varying vec3 vo;
varying vec3 vn;
void vertex() { room_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; room_n = normalize(mat3(MODEL_MATRIX) * NORMAL); vo = VERTEX; vn = NORMAL; }
void fragment() {
	// type is a mirror image of the sheet
	vec2 q = vec2(1.0 - UV.x, UV.y);
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	// small type still shows from afar as long as it is bare metal
	float bare = 1.0 - smoothstep(0.15, 0.7, texture(ink_map, q).r * 2.0);
	float face = smoothstep(mix(0.35, 0.16, bare), mix(0.65, 0.42, bare), 1.0 - texture(art, q, -0.8 * bare).r);
	float rim = smoothstep(0.30, 0.60, 1.0 - textureLod(art, q, 2.2).r);
	float up = step(q.y, set_to); face *= up; rim *= up;
	float ik = texture(ink_map, q).r * 2.0;
	float black = smoothstep(ik - 0.12, ik + 0.12, ns(q * vec2(240.0, 330.0)) * 0.8 + 0.12);   // 1 = still bare metal
	// bare type is bright metal standing in a dark pit; inked type is black, and the pit gives way so that it reads
	float t0 = engrave(vo, vn, 1.0, UV, min(l, 0.27), VIEWPORT_SIZE, VERTEX.z);
	float t1 = engrave(vo, vn, 1.0, UV, max(l, 0.58), VIEWPORT_SIZE, VERTEX.z);
	float inked = smoothstep(0.15, 0.7, ik);
	float ground = mix(t0, t1, step(ns(q * vec2(120.0, 165.0)), inked * 1.1 - 0.05));
	float a = mix(max(ground, rim * inked * (1.0 - face)), black, face);
	float in_wood = step(wood_at.x, q.x) * step(q.x, wood_at.z) * step(wood_at.y, q.y) * step(q.y, wood_at.w) * up * (1.0 - inked);
	a = mix(a, engrave(vo, vn, 1.0, UV, max(l, 0.74), VIEWPORT_SIZE, VERTEX.z) * (1.0 - face), in_wood);
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l, mix(0.10 * l - 0.16, 0.30 + 0.34 * l, in_wood), plates > 1.5 ? 20.0 + step(0.5, in_wood) : 0.0);   // lead is cold, boxwood warm
	if (plates > 1.5) { vec3 way = normalize(room_at - CAMERA_POSITION_WORLD), n = normalize(room_n); n *= -sign(dot(n, way)); ALBEDO = cast(ALBEDO, room_at, n, way, l, a, 0.0, 0.7); }
}
