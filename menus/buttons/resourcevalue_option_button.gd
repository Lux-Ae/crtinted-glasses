extends OptionButton


@export var value: ResourceValue
@export var options: ResourceValue


func _ready() -> void:
	populate_options()
	value.link(self,"selected")
	item_selected.connect(func(new_value):value.value=new_value)
	
func populate_options():
	for i in options.value:
		add_item(i)

	
