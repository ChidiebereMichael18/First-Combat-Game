shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec4 deep_color : source_color = vec4(0.08, 0.56, 0.92, 0.88);
uniform vec4 foam_color : source_color = vec4(0.92, 0.99, 1.0, 0.96);
uniform float scroll_speed = 3.2;
uniform float streak_freq = 4.5;
uniform float tip_fade = 0.65;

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
	float u = clamp(UV.x, 0.0, 1.0);
	float v = clamp(UV.y, 0.0, 1.0);
	float along = sin(u * 3.14159265);
	float across = sin(v * 3.14159265);

	// Fast surging liquid streaks flowing along the ribbon
	float n1 = noise(vec2(u * streak_freq - TIME * scroll_speed, v * 3.2));
	float n2 = noise(vec2(u * streak_freq * 2.2 - TIME * scroll_speed * 1.45, v * 6.5));
	float flow = smoothstep(0.18, 0.86, n1 * 0.65 + n2 * 0.35);

	// Crisp white seafoam crest along the ribbon edges & tapered tips (Avatar/Flowbound anime water look)
	float edge_foam = smoothstep(0.32, 0.04, abs(v - 0.5) * 2.0 - 0.52);
	float tip_white = smoothstep(0.55, 0.98, u) * 0.75;
	float foam = clamp(flow * 0.55 + (1.0 - across) * 0.65 + tip_white, 0.0, 1.0);
	foam = smoothstep(0.35, 0.85, foam) + edge_foam * 0.25;

	vec3 col = mix(deep_color.rgb, foam_color.rgb, clamp(foam, 0.0, 1.0));
	float alpha = pow(along, tip_fade) * pow(across, 0.65) * mix(0.52, 0.96, flow) * deep_color.a;
	alpha = clamp(alpha + foam * pow(along, 0.9) * across * 0.35, 0.0, 0.95);

	ALBEDO = col;
	ALPHA = alpha;
}
