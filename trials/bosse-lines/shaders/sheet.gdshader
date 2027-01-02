shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "print.gdshaderinc"
uniform float is_printed = 0.0;
varying vec3 vo;
varying vec3 vn;
void vertex() { vo = VERTEX; vn = NORMAL; }
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	float a = engrave(vo, vn, 1.0, UV, l, VIEWPORT_SIZE, VERTEX.z);
	if (is_printed > 0.5) a *= printed(UV);
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l);
}
