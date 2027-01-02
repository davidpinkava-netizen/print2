shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
#include "wood.gdshaderinc"
#include "mirror.gdshaderinc"
// A window. `oiled` 0: small panes of blown glass set in lead, each a little askew, so that the roofs outside break from one to the
// next. 1: paper made clear with oil, spoiled sheets for the most part, with the day standing behind it.
uniform float oiled = 0.0;
uniform vec2 quarrel = vec2(13.0, 18.0);   // a pane's width and height, corner to corner
uniform float lift = 0.0;                  // how much of the sky is seen over the roofs
uniform float middle = 19.0;               // how far the middle of each light is from the middle of the window
uniform sampler2D spoiled : filter_linear_mipmap, hint_default_white, repeat_disable;
varying vec3 at;
varying vec2 on;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; on = (abs(NORMAL.x) > 0.5 ? VERTEX.zy : VERTEX.xy) * 100.0 + seed * vec2(17.0, 9.0); }
float ruled(float c, float along, float k, float m) { return 1.0 - cuts(c, along, max(length(vec2(dFdx(along), dFdy(along))), 1e-6), max(length(vec2(dFdx(c), dFdy(c))), 1e-6), k, m); }
// roofs seen a long way off: how high they stand at this bearing, as a slope
float roofs(float b, float wide, float low, float high, float n) {
	float i = floor(b / wide), f = fract(b / wide), a = h2(vec2(i, n)), g = h2(vec2(i, n + 3.0)), y = low + (high - low) * a, up = a > 0.35 ? (0.5 - abs(f - 0.5)) * wide * 0.95 : 0.0;
	float pot = step(abs(f - 0.15 - 0.7 * g), 0.045) * 0.026 * step(0.3, g);   // a chimney
	return y + max(up, pot + (a > 0.35 ? (0.5 - abs(0.15 + 0.7 * g - 0.5)) * wide * 0.95 : 0.0) * step(0.001, pot));
}
void fragment() {
	float px = max(VIEWPORT_SIZE.y / 720.0, 1.0), m = max(gap * px * (plates > 1.5 ? k_gap : 1.0), 2.0) * 1.15, day = 1.0 - evening; vec2 q = FRAGCOORD.xy / px;
	vec3 way = normalize(at - CAMERA_POSITION_WORLD); float bite = (ns(q * 0.75 / k_bite_size) * 0.6 + r2(floor(q * 1.4 / k_bite_size)) * 0.4 - 0.5) * k_bite, bare, v; vec3 tint = vec3(1.0); float flame = 0.0;
	if (oiled < 0.5) {
		vec2 o = vec2(abs(on.x) - middle, on.y), k = vec2(o.x - o.y * quarrel.x / quarrel.y, o.x + o.y * quarrel.x / quarrel.y) / quarrel.x, id = floor(k) + step(on.x, 0.0) * 31.0, f = fract(k) - 0.5;
		vec2 one = vec2(h2(id + 5.0), h2(id + 17.0)) - 0.5;
		// the glass: a tilt of its own, a belly, and the long waves of the blowing
		vec2 bent = one * 0.050 + f * 0.030 * (h2(id + 29.0) - 0.3) + 0.012 * vec2(ns(on * vec2(0.5, 0.16) + id * 3.0) - 0.5, ns(on * vec2(0.22, 0.5) + id * 5.0) - 0.5);
		float eye_ = h2(id + 41.0), ring = length(f - one * 0.3);
		if (eye_ > 0.88) bent += normalize(f - one * 0.3 + 1e-3) * 0.030 * sin(ring * 34.0) * (1.0 - smoothstep(0.30, 0.55, ring));   // now and then the thick middle of the disc
		vec3 out_ = way; float flat_ = length(out_.xz); float bearing = (abs(out_.x) > abs(out_.z) ? out_.z / abs(out_.x) : out_.x / abs(out_.z)) + bent.x, rise = out_.y / flat_ + bent.y + lift;
		float far_ = roofs(bearing + 4.0, 0.115, 0.055, 0.115, 2.0), near_ = roofs(bearing + 4.03, 0.19, 0.000, 0.060, 8.0);
		float tower = step(abs(bearing - 0.12), 0.026) * (0.185 + 0.010 * step(0.5, fract(bearing * 90.0))); far_ = max(far_, tower);   // a church without its spire
		float cloud = ns(vec2(bearing * 5.0 + breath * 0.006, rise * 17.0)) * 0.65 + ns(vec2(bearing * 13.0 + breath * 0.010, rise * 40.0 + 8.0)) * 0.35;
		float a = 0.0, soft_ = max(fwidth(rise), 1e-4) * 0.8, is_far = smoothstep(far_ + soft_, far_ - soft_, rise), is_near = smoothstep(near_ + soft_, near_ - soft_, rise);
		float sky = 0.93 + 0.10 * (cloud - 0.5) - 0.28 * smoothstep(0.56, 0.72, cloud);
		v = mix(mix(sky, 0.62, is_far), 0.42, is_near) + one.x * 0.10;
		float lines = mix(mix(ruled(rise * 260.0 + cloud * 5.0, bearing * 200.0, clamp(1.0 - sky, 0.0, 0.5) * 0.9, m), ruled(rise * 260.0, bearing * 200.0, 0.34, m), is_far), ruled(bearing * 200.0 + rise * 80.0, rise * 200.0, 0.50, m), is_near);
		bare = lines; float grime = smoothstep(0.34, 0.52, max(abs(f.x), abs(f.y))) * 0.35 * ns(on * 0.5 + 3.0); v -= grime * 0.5; bare *= 1.0 - 0.6 * smoothstep(0.55, 0.7, grime * 2.2 + bite * 0.3);
		vec3 n = normalize((abs(way.x) > abs(way.z) ? vec3(-sign(way.x), bent.y * 3.0, bent.x * 3.0) : vec3(bent.x * 3.0, bent.y * 3.0, -sign(way.z)))); room_seen(at, reflect(way, n), flame); flame = max(flame, 0.0) * evening;   // at night the glass gives back the candle
		tint = mix(vec3(1.0), vec3(0.90, 1.0, 0.93), step(0.55, h2(id + 53.0)) * 0.8);
		if (plates > 1.5) {
			vec3 air = mix(k_shine, vec3(1.0), 0.35), dim = mix(k_wall_half, k_shine, 0.25), c = mix(dim, air, smoothstep(0.52, 0.86, v)) * tint; c = mix(mix(k_wall_dim, c, 0.42), c, bare);
			vec3 dark_ = mix(mix(k_ink, k_deep, 0.7), k_wood_dim, (0.10 + 0.22 * h2(id + 61.0) + 0.16 * smoothstep(0.42, 0.62, v)) * mix(0.4, 1.0, bare));   // the night outside, and a little of the room on every pane, on each its own
			ALBEDO = mix(mix(dark_, c, day), k_flame, flame);
		} else ALBEDO = sheet(mix(0.12, bare * smoothstep(0.1, 0.5, v), day), FRAGCOORD.xy, VIEWPORT_SIZE, at, day, flame, 0.0);
	} else {
		// sheets pasted one over the edge of the next
		vec2 s = (on + vec2(42.0, 42.0)) / vec2(28.4, 42.6), id = floor(s), f = fract(s); f.x = mix(f.x, 1.0 - f.x, step(0.5, h2(id + 1.0)));
		float lap = max(1.0 - smoothstep(0.045, 0.055, fract(s.x)), 1.0 - smoothstep(0.030, 0.037, fract(s.y))), fibre = ns(on * vec2(1.6, 0.5) + id * 9.0) * 0.5 + ns(on * vec2(0.4, 1.9) + 30.0) * 0.5;
		float oil = ns(on * 0.11 + id * 4.0) * 0.6 + ns(on * 0.30 + 12.0) * 0.4, sag = length((fract((on + 42.6) / 14.2) - 0.5) * vec2(1.0, 1.0));
		float run_ = smoothstep(0.62, 0.70, ns(vec2(on.x * 0.22, on.y * 0.05 + 3.0))) * smoothstep(20.0, -40.0, on.y);   // where the wet has run down
		// what was printed on it shows through the wrong way about
		vec2 z = (f - vec2(0.12, 0.42)) / vec2(0.76, 0.48); float pic = all(greaterThan(z, vec2(0.0))) && all(lessThan(z, vec2(1.0))) ? 1.0 - textureLod(spoiled, vec2(z.x, 1.0 - z.y), 1.5).r : 0.0;
		float row = fract(f.y * 26.0), word = step(0.34, ns(vec2(f.x * 26.0, floor(f.y * 26.0) * 7.0 + id.x * 3.0))); pic = max(pic, f.y < 0.37 && f.y > 0.08 && f.x > 0.12 && f.x < 0.88 ? word * step(abs(row - 0.5), 0.20) : 0.0) * step(0.45, h2(id + 7.0));
		v = 0.90 + 0.16 * (oil - 0.5) + 0.07 * (fibre - 0.5) - 0.13 * lap - 0.20 * smoothstep(0.30, 0.72, sag) - 0.14 * run_ - 0.15 * pic * (0.6 + 0.8 * oil) - 0.07 * smoothstep(10.0, 45.0, length(on - vec2(6.0, 8.0) - seed * vec2(17.0, 9.0)));
		bare = ruled(on.x * 0.55 + on.y * 0.83 + oil * 2.0, on.x, clamp((0.92 - v) * 1.7, 0.0, 0.6), m);
		if (plates > 1.5) {
			vec3 full_ = mix(k_paper_a, k_shine, 0.25), half_ = mix(k_paper_b, k_wall_half, 0.35), c = mix(half_, full_, smoothstep(0.62, 0.90, v + bite * 0.06)); c = mix(mix(k_wall_dim, c, 0.50), c, bare);
			ALBEDO = mix(mix(mix(k_ink, k_deep, 0.5), k_wood_dim, 0.40 * bare * smoothstep(0.5, 0.95, v)), c, day);
		} else ALBEDO = sheet(mix(0.2, bare * smoothstep(0.2, 0.6, v), day), FRAGCOORD.xy, VIEWPORT_SIZE, at, day, 0.0, 0.0);
	}
}
