// The body of a bolt from the arm cannon: plasma. White-hot through its middle, bright green round that, and a
// dark green rim, so that its shape holds against white walls as well as in the dark; bands of heat run back along
// it as it flies.
shader_type spatial;
render_mode unshaded;

uniform vec3 hot : source_color = vec3(0.94, 1.0, 0.95);
uniform vec3 mid : source_color = vec3(0.1, 0.95, 0.5);
uniform vec3 rim : source_color = vec3(0.0, 0.42, 0.26);
varying float along;

void vertex() {
	along = VERTEX.x;
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);    // 1 toward the eye, 0 at its outline
	float band = 0.5 + 0.5 * sin(along * 9.0 + TIME * 46.0);
	vec3 c = mix(rim, mid, smoothstep(0.3, 0.62, facing));
	c = mix(c, hot, smoothstep(0.66, 0.93, facing + band * 0.16));
	ALBEDO = c;
}
