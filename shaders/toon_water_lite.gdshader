shader_type spatial;
// Unshaded = sem custo de iluminação. Sem depth/screen texture = bem leve no mobile.
render_mode unshaded, depth_draw_never, cull_back;

uniform vec4 base_color : source_color = vec4(0.2, 0.6, 0.85, 0.8);
uniform vec4 light_band_color : source_color = vec4(0.45, 0.8, 0.95, 0.8);
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 0.95);

// Faixas claras animadas
uniform float band_scale : hint_range(0.1, 10.0) = 1.5;
uniform float band_speed : hint_range(0.0, 3.0) = 0.4;
uniform float band_threshold : hint_range(-1.0, 1.0) = 0.55;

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
	// Faixas: padrão de ondas cruzadas, cortado com step (visual toon)
	float p = sin(world_xz.x * band_scale + TIME * band_speed)
			* sin(world_xz.y * band_scale * 0.8 - TIME * band_speed * 0.7);
	vec4 col = mix(base_color, light_band_color, step(band_threshold, p));

	// Distância até a borda do mesh (usa UV de 0 a 1)
	float edge = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	float wobble = sin((UV.x + UV.y) * foam_wobble_freq + TIME * foam_speed) * foam_wobble;
	float foam = step(edge, foam_width + wobble);

	col = mix(col, foam_color, foam);
	ALBEDO = col.rgb;
	ALPHA = col.a;
}
