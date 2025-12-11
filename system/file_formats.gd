extends Node
class_name FileFormats


static func load_svg_texture(svg_filepath,svg_scale :=1.0):
	if not svg_filepath:
		return
	var img = Image.new()
	var svg_txt = System.load_text(svg_filepath)
	img.load_svg_from_string(svg_txt,svg_scale)

	var texture = ImageTexture.create_from_image(img)
	return texture
