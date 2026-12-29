shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// cast metal: pale tops with a fine line round each piece, dark flanks. COLOR.r: a little lot of its own; COLOR.g: how dark the top is
varying vec3 vo; varying vec3 vn; varying vec3 en;
void vertex() { vo = VERTEX; vn = NORMAL; en = MODELVIEW_NORMAL_MATRIX * NORMAL; }
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE), px = max(VIEWPORT_SIZE.y / 720.0, 1.0), a;
	vec2 g = vec2(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y))));
	if (abs(vn.y) > 0.6) {
		a = engrave(vo, vn, COLOR.g > 0.1 ? -0.1 : 1.0, UV, mix(max(l, 0.16), l * 0.55, COLOR.g) + COLOR.r * 0.05, VIEWPORT_SIZE, VERTEX.z);
		vec2 e = min(UV, UV2 - UV) / max(g, vec2(1e-6)), n = UV2 / max(g, vec2(1e-6)) / px;
		float line = max(soft(e.x, 1.5 * px) * smoothstep(3.5, 9.0, n.x), soft(e.y, 1.5 * px) * smoothstep(3.5, 9.0, n.y));
		a *= 1.0 - line * 0.9;
	} else a = engrave(vo, vn, facing(en, VERTEX, VIEW_MATRIX), UV, l * (vn.z > 0.5 ? 0.35 : 0.6), VIEWPORT_SIZE, VERTEX.z);
	ALBEDO = sheet(a, FRAGCOORD.xy, VIEWPORT_SIZE, vo, max(l, 0.3));
}
