// What a wet, shining thing sees of the shop: the room as a plain box, its three windows, its posts and beams, and the flames.
// `r` is the way the look is thrown back. 0 is dark, 1 a bright window.
float room_seen(vec3 at, vec3 r, out float flame) {
	if (at.x > 500.0) { flame = 0.0; return 0.10 + 0.25 * smoothstep(0.0, 0.6, r.y); }   // out of doors there is only the sky to be seen in it
	vec3 lo_ = vec3(-2.30, 0.0, -1.42), hi_ = vec3(3.40, 2.36, 3.05), far = (mix(lo_, hi_, step(0.0, r)) - at) / (abs(r) + 1e-4) * mix(vec3(-1.0), vec3(1.0), step(0.0, r));
	float t = min(far.x, min(far.y, far.z)); vec3 h = at + r * t; float v, day = 1.0 - evening;
	if (t == far.y) v = r.y > 0.0 ? 0.05 + 0.07 * smoothstep(0.30, 0.36, abs(fract(h.x / 0.9) - 0.5)) : 0.08;
	else if (t == far.x && r.x < 0.0) v = 0.07;                       // the boarded wall
	else {
		float along = t == far.x ? h.z : h.x; v = 0.40 * smoothstep(0.05, 0.09, abs(fract(along / 1.24) - 0.5) * 1.24 + 0.0) * smoothstep(0.03, 0.06, abs(h.y - 1.08));
		vec2 w = vec2(9.0);
		if (t == far.x) w = vec2((h.z - 1.72) / 0.40, (h.y - 1.91) / 0.34);
		else if (r.z < 0.0) w = h.x < 0.4 ? vec2((h.x + 0.40) / 0.38, (h.y - 1.68) / 0.37) : vec2((h.x - 1.13) / 0.42, (h.y - 1.79) / 0.42);
		float in_ = (1.0 - smoothstep(0.93, 1.0, abs(w.x))) * (1.0 - smoothstep(0.93, 1.0, abs(w.y))) * smoothstep(0.05, 0.11, abs(w.x));
		v = max(v * mix(1.0, 0.25, evening), in_ * day);
	}
	flame = 0.0;
	for (int i = 0; i < 5; i++) {
		vec3 c = CANDLES[i] + vec3(0.0, 0.03, 0.0) - at; float a = max(dot(c, r), 0.0), d = length((c - r * a) * vec3(1.0, 0.45, 1.0)) / (0.6 + 0.4 * length(c));
		flame = max(flame, (1.0 - smoothstep(0.022, 0.032, d)) * (i == 2 ? 1.0 : candles));
	}
	return v;
}
