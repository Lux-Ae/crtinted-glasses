extends OptionButton

func _ready() -> void:
	for i in Settings.theme_list:
		if i.get_extension() in ["tres","res"]:
			add_item(i.get_file().get_basename().to_pascal_case())
	
	selected = Settings.current_theme
