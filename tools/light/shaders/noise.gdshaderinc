// The light copy's noise.gdshaderinc: the same noise, worked out beforehand (tools/light/noise_make.gd) and read from
// pictures, because a phone cannot work it out for every point of every frame. scripts/packs.gd puts the pictures in.
global uniform sampler2D noise_flat : filter_linear_mipmap, repeat_enable;      // gnoise: 32 cells across
global uniform sampler2D noise_sum : filter_linear_mipmap, repeat_enable;       // gfbm: 24 cells across
global uniform sampler3D noise_deep : filter_linear, repeat_enable;             // r gnoise3, g two octaves of it: 8 cells

float hash12(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

const mat2 TURN = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));

float gnoise(vec2 p) { return texture(noise_flat, p / 32.0).r; }
float gfbm(vec2 p) { return texture(noise_sum, p / 24.0).r; }
float gnoise3(vec3 p) { return textureLod(noise_deep, p / 8.0, 0.0).r; }

float gfbm3(vec3 p) {
	float s = textureLod(noise_deep, p / 8.0, 0.0).g;
	p.xz = TURN * p.xz;
	p.xy = TURN * p.xy;
	return s + 0.25 * textureLod(noise_deep, (p * 4.12 + 17.3) / 8.0, 0.0).g;
}
