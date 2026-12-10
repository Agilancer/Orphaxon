// A light along the outline of an animal that has the colour of its room, so that it is found.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 light : source_color = vec3(0.75, 0.42, 0.22);
uniform float much = 0.8;

void fragment() {
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.2);
	ALBEDO = light * rim * much;
}
