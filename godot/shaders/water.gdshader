shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "mirror.gdshaderinc"
#include "cast.gdshaderinc"
// Water standing in a trough or a pail. It is quiet: one looks down into the dark of it, ruled across as the engravers ruled water,
// and on its skin lies the room, wavering a little: the pale wall, the posts, a window, a flame.
uniform float murk = 0.0;    // 0 clean water, 1 lye with the ink of many formes in it
uniform float stirred = 0.0; // how far something has set it moving, 0..1
varying vec3 at;
varying vec2 rim;            // 0 to 1 across a trough
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; rim = UV; }
float swell(vec2 p, float t) {
	return ns(vec2(p.x * 0.055 + t * 0.10, p.y * 0.16 + seed + t * 0.05)) * 0.7 + ns(vec2(p.x * 0.14 - t * 0.13, p.y * 0.34 + 9.0 + seed)) * 0.3
		+ stirred * 0.35 * sin(p.y * 0.8 + p.x * 0.25 + breath * 5.0) * sin(p.x * 0.42 - breath * 3.4);
}
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE), px = max(VIEWPORT_SIZE.y / 720.0, 1.0), t = breath * 0.45, light = clamp(l * 1.15, 0.0, 1.0);
	vec2 p = at.xz * 100.0, q = FRAGCOORD.xy / px; float s = swell(p, t), e = 1.2;
	vec2 tilt = (vec2(swell(p + vec2(e, 0.0), t), swell(p + vec2(0.0, e), t)) - s) / e * (0.55 + 1.6 * stirred);
	vec3 way = normalize(at - CAMERA_POSITION_WORLD), n = normalize(vec3(-tilt.x, 1.0, -tilt.y)), r = reflect(way, n); float flame, seen = room_seen(at, r, flame);
	float skin = 0.42 + 0.58 * pow(1.0 - clamp(-dot(way, n), 0.0, 1.0), 2.0), bite = (ns(q * 0.75 / k_bite_size) * 0.6 + r2(floor(q * 1.4 / k_bite_size)) * 0.4 - 0.5) * k_bite;
	float body = mix(0.20, 0.07, murk) * (0.35 + 0.65 * light) + 0.05 * (s - 0.5);
	float v = body + seen * skin * mix(1.0, 0.75, murk) * (0.35 + 0.65 * light);
	// ruled across, each line giving a little as the water lifts it
	float run = p.y + s * 2.6, w = max(length(vec2(dFdx(run), dFdy(run))), 1e-6), wa = max(length(dFdx(p)), length(dFdy(p))), m = max(gap * px * (plates > 1.5 ? k_gap : 1.0), 2.0) * 1.1;
	float bare = 1.0 - cuts(run, p.x, wa, w, clamp(0.92 - 1.15 * v, 0.0, 0.95), m);
	float bright = smoothstep(0.50, 0.56, v + bite * 0.12);   // a window lies on it whole
	if (plates > 1.5) {
		vec3 dk = mix(k_ink, k_deep, 0.55), mid = mix(k_wall_dim, k_wood_dim, 0.25 + 0.55 * murk), hi = mix(k_wall_half, k_wall_dim, 0.25 + 0.4 * murk);
		vec3 c = mix(dk, mix(mid, hi, smoothstep(0.24, 0.34, v + bite * 0.10)), bare * smoothstep(0.03, 0.12, v));
		c = mix(c, mix(dk, mix(k_shine, hi, murk * 0.4), 0.35 + 0.65 * bare), bright);
		ALBEDO = mix(cast(c, at, n, way, l, bare, 0.0, 0.8), k_flame, flame);
	} else ALBEDO = sheet(clamp(max(bare * 0.8, bright), 0.0, 1.0), FRAGCOORD.xy, VIEWPORT_SIZE, at, light, flame, 0.0);
}
