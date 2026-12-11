shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec4 air_color : source_color = vec4(0.95, 0.98, 1.0, 0.85);
uniform float scroll_speed = 2.6;
uniform float streak_freq = 4.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	// Softly feather both ends (UV.x) and both sides (UV.y) so there are zero hard polygon edges
	float along = sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
	float across = sin(clamp(UV.y, 0.0, 1.0) * 3.14159265);
	float edge_fade = pow(along, 0.85) * pow(across, 1.6);

	// Flowing wispy air streaks scrolling rapidly along the ribbon
	float n1 = noise(vec2(UV.x * streak_freq - TIME * scroll_speed, UV.y * 3.5));
	float n2 = noise(vec2(UV.x * streak_freq * 2.1 - TIME * scroll_speed * 1.4, UV.y * 6.0));
	float wisps = smoothstep(0.22, 0.88, n1 * 0.65 + n2 * 0.35);

	// Bright silky thin center thread + soft misty halo
	float core_thread = pow(across, 5.0) * along * 0.9;
	float alpha = clamp((wisps * edge_fade * 0.85 + core_thread * 0.55) * air_color.a, 0.0, 0.92);

	ALBEDO = air_color.rgb;
	ALPHA = alpha;
}
