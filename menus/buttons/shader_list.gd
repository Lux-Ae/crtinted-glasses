extends OptionButton
#extends ItemList

@onready var list_controls: BoxContainer = $"../ListControls"

func _ready() -> void:
	var shader_list = Assets.shader_list
	
	list_controls.list = shader_list
	list_controls.index_changed.connect(_on_index_changed)
	
	if not shader_list.is_empty():
		for shader in shader_list:
			add_item(shader.get_file().get_basename()) #Too long with extension, Main cause of sttingspanel stretch, along fit to largest item
			
			#add_item(shader.get_file().get_basename())
		
	set_item_text(0, "Default (CRT luminance custom)")

func _on_index_changed(index):
	select(index)
	item_selected.emit(index)
