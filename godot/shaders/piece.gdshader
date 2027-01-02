shader_type canvas_item;
#include "stock.gdshaderinc"
// A loose piece of a picture, cut clear of its ground, in the room's ink on the room's paper.
void fragment() { vec4 t = texture(TEXTURE, UV); COLOR = vec4(ui_ink, (1.0 - smoothstep(0.04, 0.92, t.r)) * t.a); }
