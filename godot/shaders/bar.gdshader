shader_type canvas_item;
// The bars at the head and foot: solid ink, torn along the side that meets the room.
uniform vec2 size = vec2(1280.0, 60.0); uniform float side = 0.0;   // 1 the head, -1 the foot, 0 a panel of its own
global uniform float u_c_bar;
float r1(vec2 k) { return fract(sin(dot(k, vec2(39.346, 11.135))) * 24634.63); }
float ns(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(r1(i), r1(i + vec2(1, 0)), f.x), mix(r1(i + vec2(0, 1)), r1(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = UV * size; float d = side > 0.5 ? size.y - p.y : side < -0.5 ? p.y : min(min(p.x, size.x - p.x), min(p.y, size.y - p.y));
	d -= u_c_bar * (ns(p / 13.0) * 3.4 + ns(p / 4.0) * 2.2 + ns(p / 1.7) * 0.9);
	COLOR.a *= smoothstep(-0.5, 0.5, u_c_bar > 0.0 ? d : 1.0);
}
