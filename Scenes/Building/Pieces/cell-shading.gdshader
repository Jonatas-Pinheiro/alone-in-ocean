shader_type spatial;
// Usa o sistema toon nativo da Godot (muito mais leve no mobile)
render_mode diffuse_toon, specular_toon;

group_uniforms Base;
uniform vec4 base_color : source_color = vec4(1.0, 0.5, 0.2, 1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform float roughness : hint_range(0.0, 1.0) = 0.2;

group_uniforms Contorno_Fresnel;
uniform vec4 outline_color : source_color = vec4(0.05, 0.05, 0.05, 1.0);
uniform float outline_thickness : hint_range(0.0, 1.0) = 0.35;
uniform float outline_softness : hint_range(0.001, 0.2) = 0.02;

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	vec3 color = base_color.rgb * tex.rgb;
	
	// Cálculo leve de Fresnel (produto escalar entre a normal e a câmera)
	float fresnel = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	
	// Smoothstep cria uma linha nítida e sem serrilhado (anti-aliasing barato)
	float edge = smoothstep(1.0 - outline_thickness, (1.0 - outline_thickness) + outline_softness, fresnel);
	
	// Mistura a cor base com a cor do contorno nas bordas
	ALBEDO = mix(color, outline_color.rgb, edge);
	ROUGHNESS = roughness;
}
