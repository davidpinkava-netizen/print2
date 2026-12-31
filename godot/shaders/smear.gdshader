shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
// Where the Devil was a moment ago: the ink he is printed in has not dried, and drags after him in dry streaks, see Devil.smear().
uniform float hair_ = 1.0; uniform float much = 0.5; uniform float turn_ = 0.0;
varying float lot_;
void vertex() { VERTEX += normalize(TANGENT) * UV2.x * (hair_ - 1.0); lot_ = COLOR.g; }
void fragment() {
	vec2 q = UV + lot_ * vec2(37.0, 91.0); float n = ns(vec2(q.x * 0.10, q.y * 1.9) + turn_) * 0.62 + ns(vec2(q.x * 0.35, q.y * 5.0) + 20.0 + turn_) * 0.38;
	if (n > much) discard;
	ALBEDO = mix(k_ink, k_deep, 0.35) * 0.8;
}
