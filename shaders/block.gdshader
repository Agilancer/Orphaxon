// The stone and plating rooms are cut from. One mesh a room: each face is ruled into metre blocks by where it lies
// in the world. Every block is a little lighter or darker than its neighbours, worn darker toward its foot and its
// corners, with a dark joint round it and a lit upper lip; what faces up carries dust; and here and there on the
// faces toward the camera a nerve of the dead moon still pulses.
// The vertex colour is the block's own colour; its alpha says how readily nerves show (none on the dark rock that
// fills the screen outside the room).
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;

uniform vec3 nerve : source_color = vec3(0.1, 0.9, 0.8);
uniform float nerve_strength = 1.0;

varying vec3 wp;
varying vec3 wn;

float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = NORMAL;
}

void fragment() {
	float front = step(0.5, abs(wn.z));
	float up = step(0.5, wn.y);
	vec2 uv = front > 0.5 ? wp.xy : (abs(wn.y) > 0.5 ? wp.xz : wp.zy);
	// courses of blocks, every other course shifted half a block (on the faces toward the camera)
	vec2 buv = uv;
	buv.x += 0.5 * step(0.5, fract(floor(uv.y) * 0.5)) * front;
	vec2 id = floor(buv);
	vec2 f = fract(buv);
	float r = h21(id);
	float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	float grain = vn(uv * 5.0) * 0.6 + vn(uv * 13.0) * 0.4;
	vec3 col = COLOR.rgb * mix(0.72, 1.12, r);
	col *= 0.8 + 0.4 * grain;                                                   // the stone's own grain
	col *= mix(0.78, 1.0, smoothstep(0.0, 0.45, f.y));                          // worn darker toward its foot
	col *= mix(0.3, 1.0, smoothstep(0.0, 0.06, edge));                          // the joint
	col *= 1.0 + 0.35 * front * smoothstep(0.84, 0.95, f.y) * smoothstep(0.0, 0.06, edge);   // a lit upper lip
	col *= mix(0.92, 1.06, vn(uv * 0.23));                                      // broad patches over whole walls
	col = mix(col, col * 1.55 + vec3(0.02, 0.022, 0.02), up * 0.7);             // dust on top
	ALBEDO = col;
	ROUGHNESS = 0.8 + 0.15 * grain;
	SPECULAR = 0.3;
	float has = step(0.86, h21(id + 7.31)) * front * COLOR.a;
	float line = smoothstep(0.07, 0.0, abs(f.y - 0.5 - 0.22 * sin(f.x * 6.2832 + r * 6.0)));
	EMISSION = nerve * has * line * nerve_strength * (0.55 + 0.45 * sin(TIME * 2.2 + r * 20.0));
}
