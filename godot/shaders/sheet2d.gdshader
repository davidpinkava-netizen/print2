shader_type canvas_item;
#include "stock.gdshaderinc"
float h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float ns(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
#include "print.gdshaderinc"
void fragment() { 
	vec2 at = FRAGCOORD.xy;
	float b = printed(UV), nap = clamp(dot(fibres(at), vec3(1.0)) * 14.0, -1.0, 1.0);
	COLOR = vec4(mix(ui_ink * (1.0 + 0.10 * nap), stock(at), b), 1.0);   // the ink lies a little thinner on the high fibres
 }
