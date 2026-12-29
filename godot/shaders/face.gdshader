shader_type canvas_item;
#include "stock.gdshaderinc"
// A picture in the room's ink on the room's paper.
void fragment() { COLOR = vec4(mix(ui_ink, stock(FRAGCOORD.xy), smoothstep(0.04, 0.92, texture(TEXTURE, UV).r)), 1.0); }
