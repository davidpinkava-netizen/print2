shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
varying vec3 vo;
varying vec3 vn;
varying vec3 en;
void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vo = VERTEX * sc;
	vn = NORMAL;
	en = MODELVIEW_NORMAL_MATRIX * NORMAL;
}
void fragment() {
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	float a = engrave(vo, vn, facing(en, VERTEX, VIEW_MATRIX), UV, l, VIEWPORT_SIZE, VERTEX.z);
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l);
}
