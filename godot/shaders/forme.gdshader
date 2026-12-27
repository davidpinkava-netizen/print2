shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
uniform sampler2D art : filter_linear_mipmap, hint_default_white;
uniform sampler2D ink_map : filter_linear, repeat_disable, hint_default_black;
varying vec3 vo;
varying vec3 vn;
void vertex() { vo = VERTEX; vn = NORMAL; }
void fragment() {
	// type is a mirror image of the sheet
	vec2 q = vec2(1.0 - UV.x, UV.y);
	float l = dot(texture(lit_tex, SCREEN_UV).rgb, vec3(0.333));
	float face = smoothstep(0.35, 0.65, 1.0 - texture(art, q).r);
	float edge = smoothstep(0.35, 0.65, 1.0 - texture(art, q + vec2(0.0018, -0.0016)).r);
	float ground = engrave(vo, vn, l * 0.62);
	float ik = texture(ink_map, q).r * 2.0;
	float metal = engrave(vo, vn, l * 2.2 + 0.4);
	float black = smoothstep(ik - 0.12, ik + 0.12, ns(q * vec2(240.0, 330.0)) * 0.8 + 0.12);
	float a = mix(ground * (1.0 - edge), metal * black, face);
	// where the type is inked the ground must stay readable, so ink shows as solid black with a paper rim
	a = max(a, edge * (1.0 - face) * (1.0 - black) * 0.9);
	ALBEDO = mix(ink, paper, a);
}
