extends OptionButton

func _ready() -> void:
	for i in Assets.gradient_list:
		#if i.get_extension() in ["tres"]:
			add_item(i.get_file().get_basename().to_pascal_case())

	set_item_text(0, "Default ( Warm Soft )")
