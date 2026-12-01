shader_type spatial;
render_mode specular_disabled;

// Cor e textura base (a textura é opcional e pode ser bem pequena)
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_nearest, hint_default_white;

// Cor aplicada nas áreas de sombra (tingir a sombra fica mais bonito que preto)
uniform vec4 shadow_color : source_color = vec4(0.45, 0.4, 0.6, 1.0);

// Onde começa a luz (0 a 1) e quão suave é a transição entre sombra e luz
uniform float light_threshold : hint_range(0.0, 1.0) = 0.3;
uniform float softness : hint_range(0.001, 0.5) = 0.02;

// Faixa extra de meio-tom (2 degraus a mais de sombra). 0 = só sombra e luz
uniform float midtone_strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	ALBEDO = albedo_color.rgb * texture(albedo_texture, UV).rgb;
	ROUGHNESS = 1.0;
}

void light() {
	float ndl = dot(NORMAL, LIGHT) * ATTENUATION;

	// Faixa principal: sombra x luz
	float lit = smoothstep(light_threshold - softness, light_threshold + softness, ndl);

	// Faixa opcional de meio-tom
	float mid = smoothstep(light_threshold * 0.3 - softness, light_threshold * 0.3 + softness, ndl);
	vec3 shade = mix(shadow_color.rgb * 0.7, shadow_color.rgb, mid * midtone_strength + (1.0 - midtone_strength));

	vec3 tone = mix(shade, vec3(1.0), lit);
	DIFFUSE_LIGHT += tone * LIGHT_COLOR / PI;
}
