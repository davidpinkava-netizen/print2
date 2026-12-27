shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
varying vec3 vo;
varying vec3 vn;
void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vo = VERTEX * sc;
	vn = NORMAL;
}
void fragment() {
	float l = dot(texture(lit_tex, SCREEN_UV).rgb, vec3(0.333));
	ALBEDO = mix(ink, paper, engrave(vo, vn, l));
}
