// The room's own paper and ink, for whatever is drawn flat on the screen: cards and the sheet held up to be read.
uniform vec3 inkc : source_color = vec3(0.173, 0.145, 0.114);
uniform vec3 paperc : source_color = vec3(0.925, 0.886, 0.816);
uniform sampler2D paper_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
vec3 fibres(vec2 at) { return (texture(paper_tex, at / 760.0).rgb - 0.502) * 0.25; }
vec3 stock(vec2 at) { return paperc * (1.0 + fibres(at) * 1.5); }
