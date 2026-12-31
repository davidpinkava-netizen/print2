shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Dust shaken out of the joints of the press when the pull comes home: it falls in a thin veil, slows, spreads and is gone.
global uniform vec3 p_high; global uniform float plates; global uniform vec3 k_shine;
uniform float since = 9.0;
varying float seen; varying vec2 at;
float h(float n) { return fract(sin(n * 78.31) * 43758.55); }
void vertex() {
	float n = float(VERTEX_ID / 4), t = since - 0.35 * h(n + 1.0) * h(n + 2.0), life = 1.3 + 1.7 * h(n + 3.0); vec2 c = VERTEX.xy; at = c;
	bool cap = h(n + 4.0) < 0.35; float joint = floor(h(n + 5.0) * 3.0) - 1.0;   // from under the cap, or from where the head goes into the cheeks
	vec3 p = cap ? vec3((h(n + 6.0) - 0.5) * 0.98, 2.02, 0.145) : vec3(joint * 0.335 + (h(n + 6.0) - 0.5) * 0.16, 1.572, 0.12 + 0.03 * h(n + 7.0));
	float big = pow(h(n + 8.0), 4.0), slow = mix(0.24, 0.95, big * 0.7 + 0.3 * h(n + 9.0)), u = max(t, 0.0);
	p.y -= slow * (u - 0.12 * (1.0 - exp(-u / 0.12)));
	p.xz += (vec2(h(n + 10.0), h(n + 11.0)) - vec2(0.5, 0.35)) * 0.13 * (1.0 - exp(-u * 1.4)) + 0.008 * sin(vec2(2.1, 1.7) * u + n);
	vec4 v = VIEW_MATRIX * vec4(p, 1.0);
	seen = step(0.0, t) * smoothstep(0.0, 0.06, t) * (1.0 - smoothstep(0.35, 1.0, t / life)) * (0.35 + 0.65 * h(n + 12.0));
	v.xy += c * (0.0013 + 0.0022 * big) * max(-v.z, 0.6);
	POSITION = PROJECTION_MATRIX * v;
}
void fragment() { ALBEDO = plates > 1.5 ? k_shine : p_high; ALPHA = seen * smoothstep(1.0, 0.25, dot(at, at)) * 0.95; }
