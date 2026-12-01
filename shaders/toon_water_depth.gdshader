shader_type spatial;
render_mode unshaded, depth_draw_never, cull_back;

// Textura de profundidade (necessária para detectar onde a água encosta nos objetos)
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec4 shallow_color : source_color = vec4(0.35, 0.8, 0.9, 0.7);
uniform vec4 deep_color : source_color = vec4(0.1, 0.4, 0.75, 0.9);
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

uniform float depth_fade : hint_range(0.1, 10.0) = 2.0;    // distância para a cor "funda"
uniform float foam_width : hint_range(0.0, 2.0) = 0.25;     // largura da espuma
uniform float foam_wobble : hint_range(0.0, 0.5) = 0.08;
uniform float foam_wobble_freq : hint_range(1.0, 30.0) = 8.0;
uniform float foam_speed : hint_range(0.0, 5.0) = 1.5;

varying vec2 world_xz;

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;

	// No Compatibility a profundidade vai de 0 a 1 e o NDC de -1 a 1.
	// (No Forward+/Mobile, troque "depth * 2.0 - 1.0" por apenas "depth".)
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth * 2.0 - 1.0);
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;

	// Distância entre a superfície da água e o que está atrás dela
	float diff = max(-view.z + VERTEX.z, 0.0);

	// Cor por profundidade em 2 degraus
	float deep = step(0.5, clamp(diff / depth_fade, 0.0, 1.0));
	vec4 col = mix(shallow_color, deep_color, deep);

	// Espuma onde a água encosta nas bordas
	float wobble = sin((world_xz.x + world_xz.y) * foam_wobble_freq + TIME * foam_speed) * foam_wobble;
	float foam = step(diff, foam_width + wobble);
	col = mix(col, foam_color, foam);

	ALBEDO = col.rgb;
	ALPHA = col.a;
}
