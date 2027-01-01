shader_type canvas_item;
// A little of what is on the screen now, laid over what was there before, see DreamLook.
uniform sampler2D seen : filter_linear, repeat_disable;
uniform float take = 1.0;
void fragment() { COLOR = vec4(textureLod(seen, UV, 0.0).rgb, take); }
