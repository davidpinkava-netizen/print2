shader_type canvas_item;
// What is seen through the looking glass: it bends a little more towards its edge, and catches the light once.
void fragment() {
	vec2 d = UV * 2.0 - 1.0; float r = length(d), e = fwidth(r);
	vec3 c = texture(TEXTURE, 0.5 + d * (0.86 + 0.14 * r * r) * 0.5).rgb;
	float ang = atan(d.y, d.x), arc = smoothstep(0.02, 0.0, abs(r - 0.90) - 0.012) * smoothstep(0.45, 0.30, abs(ang + 2.3));
	c = mix(c, vec3(0.97, 0.955, 0.925), arc * 0.9);
	COLOR = vec4(c, 1.0 - smoothstep(1.0 - e, 1.0, r));
}
