shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "street.gdshaderinc"
// The night sky, ruled in level lines, with a bare moon that has no edge but its own haze. The same night closes the street at both ends, see street.gdshaderinc.
varying vec3 dir;
void vertex() { dir = VERTEX; }
void fragment() {
	vec3 d = normalize(dir), mo = normalize(moon_ - CAMERA_POSITION_WORLD); float one = 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y), away = acos(clamp(dot(d, mo), -1.0, 1.0)), px = 1.4 * one;
	vec3 c = night_air(d, mo, one);
	vec3 disc = mix(k_wall, k_shine, 0.5) * (0.86 + 0.16 * ns(d.xy * 60.0) - 0.10 * smoothstep(0.45, 0.7, ns(d.xy * 26.0 + 5.0)));
	ALBEDO = mix(disc, mix(c, disc, 0.55 * exp(-max(away - 0.050, 0.0) * 26.0)), smoothstep(0.050 - px, 0.053 + px, away)) + mix(k_flame, k_wall, 0.3) * halo(CAMERA_POSITION_WORLD, d, 200.0) * 0.55;
	ALBEDO = swallowed(ALBEDO, 40.0, 9.0);
}
