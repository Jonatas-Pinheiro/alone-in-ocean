shader_type spatial;
// Casco invertido: desenha só as faces de trás, levemente infladas
render_mode unshaded, cull_front;

uniform vec4 outline_color : source_color = vec4(0.05, 0.05, 0.1, 1.0);
uniform float outline_width : hint_range(0.0, 0.1) = 0.02;

uniform bool use_normals = false;


void vertex() {
	if (use_normals) {
		VERTEX += NORMAL * outline_width;
	} else {
		VERTEX += sign(VERTEX) * outline_width;
	}
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
