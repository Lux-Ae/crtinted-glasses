extends OptionButton

@export var canvas_max_layer: ResourceValue

func _ready() -> void:
	item_selected.connect(on_item_selected)
	
func on_item_selected(item_index : int):
	canvas_max_layer.value = item_index
