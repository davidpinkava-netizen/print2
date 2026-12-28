shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// Whoever stands at the door: an engraved portrait, let into the daylight with no edge.
uniform sampler2D art : filter_linear_mipmap, hint_default_white;
varying vec3 vo;
void vertex() { vo = VERTEX; }
void fragment() {
	vec2 c = (UV - vec2(0.5, 0.52)) * vec2(2.0, 1.92);
	float r = pow(pow(abs(c.x), 2.6) + pow(abs(c.y), 2.6), 1.0 / 2.6) + (ns(UV * 24.0) - 0.5) * 0.10 + 0.05 * sin((UV.x * 1.24 + UV.y * 0.9) * 330.0);   // the last strokes of the graver run out
	float a = mix(smoothstep(0.06, 0.88, texture(art, UV).r), 1.0, smoothstep(0.905, 0.925, r));
	ALBEDO = sheet(a, FRAGCOORD.xy, VIEWPORT_SIZE, vo, 1.0);
}
