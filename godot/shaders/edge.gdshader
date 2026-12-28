shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D lit_tex : filter_linear;
uniform vec3 ink : source_color = vec3(0.2, 0.188, 0.173);
uniform vec3 paper : source_color = vec3(0.941, 0.922, 0.882);
uniform float width = 1.0;
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
float lin(vec2 uv, mat4 ip) {
	float d = texture(depth_tex, uv).r;
	vec4 v = ip * vec4(uv * 2.0 - 1.0, d * 2.0 - 1.0, 1.0);
	return -v.z / v.w;
}
void fragment() {
	float sc = VIEWPORT_SIZE.y / 720.0;
	float c = lin(SCREEN_UV, INV_PROJECTION_MATRIX);
	float cr = 0.0, sil = 0.0;
	// three rings: a crease gets the inner one, the outline of a thing gets all three
	for (int r = 1; r <= 3; r++) {
		vec2 px = width * sc * float(r) * 0.85 / VIEWPORT_SIZE;
		float l = lin(SCREEN_UV - vec2(px.x, 0), INV_PROJECTION_MATRIX), rr = lin(SCREEN_UV + vec2(px.x, 0), INV_PROJECTION_MATRIX);
		float u = lin(SCREEN_UV - vec2(0, px.y), INV_PROJECTION_MATRIX), d = lin(SCREEN_UV + vec2(0, px.y), INV_PROJECTION_MATRIX);
		float k = (abs(1.0/l + 1.0/rr - 2.0/c) + abs(1.0/u + 1.0/d - 2.0/c)) * c;
		if (r == 1) cr = smoothstep(0.0022, 0.0042, k);
		sil = max(sil, smoothstep(0.05, 0.09, k) * (r == 3 ? 0.6 : 1.0));
	}
	// white line where the wood round it was left uncut
	float g = 0.0;
	for (int i = -2; i <= 2; i++) for (int j = -2; j <= 2; j++) g += texture(screen_tex, SCREEN_UV + vec2(float(i), float(j)) * 3.0 * sc / VIEWPORT_SIZE).g;
	float black = 1.0 - smoothstep(0.36, 0.42, g / 25.0);
	ALBEDO = mix(ink, paper, black);
	ALPHA = mix(max(cr, sil), cr, black);
}
