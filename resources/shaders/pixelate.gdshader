shader_type canvas_item;


uniform sampler2D tex;
uniform float pixelation : hint_range(0.001, 0.1) = 0.01;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

void fragment() {
    vec2 texture_size = vec2(1.0 / TEXTURE_PIXEL_SIZE.x, 1.0 / TEXTURE_PIXEL_SIZE.y);
    float aspect = float(texture_size.x) / float(texture_size.y);

	vec2 pixel_size = vec2(pixelation / aspect, pixelation);


    vec2 uv = UV;
	
    // Round to nearest pixel boundary to prevent edge shimmer
    uv = (floor(uv / pixel_size) + 0.5) * pixel_size;

    // Add small edge tolerance
    float edge_tolerance = 0.001;
    uv = clamp(uv, pixel_size * 0.5 + edge_tolerance, 1.0 - pixel_size * 0.5 - edge_tolerance);

    // Sample with explicit LOD to prevent mipmap shimmer
    vec4 color = textureLod(tex, uv, 0.0);

    // Apply anti-alias at edges
    vec2 uv_delta = fwidth(UV);
    vec2 edge_dist = smoothstep(vec2(0.0), uv_delta * 2.0, UV) *
                     smoothstep(vec2(0.0), uv_delta * 2.0, vec2(1.0) - UV);
    float edge_factor = edge_dist.x * edge_dist.y;
	color.a = opacity * edge_factor;
    COLOR = color;
}

