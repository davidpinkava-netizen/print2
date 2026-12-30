shader_type canvas_item;
#include "stock.gdshaderinc"
// A picture in the ink of the words, printed on whatever paper it lies on.
void fragment() { COLOR = vec4(ui_ink, 1.0 - smoothstep(0.04, 0.92, texture(TEXTURE, UV).r)); }
