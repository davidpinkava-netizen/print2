shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// The thread of smoke from a candle just put out.
global uniform vec3 p_ground; uniform float age = 0.0;
varying vec2 at;
void vertex() {
	at = UV; float up = UV.y, w = 0.0018 + up * 0.010;
	vec4 v = VIEW_MATRIX * (MODEL_MATRIX * vec4(0.0, up * 0.55, 0.0, 1.0));
	v.x += (UV.x - 0.5) * w * 2.0 + up * up * 0.05 * sin(up * 9.0 - TIME * 2.1) + up * 0.02 * sin(up * 21.0 - TIME * 3.7);
	POSITION = PROJECTION_MATRIX * v;
}
void fragment() {
	float a = (1.0 - abs(at.x - 0.5) * 2.0) * smoothstep(age * 1.4 - 0.25, age * 1.4, 1.0 - at.y + age) * smoothstep(age * 0.9, 0.0, at.y - age * 0.9) * (1.0 - age);
	if (a < 0.25 + 0.5 * fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.9, 78.2))) * 43758.5)) discard;
	ALBEDO = p_ground;
}
