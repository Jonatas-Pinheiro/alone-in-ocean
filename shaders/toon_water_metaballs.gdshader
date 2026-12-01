shader_type spatial;
// Sem iluminação, sem depth/screen texture, sem texturas: tudo procedural.
render_mode unshaded, depth_draw_never, cull_back;

uniform vec4 base_color : source_color = vec4(0.15, 0.5, 0.8, 0.85);
uniform vec4 mid_color : source_color = vec4(0.3, 0.7, 0.92, 0.85);
uniform vec4 light_color : source_color = vec4(0.6, 0.9, 1.0, 0.9);
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 0.95);

// Metaballs
uniform float blob_scale : hint_range(0.1, 5.0) = 0.8;        // quantidade de bolhas (maior = menores e mais numerosas)
uniform float blob_speed : hint_range(0.0, 3.0) = 0.6;
uniform float blob_radius : hint_range(0.3, 1.5) = 1.0;       // raio de influência de cada bolha
uniform float mid_threshold : hint_range(0.05, 1.5) = 0.3;    // onde começa o tom médio
uniform float light_threshold : hint_range(0.05, 3.0) = 0.9;  // onde começa o tom claro
uniform vec2 flow_direction = vec2(0.15, 0.05);               // deslocamento lento do padrão

// Espuma nas bordas do mesh
uniform float foam_width : hint_range(0.0, 0.5) = 0.05;
uniform float foam_wobble : hint_range(0.0, 0.2) = 0.02;
uniform float foam_wobble_freq : hint_range(1.0, 100.0) = 30.0;
uniform float foam_speed : hint_range(0.0, 5.0) = 1.5;

varying vec2 world_xz;

vec2 hash22(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

// Campo de metaballs: soma da influência de pontos que se movem dentro de cada célula.
// Onde as influências se somam, as bolhas "grudam" umas nas outras.
float metaballs(vec2 p, float t) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float field = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 rnd = hash22(i + g);
			vec2 pt = g + 0.5 + 0.4 * sin(t + 6.2831 * rnd);
			float k = max(1.0 - length(f - pt) / blob_radius, 0.0);
			field += k * k;
		}
	}
	return field;
}

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 p = world_xz * blob_scale + flow_direction * TIME;
	float field = metaballs(p, TIME * blob_speed);

	// 3 tons em degraus (visual toon)
	vec4 col = mix(base_color, mid_color, step(mid_threshold, field));
	col = mix(col, light_color, step(light_threshold, field));

	// Espuma nas bordas do mesh
	float edge = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	float wobble = sin((UV.x + UV.y) * foam_wobble_freq + TIME * foam_speed) * foam_wobble;
	col = mix(col, foam_color, step(edge, foam_width + wobble));

	ALBEDO = col.rgb;
	ALPHA = col.a;
}
