shader_type spatial;
// The shadow of a thing carried across the shop, drawn into the picture of the light: soft and wide while it is high up, closer and
// darker as it comes down. The candle's own shadow of it was as sharp as a knife, and blackened half the floor.
render_mode unshaded, blend_mul, depth_draw_never, depth_test_disabled, cull_front, shadows_disabled, fog_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 mid; uniform vec2 half_ = vec2(0.26, 0.32); uniform float much = 0.0;
void fragment() {
	vec4 v = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, textureLod(depth_tex, SCREEN_UV, 0.0).r) * 2.0 - 1.0, 1.0);
	vec3 p = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz; float gap_ = mid.y - p.y, soft = 0.03 + 0.42 * max(gap_, 0.0);
	vec2 d = smoothstep(half_ + soft, half_ - soft * 0.8, abs(p.xz - mid.xz));
	ALBEDO = vec3(1.0 - d.x * d.y * much * smoothstep(0.02, 0.05, gap_) / (1.0 + 1.1 * gap_));
}
