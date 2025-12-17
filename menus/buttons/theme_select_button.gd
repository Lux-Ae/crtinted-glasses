extends OptionButton

func _ready() -> void:
	for i in ThemeConfig.theme_list:
		if i.get_extension() in ["tres","res"]:
			add_item(i.get_file().get_basename().to_pascal_case())
	
	selected = ThemeConfig.current_theme
