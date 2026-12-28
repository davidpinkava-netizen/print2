shader_type canvas_item;
#include "stock.gdshaderinc"
void fragment() { COLOR = vec4(stock(FRAGCOORD.xy), COLOR.a); }
