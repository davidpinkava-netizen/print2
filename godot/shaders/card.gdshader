shader_type canvas_item;
#include "stock.gdshaderinc"
// The paper a card is cut from: fibres, the lines of the mould, stains, spots, a fold, light across it, worn and torn edges, and a ruled line. See Looks.CARD_DIALS.
uniform vec2 size = vec2(400.0, 300.0); uniform vec2 seed = vec2(0.0); uniform float hover = 0.0;
global uniform vec3 u_card_stain; global uniform vec3 u_card_edge; global uniform vec3 u_card_rule;
global uniform float u_c_fibre; global uniform float u_c_laid; global uniform float u_c_stains; global uniform float u_c_fox; global uniform float u_c_light; global uniform float u_c_fold; global uniform float u_c_grit;
global uniform float u_c_ragged; global uniform float u_c_worn; global uniform float u_c_deep; global uniform float u_c_rule; global uniform float u_c_twice; global uniform float u_c_in;
float r1(vec2 k) { return fract(sin(dot(k, vec2(39.346, 11.135))) * 24634.63); }
float ns(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(r1(i), r1(i + vec2(1, 0)), f.x), mix(r1(i + vec2(0, 1)), r1(i + vec2(1, 1)), f.x), f.y); }
float cloud(vec2 p) { return ns(p) * 0.55 + ns(p * 2.3 + 7.0) * 0.3 + ns(p * 5.1 + 3.0) * 0.15; }
void fragment() {
	vec2 p = UV * size, q = p + seed; float e = min(min(p.x, size.x - p.x), min(p.y, size.y - p.y));
	float torn = u_c_ragged * (ns(q / 13.0) * 3.4 + ns(q / 4.0) * 2.2 + ns(q / 1.7) * 0.9); float d = e - torn;
	vec3 c = ui_paper * (1.0 + fibres(q) * 1.5 * u_c_fibre);
	c *= 1.0 - u_c_laid * (0.055 * (0.5 + 0.5 * sin(q.y * 1.5708)) * (0.6 + 0.8 * ns(q / 40.0)) + 0.09 * exp(-pow((mod(q.x, 84.0) - 42.0) / 1.1, 2.0)));
	float w = cloud(q / 120.0); c = mix(c, c * mix(vec3(1.0), u_card_stain, 0.75), u_c_stains * (smoothstep(0.44, 0.74, w) * 0.62 + 0.5 * smoothstep(0.020, 0.0, abs(w - 0.50)) * ns(q / 30.0)));
	vec2 g = floor(q / 26.0), at = (g + 0.2 + 0.6 * vec2(r1(g), r1(g + 9.0))) * 26.0; float big = 1.0 + 3.2 * r1(g + 4.0) * r1(g + 2.0);
	c = mix(c, c * u_card_stain * 0.9, u_c_fox * 0.8 * step(0.72, r1(g + 5.0)) * smoothstep(big, big * 0.3, length(q - at) + ns(q / 2.0) - 0.5));
	c *= 1.0 + u_c_light * 0.22 * (0.45 - dot(UV, vec2(0.55, 0.45)));
	float fold = abs(p.x - size.x * 0.5) ; c *= 1.0 + u_c_fold * (0.10 * exp(-pow((p.x - size.x * 0.5 + 1.5) / 1.3, 2.0)) - 0.20 * exp(-pow((p.x - size.x * 0.5) / 1.0, 2.0)) - 0.05 * exp(-fold / 14.0));
	c *= 1.0 + u_c_grit * 0.30 * (r1(floor(q)) - 0.5);
	float far = 4.0 + 60.0 * u_c_deep; c = mix(c, u_card_edge, clamp(u_c_worn * 0.75 * exp(-max(d, 0.0) / far) * (0.45 + 0.9 * cloud(q / 34.0)), 0.0, 1.0));
	float i = u_c_in + 5.0 * u_c_ragged * 0.6, on = smoothstep(0.5 * u_c_rule + 0.5, 0.5 * u_c_rule - 0.5, abs(e - i)) * step(0.05, u_c_rule);
	on = max(on, u_c_twice * step(0.05, u_c_rule) * smoothstep(1.0, 0.2, abs(e - i - u_c_rule * 0.5 - 2.6)));
	c = mix(c, u_card_rule, on * (0.80 + 0.20 * step(0.25, ns(q / 1.4))));
	if (hover > 0.5) c = mix(c, ui_ink, smoothstep(3.5, 2.5, d));
	COLOR = vec4(c, COLOR.a * smoothstep(-0.5, 0.5, u_c_ragged > 0.0 ? d : 1.0));
}
