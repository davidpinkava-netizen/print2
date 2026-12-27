shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D lit_tex : filter_linear;
uniform vec3 ink : source_color = vec3(0.2, 0.188, 0.173);
uniform vec3 paper : source_color = vec3(0.941, 0.922, 0.882);
uniform float width = 1.1;
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
float lin(vec2 uv, mat4 ip) {
	float d = texture(depth_tex, uv).r;
	vec4 v = ip * vec4(uv * 2.0 - 1.0, d * 2.0 - 1.0, 1.0);
	return -v.z / v.w;
}
void fragment() {
	vec2 px = width / VIEWPORT_SIZE;
	float c = lin(SCREEN_UV, INV_PROJECTION_MATRIX);
	float l = lin(SCREEN_UV - vec2(px.x, 0), INV_PROJECTION_MATRIX), r = lin(SCREEN_UV + vec2(px.x, 0), INV_PROJECTION_MATRIX);
	float u = lin(SCREEN_UV - vec2(0, px.y), INV_PROJECTION_MATRIX), d = lin(SCREEN_UV + vec2(0, px.y), INV_PROJECTION_MATRIX);
	// 1/z is flat across any plane, so what is left over is a crease or an outline
	float k = abs(1.0/l + 1.0/r - 2.0/c) + abs(1.0/u + 1.0/d - 2.0/c);
	float e = smoothstep(0.0016, 0.0034, k * c);
	float dark = 0.0;
	for (int i = -2; i <= 2; i++) for (int j = -2; j <= 2; j++) dark += texture(lit_tex, SCREEN_UV + vec2(float(i), float(j)) * 5.0 / VIEWPORT_SIZE).g;
	ALBEDO = mix(paper, ink, step(0.10, dark / 25.0));
	ALPHA = e;
}
