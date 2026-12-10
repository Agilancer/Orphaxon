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
varying vec3 bent;                   // what changes slowly is found at the corners of the mesh, a foot apart
varying vec4 slow;                   // how thick the beds are, where the cracks are, the two broad shades

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	bent = 0.5 * vec3(gnoise3(at * 0.7), gnoise3(at * 0.7 + 9.3), gnoise3(at * 0.7 + 21.6));
	slow.x = 0.075 * (0.6 + gnoise3(at * 0.5));
	slow.y = smoothstep(0.0, 0.25, gnoise3(at * 0.6 + 40.3));
	slow.z = textureLod(noise_deep, (at * 0.8 + 3.0) / 8.0, 0.0).g;
	slow.w = textureLod(noise_deep, (at * vec3(0.5, 1.3, 0.5) + 31.0) / 8.0, 0.0).g;
}

// how far the stone stands out here (w), and which way that rises (xyz)
vec4 relief(vec3 p) {
	const vec3 LIE = vec3(0.35, 1.9, 0.2);
	vec3 w = p + bent;
	float f = fract(dot(w, LIE));
	float u = clamp(f / 0.16, 0.0, 1.0), v = clamp((f - 0.35) / 0.65, 0.0, 1.0);
	float up = u * u * (3.0 - 2.0 * u), down = 1.0 - 0.75 * v * v * (3.0 - 2.0 * v);
	float rise = 6.0 * u * (1.0 - u) / 0.16 * down - up * 0.75 * 6.0 * v * (1.0 - v) / 0.65;
	rise -= 6.5 * step(0.962, f);                                                  // the foot of the next bed
	vec4 r = vec4(LIE * rise, up * down) * slow.x;
	if (slow.y > 0.02) {
		const vec3 S = vec3(0.8, 0.45, 0.8);
		vec4 c = slope3(w * S + 4.0);
		float a = clamp(abs(c.w) / 0.019, 0.0, 1.0);
		r -= 0.06 * slow.y * vec4(-6.0 * a * (1.0 - a) / 0.019 * sign(c.w) * c.xyz * S, 1.0 - a * a * (3.0 - 2.0 * a));
	}
	vec4 g = slope3(p * 1.9);
	vec4 h = slope3(p.zxy * 7.83 + 17.3);
	return r + 0.24 * (g * vec4(vec3(1.9), 1.0) + 0.25 * h.yzxw * vec4(vec3(7.83), 1.0));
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
		vec4 rel = relief(at);
		float h = rel.w;
		vec3 g = rel.xyz;
		vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		n = normalize(n - (g - n * dot(g, n)) * 0.85);
		NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
		float t = slow.z + 0.5 + (h - 0.03) * 0.8;
		vec3 c = mix(dark, pale, smoothstep(0.30, 0.75, t));
		c = mix(c, rust, smoothstep(0.50, 0.80, slow.w + 0.5 + (h - 0.03) * 0.8) * 0.7);
		c *= 0.62 + 2.6 * clamp(h + 0.07, 0.0, 0.25);
		c *= mix(0.75, 1.1, smoothstep(-0.4, 0.7, n.y));                // dust lies on what faces up
		ALBEDO = c;
		ROUGHNESS = mix(0.55, 0.92, smoothstep(0.35, 0.6, t));
		SPECULAR = 0.35;
		EMISSION = edge * edge_e * 0.62 * smoothstep(0.45, 0.85, level) * (0.35 + 1.6 * clamp(h + 0.05, 0.0, 0.3) * 3.0)
			* smoothstep(cut_z - 0.75, cut_z - 0.05, at.z);
	}
}
