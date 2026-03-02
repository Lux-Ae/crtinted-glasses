extends OptionButton
#extends ItemList


func _ready() -> void:
	var shader_list = Assets.screen_shader_list
	if not shader_list.is_empty():
		for shader in shader_list:
			add_item(shader.get_file()) #Too long with extension, Main cause of sttingspanel stretch, along fit to largest item
			
			#add_item(shader.get_file().get_basename())
		
	set_item_text(0,"(Default) mit-Asciirola no edge detection by Dan custom")
	item_selected.connect(shader_selected)
	
func shader_selected(index):
	var shader
	if "res://" in Assets.screen_shader_list[index]:
		shader = ResourceLoader.load(Assets.screen_shader_list[index])
	else:
		shader = load(Assets.screen_shader_list[index])
	Signals.screen_shader_changed.emit(shader)
