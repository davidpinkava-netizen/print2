shader_type spatial;
// The air between the eye and the room: what lies out of focus, and the sun coming in by the window, seen in the dust it lights.
// One sheet over the whole picture, on a layer of its own; it is put away when there is neither, see Plate.air().
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
global uniform vec2 beam; global uniform float sun; global uniform float sunlit; global uniform float wick;
global uniform vec3 k_shine; global uniform vec3 k_flame; global uniform float k_ray;
uniform int threads = 36;     // of how many looks the blur is made, see Pace
uniform float dof = 0.0;       // how much is out of focus
uniform float held = 2.0;      // how far off the eye is focused, in metres
uniform float closing = 0.0; uniform vec3 last_light = vec3(0.0);   // the dark coming in on the candle just put out, and where it stood
uniform mat4 was = mat4(1.0); uniform float stir = 0.0;   // where the eye was when the shutter opened, seen from where it is; and whether it moved
uniform float drift = 0.0;     // seconds
float r2(vec2 k) { return fract(sin(dot(k, vec2(12.9898, 78.233))) * 43758.5453); }
float ns(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(r2(i), r2(i + vec2(1, 0)), f.x), mix(r2(i + vec2(0, 1)), r2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { POSITION = vec4(VERTEX.xy, 1.0, 1.0); }
float away(vec2 uv, mat4 ip) { return clamp(1.0 / (ip[2].w * (textureLod(depth_tex, uv, 0.0).r * 2.0 - 1.0) + ip[3].w), 0.03, 80.0); }   // all that is left of the whole reckoning, since straight ahead is always -1
// How far a point spreads, in px at 720 high: nothing near the place looked at, more behind it, most close before the eye.
float spread(float d) { d = min(d, 12.0); return dof * 13.0 * smoothstep(0.0, 1.0, max(abs(d - held) / d - 0.10, 0.0) * 1.25); }
void fragment() {
	mat4 ip = INV_PROJECTION_MATRIX; float px = max(VIEWPORT_SIZE.y / 720.0, 0.5), d = away(SCREEN_UV, ip);
	vec3 c = textureLod(screen, SCREEN_UV, 0.0).rgb;
	if (dof > 0.005) {
		float own = spread(d), all = 1.0, far = dof * 13.0, turn = r2(FRAGCOORD.xy) * 6.2832;
		for (int i = 0; i < threads; i++) {   // near things spread over what lies behind them, never the other way about
			float r = sqrt((float(i) + 0.5) / float(threads)) * far, a = float(i) * 2.399963 + turn; vec2 u = SCREEN_UV + vec2(cos(a), sin(a)) * r * px / VIEWPORT_SIZE;
			float e = away(u, ip), s = spread(e); if (e > d) s = min(s, own * 1.5);
			c += mix(c / all, textureLod(screen, u, 0.0).rgb, smoothstep(r - 0.7, r + 0.7, s)); all += 1.0;
		}
		c /= all;
	}
	if (stir > 0.005) {   // what the eye sweeps past is drawn out along its path
		vec4 v = ip * vec4(SCREEN_UV * 2.0 - 1.0, textureLod(depth_tex, SCREEN_UV, 0.0).r * 2.0 - 1.0, 1.0), q = PROJECTION_MATRIX * (was * vec4(v.xyz / v.w, 1.0));
		vec2 go = q.w > 0.02 ? (q.xy / q.w * 0.5 + 0.5 - SCREEN_UV) * stir : vec2(0.0); float long_ = length(go * VIEWPORT_SIZE) / px; go *= min(1.0, 70.0 / max(long_, 0.001));
		if (long_ > 0.6) {
			vec3 sum = vec3(0.0); float off = r2(FRAGCOORD.xy + 9.0), soft = spread(d);
			for (int i = 0; i < 14; i++) { float a = float(i) * 2.399963 + off * 6.2832; vec2 u = SCREEN_UV + go * ((float(i) + off) / 14.0 - 0.5) + vec2(cos(a), sin(a)) * soft * sqrt((float(i) + 0.5) / 14.0) * px / VIEWPORT_SIZE; sum += textureLod(screen, clamp(u, vec2(0.001), vec2(0.999)), 0.0).rgb; }
			c = mix(c, sum / 14.0, smoothstep(0.6, 3.0, long_));
		}
	}
	if (k_ray * sun > 0.005) {
		vec3 eye = CAMERA_POSITION_WORLD;
		vec4 v = ip * vec4(SCREEN_UV * 2.0 - 1.0, 1.0, 1.0); vec3 way = (INV_VIEW_MATRIX * vec4(normalize(v.xyz / v.w), 0.0)).xyz; float upto = d / max(dot(way, -INV_VIEW_MATRIX[2].xyz), 0.1);
		// followed back along the beam to the window every place has its own pane; along the eye's ray that pane moves evenly
		vec2 w0 = eye.yz + (3.40 - eye.x) * beam - vec2(1.91, 1.72), dw = way.yz - way.x * beam, half_ = vec2(0.36, 0.41);
		vec2 a = (-half_ - w0) / dw, b = (half_ - w0) / dw; float t0 = max(max(min(a.x, b.x), min(a.y, b.y)), 0.02), t1 = min(min(max(a.x, b.x), max(a.y, b.y)), upto);
		float wall = (3.38 - eye.x) / way.x; if (way.x > 0.0) t1 = min(t1, wall); else t0 = max(t0, wall);
		if (t1 > t0) {
			float sum = 0.0, by = (t1 - t0) / 16.0, off = r2(FRAGCOORD.xy + 3.0);
			for (int i = 0; i < 16; i++) {
				vec3 p = eye + way * (t0 + (float(i) + off) * by); vec2 w = p.yz + (3.40 - p.x) * beam - vec2(1.91, 1.72); float s = 3.40 - p.x;
				vec2 rim = smoothstep(half_, half_ - vec2(0.03 + 0.035 * s), abs(w));   // sharp at the window, soft farther in
				float bars = mix(0.10 + 1.40 * smoothstep(0.25, 0.75, ns(w * vec2(12.0, 10.0) + 5.0)), 0.85, clamp(s * 0.16, 0.0, 0.7));   // leads and old uneven glass part it into rays
				float dusty = 0.55 + 0.9 * ns(p.xy * vec2(3.1, 4.3) + vec2(p.z * 2.7 + drift * 0.035, -drift * 0.022));
				vec2 on = p.xz + (0.80 - p.y) / beam.x * vec2(1.0, beam.y);   // where this ray crossed the height of the stone: beneath the slab there is none
				float under = step(p.y, 0.79) * step(abs(on.x - 2.40), 0.52) * step(abs(on.y - 1.20), 0.42);
				sum += smoothstep(0.1, 1.3, distance(p, eye)) * rim.x * rim.y * bars * dusty * (1.0 - under) * exp(-0.22 * s);
			}
			float toward = 0.75 + 0.9 * pow(max(dot(way, normalize(vec3(1.0, beam.x, beam.y))), 0.0), 3.0);
			float much = 1.0 - exp(-sum * by * toward * k_ray * sun * 1.35);
			c = mix(c, mix(k_shine, k_flame, 0.35 * sunlit), clamp(much + (off - 0.5) * 0.05 * smoothstep(0.0, 0.1, much), 0.0, 0.85));
		}
	}
	if (closing > 0.001) {   // by true distance in the room: the walls and far corners go first, what stood round the candle last
		vec4 v = ip * vec4(SCREEN_UV * 2.0 - 1.0, textureLod(depth_tex, SCREEN_UV, 0.0).r * 2.0 - 1.0, 1.0); float from = distance((INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz, last_light);
		float reach = mix(4.6, -0.75, pow(closing, 0.55)); c *= 1.0 - smoothstep(reach, reach + 0.75, from + (r2(FRAGCOORD.xy) - 0.5) * 0.22);
	}
	ALBEDO = c; ALPHA = 1.0;
}
