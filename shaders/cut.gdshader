// The face of what the view cuts through: under the floors, over the ceilings, between the rooms. Nearly black, so the
// lit room is what is seen; a little of it shows near an open edge (COLOR.r: 1 at the edge, 0 deep in) and dies away.
// Metal shows plates and ribs; rock (COLOR.g) shows its grain.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;

uniform vec3 deep : source_color = vec3(0.006, 0.006, 0.008);
uniform vec3 metal : source_color = vec3(0.105, 0.108, 0.115);
uniform vec3 rock : source_color = vec3(0.115, 0.062, 0.048);

varying vec3 at;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float near = COLOR.r;
	vec2 p = at.xy;
	// plates two metres by one, their joints dark, every few of them a different shade, with rivets along the joints
	vec2 cell = vec2(2.0, 1.0);
	vec2 q = p / cell + vec2(floor(p.y / cell.y) * 0.5, 0.0);
	vec2 f = fract(q);
	vec2 e = min(f, 1.0 - f) * cell;
	float joint = smoothstep(0.015, 0.05, min(e.x, e.y));
	float shade = 0.65 + 0.35 * hash(floor(q));
	float worn = 0.75 + 0.5 * noise(p * 3.1) * noise(p * 0.7 + 4.0);
	vec2 r = vec2(fract(p.x * 4.0) - 0.5, (e.y - 0.11) * 4.0);
	float rivet = 1.0 - smoothstep(0.10, 0.16, length(r));
	float m = shade * worn * mix(0.25, 1.0, joint) + rivet * 0.25;
	// strata, broken up
	float s = noise(vec2(p.x * 0.6 + noise(p) * 1.5, p.y * 3.2)) * 0.6 + noise(p * 5.0) * 0.4;
	vec3 c = mix(metal * m, rock * (0.35 + s), COLOR.g);
	ALBEDO = mix(deep, c, pow(near, 1.7));
}
