// The ground of Selkirk: red dust over grey rock, stones, and the long soft ripples nothing has disturbed for eleven
// years. Made by arithmetic, so it is as sharp as the camera is near.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 dust : source_color = vec3(0.37, 0.195, 0.145);
uniform vec3 dark_dust : source_color = vec3(0.215, 0.112, 0.090);
uniform vec3 stone : source_color = vec3(0.21, 0.185, 0.18);

varying vec3 at;

#include "res://shaders/noise.gdshaderinc"

float hash(vec2 p) { return hash12(p); }
float noise(vec2 p) { return gnoise(p) * 0.75 + 0.5; }
float fbm(vec2 p) { return gfbm(p) * 0.85 + 0.48; }

// stones: how far into the nearest one, and its shade
vec2 stones(vec2 p, float few) {
	vec2 i = floor(p), f = fract(p);
	float best = 0.0, shade = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = i + vec2(float(x), float(y));
		float h = hash(c);
		if (h < few) { continue; }
		vec2 o = vec2(float(x), float(y)) + vec2(hash(c + 3.1), hash(c + 7.7)) - f;
		float a = h * 40.0;
		o = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * o;
		float r = 0.10 + 0.26 * hash(c + 1.9);
		float d = 1.0 - length(o * vec2(1.0, 1.5)) / r + textureLod(noise_flat, (p + c) * 9.0 / 32.0, 0.0).r * 0.26;
		if (d > best) { best = d; shade = hash(c + 5.3); }
	}
	return vec2(best, shade);
}

float height(vec2 p, float near, out vec2 big, out vec2 small_) {
	big = stones(p * 0.8, 0.80);
	small_ = vec2(0.0);
	if (near > 0.0) { small_ = stones(p * 3.1 + 5.0, 0.62) * vec2(near, 1.0); }
	float ripple = sin(p.y * 5.5 + p.x * 1.1 + fbm(p * 0.5) * 9.0) * 0.5 + 0.5;
	float h = fbm(p * 0.9) * 0.22 + fbm(p * 6.0) * 0.035 + ripple * 0.018 * smoothstep(0.35, 0.65, noise(p * 0.22));
	h += sqrt(max(0.0, min(big.x, 0.5))) * 0.17 + sqrt(max(0.0, min(small_.x, 0.5))) * 0.04;
	return h;
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = at.xz;
	vec2 b, s, q, r;
	float e = 0.012 + length(fwidth(p)) * 0.5;
	float near = 1.0 - smoothstep(0.05, 0.11, e);                  // further off, the small stones are finer than a point
	float h = height(p, near, b, s);
	float hx = height(p + vec2(e, 0.0), near, q, r);
	float hz = height(p + vec2(0.0, e), near, q, r);
	float far = clamp(length(VERTEX) / 70.0, 0.0, 1.0);
	vec3 bump = normalize(vec3(-(hx - h) / e, 1.0, -(hz - h) / e));
	vec3 n = normalize((inverse(VIEW_MATRIX) * vec4(NORMAL, 0.0)).xyz);
	n = normalize(n + vec3(bump.x, 0.0, bump.z) * mix(1.0, 0.25, far));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float patches = smoothstep(0.35, 0.68, fbm(p * 0.16 + 3.0));
	vec3 c = mix(dark_dust, dust, patches) * (0.72 + 0.56 * fbm(p * 2.3));
	c = mix(c, stone * (0.7 + 0.6 * s.y), smoothstep(0.02, 0.2, s.x) * 0.8);
	c = mix(c, mix(stone, dust, 0.25) * (0.6 + 0.6 * b.y) * (0.8 + 0.4 * noise(p * 14.0)), smoothstep(0.02, 0.15, b.x));
	c *= 1.0 - 0.35 * smoothstep(0.0, 0.06, b.x) * (1.0 - smoothstep(0.06, 0.2, b.x));
	ALBEDO = c;
	ROUGHNESS = 0.93;
	SPECULAR = 0.2;
}
