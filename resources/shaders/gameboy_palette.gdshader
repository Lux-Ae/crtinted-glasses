shader_type canvas_item;
render_mode blend_mix;



// TurnGameBoyPalette
#include "res://addons/shaderV/rgba/turnGBPalette.gdshaderinc"

void fragment() {
	vec4 n_out3p0;
// Texture2D:3
	n_out3p0 = texture(TEXTURE, UV);
	float n_out3p4 = n_out3p0.a;


// FloatConstant:32
	float n_out32p0 = 1.600000;


	vec3 n_out33p0;
// TurnGameBoyPalette:33
	{
		n_out33p0 = _gameboyPaletteFunc(vec3(n_out3p0.xyz), n_out32p0);
	}


// Output:0
	COLOR.rgb = n_out33p0;
	COLOR.a = n_out3p4;


}
