shader_type spatial;
render_mode cull_back;

uniform vec4 tile_color_a : source_color = vec4(0.30, 0.29, 0.27, 1.0);
uniform vec4 tile_color_b : source_color = vec4(0.22, 0.21, 0.20, 1.0);
uniform vec4 grout_color : source_color = vec4(0.08, 0.09, 0.08, 1.0);
uniform vec4 crevice_tint : source_color = vec4(0.14, 0.22, 0.14, 1.0);
uniform float tile_scale = 0.42;
uniform float rough_base = 0.78;
uniform float sheen = 0.18;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Staggered ashlar temple flagstones in world-space XZ (seamless across every floor & terrace!)
	vec2 wp = world_pos.xz * tile_scale;
	float row = floor(wp.y);
	wp.x += mod(row, 2.0) * 0.5;
	vec2 cell = floor(wp);
	vec2 f = fract(wp);

	// Crisp beveled mortar seams
	float edge_x = min(f.x, 1.0 - f.x);
	float edge_y = min(f.y, 1.0 - f.y);
	float seam = smoothstep(0.025, 0.065, min(edge_x, edge_y));

	// Per-stone variation + fine carved grain
	float rnd = hash21(cell);
	float grain = noise(world_pos.xz * 2.4) * 0.65 + noise(world_pos.xz * 7.5) * 0.35;
	vec3 stone = mix(tile_color_a.rgb, tile_color_b.rgb, rnd * 0.7 + grain * 0.3);

	// Subtle moss / snow / ash gathering in crevices and corners
	float moss = smoothstep(0.58, 0.85, noise(world_pos.xz * 0.18)) * (1.0 - seam * 0.65);
	stone = mix(stone, crevice_tint.rgb, moss * 0.55);

	ALBEDO = mix(grout_color.rgb, stone, seam);
	ROUGHNESS = clamp(rough_base + (1.0 - seam) * 0.18 - grain * 0.14, 0.25, 0.96);
	SPECULAR = sheen * seam;
}
