import sys,re
d,AMT,GLOSS,LAN=sys.argv[1],*map(float,sys.argv[2:5])
f=d+'/shaders/wood.gdshader'; s=open(f).read()
fn='''
const float AMT = %f; const float GLOSS = %f; const float LAN = %f;
const vec3 COOL = vec3(0.62, 0.86, 1.28); const vec3 WARM = vec3(1.62, 0.94, 0.42); const vec3 EMBER = vec3(1.75, 0.72, 0.30); const vec3 BOARDS = vec3(1.30, 0.93, 0.66); const vec3 CREAM = vec3(1.10, 1.01, 0.86);
float from_(vec3 pt, vec3 n, vec3 p, float wide, float reach) { vec3 d = p - pt; float r = length(d); return clamp((dot(n, d / r) + wide) / (1.0 + wide), 0.0, 1.0) / (1.0 + r * r / (reach * reach)); }
float pane_(vec3 pt, vec3 r, vec3 c, vec3 face, vec2 half_) {   // a window seen in a dull polish
	float k = dot(c - pt, face) / (dot(r, face) + 1e-4); if (k < 0.0) return 0.0; vec3 h = pt + r * k - c; vec2 w = vec2(abs(face.x) > 0.5 ? h.z : h.x, h.y); float b = 0.10 + 0.16 * k;
	vec2 e = smoothstep(half_ + b, half_ - b * 0.5, abs(w)); return e.x * e.y; }
vec3 caught(vec3 c, vec3 pt, vec3 n, vec3 way, float l, float line, float sunny, bool polished) {
	float day = 1.0 - evening; vec3 w1 = vec3(3.36, 1.91, 1.72), w2 = vec3(1.13, 1.79, -1.40), w3 = vec3(-0.40, 1.68, -1.40), lan = vec3(-0.16, 2.26, 0.02), fire_ = vec3(-2.35, 0.8, 0.43);
	float open_ = 0.30 + 0.70 * smoothstep(0.05, 0.5, l);
	float cold = day * (1.5 * from_(pt, n, w1, 0.35, 1.9) + 1.1 * from_(pt, n, w2, 0.35, 1.3) + 0.8 * from_(pt, n, w3, 0.35, 1.2)) * open_ + 0.10 * day;
	float hot = 0.85 * from_(pt, n, lamp, 0.25, 0.75) * smoothstep(0.02, 0.5, l) + LAN * 1.9 * from_(pt, n, lan, 0.45, 1.0) * open_;
	float red = 0.8 * from_(pt, n, fire_, 0.2, 0.9) * hearth;
	float low = (0.10 + 0.40 * max(-n.y, 0.0) + 0.16 * (1.0 - abs(n.y))) * exp(-max(pt.y, 0.0) * 0.9);   // thrown up from the boards
	float patch_ = sun * 1.1 * from_(pt, n, vec3(1.5, 0.02, 1.0), 0.3, 0.8) * step(0.03, pt.y);          // and from where the sun lies
	float walls = 0.16 + 0.10 * max(n.y, 0.0);
	vec3 li = COOL * cold + WARM * hot + EMBER * red + BOARDS * low + vec3(1.42, 1.02, 0.62) * patch_ + CREAM * walls; float y = dot(li, vec3(0.30, 0.59, 0.11)); vec3 tint = li / max(y, 1e-3);
	float pale_ = smoothstep(0.25, 0.7, dot(c, vec3(0.3, 0.59, 0.11)));
	vec3 o = c * mix(vec3(1.0), tint, AMT * mix(1.0, 0.62, pale_)) * mix(1.0, clamp(0.62 + 0.62 * y, 0.6, 1.45), AMT * mix(0.75, 0.35, pale_));
	o += AMT * 0.034 * tint * vec3(0.66, 0.62, 0.56) * (1.0 - l) * (1.0 - pale_);                          // no shade is without colour
	if (polished) {
		vec3 r = reflect(way, n); float f = 0.10 + 0.90 * pow(1.0 - abs(dot(n, way)), 3.0);
		float g = day * (pane_(pt, r, w1, vec3(1.0, 0.0, 0.0), vec2(0.40, 0.34)) + 0.8 * pane_(pt, r, w2, vec3(0.0, 0.0, -1.0), vec2(0.42)) + 0.7 * pane_(pt, r, w3, vec3(0.0, 0.0, -1.0), vec2(0.38)) + 0.20 * max(n.y, 0.0));
		float gl = pow(max(dot(r, normalize(lan - pt)), 0.0), 18.0) * LAN / (0.5 + distance(lan, pt)), gc = pow(max(dot(r, normalize(lamp - pt)), 0.0), 22.0) * 0.6 / (0.5 + distance(lamp, pt));
		o += GLOSS * mix(0.40, 1.0, line) * open_ * (vec3(0.50, 0.66, 0.86) * g * f * 0.75 + vec3(1.0, 0.62, 0.28) * (gl + gc) * (0.12 + f) * 0.8);
	}
	if (LAN > 0.0) { float q = distance(pt, lan); o += vec3(1.0, 0.62, 0.22) * LAN * (1.0 - smoothstep(0.045, 0.085, length((pt - lan).xz))) * step(abs(pt.y - lan.y), 0.075) * 0.9; }
	float pu = max(min(o.r, o.b) - o.g, 0.0); o.b -= pu * 0.75 * (1.0 - pale_) * AMT; o.g += pu * 0.15 * (1.0 - pale_) * AMT;   // red and blue light meet in brown, not in purple
	return o;
}
void vertex() {'''%(AMT,GLOSS,LAN)
s=s.replace('void vertex() {',fn,1)
end='''	} else
	ALBEDO = sheet('''; assert s.count(end)==1
s=s.replace(end,'''		if (glow < 0.4 && (stuff < 25.5 || stuff > 26.5) && stuff < 36.5) ALBEDO = caught(ALBEDO, at, n, way, l, a, sunny, tone < 1.35 && stuff < 0.5 || stuff > 21.2 && stuff < 24.5 || stuff > 30.5 && stuff < 31.5 || stuff > 33.5 && stuff < 36.5);
'''+end)
open(f,'w').write(s)
if LAN>0:
    f=d+'/scripts/plate.gd'; s=open(f).read(); a='	hearth = OmniLight3D.new();'; assert s.count(a)==1
    s=s.replace(a,'	var lan := OmniLight3D.new(); lan.position = Vector3(-0.16, 2.40, 0.10); lan.omni_range = 3.2; lan.omni_attenuation = 1.1; lan.light_energy = 0.55; lan.light_cull_mask = 1; add_child(lan)\n'+a); open(f,'w').write(s)
