extends OptionButton

@onready var list_controls: BoxContainer = $"../ListControls"

func _ready() -> void:
	list_controls.list = Assets.gradient_list
	list_controls.index_changed.connect(_on_index_changed)
	
	for i in Assets.gradient_list:
		#if i.get_extension() in ["tres"]:
			add_item(i.get_file().get_basename().to_pascal_case())

	set_item_text(0, "Default ( Warm Soft )")

func _on_index_changed(index):
	select(index)
	item_selected.emit(index)
