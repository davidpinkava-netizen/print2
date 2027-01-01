shader_type canvas_item;
// The last hand over the picture of the room, beneath the cards: colour, grain, glow, and plates that have slipped.
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
global uniform float breath;
uniform float saturation = 1.0; uniform float contrast = 1.0; uniform float bright = 0.0; uniform float warmth = 0.0; uniform float hue = 0.0; uniform float levels = 0.0;
uniform float grain = 0.0; uniform float grain_size = 1.2; uniform float grain_fast = 12.0; uniform float halo = 0.0; uniform float vignette = 0.0; uniform float slip = 0.0;
uniform float dreaming = 0.0;   // a dream is darker, its film coarser, and the dark stands closer round the eye
float r2(vec2 k) { return fract(sin(dot(k, vec2(39.346, 11.135))) * 24634.63); }
void fragment() {
	vec2 u = SCREEN_UV, p = SCREEN_PIXEL_SIZE; float px = max(1.0 / p.y / 720.0, 1.0);
	vec3 c = textureLod(screen, u, 0.0).rgb;
	if (slip > 0.02) { vec2 o = vec2(0.94, 0.34) * slip * px * p; c = vec3(textureLod(screen, u + o, 0.0).r, c.g, textureLod(screen, u - o * vec2(0.8, -0.6), 0.0).b); }
	if (halo > 0.005) {
		vec3 g = vec3(0.0);
		for (int i = 0; i < 16; i++) { float a = float(i) * 2.399963, r = sqrt(float(i) + 0.5) * 7.0 * px; vec3 s = textureLod(screen, u + vec2(cos(a), sin(a)) * r * p, 0.0).rgb; g += s * smoothstep(0.62, 0.95, dot(s, vec3(0.3, 0.6, 0.1))); }
		c = 1.0 - (1.0 - c) * (1.0 - g / 16.0 * halo * vec3(1.0, 0.86, 0.72));
	}
	if (abs(hue) > 0.5) { float a = radians(hue), s = sin(a), k = cos(a); vec3 w = vec3(0.57735); c = c * k + cross(w, c) * s + w * dot(w, c) * (1.0 - k); }
	c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, saturation);
	c = (c - 0.5) * contrast + 0.5 + bright;
	c *= 1.0 + warmth * vec3(0.16, 0.02, -0.20);
	if (levels > 0.02) { float n = mix(14.0, 2.0, levels); vec3 s = c * n + 0.5; c = mix(c, (floor(s) - 1.0 + smoothstep(-0.16, 0.16, fract(s)) + smoothstep(0.84, 1.16, fract(s))) / n, smoothstep(0.02, 0.10, levels)); }
	if (dreaming > 0.005) { float y = clamp(dot(c, vec3(0.3, 0.59, 0.11)), 0.0, 1.0); c *= mix(1.0, 0.80 * pow(y + 0.02, 0.28) / pow(0.62, 0.28), dreaming); }
	if (grain > 0.005) {
		vec2 k = floor(FRAGCOORD.xy / px / grain_size * 1.25) + floor(breath * grain_fast) * vec2(17.13, 9.71);
		float y = clamp(dot(c, vec3(0.3, 0.6, 0.1)), 0.0, 1.0); c += (r2(k) + r2(k.yx + 7.7) - 1.0) * grain * 0.26 * (0.35 + 2.6 * y * (1.0 - y));
	}
	if (dreaming > 0.005) {   // clots of silver of two sizes, twelve times a second; now and then the whole frame is a shade darker
		float f = floor(breath * 12.0); vec2 q = FRAGCOORD.xy / px / 1.5, k = floor(q) + mod(f, 61.0) * vec2(17.13, 9.71), k2 = floor(q / 2.1) + mod(f, 53.0) * vec2(7.31, 23.9);
		float y = clamp(dot(c, vec3(0.3, 0.6, 0.1)), 0.0, 1.0); c += ((r2(k) + r2(k.yx + 7.7) - 1.0) * 0.17 + (r2(k2) - 0.5) * 0.09) * (0.22 + 2.0 * y * (1.0 - y)) * dreaming; c *= 1.0 - 0.05 * r2(vec2(f, 3.0)) * dreaming;
		vec2 e = (u - 0.5) * vec2(1.0, 0.9); c *= 1.0 - 0.45 * dreaming * smoothstep(0.12, 0.62, length(e));
	}
	vec2 d = (u - 0.5) * vec2(1.0, 0.9); c *= 1.0 - vignette * smoothstep(0.10, 0.62, dot(d, d) * 1.6 + length(d) * 0.35);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
