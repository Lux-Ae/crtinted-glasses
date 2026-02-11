extends OptionButton
#extends ItemList


func _ready() -> void:
	var shader_list = Assets.shader_list
	
	if not shader_list.is_empty():
		for shader in shader_list:
			add_item(shader.get_file()) #Too long with extension, Main cause of sttingspanel stretch, along fit to largest item
			
			#add_item(shader.get_file().get_basename())
		
	set_item_text(0, "Default (CRT luminance custom)")
