// The sky over Selkirk: no weather and hardly any air. Stars, a band of them, a dull red glow along the horizon where
// the sun has gone, and the planet this rock goes round, lit from one side.
shader_type sky;

uniform vec3 planet_dir = vec3(0.17, 0.135, -0.97);
uniform float planet_size = 0.175;

float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }

float noise(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float fbm(vec3 p) { return noise(p) * 0.55 + noise(p * 2.1) * 0.28 + noise(p * 4.3) * 0.17; }

float stars(vec3 d, float n, float few) {
	vec3 p = d * n;
	vec3 c = floor(p);
	float h = hash(c);
	if (h < few) { return 0.0; }
	vec3 o = vec3(hash(c + 1.3), hash(c + 2.7), hash(c + 4.1)) * 0.6 + 0.2;
	return smoothstep(0.09, 0.0, length(fract(p) - o)) * fract(h * 57.0);
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float up = d.y;
	vec3 col = mix(vec3(0.016, 0.014, 0.022), vec3(0.004, 0.005, 0.011), smoothstep(0.0, 0.5, up));
	float band = exp(-pow(dot(d, normalize(vec3(0.62, 0.70, 0.28))) * 3.4, 2.0));
	col += vec3(0.034, 0.024, 0.040) * band * fbm(d * 6.0) * fbm(d * 14.0) * 3.0;
	float s = stars(d, 130.0, 0.93) * 1.3 + stars(d, 60.0, 0.97) * 2.6 + band * stars(d, 210.0, 0.88);
	col += s * mix(vec3(0.75, 0.85, 1.0), vec3(1.0, 0.86, 0.7), hash(floor(d * 70.0)));
	// the light still lying along the edge of the world
	float low = exp(-max(up, 0.0) * 9.0);
	float west = 0.45 + 0.55 * smoothstep(-0.9, 0.9, d.x);
	col += vec3(0.30, 0.085, 0.040) * low * west * 0.55;
	// the planet: banded, lit from the lower right, its dark side just told from the sky
	vec3 pd = normalize(planet_dir);
	vec3 rx = normalize(cross(vec3(0.15, 1.0, 0.0), pd));
	vec3 ry = cross(pd, rx);
	vec2 q = vec2(dot(d, rx), dot(d, ry)) / planet_size;
	float r = length(q);
	if (dot(d, pd) > 0.0 && r < 1.06) {
		vec3 n = vec3(q, sqrt(max(0.0, 1.0 - r * r)));
		float lit = clamp(dot(n, normalize(vec3(0.78, -0.42, 0.28))), 0.0, 1.0);
		float bands = fbm(vec3(q.y * 7.0 + 0.5 * fbm(vec3(q * 2.5, 1.0)), q.x * 0.5, 3.0));
		vec3 skin = mix(vec3(0.42, 0.27, 0.19), vec3(0.72, 0.58, 0.44), bands);
		float edge = smoothstep(1.0, 0.985, r);
		vec3 body = skin * lit * 0.62 + vec3(0.006, 0.006, 0.010);
		col = mix(col, body, edge);
		col += vec3(0.55, 0.36, 0.24) * smoothstep(1.06, 0.97, r) * (1.0 - edge) * lit * 0.5;
	}
	COLOR = up < -0.02 ? mix(col, vec3(0.006, 0.005, 0.006), smoothstep(-0.02, -0.2, up)) : col;
}
