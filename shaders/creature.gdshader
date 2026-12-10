// The skin of the animals that came without bones, or that need more than their bones: its pictures as they are, and the
// body moved by waves. Its own space has +Z ahead of it (it was made facing the camera), +Y up and +X at its side.
shader_type spatial;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic;
uniform sampler2D glow_tex : source_color, hint_default_black, filter_linear_mipmap_anisotropic;
uniform float glow = 2.0;
uniform vec3 size = vec3(1.0);       // the size of the body, metres (what the waves are measured against)
uniform float clock = 0.0;           // its own time: an animal that is frozen stands still in it
uniform float flap = 0.0;            // wings: how far their tips go up and down, as a share of half its width
uniform float lag = 1.2;             // how far the tips are behind the shoulders
uniform float fold = 0.0;            // the wings drawn in: 0 open, 1 shut round it
uniform float sway = 0.0;            // what hangs from it, swinging: metres at its lowest
uniform float hang = 0.5;            // below this share of its height it swings
uniform float breathe = 0.0;         // it swells and sinks, as a share of its size
uniform float coil = 0.0;            // drawn down on itself before it spits: 0 to 1
uniform vec3 hot : source_color = vec3(1.0, 0.95, 0.85);
uniform float struck = 0.0;          // 1 as something strikes it, back to 0
uniform float cold = 0.0;            // 0 to 1: ice on it

void vertex() {
	vec3 p = VERTEX;
	float half_w = max(size.x * 0.5, 0.01);
	float out_ = abs(p.x) / half_w;
	float w = out_ * out_;
	p.y += flap * half_w * w * sin(clock * 6.0 - out_ * lag);
	float a = fold * 1.9 * smoothstep(0.12, 1.0, out_);
	if (fold > 0.0) {
		float r = abs(p.x) - 0.12 * half_w;
		if (r > 0.0) {
			p.z += r * sin(a) * 0.9;
			float side = sign(p.x);
			p.x = side * (0.12 * half_w + r * cos(a));
			// what it is covered with turns with it, or the backs of the wings would take no light
			mat3 turn = mat3(vec3(cos(a), 0.0, side * sin(a)), vec3(0.0, 1.0, 0.0), vec3(-side * sin(a), 0.0, cos(a)));
			NORMAL = turn * NORMAL;
			TANGENT = turn * TANGENT;
			BINORMAL = turn * BINORMAL;
		}
	}
	float yy = clamp((p.y / max(size.y, 0.01)) + 0.5, 0.0, 1.0);
	float low = max(0.0, hang - yy) / max(hang, 0.01);
	p.x += sway * low * low * sin(clock * 2.1 + p.y * 1.7 + p.z);
	p.z += sway * low * low * 0.8 * cos(clock * 1.6 + p.y * 1.3 + p.x);
	float b = breathe * sin(clock * 2.4 + yy * 2.0);
	p.xz *= 1.0 + b + coil * 0.22;
	p.y *= 1.0 - b * 0.5 - coil * 0.26;
	VERTEX = p;
}

void fragment() {
	vec3 a = texture(albedo_tex, UV).rgb;
	vec3 orm = texture(orm_tex, UV).rgb;
	float lum = dot(a, vec3(0.3, 0.59, 0.11));
	vec3 ice = mix(vec3(0.20, 0.46, 0.72), vec3(0.86, 0.96, 1.0), smoothstep(0.05, 0.5, lum));
	ALBEDO = mix(a, ice, cold * 0.85);
	ROUGHNESS = mix(orm.g, 0.12, cold);
	METALLIC = orm.b * (1.0 - cold);
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.0);
	EMISSION = texture(glow_tex, UV).rgb * glow * (1.0 - cold * 0.8) + hot * struck * 0.7 + vec3(0.25, 0.65, 1.0) * rim * cold * 0.9;
}
