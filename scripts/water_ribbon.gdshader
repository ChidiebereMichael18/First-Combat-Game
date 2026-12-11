shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;

uniform vec4 deep_color : source_color = vec4(0.04, 0.38, 0.82, 0.88);
uniform vec4 mid_color : source_color = vec4(0.14, 0.72, 0.98, 0.92);
uniform vec4 foam_color : source_color = vec4(0.92, 0.99, 1.0, 0.98);
uniform float scroll_speed = 3.4;
uniform float streak_freq = 4.2;
uniform float tip_fade = 0.65;
uniform float wave_amp = 0.08;
uniform float wave_freq = 5.0;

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

void vertex() {
	// Organic Studio Mir fluid undulation so water bends and sways like living liquid
	float phase = UV.x * wave_freq - TIME * (scroll_speed * 1.6);
	float sway = sin(phase) * wave_amp * sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
	VERTEX.x += sway;
	VERTEX.z += cos(phase * 0.85) * wave_amp * 0.65 * sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
}

void fragment() {
	float u = clamp(UV.x, 0.0, 1.0);
	float v = clamp(UV.y, 0.0, 1.0);
	float along = sin(u * 3.14159265);
	float across = sin(v * 3.14159265);

	// Dual-layer turbulent liquid flow
	float n1 = noise(vec2(u * streak_freq - TIME * scroll_speed, v * 3.4));
	float n2 = noise(vec2(u * streak_freq * 2.3 - TIME * scroll_speed * 1.55, v * 6.8 + n1 * 0.9));
	float flow = smoothstep(0.16, 0.86, n1 * 0.6 + n2 * 0.4);

	// Fresnel luminous edge (makes Korra's water glow softly in moonlit night battles)
	float fresnel = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);

	// Liquid gradient: deep sapphire -> bright aqua -> crisp seafoam crest
	vec3 body = mix(deep_color.rgb, mid_color.rgb, clamp(flow * 0.85 + fresnel * 0.45, 0.0, 1.0));
	float foam_mask = smoothstep(0.56, 0.92, flow + (1.0 - across) * 0.42 + fresnel * 0.35);
	vec3 col = mix(body, foam_color.rgb, clamp(foam_mask, 0.0, 1.0));

	float alpha = pow(along, tip_fade) * pow(across, 0.55) * mix(0.48, 0.95, flow) * deep_color.a;
	alpha = clamp(alpha + foam_mask * pow(along, 0.85) * 0.28, 0.0, 0.96);

	ALBEDO = col;
	ALPHA = alpha;
}
