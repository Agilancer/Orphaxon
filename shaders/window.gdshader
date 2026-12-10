// What is seen through a window: the land outside, far behind the glass, so that it slides as he walks by.
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;

uniform sampler2D view : source_color, filter_linear_mipmap, repeat_enable;
uniform float away = 55.0;                         // how far behind the wall the picture stands
uniform vec4 span = vec4(60.0, -3.4, 60.0, 15.0);  // its middle (x, and y over the window's own middle) and its size
uniform float strength = 0.75;

varying vec3 at;
varying flat float mid;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	mid = MODEL_MATRIX[3].y;
}

void fragment() {
	vec3 d = at - CAMERA_POSITION_WORLD;
	vec3 p = at + d * (away / max(0.1, -d.z));
	vec2 uv = vec2((p.x - span.x) / span.z + 0.5, 0.5 - (p.y - mid - span.y) / span.w);
	uv.x = abs(fract(uv.x * 0.5) * 2.0 - 1.0);       // there and back again, so that its ends always meet
	vec3 c = texture(view, vec2(uv.x, clamp(uv.y, 0.01, 0.99))).rgb;
	// old glass: dust along its foot and in its corners
	vec2 q = UV - 0.5;
	float dust = smoothstep(0.15, 0.5, q.y) * 0.5 + smoothstep(0.35, 0.72, length(q)) * 0.6;
	c = c * strength * (1.0 - dust * 0.6) + vec3(0.030, 0.024, 0.024) * dust;
	ALBEDO = c;
}
