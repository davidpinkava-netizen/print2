// What reaches the paper. ink_map and press_map are measured where the player beat and pulled.
uniform sampler2D art : filter_linear_mipmap, hint_default_white;
uniform sampler2D ink_map : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D press_map : filter_linear, repeat_disable, hint_default_black;
uniform float wet = 0.5;
uniform vec2 shift = vec2(0.0);

float speck(vec2 p) { return ns(p * 230.0) * 0.55 + ns(p * 610.0) * 0.45; }
// 1 = bare paper, 0 = ink
float printed(vec2 uv) {
	// the page is smaller than the paper round it
	vec2 q = (uv - 0.5) * vec2(34.0 / 29.0, 45.0 / 39.6) + 0.5 - shift;
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) return 1.0;
	float ik = texture(ink_map, q).r * 2.0;
	float pr = texture(press_map, q).r * 2.0;
	float take = ik * smoothstep(0.15, 0.85, pr) * mix(0.55, 1.0, smoothstep(0.1, 0.4, wet));
	float fat = clamp((ik - 1.25) * 0.5 + max(pr - 1.25, 0.0) * 0.35 + max(wet - 0.72, 0.0) * 0.9, 0.0, 0.46);
	// seen small, a hatched part takes its true share of ink, so the white between the lines stays open; seen large, each line has its own edge
	vec2 tex = vec2(textureSize(art, 0));
	float lod = log2(max(max(length(dFdx(q) * tex), length(dFdy(q) * tex)), 1e-4));
	float sharp = 1.0 - textureLod(art, q, max(lod - 0.6, 0.0)).r;
	float small = smoothstep(-1.0, 0.3, lod);
	float line = smoothstep(mix(0.34, 0.06, small), mix(0.62, 0.88, small), sharp);
	float soft = 1.0 - textureLod(art, q, 2.6).r;
	float d = max(line, smoothstep(0.50 - fat, 0.56 - fat, soft) * step(0.02, fat));
	float hold = smoothstep(take - 0.10, take + 0.10, speck(uv * vec2(1.0, 1.4)) * 0.95 + 0.04);
	return 1.0 - d * (1.0 - hold);
}
