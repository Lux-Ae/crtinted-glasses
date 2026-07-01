extends OptionButton


#@export var list: ResourceList
#@export var list_source : = ""

var list =[]
@export var preset_icon: CompressedTexture2D

func _ready() -> void:
	list = Assets.shader_presets
	#list.link(self,"selected")
	#item_selected.connect(func(new_value):list.value=new_value)
	populate_options()
	item_selected.connect(on_item_selected)
	
func populate_options():
	clear()
	#if list.list == []:
	if list.is_empty():
		add_item("No Presets found")
		selected = 0
	else:
		#for i in list.list.size:
		selected = -1
		for i in list.size():
			#add_item(list[i].get_file().get_basename())
			add_icon_item(preset_icon,list[i].get_file().get_basename(),i)

	
func on_item_selected(index):
	Signals.load_shader_preset.emit(list[index])
