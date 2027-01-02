#include "wood.gdshaderinc"
#include "mirror.gdshaderinc"
#include "cast.gdshaderinc"
#include "street.gdshaderinc"
global uniform float k_wear;   // how old the wood looks: each timber its own tone, grime where they meet, shine
uniform float timbered = 0.0; // 1: a piece of wood that knows its own length and width, see Joiner.own()
varying vec4 mine;
varying vec3 vo;
varying vec3 vn;
varying vec3 en;
varying vec3 at;
uniform float carried = 0.0; // 1: a tool in the hand. The sun does not dye it, or it would change colour at every blow
uniform float stuff = 0.0;   // 20: lead and other pale metal, see look()
global uniform vec2 beam;    // how it falls: down and along, for every step into the room
global uniform float sunlit; // how warm it is: least in the morning
global uniform float k_ages; global uniform float k_lift; global uniform float k_sheen; global uniform float pool;   // 1 when there is close work on the stone
float warmth_(vec3 p, float l) { return out_there(p) ? lanterns(p) * smoothstep(0.02, 0.4, l) : heat(p, l); }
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
	vn = NORMAL; mine = CUSTOM0;
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	en = MODELVIEW_NORMAL_MATRIX * NORMAL;
}
void fragment() {
#ifdef ASH
	if (stuff > 37.5 && stuff < 38.5) { vec3 v_ = vo * 100.0; if (v_.y < 6.75 + 1.3 * ns(v_.xz * 0.22) + 0.7 * ns(v_.xz * 0.9)) discard; }   // a heap of ash runs out in tongues and specks, not at a line
#endif
	float l = lit(SCREEN_UV, VIEWPORT_SIZE);
	l = mix(l, mix(0.80, l, 0.35), carried * smoothstep(0.1, 0.4, l));   // in the hand it is seen by an even light
	float sunny = bright(l) * (1.0 - carried);
	bool aged_ = timbered > 0.5 && stuff < 0.5 && mine.x > 200.0; float k_ = floor(mine.x / 512.0 + 0.5); vec2 p_ = vec2(mine.x - 512.0 * k_, mine.y); bool end_ = mine.z < 0.0;
	bool peck = plates > 1.5 && (stuff > 24.5 && stuff < 25.5 || stuff > 28.5 && stuff < 30.5 || stuff > 35.5 && stuff < 41.5);
	float nl = facing(en, VERTEX, VIEW_MATRIX), a = peck ? pecked(vo * 100.0, vn, want(dark(l + sunny), nl) * 0.95) : engrave(vo, vn, nl, UV, l + sunny * (plates > 1.5 && tone < 1.2 && (stuff < 0.5 || stuff > 26.5 && stuff < 28.5) ? 0.25 : 1.0), VIEWPORT_SIZE, VERTEX.z);
	if (plates > 1.5) {   // which way does this face, in the room?
		vec3 n = normalize(cross(dFdx(at), dFdy(at))); n *= sign(dot(n, CAMERA_POSITION_WORLD - at));
		float dim = l * (n.y < -0.5 ? 1.0 - k_under : n.x > 0.6 && at.y > 0.02 ? 1.0 - k_under * 0.37 : 1.0) * mix(1.0, 1.0 - k_away, smoothstep(1.6, 3.4, distance(at, vec3(2.0, 1.2, 0.6))) * (out_there(at) ? 0.0 : 1.0));
		ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, dim, sunny, stuff > 41.5 ? min(warmth_(at, l), 0.95) : stuff > 0.0 ? stuff + (stuff > 24.5 ? min(warmth_(at, l), 0.95) : 0.0) : (abs(n.x) > 0.8 && at.x < -2.0 && at.x > -2.36 ? 3.0 : 0.0) + min(warmth_(at, l), 0.95));
		if (tone >= 1.35 && glow < 0.4 && stuff < 20.5 || (stuff > 29.5 && stuff < 32.5)) ALBEDO = mix(ALBEDO, k_ink, dusky(at, CAMERA_POSITION_WORLD));
		if (k_ages + k_lift + k_sheen > 0.0 && (stuff < 0.5 && tone < 1.35 && glow < 0.4 && tone > 0.05 || (stuff > 26.5 && stuff < 27.5))) {   // each wood its own age: beams smoked, the floor trodden grey, the boarded wall never treated, the press oiled and handled, the furniture pale
			vec3 w = vec3(1.0);
			if (out_there(at)) w = vec3(1.02, 0.97, 0.90);
			else if (at.y > 2.10) w = vec3(0.60, 0.53, 0.48);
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
		if (stuff > 39.5 && stuff < 40.5 && out_there(at)) {
			vec2 c_ = cobbles(at.xz, l, normalize(at - CAMERA_POSITION_WORLD), normalize(moon_ - at), max(gap * max(VIEWPORT_SIZE.y / 720.0, 1.0), 2.0));
			ALBEDO = sheet(contour(c_.x, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l * 0.85, 0.0, 30.0 + min(lanterns(at) * smoothstep(0.02, 0.4, l), 0.95)); ALBEDO = mix(ALBEDO, mix(k_wall, k_flame, clamp(lanterns(at) * 1.5, 0.0, 0.7)), clamp(c_.y, 0.0, 0.85));
		}
		if (stuff > 41.5 && out_there(at)) {
			vec3 run = normalize(cross(vec3(0.0, 1.0, 0.0), vn) + vec3(1e-4, 0.0, 0.0)); vec2 on = vec2(dot(vo, run), vo.y / max(length(vec2(vn.x, vn.z)), 0.25));   // along the face, and up it
			if (stuff < 42.5) ALBEDO = quarries(ALBEDO, on, n, at, normalize(at - CAMERA_POSITION_WORLD), normalize(moon_ - at), l);
			else ALBEDO *= courses(on, stuff > 43.5 ? vec2(0.23, 0.075) : vec2(0.17, 0.13), stuff > 43.5);
		}
		vec3 way = normalize(at - CAMERA_POSITION_WORLD); float lt = clamp(l * 1.15 + sunny * 0.3, 0.0, 1.0), fl_ = 0.0;
		if (aged_ && k_wear > 0.0) {
			float much = min(k_wear, 1.0), lot = h2(vec2(floor((k_ - 1.0) / 4.0), 3.0));   // the lines are ruled as on anything else: splits and knocks are in the timber itself (joiner.gd)
			ALBEDO *= mix(vec3(1.0), mix(vec3(0.66, 0.64, 0.66), vec3(1.24, 1.13, 1.04), lot), much);   // no two timbers of one tree
			if (!end_) {
				float tip = mine.z - abs(p_.x), nick = (ns(vec2(p_.x * 0.23, k_)) - 0.5) * 1.5;
				ALBEDO *= 1.0 - 0.45 * much * (1.0 - smoothstep(0.0, 6.0, tip + nick * 2.0));                       // grime gathers where one timber goes into another
			} else ALBEDO *= 0.72;
			// a hundred years of hands, oil and smoke: along the grain it shines, and the window lies cold on it
			vec3 n2 = normalize(n + 0.16 * (vec3(ns(p_ * vec2(0.05, 0.8) + 3.0), ns(p_ * vec2(0.05, 0.8) + 33.0), ns(p_ * vec2(0.05, 0.8) + 63.0)) - 0.5)); float seen = room_seen(at, reflect(way, n2), fl_), slant = pow(1.0 - abs(dot(n, way)), 2.2);
			ALBEDO += mix(k_ash, k_shine, 0.4) * much * seen * (0.07 + 0.75 * slant) * 0.8 * mix(0.45, 1.0, a) * (0.30 + 0.70 * lt); ALBEDO += k_flame * fl_ * much * 0.20 * (0.3 + slant);
		}
		if (stuff > 22.5 && stuff < 23.5 || stuff > 21.2 && stuff < 21.4) {   // forged iron, black from the fire; where hands go it is bright. And a turned handle, dark and polished
			vec3 m = normalize(mat3(MODEL_MATRIX) * vn); if (dot(m, way) > 0.0) m = -m; vec3 v_ = vo * 100.0; bool wood_ = stuff < 22.0; float hand_ = stuff > 23.2 || wood_ ? 1.0 : 0.0, mott = ns(v_.xy * 0.55 + v_.z * 0.5);
			m = normalize(m + (0.30 - 0.18 * hand_) * (vec3(ns(v_.xy * 0.8 + v_.z), ns(v_.yz * 0.8 + 9.0 + v_.x), ns(v_.xz * 0.8 + 19.0 + v_.y)) - 0.5)); vec3 r_ = reflect(way, m);
			float seen = room_seen(at, r_, fl_), s_ = pow(max(dot(r_, normalize(lamp - at)), 0.0), 14.0) * 0.9 + seen * (0.35 + 0.65 * pow(1.0 - abs(dot(m, way)), 2.0)) * 0.85;
			ALBEDO *= wood_ ? vec3(0.31, 0.235, 0.19) : mix(vec3(0.40), vec3(0.50, 0.48, 0.47), hand_); if (!wood_) ALBEDO = mix(ALBEDO, k_brick_dark * 0.35 * (0.3 + lt), 0.40 * smoothstep(0.55, 0.75, mott) * (1.0 - 0.6 * hand_));
			float br = smoothstep(0.42, 0.62, s_ * (0.45 + 0.65 * lt) * (0.8 + 0.4 * mott)); ALBEDO = mix(ALBEDO, wood_ ? mix(k_wood_lit * 1.6, k_shine, 0.35) : mix(k_metal, k_shine, 0.45), br * mix(0.62, 0.85, hand_) * mix(0.45, 1.0, a)); ALBEDO = mix(ALBEDO, k_flame, fl_ * 0.7);
		}
		if (stuff > 28.5 && stuff < 29.5 && at.x < -2.31) {   // each brick stands out from its bed: its upper edges catch the light, its lower lie in shade, and the mortar is sunk between
			float out_ = step(-4.38, at.x), one = h2(vec2(floor((k_ - 1.0) / 4.0), 11.0)), two = fract(one * 37.7); vec3 v_ = vo * 100.0;
			if (tone > 1.2) {   // lime and sand, gone grey: struck off with the trowel, rough, and dark close in under the bricks
				vec3 lime_ = mix(k_mortar, k_wall_half, 0.46); lime_ = mix(lime_, dot(lime_, vec3(0.34)) * vec3(1.10, 1.0, 0.90), 0.75); float sand_ = ns(v_.zy * 1.7 + 5.0) * 0.6 + ns(v_.zy * 0.45) * 0.4;
				ALBEDO = mix(ALBEDO, lime_ * (0.58 + 0.36 * lt) * (0.74 + 0.52 * sand_), out_ * (1.0 - evening)) * mix(1.0, 0.34, out_ * evening); ALBEDO = mix(ALBEDO, k_ink * 0.5, out_ * 0.30 * struck(v_.zy, l, 0.91));
			}
			else {
				// no two bricks came out of the kiln alike: red, deep red, pale from the outside of the clamp, plum, and a few burnt blue and glassy beside the fire-holes
				vec3 hue = one < 0.34 ? vec3(0.50, 0.335, 0.27) : one < 0.60 ? vec3(0.42, 0.27, 0.225) : one < 0.76 ? vec3(0.58, 0.43, 0.345) : one < 0.90 ? vec3(0.36, 0.265, 0.265) : vec3(0.285, 0.225, 0.215);
				float burn_ = ns(p_ * 0.16 + two * 50.0), edge_ = min(abs(mine.z) - abs(p_.x), mine.w - abs(p_.y)), rough = ns(p_ * 0.9 + one * 60.0);
				ALBEDO = mix(ALBEDO * mix(0.66, 1.0, 1.0 - out_) * mix(1.0, 0.78 + 0.44 * two, 0.8), k_brick * hue * (0.84 + 0.34 * two) * (0.50 + 0.62 * lt), 0.86 * out_ * (1.0 - evening));
				ALBEDO *= 1.0 - 0.34 * smoothstep(0.42, 0.85, burn_);                                        // the heart of it burnt darker
				if (abs(n.y) < 0.6) ALBEDO = mix(ALBEDO, k_ink * 0.45, struck(p_, l, one) * mix(0.34, 0.50, out_));
				ALBEDO = mix(ALBEDO, k_ink * 0.5, 0.65 * smoothstep(0.90, 0.93, ns(p_ * 1.9 + two * 31.0)) * out_);   // pits where a stone or a straw burnt out
				ALBEDO = mix(ALBEDO, mix(k_mortar, k_wall_half, 0.45) * (0.35 + 0.5 * lt), 0.45 * out_ * (1.0 - evening) * smoothstep(0.74, 0.90, rough + 0.30 * (1.0 - smoothstep(0.0, 1.0, edge_)) - 0.10));   // lime left on the edges by the trowel
				ALBEDO = mix(ALBEDO, k_mortar * 0.8 + k_brick * 0.10 * out_, clamp(n.y * 1.1 - 0.18, 0.0, 0.5) * mix(0.5, 1.0, out_)); ALBEDO *= 1.0 - 0.72 * clamp(-n.y * 1.3 - 0.1, 0.0, 1.0);
			}
			// what the smoke has done above the mouth, wherever the fire drew badly
			float up_ = length(vec2((v_.z + 37.0) / 62.0, (v_.y - 112.0) / 58.0)); ALBEDO *= 1.0 - 0.30 * out_ * step(100.0, v_.y + abs(v_.z + 37.0) * 0.25) * (1.0 - smoothstep(0.25, 1.15, up_ + (ns(v_.zy * 0.05) - 0.5) * 0.6));
			if (tone < 1.2) ALBEDO += k_brick * 0.20 * out_ * evening * hearth * (0.55 + 0.6 * two) * (1.0 - 0.75 * struck(p_, l, one)) * (1.0 - smoothstep(0.5, 1.9, distance(at.yz, vec2(0.75, 0.43))));   // of an evening the glow comes back to it off the hearthstones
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
		if (glow < 0.4 && (stuff < 25.5 || stuff > 26.5) && stuff < 36.5) ALBEDO = cast(ALBEDO, at, n, way, l, a, tone < 1.35 && stuff < 0.5 || stuff > 21.2 && stuff < 24.5 || stuff > 30.5 && stuff < 31.5 || stuff > 33.5 && stuff < 36.5 ? 1.0 : 0.0, (1.0 - carried) * (stuff > 30.5 && stuff < 31.5 ? 0.6 : 1.0));
		if (out_there(at)) {
			if (stuff > 40.5 && stuff < 41.5) {   // the horn of a lantern, and the flame behind it
				vec2 h_ = vec2(min(abs(vo.x), abs(vo.z)), vo.y + pieces * 0.15) / pieces; float c_ = exp(-dot(h_ * vec2(1.6, 1.0), h_ * vec2(1.6, 1.0)) * 5.0);
				ALBEDO = mix(k_flame * vec3(0.80, 0.56, 0.26), mix(k_flame, vec3(1.0, 0.97, 0.86), 0.7), clamp(c_ * 1.3 + 0.10, 0.0, 1.0)) * (0.86 + 0.14 * ns(vo.xy * 90.0));
			}
			float far_ = distance(at, CAMERA_POSITION_WORLD), f_ = murk(far_, way, normalize(moon_ - CAMERA_POSITION_WORLD)) * (glow > 0.6 ? 0.45 : 1.0);
			ALBEDO = mix(ALBEDO, night_air(way, normalize(moon_ - CAMERA_POSITION_WORLD), 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y)), f_); ALBEDO = mix(ALBEDO, fog_lit(at, way, normalize(moon_ - at)), low_fog(at, CAMERA_POSITION_WORLD, far_) * (1.0 - f_ * 0.7)); ALBEDO += mix(k_flame, k_wall, 0.3) * halo(CAMERA_POSITION_WORLD, way, far_) * 0.55; ALBEDO = swallowed(ALBEDO, far_, way.y);
		}
	} else
	ALBEDO = sheet(contour(a, SCREEN_UV, VIEWPORT_SIZE, vo), FRAGCOORD.xy, VIEWPORT_SIZE, vo, l, warmth_(at, l) + sunny * sunlit, remote(at));
}
