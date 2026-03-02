
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float intensity : hint_range(0, 1) = 0.0;
uniform float aspect : hint_range(0.5, 1.0) = 0.75;

vec2 warp(vec2 uv, float _aspect, float _curve)
{
	// Centralizes coordinates (0 is in the middle)
	uv -= 0.5;

	uv.x /= _aspect;

	// Squared distance from the middle
	float warping = dot(uv, uv) * _curve;

	// Compensate for shrinking
	warping -= _curve * 0.25;

	// Warp the coordinates
	uv /= 1.0 - warping;

	uv.x *= _aspect;

	// Decentralize the coordinates
	uv += 0.5;

	return uv;
}

void fragment()
{
	// Warp UV coordinates
	vec2 warped_coords = warp(SCREEN_UV, aspect, intensity * 0.5);

	COLOR = texture(screen_texture,warped_coords);
}