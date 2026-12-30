shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// Still water in a trough: dark, with long broken glints that drift a little, and in it the window and the candles.
uniform float murk = 0.0;    // 0 clean water, 1 lye with the ink of many formes in it
uniform float stirred = 0.0; // how far something has set it moving, 0..1
global uniform float sun;
varying vec3 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float swell(vec2 p, float t) {
	float bend = sin(p.x * 0.07 + t * 0.7) * 1.2 + sin(p.x * 0.17 - t) * 0.5;
	return ns(vec2(p.x * 0.040 + t * 0.09, (p.y + bend) * 0.36 + seed)) * 0.55 + ns(vec2(p.x * 0.085 - t * 0.12, (p.y + bend) * 0.95 + 9.0 + seed)) * 0.30 + ns(p * 0.035 + seed + 40.0) * 0.15;
}
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE), px = max(VIEWPORT_SIZE.y / 720.0, 1.0), t = breath * 0.55;
	vec2 p = at.xz * 100.0, q = FRAGCOORD.xy / px;
	float s = swell(p, t) + stirred * 0.09 * sin(p.y * 1.3 + p.x * 0.35 + breath * 5.0) * sin(p.x * 0.5 - breath * 3.0), bite = (ns(q * 0.75 / k_bite_size) * 0.6 + r2(floor(q * 1.4 / k_bite_size)) * 0.4 - 0.5) * k_bite;
	vec2 tilt = vec2(swell(p + vec2(0.6, 0.0), t) - s, swell(p + vec2(0.0, 0.6), t) - s) * (0.16 + 0.5 * stirred);
	vec3 r = reflect(normalize(at - CAMERA_POSITION_WORLD), normalize(vec3(tilt.x, 1.0, tilt.y)));
	// lines along the water, as the engravers ruled it
	float run = p.y + sin(p.x * 0.07 + t * 0.7) * 1.2 + s * 2.0, w = max(length(vec2(dFdx(run), dFdy(run))), 1e-6), wa = max(length(dFdx(p)), length(dFdy(p)));
	float m = max(gap * px * (plates > 1.5 ? k_gap : 1.0), 2.0) * 1.1, light = clamp(l * 1.15, 0.0, 1.0);
	float cover = cuts(run, p.x, wa, w, clamp(0.94 - 0.55 * smoothstep(0.42, 0.72, s) * light + murk * 0.05, 0.0, 0.97), m), bare = 1.0 - cover;
	float shine = smoothstep(0.635, 0.655, s + bite * 0.10 - murk * 0.05), half_ = smoothstep(0.50, 0.52, s + bite * 0.10);
	// the sun window, seen in the water
	float k = r.x > 0.01 ? (3.40 - at.x) / r.x : -1.0; vec3 hit = at + r * k;
	float pane = k > 0.0 && abs(hit.y - 1.91) < 0.34 && abs(hit.z - 1.72) < 0.38 && abs(hit.z - 1.72) > 0.03 ? 1.0 - evening : 0.0;
	float fire = 0.0;
	for (int i = 0; i < 5; i++) {
		vec3 c = CANDLES[i] + vec3(0.0, 0.03, 0.0) - at; float a = max(dot(c, r), 0.0);
		fire = max(fire, (1.0 - smoothstep(0.022, 0.030, length((c - r * a) * vec3(1.0, 0.45, 1.0)))) * (i == 2 ? 1.0 : candles));
	}
	if (plates > 1.5) {
		vec3 dk = mix(k_ink, k_deep, 0.5), mid = mix(k_wall_dim, k_wood_dim, 0.45 + 0.4 * murk), hi = mix(k_shine, k_wall_half, 0.25 + 0.55 * murk);
		vec3 c = mix(dk, mix(dk, mid, step(0.12, light)), half_);
		c = mix(c, mix(mid, hi, step(0.30, light)), shine);
		c = mix(dk, c, clamp(bare * 1.6 + shine * 0.45, 0.0, 1.0));
		c = mix(c, mix(k_shine, dk, cover * 0.35), pane * step(0.25 - s * 0.2, light));
		ALBEDO = mix(c, k_flame, fire);
	} else ALBEDO = sheet(clamp(bare + shine * 0.5, 0.0, 1.0), FRAGCOORD.xy, VIEWPORT_SIZE, at, light, fire, 0.0);
}
