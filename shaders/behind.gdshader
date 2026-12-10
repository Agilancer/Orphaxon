// The man where something large is in front of him: his shape in a cold light, drawn only where he is covered.
shader_type spatial;
render_mode unshaded, blend_mix, depth_test_inverted, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec3 light : source_color = vec3(0.55, 0.85, 1.0);
uniform float shown = 0.0;           // 0 to 1
uniform float nearer = 0.9;          // metres: what covers him by less than this is himself

void vertex() {
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec4 c = PROJECTION_MATRIX * v;
	vec4 n = PROJECTION_MATRIX * vec4(v.xy, v.z + nearer, 1.0);
	c.z = n.z / n.w * c.w;               // where he is on the screen, and the depth of somebody nearer
	POSITION = c;
}

void fragment() {
	float rim = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 1.6);
	ALBEDO = light;
	ALPHA = shown * (0.16 + 0.75 * rim);
}
