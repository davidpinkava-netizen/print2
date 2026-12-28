shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, alpha_to_coverage;
#include "wood.gdshaderinc"
// A figure cut out of the printed sheet, standing up by itself. It is as good a print as the sheet was: worn is how pale.
uniform sampler2D art : filter_linear_mipmap, repeat_disable, hint_default_white;
uniform float worn = 0.0;
varying vec3 vo;
void vertex() { vo = VERTEX; }
void fragment() {
	vec4 t = texture(art, UV);
	float a = smoothstep(0.2, 0.8, t.r);
	float hole = ns(UV * vec2(310.0, 470.0)) * 0.6 + ns(UV * vec2(37.0, 59.0)) * 0.4;
	a = max(a, smoothstep(1.0 - worn - 0.06, 1.0 - worn + 0.06, hole) * step(0.01, worn));
	ALBEDO = sheet(a, FRAGCOORD.xy, VIEWPORT_SIZE, vo * 0.1, 1.0);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
