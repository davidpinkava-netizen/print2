shader_type spatial;
render_mode cull_disabled, unshaded, shadows_disabled, fog_disabled;
// The Devil as a mere outline, for his own shadow, see shade.gd.
uniform float hair_ = 1.0;
void vertex() { VERTEX += normalize(TANGENT) * UV2.x * (hair_ - 1.0); }
void fragment() { ALBEDO = vec3(1.0); }
