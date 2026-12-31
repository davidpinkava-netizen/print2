shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// The night sky, ruled in level lines that grow heavier upward, with a bare moon.
uniform vec3 moon = vec3(0.0, 0.5, 1.0);
varying vec3 dir;
void vertex() { dir = VERTEX; }
void fragment() {
	vec3 d = normalize(dir), mo = normalize(moon);
	float up = asin(clamp(d.y, -1.0, 1.0)), away = acos(clamp(dot(d, mo), -1.0, 1.0));
	float cloud = ns(vec2(d.x * 6.0 + d.z * 2.3, up * 17.0 + d.z * 2.0) + 40.0) * 0.6 + ns(vec2(d.x * 13.0 - d.z * 5.0, up * 41.0) + 90.0) * 0.4;
	float k = mix(0.16, 0.66, smoothstep(0.0, 0.75, up)) + (cloud - 0.5) * 0.55;
	k *= smoothstep(0.07, 0.42, away); float glow_ = exp(-away * away * 2.6) * (0.75 + 0.5 * cloud);   // the moon lights the haze round it: whatever stands there is seen black against it
	k = mix(k, 0.10, clamp(glow_ * 1.15, 0.0, 1.0) * step(1.5, plates));
	float c = up * 600.0 + sin(atan(d.x, d.z) * 9.0) * 1.6, w = max(length(vec2(dFdx(c), dFdy(c))), 1e-5);
	float a = 1.0 - cuts(c, (d.x + d.z * 0.4) * 300.0, w, w, clamp(k, -0.05, 0.8), max(gap * max(VIEWPORT_SIZE.y / 720.0, 1.0), 2.0) * 1.7);
	float px = 1.4 * length(vec2(dFdx(away), dFdy(away)));
	a = max(a, 1.0 - smoothstep(0.052 - px, 0.052, away));                       // the disc
	a *= smoothstep(px * 0.5, px * 1.2, abs(away - 0.053));                         // and its rim
	if (plates > 1.5) { vec3 c_ = mix(mix(k_ink, k_wall_dim, 0.42), mix(k_wall_half, k_wall, 0.35), clamp(glow_, 0.0, 1.0)); ALBEDO = mix(mix(k_ink, k_deep, 0.5), c_, contour(a, SCREEN_UV, VIEWPORT_SIZE, dir)); if (away < 0.052) ALBEDO = mix(k_wall, k_shine, 0.5) * (0.88 + 0.12 * ns(d.xy * 60.0)); }
	else ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, dir), FRAGCOORD.xy, VIEWPORT_SIZE, dir * 0.2, 1.0);
}
