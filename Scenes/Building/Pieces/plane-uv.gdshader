shader_type spatial;
render_mode diffuse_toon, specular_toon;

group_uniforms Base;
uniform vec4 base_color : source_color = vec4(1.0, 0.5, 0.2, 1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
// Para o BoxMesh padrão da Godot use (3.0, 2.0). Para PlaneMesh ou malha do Blender use (1.0, 1.0)
uniform vec2 uv_grid = vec2(3.0, 2.0);

group_uniforms Contorno_Plano;
uniform vec4 outline_color : source_color = vec4(0.05, 0.05, 0.05, 1.0);
uniform float border_size : hint_range(0.0, 0.2) = 0.03;

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	vec3 color = base_color.rgb * tex.rgb;
	
	// Isola o UV de cada face do BoxMesh padrão da Godot
	vec2 face_uv = fract(UV * uv_grid);
	
	vec2 border = step(vec2(border_size), face_uv) * step(vec2(border_size), 1.0 - face_uv);
	float is_inside = border.x * border.y;
	
	ALBEDO = mix(outline_color.rgb, color, is_inside);
	ROUGHNESS = 1.0;
}
