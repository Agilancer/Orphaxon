// The test area's white. Every face takes its colour from the mesh (level.gd), which also darkens corners; the
// colour's alpha says how the face is panelled:
//   0    plain (floors, ceilings, platform tops, and the solid mass the view cuts through)
//   0.5  two-metre panels: a fine joint, a light lip beside it
//   1    the room's far wall: four-metre panels, and a broad rib every eight metres, so its size is felt
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = NORMAL;
}

float joints(vec2 uv, float size, float width) {
	vec2 f = fract(uv / size);
	float e = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)) * size;
	return 1.0 - smoothstep(width * 0.5, width, e);
}

void fragment() {
	vec2 uv = abs(wn.z) > 0.5 ? wp.xy : (abs(wn.y) > 0.5 ? wp.xz : wp.zy);
	vec3 col = COLOR.rgb;
	float kind = COLOR.a;
	if (kind > 0.25) {
		float size = kind > 0.75 ? 4.0 : 2.0;
		float j = joints(uv, size, 0.015);
		float lip = joints(uv + vec2(0.02, -0.02), size, 0.012) * (1.0 - j);
		col *= 1.0 - 0.2 * j;
		col *= 1.0 + 0.045 * lip;
		if (kind > 0.75) {
			// ribs standing up the far wall, a shade darker, with a soft edge
			float rx = abs(fract(uv.x / 8.0) - 0.5) * 8.0;
			col *= 1.0 - 0.09 * (1.0 - smoothstep(0.32, 0.4, rx));
			col *= 1.0 - 0.1 * (1.0 - smoothstep(0.0, 0.05, abs(rx - 0.4)));
		}
	}
	ALBEDO = col;
	// matt: a white wall that mirrored the room's sky would wash out to nothing
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
