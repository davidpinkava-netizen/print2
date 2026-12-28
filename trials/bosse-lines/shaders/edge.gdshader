shader_type spatial;
// Runs inside the grey picture, which is drawn larger than the screen: finds outlines and creases in its
// depth and adds them to the green and blue channels, with how closely each place is hemmed in by things near it. The engraved picture averages them down, so they stay soft and steady.
render_mode unshaded, blend_add, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float outline = 0.9;   // px at 720 high
uniform float crease = 0.9;
uniform float near_by = 0.07;   // m
uniform float far_by = 0.42;
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
// one over the depth: on any flat face this is exactly linear across the screen
float inv(vec2 uv, mat4 ip) {
	vec4 v = ip * vec4(uv * 2.0 - 1.0, textureLod(depth_tex, uv, 0.0).r * 2.0 - 1.0, 1.0);
	return -v.w / v.z;
}
// how sharply the surface turns along o, in radians, and how far the depth breaks
vec2 bend(vec2 uv, vec2 o, float len, float c, float f, mat4 ip) {
	float a = inv(uv - o, ip), b = inv(uv + o, ip);
	float k = f / (c * len);
	return vec2(abs(atan((b - c) * k) - atan((c - a) * k)), abs(a + b - 2.0 * c) / c);
}
// where the point lies, seen from the eye
vec3 spot(vec2 uv, mat4 ip) {
	vec4 v = ip * vec4(uv * 2.0 - 1.0, textureLod(depth_tex, uv, 0.0).r * 2.0 - 1.0, 1.0);
	return v.xyz / v.w;
}
// How far a place is hemmed in, 0 to 1: sixteen looks round it, at widths that belong to the room and not to the screen.
float hem(vec2 uv, vec2 p, float f, mat4 ip) {
	vec3 c = spot(uv, ip);
	vec3 r = spot(uv + vec2(p.x, 0.0), ip) - c, l = c - spot(uv - vec2(p.x, 0.0), ip), u = spot(uv + vec2(0.0, p.y), ip) - c, d = c - spot(uv - vec2(0.0, p.y), ip);
	vec3 n_ = normalize(cross(abs(r.z) < abs(l.z) ? r : l, abs(u.z) < abs(d.z) ? u : d));
	if (dot(n_, c) > 0.0) n_ = -n_;
	float sum = 0.0;
	for (int i = 0; i < 16; i++) {   // on a spiral, so that no two looks lie equally far out and the dark fades without steps
		float n = (float(i) + 0.5) / 16.0, a = float(i) * 2.39996, wide = mix(near_by, far_by, n);
		vec2 o = vec2(cos(a), sin(a)) * min(mix(0.02, far_by, n * n) * f / -c.z * p.y, 0.22);
		vec3 v = spot(uv + o * vec2(p.x / p.y, 1.0), ip) - c;
		float len = max(length(v), 1e-4);
		sum += smoothstep(0.02, 0.80, dot(v, n_) / len) * (1.0 - smoothstep(0.6, 2.0, len / wide));
	}
	return clamp(sum / 3.6, 0.0, 1.0);
}
void fragment() {
	mat4 ip = INV_PROJECTION_MATRIX;
	float sc = VIEWPORT_SIZE.y / 720.0, f = PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y * 0.5;
	float c = inv(SCREEN_UV, ip);
	float a = max(1.0, floor(crease * sc * 0.5 + 0.5)), b = max(1.0, floor(outline * sc * 0.5 + 0.5));
	vec2 p = 1.0 / VIEWPORT_SIZE;
	float turn = max(bend(SCREEN_UV, vec2(a * p.x, 0.0), a, c, f, ip).x, bend(SCREEN_UV, vec2(0.0, a * p.y), a, c, f, ip).x);
	float jump = max(bend(SCREEN_UV, vec2(b * p.x, 0.0), b, c, f, ip).y, bend(SCREEN_UV, vec2(0.0, b * p.y), b, c, f, ip).y);
	vec2 rim = min(FRAGCOORD.xy, VIEWPORT_SIZE - FRAGCOORD.xy);   // no neighbours beyond the picture's own border
	float ok = step(b, min(rim.x, rim.y));
	ALBEDO = vec3(0.0, ok * smoothstep(0.014, 0.030, jump), max(ok * smoothstep(0.95, 1.25, turn), 0.6 * hem(SCREEN_UV, p, f, ip)));   // green: outlines, blue: creases (square ones only: a worn edge would show as two)
}
