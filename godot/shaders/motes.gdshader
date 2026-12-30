shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Dust in the beam of the sun: every speck drifts slowly, turns now and then to catch the light, and is lost again.
global uniform float sun; global uniform vec2 beam; global uniform vec3 p_high; global uniform float plates; global uniform vec3 k_shine; global uniform float k_dust;
varying float seen; varying vec2 at;
float h(float n) { return fract(sin(n * 91.17) * 43758.55); }
void vertex() {
	float n = float(VERTEX_ID / 4); vec2 c = VERTEX.xy; at = c;
	float along = fract(h(n) + TIME * 0.006 * (0.5 + h(n + 7.0))) * 3.1;
	vec3 p = vec3(3.35, 1.91, 1.72) - vec3(1.0, beam.x, beam.y) * along;
	p.yz += (vec2(h(n + 1.0), h(n + 2.0)) - 0.5) * vec2(0.62, 0.72) + 0.03 * vec2(sin(TIME * 0.31 + n), cos(TIME * 0.23 + n * 1.7));
	vec4 v = VIEW_MATRIX * vec4(p, 1.0);
	float catches = pow(0.5 + 0.5 * sin(TIME * (0.4 + h(n + 3.0)) + n * 2.4), 3.0);
	seen = catches * step(0.05, p.y) * sun * smoothstep(0.0, 0.5, along);
	v.xy += c * (0.0013 + 0.0016 * h(n + 4.0)) * max(-v.z, 0.6);
	POSITION = PROJECTION_MATRIX * v;
}
void fragment() { if (seen < 1.36 - 1.01 * k_dust || dot(at, at) > 1.0) discard; ALBEDO = plates > 1.5 ? k_shine : p_high; }
