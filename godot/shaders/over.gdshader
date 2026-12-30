shader_type canvas_item;
// What the cards and bars take of the film that lies over the room, and how worn their print is.
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
global uniform float breath; global uniform vec3 ui_paper;
uniform float saturation = 1.0; uniform float contrast = 1.0; uniform float bright = 0.0; uniform float warmth = 0.0; uniform float hue = 0.0;
uniform float grain_size = 1.2; uniform float grain_fast = 12.0;
uniform float c_take = 0.0; uniform float c_slip = 0.0; uniform float c_wear = 0.0; uniform float c_grain = 0.0;
float r2(vec2 k) { return fract(sin(dot(k, vec2(39.346, 11.135))) * 24634.63); }
float ns(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(r2(i), r2(i + vec2(1, 0)), f.x), mix(r2(i + vec2(0, 1)), r2(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 u = SCREEN_UV, p = SCREEN_PIXEL_SIZE; float px = max(1.0 / p.y / 720.0, 1.0); vec2 at = FRAGCOORD.xy / px;
	vec3 c = textureLod(screen, u, 0.0).rgb;
	if (c_slip > 0.02) { vec2 o = vec2(0.94, 0.34) * c_slip * px * p; c = vec3(textureLod(screen, u + o, 0.0).r, c.g, textureLod(screen, u - o * vec2(0.8, -0.6), 0.0).b); }
	if (c_wear > 0.005) { float dark = 1.0 - smoothstep(0.25, 0.6, dot(c, vec3(0.3, 0.59, 0.11))); float n = ns(at / 1.3) * 0.7 + ns(at / 26.0) * 0.45; c = mix(c, ui_paper, dark * 0.55 * smoothstep(1.02 - c_wear * 0.42, 1.12 - c_wear * 0.30, n)); }
	if (c_take > 0.005) {
		vec3 t = c;
		if (abs(hue) > 0.5) { float a = radians(hue), s = sin(a), k = cos(a); vec3 w = vec3(0.57735); t = t * k + cross(w, t) * s + w * dot(w, t) * (1.0 - k); }
		t = mix(vec3(dot(t, vec3(0.3, 0.59, 0.11))), t, saturation); t = (t - 0.5) * contrast + 0.5 + bright; t *= 1.0 + warmth * vec3(0.16, 0.02, -0.20);
		c = mix(c, t, c_take);
	}
	if (c_grain > 0.005) { float gs = grain_size * px; vec2 k = floor(FRAGCOORD.xy / max(gs, 1.0)) + 61.0 * floor(breath * max(grain_fast, 0.001)); c += (r2(mod(k, 977.0)) - 0.5) * c_grain * 0.55; }
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
