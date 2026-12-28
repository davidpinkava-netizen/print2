shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// The face of a block of boxwood: the picture is drawn on it the wrong way round, and stands up in black once the wood round it is cut away.
uniform sampler2D art : filter_linear_mipmap, hint_default_white;
uniform sampler2D cut_map : filter_linear, repeat_disable, hint_default_black;
varying vec3 vo;
varying vec3 vn;
void vertex() { vo = VERTEX; vn = NORMAL; }
void fragment() {
	vec2 q = vec2(1.0 - UV.x, UV.y);
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	float d = 1.0 - texture(art, q).r;
	float gone = smoothstep(0.42, 0.58, texture(cut_map, UV).r + (ns(UV * 46.0) - 0.5) * 0.22);
	float wood = engrave(vo, vn, 1.0, UV, min(l, 0.42), VIEWPORT_SIZE, VERTEX.z);
	float bare = engrave(vo, vn, 1.0, UV, max(l, 0.80), VIEWPORT_SIZE, VERTEX.z);
	float face = smoothstep(0.35, 0.65, d);
	float a = mix(wood, bare, gone) * (1.0 - face);
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l);
}
