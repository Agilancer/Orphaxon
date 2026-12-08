// What lies behind the room: the hollow of the moon, dark, with bundles of its nerves running through the deep and
// pulses travelling along them.
shader_type spatial;
render_mode unshaded;

uniform vec3 deep : source_color = vec3(0.012, 0.02, 0.04);
uniform vec3 high : source_color = vec3(0.03, 0.05, 0.09);
uniform vec3 strand_a : source_color = vec3(0.08, 0.6, 0.6);
uniform vec3 strand_b : source_color = vec3(0.45, 0.2, 0.7);

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wp.xy * 0.07;
	vec3 col = mix(deep, high, clamp(wp.y / 42.0, 0.0, 1.0));
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float y = p.y * (1.0 + fi * 0.55) + sin(p.x * (1.1 + fi * 0.8) + fi * 2.1) * 0.55 + fi * 0.37;
		float d = abs(fract(y) - 0.5);
		float line = smoothstep(0.035, 0.0, d);
		float pulse = smoothstep(0.92, 1.0, sin(p.x * 2.4 - TIME * (0.5 + fi * 0.3) + fi * 1.7));
		vec3 sc = mix(strand_a, strand_b, fi * 0.5);
		col += sc * line * (0.16 + 0.7 * pulse) / (1.0 + fi * 0.6);
		col += sc * smoothstep(0.22, 0.0, d) * 0.03;
	}
	// great ribs of the hull, far off
	float rib = smoothstep(0.42, 0.5, abs(fract(wp.x * 0.045 + 0.2 * sin(wp.y * 0.05)) - 0.5));
	col *= 1.0 - 0.45 * rib;
	ALBEDO = col;
}
