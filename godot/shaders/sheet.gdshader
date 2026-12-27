shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "print.gdshaderinc"
uniform float is_printed = 0.0;
varying vec3 vo;
varying vec3 vn;
void vertex() { vo = VERTEX; vn = NORMAL; }
void fragment() {
	float l = dot(texture(lit_tex, SCREEN_UV).rgb, vec3(0.333));
	float a = engrave(vo, vn, l);
	if (is_printed > 0.5) a *= printed(UV);
	ALBEDO = mix(ink, paper, a);
}
