// A shaft of light in dusty air: an open cone, added to what is behind it, soft at its sides and fading along it, with
// dust drifting through.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform vec4 tint : source_color = vec4(1.0);
uniform float strength = 1.0;

varying vec3 at;

float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }

float noise(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float side = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float along = UV.y * 2.0;                       // 0 at the lamp, 1 at the far end (a cylinder's side uses half of v)
	float fade = pow(1.0 - clamp(along, 0.0, 1.0), 1.6);
	float dust = 0.65 + 0.7 * noise(at * 1.3 + vec3(TIME * 0.12, -TIME * 0.05, 0.0));
	ALBEDO = tint.rgb * strength * 0.16 * pow(side, 2.2) * fade * dust;
}
