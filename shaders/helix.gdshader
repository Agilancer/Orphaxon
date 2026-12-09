// The wake of a bolt: two ribbons of energy wound round its path, turning as it flies and thinning to nothing
// behind it. The ribbons are shaped here from each point's place along the wake (UV.x, 0 at the bolt to 1 at the
// tail), its side of the ribbon (UV.y, -1 or 1) and which ribbon it belongs to (COLOR.r, 0 or 1); they always
// show their width to the camera.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform float reach = 2.8;          // metres from the bolt to the tail
uniform float turns = 2.5;
uniform float spin = 30.0;
uniform vec3 hot : source_color = vec3(0.85, 1.0, 0.9);
uniform vec3 cool : source_color = vec3(0.0, 0.6, 0.36);
varying float t;
varying float side;

void vertex() {
	t = UV.x;
	side = UV.y;
	float a = t * turns * 6.28318 + COLOR.r * 3.14159 - TIME * spin;
	float r = 0.25 * sin(3.14159 * pow(t, 0.5)) * (1.0 - 0.3 * t) + 0.02;
	float w = 0.13 * (1.0 - 0.7 * t);
	VERTEX = vec3(-t * reach, r * cos(a) + side * w * 0.5, r * sin(a));
}

void fragment() {
	float middle = 1.0 - abs(side);
	ALBEDO = mix(cool, hot, smoothstep(0.55, 0.95, middle));
	ALPHA = pow(1.0 - t, 1.1) * smoothstep(0.0, 0.05, t) * smoothstep(0.0, 0.22, middle);
}
