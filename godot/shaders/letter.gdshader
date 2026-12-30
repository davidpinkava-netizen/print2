shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
varying vec3 vo; varying vec3 vn; varying vec3 en;
void vertex() { vo = VERTEX; vn = NORMAL; en = MODELVIEW_NORMAL_MATRIX * NORMAL; }
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	float a = abs(vn.y) > 0.6 ? 0.0 : engrave(vo, vn, facing(en, VERTEX, VIEW_MATRIX), UV, l * 0.75, VIEWPORT_SIZE, VERTEX.z);
	ALBEDO = sheet(a, FRAGCOORD.xy, VIEWPORT_SIZE, vo, 0.4, 0.09, plates > 1.5 ? 20.0 : 0.0);
}
