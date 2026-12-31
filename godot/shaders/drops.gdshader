shader_type canvas_item;
render_mode blend_add, unshaded, skip_vertex_transform;
// The ink of the words come loose from the paper, drop by drop; threshold.gdshader draws one skin over them all. See Threshold.gather().
uniform vec2 size = vec2(544.0, 720.0); uniform vec2 spread = vec2(0.004); uniform float melt = 0.0;   // which pool a drop belongs to, and how far out in it, stands in its own turn and place
varying vec2 at;
float h1(float x) { return fract(sin(x * 12.9898) * 43758.5453); }
void vertex() {
	vec2 a = COLOR.xy, b = COLOR.zw, c = INSTANCE_CUSTOM.xy, d = INSTANCE_CUSTOM.zw; float bead = floor(atan(MODEL_MATRIX[0].y, MODEL_MATRIX[0].x) * 64.0 + 0.5), late = h1(bead + 1.0), me = MODEL_MATRIX[3].x;
	float t = clamp((melt - 0.05) / 0.88, 0.0, 1.0) * 1.22 - 0.16 * late - 0.02 * h1(float(INSTANCE_ID) + 3.0);
	float draw = smoothstep(0.0, 0.34, t), go = smoothstep(0.26, 0.74, t - 0.030 * me), lie = smoothstep(0.66, 1.0, t); go = mix(go, go * go * (3.0 - 2.0 * go), 0.5);
	vec2 way = c - b, side = vec2(-way.y, way.x); vec2 p = mix(a, b, draw) + way * go + side * (h1(bead + 9.0) - 0.5) * 1.1 * sin(go * PI);   // no bead goes quite straight
	p += 0.0035 * vec2(sin(TIME * 5.0 + bead * 2.1 + p.y * 30.0), cos(TIME * 4.3 + bead * 1.3 + p.x * 30.0)) * sin(clamp(t, 0.0, 1.0) * PI);
	p.y += 0.010 * sin(draw * PI) + (1.0 - go) * draw * 0.006 * (0.5 + late);       // it sags a little before it runs
	p = mix(p, d, lie);
	float s = mix(spread.x, spread.y, go) * 1.3 * size.y; at = VERTEX * 6.0; VERTEX = p * size + VERTEX * 6.0 * s; COLOR = vec4(1.0);
}
void fragment() { float w = exp(-0.5 * dot(at, at)); COLOR = vec4(vec3(w * 0.15), 1.0); }
