
shader_type spatial;

render_mode unshaded, fog_disabled, blend_mix,
    depth_draw_never, depth_test_disabled, cull_disabled;

uniform sampler2D depth_texture :
    hint_depth_texture, repeat_disable, filter_nearest;

uniform vec4 outline_color : source_color =
    vec4(0.05, 0.05, 0.1, 1.0);

uniform float depth_threshold :
    hint_range(0.001, 0.08, 0.001) = 0.02;

uniform float outline_thickness_pixels :
    hint_range(1.0, 3.0, 1.0) = 1.0;


float get_linear_depth(vec2 uv, float depth_value) {
    #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
        vec3 ndc = vec3(uv, depth_value) * 2.0 - 1.0;
    #else
        vec3 ndc = vec3(uv * 2.0 - 1.0, depth_value);
    #endif

    vec4 view_position =
        INV_PROJECTION_MATRIX * vec4(ndc, 1.0);

    return -view_position.z / view_position.w;
}


float detect_edge(vec2 sample_uv, float center_depth) {
    vec2 safe_uv = clamp(
        sample_uv,
        vec2(0.0),
        vec2(1.0)
    );

    float sample_raw = texture(depth_texture, safe_uv).r;

    // Detecta o limite entre geometria e fundo.
    if (sample_raw <= 0.000001) {
        return 1.0;
    }

    float sample_depth = get_linear_depth(
        safe_uv,
        sample_raw
    );

    float difference = abs(sample_depth - center_depth);
    float relative_difference =
        difference / max(center_depth, 0.001);

    return step(depth_threshold, relative_difference);
}


void vertex() {
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}


void fragment() {
    float center_raw = texture(depth_texture, SCREEN_UV).r;
    float edge = 0.0;

    if (center_raw > 0.000001) {
        float center_depth = get_linear_depth(
            SCREEN_UV,
            center_raw
        );

        vec2 pixel_size =
            vec2(1.0) / VIEWPORT_SIZE * outline_thickness_pixels;

        edge = max(edge, detect_edge(
            SCREEN_UV + vec2(pixel_size.x, 0.0),
            center_depth
        ));

        edge = max(edge, detect_edge(
            SCREEN_UV - vec2(pixel_size.x, 0.0),
            center_depth
        ));

        edge = max(edge, detect_edge(
            SCREEN_UV + vec2(0.0, pixel_size.y),
            center_depth
        ));

        edge = max(edge, detect_edge(
            SCREEN_UV - vec2(0.0, pixel_size.y),
            center_depth
        ));
    }

    ALBEDO = outline_color.rgb;
    ALPHA = edge * outline_color.a;
}
