shader_type spatial;
// Sem iluminação e sem depth/screen texture. Só 2 leituras de uma textura pequena.
render_mode unshaded, depth_draw_never, cull_back;

// Textura de metaballs em loop (water_blobs.png)
uniform sampler2D blob_tex : filter_linear, repeat_enable;

uniform vec4 base_color : source_color = vec4(0.15, 0.5, 0.8, 0.85);
uniform vec4 mid_color : source_color = vec4(0.3, 0.7, 0.92, 0.85);
uniform vec4 light_color : source_color = vec4(0.6, 0.9, 1.0, 0.9);
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 0.95);

// Duas camadas em escalas e direções diferentes: as bolhas parecem se fundir e se separar
uniform float scale_a : hint_range(0.01, 2.0) = 0.25;
uniform float scale_b : hint_range(0.01, 2.0) = 0.18;
uniform vec2 flow_a = vec2(0.03, 0.01);
uniform vec2 flow_b = vec2(-0.02, 0.025);

// O campo é a soma das duas camadas (0 a 2)
uniform float mid_threshold : hint_range(0.0, 2.0) = 0.75;
uniform float light_threshold : hint_range(0.0, 2.0) = 1.3;

// Espuma nas bordas do mesh
uniform float foam_width : hint_range(0.0, 0.5) = 0.05;
uniform float foam_wobble : hint_range(0.0, 0.2) = 0.02;
uniform float foam_wobble_freq : hint_range(1.0, 100.0) = 30.0;
uniform float foam_speed : hint_range(0.0, 5.0) = 1.5;

varying vec2 world_xz;

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float a = texture(blob_tex, world_xz * scale_a + flow_a * TIME).r;
	float b = texture(blob_tex, world_xz * scale_b + flow_b * TIME + vec2(0.37, 0.61)).r;
	float field = a + b;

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
