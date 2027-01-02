shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "cast.gdshaderinc"
varying vec3 room_at; varying vec3 room_n;   // for the colour of the light
// The face of a block of boxwood. The picture is drawn on it the wrong way round; where the knife has been, the wood
// between the lines sinks, and the lines stand up on their own dark sides. The eye's ray is followed down into the wood.
uniform sampler2D art : filter_linear_mipmap, hint_default_white;
uniform sampler2D relief : filter_linear_mipmap, hint_default_white;
uniform sampler2D cut_map : filter_linear, repeat_disable, hint_default_black;
uniform vec2 size_cm = vec2(20.0, 20.0);
uniform float depth_cm = 0.40;
uniform float inked = 0.0;   // 1: an old block, its lines still black from the last sheet
varying vec3 vo;
varying vec3 vn;
varying vec3 eye;
varying vec3 candle;
void vertex() { room_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; room_n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vo = VERTEX; vn = NORMAL;
	mat4 back = inverse(MODEL_MATRIX);
	eye = (back * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	candle = (back * vec4(lamp, 1.0)).xyz;
}
float gone(vec2 u) { return smoothstep(0.40, 0.60, textureLod(cut_map, u, 0.0).r + (ns(u * 46.0) - 0.5) * 0.22); }
float black(vec2 u) { return smoothstep(0.35, 0.65, 1.0 - textureLod(art, vec2(1.0 - u.x, u.y), 0.6).r); }
float high(vec2 u) { vec2 e = min(u, 1.0 - u) * size_cm; if (min(e.x, e.y) < 0.12) return 1.0; return max(mix(1.0, textureLod(relief, vec2(1.0 - u.x, u.y), 0.0).r, gone(u)), step(0.5, black(u))); }
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	vec3 d = normalize(vo - eye);
	vec2 run = d.xz / max(-d.y, 0.12) * depth_cm / size_cm;     // how far the ray travels across while it sinks to the floor
	float t0 = 0.0, t1 = 1.0;
	for (int i = 1; i <= 30; i++) {
		float t = float(i) / 30.0;
		if (high(clamp(UV + run * t, 0.0, 1.0)) >= 1.0 - t) { t1 = t; break; }
		t0 = t;
	}
	for (int i = 0; i < 5; i++) { float t = (t0 + t1) * 0.5; if (high(clamp(UV + run * t, 0.0, 1.0)) >= 1.0 - t) t1 = t; else t0 = t; }
	vec2 u = clamp(UV + run * t1, 0.0, 1.0);
	float h = 1.0 - t1, cut = gone(u);
	bool top = t1 < 0.04;
	// shade: is anything standing between this place and the candle, and does the slope turn away from it?
	vec3 to = normalize(candle - vo);
	vec2 way = to.xz / max(to.y, 0.35) * depth_cm / size_cm;
	float shade = 0.0;
	if (!top) for (int i = 1; i <= 8; i++) { float s = float(i) / 8.0 * (1.0 - h); shade = max(shade, smoothstep(0.10, 0.30, high(clamp(u + way * s, 0.0, 1.0)) - h - s)); }
	vec2 e = 0.10 / size_cm;
	float slope = high(u + vec2(e.x, 0.0)) - high(u - vec2(e.x, 0.0)), rise = high(u + vec2(0.0, e.y)) - high(u - vec2(0.0, e.y));
	float away = smoothstep(0.05, 0.7, dot(vec2(slope, rise), normalize(to.xz + 1e-4)));
	float wood = engrave(vo, vn, 1.0, UV, min(l, 0.42), VIEWPORT_SIZE, VERTEX.z);
	float face = engrave(vo, vn, 1.0, UV, clamp(l, 0.33, 0.39), VIEWPORT_SIZE, VERTEX.z);
	float floor_ = engrave(vo, vn, 1.0, UV, mix(0.95, 0.22, max(shade, away * 0.5)), VIEWPORT_SIZE, VERTEX.z);
	float wall = smoothstep(0.36, 0.44, h) * smoothstep(0.12, 0.45, away) * black(UV + (u - UV) * 0.5);   // the steep sides of a line, in solid ink where they turn from the candle; a fine groove stays light
	float a = top ? mix(wood, face, cut * 0.6) * (1.0 - black(u) * mix(1.0, 0.90, cut)) :   // the drawing is in ink, and stays on what is left standing
		 min(floor_, 1.0 - wall);
	if (top) a *= 1.0 - 0.92 * inked * black(u);
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l, 0.30 + 0.34 * l, plates > 1.5 ? 21.0 : 0.0);   // boxwood is a warm wood
	if (plates > 1.5) { vec3 way = normalize(room_at - CAMERA_POSITION_WORLD), n = normalize(room_n); n *= -sign(dot(n, way)); ALBEDO = cast(ALBEDO, room_at, n, way, l, a, 0.0, 0.7); }
}
