shader_type canvas_item;
// The room is drawn in one ink on one paper; here both become the week's own.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform vec3 inkc : source_color; uniform vec3 paperc : source_color;
const vec3 I = vec3(0.173, 0.145, 0.114), P = vec3(0.925, 0.886, 0.816);
void fragment() {
	vec3 c = texture(screen, SCREEN_UV).rgb;
	float v = clamp(dot(c - I, P - I) / dot(P - I, P - I), 0.0, 1.06);
	COLOR = vec4(mix(inkc, paperc, v), 1.0);
}
