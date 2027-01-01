shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Nothing in here may ever discard: a shader that does is run for all that is hidden behind other things too, and this one is long.
#include "wood_body.gdshaderinc"
