extends OptionButton
#extends ItemList
@onready var previous: Button = $"../ListControls/Previous"
@onready var next: Button = $"../ListControls/Next"
@onready var random: Button = $"../ListControls/Random"


func _ready() -> void:
	previous.pressed.connect(previous_item)
	next.pressed.connect(next_item)
	random.pressed.connect(random_item)
	var shader_list = Assets.shader_list
	
	if not shader_list.is_empty():
		for shader in shader_list:
			add_item(shader.get_file()) #Too long with extension, Main cause of sttingspanel stretch, along fit to largest item
			
			#add_item(shader.get_file().get_basename())
		
	set_item_text(0, "Default (CRT luminance custom)")

func previous_item():
	selected = posmod(get_selected() - 1, item_count)
	item_selected.emit(selected)
	
func next_item():
	selected = posmod(get_selected() + 1, item_count)
	item_selected.emit(selected)

func random_item():
	selected  = randi_range(0,item_count)
	item_selected.emit(selected)
