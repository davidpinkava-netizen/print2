shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
varying vec3 vo;
varying vec3 vn;
varying vec3 en;
varying vec3 at;
uniform float carried = 0.0; // 1: a tool in the hand. The sun does not dye it, or it would change colour at every blow
uniform float stuff = 0.0;   // 20: lead and other pale metal, see look()
global uniform float sun;    // 1 by day: it comes in by the window on the right, see Plate.lights()
global uniform vec2 beam;    // how it falls: down and along, for every step into the room
global uniform float sunlit; // how warm it is: least in the morning
global uniform float k_ages; global uniform float k_lift; global uniform float k_sheen; global uniform float pool;   // 1 when there is close work on the stone
// How much more than candle-light falls here. The light itself, l, knows what stands in the way.
float bright(float l) {
	vec2 w = at.yz + (3.40 - at.x) * beam;     // back along the beam to the window
	float in_beam = step(abs(w.x - 1.91), 0.36) * step(abs(w.y - 1.72), 0.41) * step(at.x, 3.3);
	vec2 q_ = (w - vec2(1.91, 1.72)) * 100.0, d_ = abs(fract(vec2(q_.x / 17.0 + q_.y / 11.6, q_.x / 17.0 - q_.y / 11.6)) - 0.5);   // the bar down the middle and the leads throw their shadows, soft from so far off
	in_beam *= (1.0 - 0.72 * (1.0 - smoothstep(1.2, 3.8, abs(q_.y)))) * (1.0 - 0.30 * smoothstep(0.36, 0.48, max(d_.x, d_.y)));
	float near = (1.0 - smoothstep(0.20, 0.54, length((at.xz - vec2(2.38, 1.20)) * vec2(1.0, 1.15)))) * step(0.74, at.y) * step(at.y, 1.1);
	float on_stone = step(0.74, at.y) * step(1.84, at.x);
	in_beam *= 1.0 - 0.72 * pool * on_stone;              // for close work a cloud goes over: the tools must stay plain to see
	return max(sun * in_beam * smoothstep(0.80, 0.96, l), 0.5 * pool * near * smoothstep(0.25, 0.6, l));
}
void vertex() {
	vec3 sc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vo = VERTEX * sc;
	vn = NORMAL;
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	en = MODELVIEW_NORMAL_MATRIX * NORMAL;
}
void fragment() {
	if (stuff > 37.5 && stuff < 38.5) { vec3 v_ = vo * 100.0; if (v_.y < 6.75 + 1.3 * ns(v_.xz * 0.22) + 0.7 * ns(v_.xz * 0.9)) discard; }   // a heap of ash runs out in tongues and specks, not at a line
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	l = mix(l, mix(0.80, l, 0.35), carried * smoothstep(0.1, 0.4, l));   // in the hand it is seen by an even light
	float sunny = bright(l) * (1.0 - carried);
	bool peck = plates > 1.5 && (stuff > 24.5 && stuff < 25.5 || stuff > 28.5 && stuff < 30.5 || stuff > 35.5);
	float nl = facing(en, VERTEX, VIEW_MATRIX), a = peck ? pecked(vo * 100.0, vn, want(dark(l + sunny), nl) * 0.95) : engrave(vo, vn, nl, UV, l + sunny * (plates > 1.5 && tone < 1.2 && (stuff < 0.5 || stuff > 26.5 && stuff < 28.5) ? 0.25 : 1.0), VIEWPORT_SIZE, VERTEX.z);
	if (plates > 1.5) {   // which way does this face, in the room?
		vec3 n = normalize(cross(dFdx(at), dFdy(at))); n *= sign(dot(n, CAMERA_POSITION_WORLD - at));
		float dim = l * (n.y < -0.5 ? 1.0 - k_under : n.x > 0.6 && at.y > 0.02 ? 1.0 - k_under * 0.37 : 1.0) * mix(1.0, 1.0 - k_away, smoothstep(1.6, 3.4, distance(at, vec3(2.0, 1.2, 0.6))));
		ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, dim, sunny, stuff > 0.0 ? stuff + (stuff > 24.5 ? min(heat(at, l), 0.95) : 0.0) : (abs(n.x) > 0.8 && at.x < -2.0 && at.x > -2.36 ? 3.0 : 0.0) + min(heat(at, l), 0.95));
		if (tone >= 1.35 && glow < 0.4 && stuff < 20.5 || (stuff > 29.5 && stuff < 32.5)) ALBEDO = mix(ALBEDO, k_ink, dusky(at, CAMERA_POSITION_WORLD));
		if (k_ages + k_lift + k_sheen > 0.0 && (stuff < 0.5 && tone < 1.35 && glow < 0.4 && tone > 0.05 || (stuff > 26.5 && stuff < 27.5))) {   // each wood its own age: beams smoked, the floor trodden grey, the boarded wall never treated, the press oiled and handled, the furniture pale
			vec3 w = vec3(1.0);
			if (at.y > 2.10) w = vec3(0.60, 0.53, 0.48);
			else if (at.y < 0.03) w = vec3(0.98, 1.06, 1.18);
			else if (at.x < -2.0 && at.x > -2.45) w = vec3(0.84, 0.88, 0.90);
			else if (at.z < -1.36 || at.x > 3.2 || at.z > 2.86) w = vec3(0.80, 0.76, 0.72);
			else if (abs(at.x) < 0.62 && at.z > -1.2 && at.z < 1.75) w = vec3(0.80, 0.67, 0.55);
			else w = vec3(1.16, 1.12, 1.04);
			if (stuff > 0.5 || !(tone > 0.89 && tone < 0.91)) {
				ALBEDO *= mix(vec3(1.0), w, k_ages) * (1.0 + k_lift * (at.y < 0.03 ? 0.75 : at.y < 2.10 && at.x < -2.0 && at.x > -2.45 ? 0.80 : 0.0));   // floor and back wall, so that dark furniture stands out before them
				float skim = pow(1.0 - abs(dot(n, normalize(CAMERA_POSITION_WORLD - at))), 2.0), up = max(n.y, 0.0);   // polish: the window seen in it at a slant, along the tops and the sides turned to the light
				ALBEDO = mix(ALBEDO, mix(k_ash, k_shine, 0.22), k_sheen * a * smoothstep(0.34, 0.85, l + sunny * 0.4) * clamp(0.10 + 0.70 * skim + 0.22 * up, 0.0, 0.8) * (at.y < 0.03 ? 0.4 : 1.0));
			}
		}
		if (stuff > 28.5 && stuff < 29.5 && at.x < -2.31) {   // each brick stands out from its bed: its upper edges catch the light, its lower lie in shade, and the mortar is sunk between
			float out_ = step(-4.38, at.x); ALBEDO *= mix(1.0, tone > 1.2 ? 0.34 : 0.66, out_);
			if (tone < 1.2) ALBEDO = mix(ALBEDO, k_brick * vec3(0.44, 0.34, 0.32), 0.62 * out_ * (1.0 - evening));   // dark, but still brick
			if (tone < 1.2 && abs(n.y) < 0.6) { vec2 p = (abs(n.x) > 0.5 ? vo.zy : vo.xy) * 100.0; ALBEDO = mix(ALBEDO * mix(1.0, 1.12, out_), k_ink * 0.45, struck(p, l) * mix(0.35, 0.72, out_)); }
			if (tone < 1.2) { ALBEDO = mix(ALBEDO, k_mortar * 0.8, clamp(n.y * 1.1 - 0.18, 0.0, 0.5) * mix(0.5, 1.0, out_)); ALBEDO *= 1.0 - 0.80 * clamp(-n.y * 1.3 - 0.1, 0.0, 1.0); }
		}
		if (stuff > 29.5 && stuff < 30.5 && at.x < -2.31) ALBEDO = mix(ALBEDO, k_ink * 0.5, tooled(vo * 100.0, n, l) * mix(0.80, 0.55, clamp(l * 1.3, 0.0, 1.0)));   // the hearthstones
		if (stuff > 36.5 && stuff < 37.5) ALBEDO = coals(vo * 100.0, n, l, contour(1.0, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy / max(VIEWPORT_SIZE.y / 720.0, 1.0));
		else if (stuff < 25.5 || stuff > 26.5) ALBEDO = firelit(ALBEDO, a, at, n, FRAGCOORD.xy, VIEWPORT_SIZE.y, stuff > 35.5 && stuff < 36.5 ? 0.20 + 0.24 * raised(vo * 100.0) : stuff > 29.5 && stuff < 30.5 ? 0.55 : stuff > 37.5 && stuff < 38.5 ? 0.55 : stuff > 24.5 && stuff < 29.5 ? 0.85 - 0.45 * smoothstep(0.40, 1.05, at.y) : 1.0);
		if (at.x < -2.31 && (stuff > 29.5 && stuff < 30.5 || stuff > 37.5 && stuff < 38.5)) {   // soot takes the firelight in and gives none back; ash gives it back grey
			vec3 v_ = vo * 100.0; float sp_ = r2(floor(FRAGCOORD.xy / max(VIEWPORT_SIZE.y / 720.0, 1.0) * 1.4)) - 0.5, grey_ = dot(ALBEDO, vec3(0.3, 0.59, 0.11));
			if (stuff < 31.0) {
				float black_ = foul(v_) + sp_ * 0.22, drift = strewn(v_) + sp_ * 0.24; ALBEDO = mix(ALBEDO, grey_ * vec3(0.98, 0.99, 1.04), 0.52) * 0.80;
				ALBEDO *= 1.0 - 0.46 * smoothstep(0.12, 0.34, black_) - 0.28 * smoothstep(0.42, 0.56, black_) - 0.14 * smoothstep(0.66, 0.80, black_);
				ALBEDO = mix(ALBEDO, mix(k_ash, k_wall_half, 0.5) * (0.22 + 0.55 * grey_ + 0.18 * l) * (1.0 - 0.6 * evening), 0.70 * smoothstep(0.50, 0.72, drift));
			} else ALBEDO = mix(ALBEDO, grey_ * vec3(0.97, 0.98, 1.0), 0.60) * 0.82;
		}
	} else
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l, heat(at, l) + sunny * sunlit, remote(at));
}
