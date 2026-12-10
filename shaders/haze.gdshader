// The air of a room between one depth and the next: thickest at its foot, and fading out wherever it meets something, so
// that it never cuts a line across a rock or a floor.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, depth_draw_never, cull_disabled, blend_mix;

uniform vec4 tint : source_color = vec4(0.5, 0.6, 0.7, 0.2);
uniform float soft = 1.8;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;

void fragment() {
	vec4 p = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, texture(depth_tex, SCREEN_UV).r) * 2.0 - 1.0, 1.0);
	float behind = VERTEX.z - p.z / p.w;
	float k = pow(UV.y, 1.5) * smoothstep(0.0, 0.12, UV.x) * smoothstep(1.0, 0.88, UV.x);
	ALBEDO = tint.rgb;
	ALPHA = tint.a * k * smoothstep(0.0, soft, behind);
}
