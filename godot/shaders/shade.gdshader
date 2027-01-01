shader_type spatial;
// Takes the light out of the grey drawing wherever a figure stands between it and the light, see shade.gd.
render_mode unshaded, blend_mul, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D him_ : filter_linear, repeat_disable;
uniform mat4 from_; uniform vec3 at_; uniform vec3 mid; uniform float black = 0.0;
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
void fragment() {
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, textureLod(depth_tex, SCREEN_UV, 0.0).r * 2.0 - 1.0, 1.0); vec3 p = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
	float behind = dot(p - mid, normalize(mid - at_)), s = 0.0; vec4 q = from_ * vec4(p, 1.0); vec2 u = q.xy / max(q.w, 0.001) * vec2(0.5, -0.5) + 0.5;
	if (behind > -0.2 && q.w > 0.0 && abs(u.x - 0.5) < 0.5 && abs(u.y - 0.5) < 0.5) {
		float r = 0.003 + 0.0016 * clamp(behind, 0.0, 8.0); s = textureLod(him_, u, 0.0).a;   // sharp at his feet, softer farther off
		for (int i = 0; i < 8; i++) { float a = float(i) * 2.399963; s += textureLod(him_, u + vec2(cos(a), sin(a)) * r * sqrt(float(i) + 0.5), 0.0).a; }
		s *= smoothstep(-0.2, 0.05, behind) * (1.0 - smoothstep(9.0, 16.0, behind)) / 9.0;
	}
	ALBEDO = vec3(1.0 - s * black, 1.0, 1.0);
}
