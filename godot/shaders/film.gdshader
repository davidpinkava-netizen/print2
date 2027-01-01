shader_type canvas_item;
// The last hand over the picture of the room, beneath the cards: colour, grain, glow, and plates that have slipped.
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
global uniform float breath;
uniform float saturation = 1.0; uniform float contrast = 1.0; uniform float bright = 0.0; uniform float warmth = 0.0; uniform float hue = 0.0; uniform float levels = 0.0;
uniform float grain = 0.0; uniform float grain_size = 1.2; uniform float grain_fast = 12.0; uniform float halo = 0.0; uniform float vignette = 0.0; uniform float slip = 0.0;
uniform float d_dark = 1.0; uniform float d_edges = 1.0; uniform float d_contrast = 1.0; uniform float d_grain = 1.0; uniform float d_size = 1.0; uniform float d_flick = 1.0; uniform float d_sat = 1.0; uniform float d_hue = 0.0;
uniform float d_tint = 0.0; uniform vec3 d_pale = vec3(1.0); uniform vec3 d_deep = vec3(0.0); uniform float d_ghost = 0.0; uniform float d_wave = 0.0; uniform float d_wave_long = 1.0; uniform float d_phase = 0.0;   // see DreamLook
uniform sampler2D trail : filter_linear, repeat_disable;   // what was there a moment ago
uniform float e_psy = 0.0; uniform float e_melt = 0.0; uniform float e_echo = 0.0; uniform float e_inv = 0.0; uniform float e_black = 0.0; uniform float e_flow = 0.0; uniform float end_which = 0.0; uniform float end_sat = 1.0; uniform float end_bands = 2.0; uniform float end_rings = 1.0; uniform float inv_lit = 0.8; uniform float blk_rim = 0.5;   // the end of a dream, see DreamLook.trip
uniform float dreaming = 0.0;   // a dream is darker, its film coarser, and the dark stands closer round the eye
float r2(vec2 k) { return fract(sin(dot(k, vec2(39.346, 11.135))) * 24634.63); }
void fragment() {
	vec2 u = SCREEN_UV, p = SCREEN_PIXEL_SIZE; float px = max(1.0 / p.y / 720.0, 1.0);
	if (dreaming * d_wave > 0.005) {   // as if seen through water or old glass: two slow swells across and one along, and still at the rim
		float w = 6.2832 / d_wave_long, t = d_phase; vec2 o = vec2(sin(u.y * w * 1.5 + t * 0.9) + 0.45 * sin(u.y * w * 3.7 - t * 1.37 + u.x * 2.0), 0.7 * sin(u.x * w * 1.3 + t * 0.71) + 0.3 * sin((u.x + u.y) * w * 2.9 - t * 1.1));
		vec2 rim = smoothstep(vec2(0.0), vec2(0.06), u) * smoothstep(vec2(0.0), vec2(0.06), 1.0 - u); u += o * rim * 0.0052 * d_wave * dreaming;
	}
	float wide_ = p.y / p.x; vec2 m_ = (u - vec2(0.5, 0.45)) * vec2(wide_, 1.0); float r_ = length(m_);
	if (e_melt > 0.005) {   // it runs and breathes round the middle
		float t = e_flow * 6.0, w = 0.10 * sin(r_ * 9.0 - t * 1.1) + 0.06 * sin(r_ * 21.0 + t * 0.7); float s = sin(w * e_melt * smoothstep(0.02, 0.45, r_)), k = cos(w * e_melt * smoothstep(0.02, 0.45, r_)); m_ = mat2(vec2(k, s), vec2(-s, k)) * m_;
		m_ += vec2(sin(m_.y * 13.0 + t), cos(m_.x * 11.0 - t * 0.8)) * 0.014 * e_melt; u = clamp(m_ / vec2(wide_, 1.0) + vec2(0.5, 0.45), vec2(0.001), vec2(0.999));
	}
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
	if (dreaming > 0.005) { float y = clamp(dot(c, vec3(0.3, 0.59, 0.11)), 0.0, 1.0); c *= mix(1.0, 0.80 * pow(y + 0.02, 0.28) / pow(0.62, 0.28), min(dreaming * d_dark, 1.0)) * (1.0 - 0.45 * max(d_dark - 1.0, 0.0) * dreaming);
		if (abs(d_hue) > 0.5) { float a = radians(d_hue) * dreaming, s = sin(a), k = cos(a); vec3 w = vec3(0.57735); c = c * k + cross(w, c) * s + w * dot(w, c) * (1.0 - k); }
		float g = dot(c, vec3(0.3, 0.59, 0.11)); c = mix(c, mix(vec3(g), c, d_sat), dreaming); c = mix(c, mix(d_deep, d_pale, smoothstep(0.0, 0.85, g)), d_tint * dreaming); c = mix(c, (c - 0.22) * d_contrast + 0.22, dreaming);
	}
	if (e_psy > 0.003) {   // light and dark become colours that flow outwards from him
		float y = sqrt(clamp(dot(c, vec3(0.3, 0.59, 0.11)), 0.0, 1.0)), q = y * end_bands + r_ * end_rings - e_flow + end_which; vec3 k = 0.5 + 0.5 * cos(6.2832 * (q + vec3(0.0, 0.34, 0.67)));
		k = mix(vec3(dot(k, vec3(0.3, 0.59, 0.11))), k, end_sat); k *= 0.16 + 1.05 * y; c = mix(c, clamp(k, 0.0, 1.0), e_psy);
	}
	if (e_echo > 0.005) { vec2 v = (SCREEN_UV - vec2(0.5, 0.45)) * 0.965 + vec2(0.5, 0.45); vec3 o = textureLod(trail, v, 0.0).rgb; c = max(c, mix(o, o.gbr, 0.12) * 0.94 * e_echo); }
	if (e_inv > 0.002) { float y = clamp(dot(c, vec3(0.3, 0.59, 0.11)) * 1.6, 0.0, 1.0), k = smoothstep(0.0, 1.0, clamp(e_inv * 1.5 - (1.0 - y) * 0.5, 0.0, 1.0)); c = mix(c, (1.0 - clamp(c * 1.5, 0.0, 1.0)) * inv_lit, k); }   // what is light turns first
	if (grain > 0.005) {
		vec2 k = floor(FRAGCOORD.xy / px / grain_size * 1.25) + floor(breath * grain_fast) * vec2(17.13, 9.71);
		float y = clamp(dot(c, vec3(0.3, 0.6, 0.1)), 0.0, 1.0); c += (r2(k) + r2(k.yx + 7.7) - 1.0) * grain * 0.26 * (0.35 + 2.6 * y * (1.0 - y));
	}
	if (dreaming > 0.005) {   // clots of silver of two sizes, twelve times a second; now and then the whole frame is a shade darker
		float f = floor(breath * 12.0); vec2 q = FRAGCOORD.xy / px / 1.5 / d_size, k = floor(q) + mod(f, 61.0) * vec2(17.13, 9.71), k2 = floor(q / 2.1) + mod(f, 53.0) * vec2(7.31, 23.9);
		float y = clamp(dot(c, vec3(0.3, 0.6, 0.1)), 0.0, 1.0); c += ((r2(k) + r2(k.yx + 7.7) - 1.0) * 0.17 + (r2(k2) - 0.5) * 0.09) * (0.22 + 2.0 * y * (1.0 - y)) * dreaming * d_grain; c *= 1.0 - 0.05 * d_flick * r2(vec2(f, 3.0)) * dreaming;
		vec2 e = (u - 0.5) * vec2(1.0, 0.9); c *= 1.0 - min(0.45 * d_edges, 1.0) * dreaming * (1.0 - 0.7 * e_inv) * smoothstep(0.12, 0.62, length(e));
	}
	vec2 d = (u - 0.5) * vec2(1.0, 0.9); c *= 1.0 - vignette * smoothstep(0.10, 0.62, dot(d, d) * 1.6 + length(d) * 0.35);
	if (d_ghost * dreaming > 0.005) { vec3 old = textureLod(trail, SCREEN_UV, 0.0).rgb; c = mix(c, old, 0.62 * d_ghost * dreaming); }   // both what is gone and what has just come are half there
	if (e_black > 0.001) c *= 1.0 - smoothstep(0.0, 1.0, clamp(e_black * (1.0 + blk_rim) - blk_rim * (1.0 - smoothstep(0.0, 0.95, r_)), 0.0, 1.0));
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
