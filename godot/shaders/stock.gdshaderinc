// The room's own paper and ink, for whatever is drawn flat on the screen: cards and the sheet held up to be read.
global uniform vec3 ui_ink;     // the week's darkest ink and its palest, see inks.gd
global uniform vec3 ui_paper;
uniform sampler2D paper_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
vec3 fibres(vec2 at) { return (texture(paper_tex, at / 760.0).rgb - 0.502) * 0.25; }
vec3 stock(vec2 at) { return ui_paper * (1.0 + fibres(at) * 1.5); }
