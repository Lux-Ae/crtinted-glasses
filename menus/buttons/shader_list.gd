extends OptionButton


func _ready() -> void:
	var shader_list = System.shader_list
	
	if not shader_list.is_empty():
		for shader in shader_list:
			add_item(shader.get_file())
		
	set_item_text(0, "Default (CRT luminance custom)")
