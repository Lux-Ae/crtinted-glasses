shader_type canvas_item;

uniform float tile_multiplier : hint_range(0.0,4.0,0.01)= 1.5;
uniform float tile_offset_x : hint_range(-0.5,0.5,0.01)= 0.5;
uniform float tile_offset_y : hint_range(-0.5,0.5,0.01)= 0.5;

vec2 mirroring(vec2 uv) {
	uv.x = uv.x + tile_offset_x;
	uv.y = uv.y + tile_offset_y;
    uv = fract(uv); 
	uv = 1.0 - abs(2.0 * uv - 1.0);
    return uv;
}

void fragment() {
	vec2 mirror_tiled_uv = mirroring(UV * tile_multiplier);
	COLOR = texture(TEXTURE, mirror_tiled_uv);
}
