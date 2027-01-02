shader_type canvas_item;
#include "stock.gdshaderinc"
#include "cardpaper.gdshaderinc"
float h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float ns(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
#include "print.gdshaderinc"
void fragment() { 
	// the same stock as the cards, with the same settings; its texture keeps its size however large the sheet is held
	vec2 at = FRAGCOORD.xy, size = max(floor(vec2(1.0 / max(fwidth(UV.x), 1e-5), 1.0 / max(fwidth(UV.y), 1e-5)) * SCREEN_PIXEL_SIZE.y * 720.0 + 0.5), vec2(20.0)); float d; vec3 paper = card_paper(UV * size, size, vec2(311.0, 127.0), d);
	float b = printed(UV), nap = clamp(dot(fibres(at), vec3(1.0)) * 14.0, -1.0, 1.0);
	COLOR = vec4(mix(ui_ink * (1.0 + 0.10 * nap), paper, b), COLOR.a * smoothstep(-0.5, 0.5, u_c_ragged > 0.0 ? d : 1.0));   // the ink lies a little thinner on the high fibres
 }
