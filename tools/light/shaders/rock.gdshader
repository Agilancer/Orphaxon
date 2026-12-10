// Rock seen from inside: beds of dark stone lying a little aslant, split by cracks, damp in the hollows. The same mesh
// carries the face the view cuts through it (COLOR.r: 1 at the edge of the open, 0 deep in), which takes no light.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://shaders/noise.gdshaderinc"

uniform float cut_z = 1.5;
uniform vec3 pale : source_color = vec3(0.40, 0.33, 0.30);
uniform vec3 dark : source_color = vec3(0.17, 0.145, 0.15);
uniform vec3 rust : source_color = vec3(0.34, 0.16, 0.11);
uniform vec3 edge : source_color = vec3(0.75, 0.82, 0.95);      // the light along the near edge of what he can walk on
uniform float edge_e = 0.5;
uniform vec3 deep : source_color = vec3(0.006, 0.006, 0.008);

varying vec3 at;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// how far the stone stands out here. What changes slowly (how it is bent, how thick its beds are, where it is cracked)
// is found once for the point and its three neighbours.
float relief(vec3 p, vec3 bent, float bed_h, float cracked) {
	vec3 w = p + bent;
	float f = fract(w.y * 1.9 + w.x * 0.35 + w.z * 0.2);
	float ledge = smoothstep(0.0, 0.16, f) * (1.0 - 0.75 * smoothstep(0.35, 1.0, f));
	float crack = cracked > 0.0 ? cracked * (1.0 - smoothstep(0.0, 0.035, abs(gnoise3(w * vec3(0.8, 0.45, 0.8) + 4.0)))) : 0.0;
	return ledge * bed_h - crack * 0.06 + gfbm3(p * 1.9) * 0.24;
}

void fragment() {
	if (at.z > cut_z - 0.02) {
		float near = pow(COLOR.r, 1.6);
		float s = gfbm(vec2(at.x * 0.5 + 0.6 * gnoise(at.xy * 0.5), at.y * 1.5)) + 0.5;
		float line_ = smoothstep(0.80, 1.0, COLOR.r);
		ALBEDO = vec3(0.0);
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
		EMISSION = mix(deep, dark * (0.16 + 0.55 * s * s), near) + pale * line_ * (0.07 + 0.14 * s);
	} else {
		float level = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
		vec3 bent = 0.5 * vec3(gnoise3(at * 0.7), gnoise3(at * 0.7 + 9.3), gnoise3(at * 0.7 + 21.6));
		float bed_h = 0.075 * (0.6 + gnoise3(at * 0.5));
		float cracked = smoothstep(0.0, 0.25, gnoise3(at * 0.6 + 40.3));
		float h = relief(at, bent, bed_h, cracked);
		const float e = 0.02;
		vec3 g = vec3(relief(at + vec3(e, 0, 0), bent, bed_h, cracked), relief(at + vec3(0, e, 0), bent, bed_h, cracked),
			relief(at + vec3(0, 0, e), bent, bed_h, cracked)) - h;
		vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		g = g / e;
		n = normalize(n - (g - n * dot(g, n)) * 0.85);
		NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
		float t = gfbm3(at * 0.8 + 3.0) + 0.5;
		vec3 c = mix(dark, pale, smoothstep(0.30, 0.75, t));
		c = mix(c, rust, smoothstep(0.50, 0.80, gfbm3(at * vec3(0.5, 1.3, 0.5) + 31.0) + 0.5) * 0.7);
		c *= 0.62 + 2.6 * clamp(h + 0.07, 0.0, 0.25);
		c *= mix(0.75, 1.1, smoothstep(-0.4, 0.7, n.y));                // dust lies on what faces up
		ALBEDO = c;
		ROUGHNESS = mix(0.55, 0.92, smoothstep(0.35, 0.6, t));
		SPECULAR = 0.35;
		EMISSION = edge * edge_e * 0.62 * smoothstep(0.45, 0.85, level) * (0.35 + 1.6 * clamp(h + 0.05, 0.0, 0.3) * 3.0)
			* smoothstep(cut_z - 0.75, cut_z - 0.05, at.z);
	}
}
