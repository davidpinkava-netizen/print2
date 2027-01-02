shader_type spatial;
render_mode cull_disabled, specular_disabled;
// The Devil in the grey picture: red only, Plate puts the contours in green. The hair must be as long here as in the other.
uniform float hair_ = 1.0;
void vertex() { VERTEX += normalize(TANGENT) * UV2.x * (hair_ - 1.0); }
void fragment() { ALBEDO = vec3(0.8, 0.0, 0.0); ROUGHNESS = 1.0; SPECULAR = 0.0; METALLIC = 0.0; }
