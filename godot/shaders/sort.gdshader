shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "cast.gdshaderinc"
varying vec3 room_at; varying vec3 room_n;   // for the colour of the light
// Cast metal and furniture: pale tops with a fine line round each piece, dark flanks.
// COLOR.r: each piece's own small lot; COLOR.g: how much of the top is hatched; COLOR.b: 1 for wood
varying vec3 vo;
varying vec3 vn;
varying vec3 en;
void vertex() { room_at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; room_n = normalize(mat3(MODEL_MATRIX) * NORMAL); vo = VERTEX; vn = NORMAL; en = MODELVIEW_NORMAL_MATRIX * NORMAL; }
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE), px = max(VIEWPORT_SIZE.y / 720.0, 1.0), a;
	vec2 g = max(vec2(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))), vec2(1e-6));
	if (abs(vn.y) > 0.6) {
		a = engrave(vo, vn, mix(1.0, -0.1, step(0.1, COLOR.g + COLOR.b)), UV, mix(max(l, 0.16), l * 0.55, max(COLOR.g, COLOR.b * 0.55)) + COLOR.r * 0.05, VIEWPORT_SIZE, VERTEX.z);
		vec2 e = min(UV, UV2 - UV) / g, n = UV2 / g / px;
		float line = max(soft(e.x, 1.5 * px) * smoothstep(3.5, 9.0, n.x), soft(e.y, 1.5 * px) * smoothstep(3.5, 9.0, n.y));
		a *= 1.0 - line * 0.9;
	} else a = engrave(vo, vn, facing(en, VERTEX, VIEW_MATRIX), UV, l * (vn.z > 0.5 ? 0.35 : 0.6), VIEWPORT_SIZE, VERTEX.z);
	ALBEDO = sheet(a, FRAGCOORD.xy, VIEWPORT_SIZE, vo, max(l, 0.3), mix(0.10 * l - 0.16, 0.20 + 0.30 * l, COLOR.b), plates > 1.5 ? 20.0 + step(0.5, COLOR.b) : 0.0);   // lead is cold, wood warm
	if (plates > 1.5) { vec3 way = normalize(room_at - CAMERA_POSITION_WORLD), n = normalize(room_n); n *= -sign(dot(n, way)); ALBEDO = cast(ALBEDO, room_at, n, way, l, a, 0.0, 0.7); }
}
