shader_type spatial;
render_mode unshaded;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;
uniform vec4 outline_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float outline_width = 2.0;

void fragment() {
	vec4 pixelatedtext = texture(SCREEN_TEXTURE, SCREEN_UV);
	vec2 pixel_size = 1.0 / VIEWPORT_SIZE;
	ALBEDO = pixelatedtext.rgb;
	ALPHA = pixelatedtext.a;
	
	int width = int(outline_width);
	
	for (int y = -width; y <= width; y++) {
		for (int x = -width; x <= width; x++) {
			vec2 offset = vec2(float(x), float(y)) * pixel_size;
			vec2 sample_uv = SCREEN_UV + offset;
			
			if (sample_uv.x < 1.0 && sample_uv.x > 0.0 && sample_uv.y < 1.0 && sample_uv.y > 0.0) {
				vec4 tex = texture(SCREEN_TEXTURE, sample_uv);
				if (tex.a == 0.0 && pixelatedtext.a > 0.0) {
					ALBEDO = outline_color.rgb;
					ALPHA = 1.0;
				}
			}
		}
	}
}
