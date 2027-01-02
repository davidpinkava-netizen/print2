shader_type canvas_item;
uniform vec3 inkc : source_color = vec3(0.2, 0.188, 0.173);
uniform vec3 paperc : source_color = vec3(0.941, 0.922, 0.882);
float h2(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float ns(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
#include "print.gdshaderinc"
void fragment() { COLOR = vec4(mix(inkc, paperc, printed(UV)), 1.0); }
