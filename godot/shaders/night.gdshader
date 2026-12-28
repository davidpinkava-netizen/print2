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
	k *= smoothstep(0.07, 0.42, away);
	float c = up * 600.0 + sin(atan(d.x, d.z) * 9.0) * 1.6, w = max(length(vec2(dFdx(c), dFdy(c))), 1e-5);
	float a = 1.0 - cuts(c, (d.x + d.z * 0.4) * 300.0, w, w, clamp(k, -0.05, 0.8), max(gap * max(VIEWPORT_SIZE.y / 720.0, 1.0), 2.0) * 1.7);
	float px = 1.4 * length(vec2(dFdx(away), dFdy(away)));
	a = max(a, 1.0 - smoothstep(0.052 - px, 0.052, away));                       // the disc
	a *= smoothstep(px * 0.5, px * 1.2, abs(away - 0.053));                         // and its rim
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, dir), FRAGCOORD.xy, VIEWPORT_SIZE, dir * 0.2, 1.0);
}
