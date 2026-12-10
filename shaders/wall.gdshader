// The base's walls: steel panels in even bays, painted long ago in two colours with a line between, and left. The paint
// is gone where people leaned and where water ran. Everything is drawn from where it is in the place (metres), so that
// it is as sharp close to as far off. COLOR.r says which part: 0 a panel, 0.5 a rib or a rail, 1 the edge of an opening.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://shaders/noise.gdshaderinc"

uniform vec3 low : source_color = vec3(0.16, 0.22, 0.24);       // the paint below the line
uniform vec3 high : source_color = vec3(0.42, 0.43, 0.39);      // and above it
uniform vec3 steel : source_color = vec3(0.20, 0.20, 0.21);     // ribs, rails
uniform float foot = 3.0;            // the height of the floor it stands on
uniform float dado = 1.45;           // the line's height over that
uniform float from_x = 0.0;
uniform float bay = 3.2;
uniform float tall = 1.55;           // the height of a panel above the line
uniform float wear = 0.5;            // 0 as new, 1 a ruin

varying vec3 at;
varying vec3 face;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	face = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

// distance to the nearest joint (x: upright, y: level), and which panel this is
vec4 panel(vec2 p) {
	float u = (p.x - from_x) / (bay * 0.5);
	float v = (p.y - foot - dado) / tall;
	if (v < 0.0) v = (p.y - foot) / dado - 1.0;
	float t = p.y - foot < dado ? dado : tall;
	vec2 f = vec2(fract(u), fract(v));
	return vec4(min(f.x, 1.0 - f.x) * bay * 0.5, min(f.y, 1.0 - f.y) * t, floor(u), floor(v));
}

// how far the surface stands out
float relief(vec2 p, float part) {
	if (part > 0.25) return 0.0;
	vec4 j = panel(p);
	float d = min(j.x, j.y);
	float h = smoothstep(0.004, 0.013, d) * 0.010;                                       // the joints
	h += smoothstep(0.060, 0.072, d) * 0.004;                                            // a pressed margin
	vec2 b = vec2(abs(j.x - 0.034), fract(p.y * 3.2) - 0.5);                              // bolts up the joints
	h += (1.0 - smoothstep(0.010, 0.015, length(vec2(b.x, b.y / 3.2)))) * 0.006;
	h += gnoise(p * 1.1 + j.zw * 3.7) * 0.012;                                            // it is not quite flat
	return h;
}

void fragment() {
	float part = COLOR.r;
	bool ahead = abs(face.z) > 0.6;
	vec2 p = ahead ? at.xy : (abs(face.x) > 0.6 ? vec2(at.z * 1.37 + 40.0, at.y) : at.xz);
	float y = at.y - foot;
	vec4 j = panel(p);
	float one = hash12(j.zw + 7.0);

	// where the paint has gone: along the joints, at the height of hands and boots, and in sheets where it was damp
	float n = gfbm(p * 2.3 + 11.0) + 0.5;
	float fine = gfbm(p * 13.0) + 0.5;
	float edge = part < 0.25 ? 1.0 - smoothstep(0.0, 0.16, min(j.x, j.y)) : 0.45;
	float boots = exp(-y * 3.5) * 0.35;
	float chip = n * 0.62 + fine * 0.38 + edge * 0.13 + boots + (wear - 0.5) * 0.35;
	float bare = smoothstep(0.80, 0.83, chip);
	float rim = smoothstep(0.765, 0.80, chip) * (1.0 - bare);

	vec3 paint = y < dado ? low : high;
	float line_ = smoothstep(0.052, 0.046, abs(y - dado - 0.12));
	paint = mix(paint, low * 0.55, line_);
	paint *= 0.90 + 0.16 * one;
	paint *= 0.90 + 0.20 * gfbm(p * 0.6 + 3.0);
	vec3 metal = steel * (0.55 + 0.5 * fine);
	vec3 rust = vec3(0.17, 0.065, 0.028) * (0.6 + 0.8 * fine);
	vec3 c = mix(paint, mix(metal, rust, smoothstep(0.42, 0.75, gfbm(p * 3.7 + 50.0) + 0.5)), bare);
	c = mix(c, paint * 1.25, rim * 0.5);
	if (part > 0.25) c = mix(steel * (0.85 + 0.3 * n), c * 0.8, 0.15);
	if (part > 0.75) c = mix(c, vec3(0.50, 0.36, 0.10) * (0.7 + 0.4 * fine), 0.35 * (1.0 - bare));

	// dirt: runs down from the joints, lies along the foot, and gathers under the top
	float runs = smoothstep(0.35, 0.85, gnoise(vec2(p.x * 9.0, p.y * 0.35)) + gnoise(vec2(p.x * 2.1, p.y * 0.2 + 4.0)) * 0.6 + 0.35);
	float damp = clamp(0.55 * runs * (0.4 + wear) + 0.5 * exp(-y * 2.2) + edge * 0.12, 0.0, 0.85);
	c = mix(c, c * vec3(0.34, 0.30, 0.27), damp);

	ALBEDO = c;
	METALLIC = mix(0.05, 0.65, max(bare, part > 0.25 ? 0.8 : 0.0)) * 0.8;
	ROUGHNESS = clamp(mix(0.52, 0.72, n) + damp * 0.2 - bare * 0.12, 0.25, 1.0);
	SPECULAR = 0.42;

	if (ahead && part < 0.25) {
		const float e = 0.004;
		float h = relief(p, part);
		vec2 g = vec2(relief(p + vec2(e, 0.0), part) - h, relief(p + vec2(0.0, e), part) - h) / e;
		g += vec2(0.0, 0.0);
		// far off, what is smaller than a point of the picture is left out
		float px = length(fwidth(p));
		g *= 1.0 - smoothstep(0.010, 0.05, px);
		vec3 nn = normalize(vec3(-g * 1.1, 1.0));
		NORMAL = normalize((VIEW_MATRIX * vec4(nn * sign(face.z), 0.0)).xyz);
		AO = 0.55 + 0.45 * smoothstep(0.0, 0.05, min(j.x, j.y));
		AO_LIGHT_AFFECT = 0.6;
	}
}
