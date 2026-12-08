// The test area's white: walls, floors and platforms ruled into large clean panels by where they lie in the world,
// with a fine grey joint between them, a slightly cooler tone low on each panel and a soft sheen. The vertex colour
// tints a face (the back wall is a little greyer than what he stands on, so the platforms read against it).
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;

uniform float panel = 2.0;        // metres a panel

varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = NORMAL;
}

void fragment() {
	vec2 uv = abs(wn.z) > 0.5 ? wp.xy : (abs(wn.y) > 0.5 ? wp.xz : wp.zy);
	vec2 f = fract(uv / panel);
	float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) * panel;
	float joint = smoothstep(0.0, 0.035, edge);
	vec3 col = COLOR.rgb * mix(0.62, 1.0, joint);
	col *= mix(0.95, 1.0, smoothstep(0.0, 0.5, f.y));
	ALBEDO = col;
	ROUGHNESS = 0.42;
	SPECULAR = 0.5;
}
