shader_type spatial;
render_mode blend_mix, cull_disabled;

uniform vec4 deep_col : source_color = vec4(0.03, 0.10, 0.20, 0.92);
uniform vec4 shallow_col : source_color = vec4(0.09, 0.30, 0.48, 0.86);
uniform vec4 moon_spec : source_color = vec4(0.75, 0.88, 1.0, 1.0);
uniform float wave_speed = 0.85;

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

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(wp.x * 0.45 + TIME * wave_speed) * 0.08 + cos(wp.z * 0.38 - TIME * wave_speed * 0.8) * 0.07;
}

void fragment() {
	float t = TIME * wave_speed;
	float n1 = noise(wp.xz * 0.42 + vec2(t * 0.35, -t * 0.22));
	float n2 = noise(wp.xz * 0.95 - vec2(t * 0.28, t * 0.40));
	float ripple = n1 * 0.55 + n2 * 0.45;
	float fresnel = pow(1.0 - abs(dot(NORMAL, VIEW)), 3.0);

	vec3 col = mix(deep_col.rgb, shallow_col.rgb, ripple * 0.75 + fresnel * 0.4);
	float shimmer = smoothstep(0.72, 0.92, ripple) * (0.45 + fresnel * 0.85);
	col = mix(col, moon_spec.rgb, clamp(shimmer * 0.65, 0.0, 0.75));

	ALBEDO = col;
	ROUGHNESS = 0.14;
	METALLIC = 0.18;
	SPECULAR = 0.85;
	ALPHA = mix(deep_col.a, 0.98, fresnel);
}
