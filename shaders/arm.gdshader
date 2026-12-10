// The armour round the cannon, in the colour of the head that is on it: the same plates and wear as the armour under it
// (its own pictures), painted. COLOR.r says how much of a point belongs to the forearm.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic;
uniform vec3 paint : source_color = vec3(0.1, 0.4, 0.9);
uniform vec3 light : source_color = vec3(0.4, 0.8, 1.0);
uniform float lit = 0.0;             // 1 as the head is changed, back to 0

varying float mine;

void vertex() {
	mine = COLOR.r;
	VERTEX += NORMAL * 0.0012;
}

void fragment() {
	vec3 a = texture(albedo_tex, UV).rgb;
	float lum = dot(a, vec3(0.30, 0.59, 0.11));
	vec3 orm = texture(orm_tex, UV).rgb;
	// enamel on the plates; the dark of the joints and the bright of the scratches are left as they are
	float plate = smoothstep(0.02, 0.10, lum) * (1.0 - smoothstep(0.62, 0.85, lum));
	vec3 enamel = paint * (0.45 + 2.1 * lum);
	ALBEDO = mix(a, enamel, 0.25 + 0.70 * plate);
	ROUGHNESS = mix(orm.g, 0.34, 0.6);
	METALLIC = 0.25;
	SPECULAR = 0.6;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.5);
	EMISSION = light * (0.10 + 0.55 * rim) * (0.35 + lit * 3.0) + paint * 0.05;
	ALPHA = smoothstep(0.42, 0.58, mine);
}
