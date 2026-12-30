shader_type canvas_item;
#include "stock.gdshaderinc"
#include "cardpaper.gdshaderinc"
// A card: its paper, see cardpaper.gdshaderinc, and a ruled line. See Looks.CARD_DIALS.
uniform vec2 size = vec2(400.0, 300.0); uniform vec2 seed = vec2(0.0); uniform float hover = 0.0;
global uniform vec3 u_card_rule; global uniform float u_c_rule; global uniform float u_c_twice; global uniform float u_c_in;
void fragment() {
	vec2 p = UV * size; float e = min(min(p.x, size.x - p.x), min(p.y, size.y - p.y)), d; vec3 c = card_paper(p, size, seed, d);
	float i = u_c_in + 5.0 * u_c_ragged * 0.6, on = smoothstep(0.5 * u_c_rule + 0.5, 0.5 * u_c_rule - 0.5, abs(e - i)) * step(0.05, u_c_rule);
	on = max(on, u_c_twice * step(0.05, u_c_rule) * smoothstep(1.0, 0.2, abs(e - i - u_c_rule * 0.5 - 2.6)));
	c = mix(c, u_card_rule, on * (0.80 + 0.20 * step(0.25, cns((p + seed) / 1.4))));
	if (hover > 0.5) c = mix(c, ui_ink, smoothstep(3.5, 2.5, d));
	COLOR = vec4(c, COLOR.a * smoothstep(-0.5, 0.5, u_c_ragged > 0.0 ? d : 1.0));
}
