extends HSlider

@export var image_list: ResourceValue
@export var index: ResourceValue

func _ready() -> void:
	index.changed.connect(set_value_no_signal)
	image_list.changed.connect(update_values)
	value_changed.connect(func(new_value):index.value=new_value)

func update_values(images):
	max_value = images.size() - 1
	value = 1
