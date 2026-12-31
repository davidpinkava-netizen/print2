shader_type canvas_item;
// Over the film, once the last candle is out: black that no colour of the look can lift, the tip of the wick, in the candle’s own colour, with its thread of smoke, and the banked fire seen down the edge of the door.
uniform float black = 0.0; uniform float glow = 0.0; uniform float t = 0.0;
uniform vec2 wick_px = vec2(0.0); uniform vec2 door_a = vec2(0.0); uniform vec2 door_b = vec2(0.0); uniform vec3 candle = vec3(1.0); uniform vec3 fire = vec3(1.0); uniform float unit = 1.0;   // px, and how many of them go to one at 720 high
float r2(vec2 k) { return fract(sin(dot(k, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 p = FRAGCOORD.xy; vec2 w = (p - wick_px) / unit; vec3 c = vec3(0.0);
	float d = length(w * vec2(1.25, 1.0));
	c += candle * smoothstep(2.4, 0.9, d) + candle * 0.45 * exp(-d * 0.42) * 0.55;
	float up = -w.y;   // the smoke, seen only as far as the wick lights it
	if (up > 0.0) { float x = w.x - up * 0.10 * sin(up * 0.11 - t * 3.0) - up * 0.04 * sin(up * 0.31 - t * 5.0); c += candle * 0.32 * smoothstep(1.0 + up * 0.03, 0.0, abs(x)) * exp(-up * 0.035) * step(0.25, r2(floor(p / unit))) * 0.7; }
	vec2 along = door_b - door_a; float l = max(dot(along, along), 1.0), k = dot(p - door_a, along) / l; vec2 off = (p - door_a - along * clamp(k, 0.0, 1.0)) / unit;
	float ends = smoothstep(-0.03, 0.06, k) * pow(clamp(1.0 - k, 0.0, 1.0), 1.4), breaks = 0.7 + 0.3 * sin(k * 19.0) * sin(k * 7.0 + 1.0), far = length(off);
	c += fire * 0.85 * ends * breaks * smoothstep(1.3, 0.3, far) + fire * 0.32 * ends * exp(-far * 0.35) * 0.5;
	c *= glow; COLOR = vec4(c, max(black, clamp(max(c.r, c.g) * 1.2, 0.0, 1.0)));
}
