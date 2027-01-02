shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "print.gdshaderinc"
#include "cast.gdshaderinc"
#include "street.gdshaderinc"
uniform float is_printed = 0.0;
uniform float lot = 0.2;     // which of the four papers it is, 0 to 1. Its own for good: it once came from where the sheet stood, and changed at every step it was carried
uniform float faces = 0.0;   // which way a hung sheet looks along z; its back is bare
uniform float there = 1.0;   // a sheet coming into sight, speck by speck
varying vec3 vo;
varying float wz;
varying vec3 at;
varying vec3 vn;
void vertex() { vo = vec3(VERTEX.x, 0.0, VERTEX.z); wz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).z; vn = vec3(0.0, 1.0, 0.0); at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (there < 1.0 && ns(UV * vec2(70.0, 96.0)) * 0.6 + ns(UV * vec2(9.0, 12.0)) * 0.4 > there) discard;
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	float a = engrave(vo, vn, 1.0, UV, l, VIEWPORT_SIZE, VERTEX.z);
	if (is_printed > 0.5 && (CAMERA_POSITION_WORLD.z - wz) * faces >= 0.0) a *= printed(UV);
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l, plates > 1.5 ? step(0.75, l) * 0.2 : heat(at, l) + 0.50 * l, plates > 1.5 ? 10.0 + lot * 0.98 : remote(at) * 0.6);
	if (plates > 1.5) ALBEDO = mix(ALBEDO, k_ink, dusky(at, CAMERA_POSITION_WORLD));
	if (plates > 1.5) { vec3 n = normalize(cross(dFdx(at), dFdy(at))), way = normalize(at - CAMERA_POSITION_WORLD); n *= -sign(dot(n, way)); ALBEDO = cast(ALBEDO, at, n, way, l, a, 0.0, 0.8); }
	if (at.x < -2.31 && at.y > 1.4) ALBEDO = mix(k_ink, ALBEDO, 0.20);   // those on the lines in the room behind hang in its shade
	if (out_there(at)) { vec3 way_ = normalize(at - CAMERA_POSITION_WORLD), mo_ = normalize(moon_ - CAMERA_POSITION_WORLD); ALBEDO = mix(ALBEDO, night_air(way_, mo_, 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y)), murk(distance(at, CAMERA_POSITION_WORLD), way_, mo_)); ALBEDO = swallowed(ALBEDO, distance(at, CAMERA_POSITION_WORLD), at.y); }
}
