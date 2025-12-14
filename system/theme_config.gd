extends Node
#class_name ThemeConfig

#@export var highlight_color :Color = Color.ORANGE
const highlight_color :Color = Color.ORANGE
#var highlight_color :Color = Color.ORANGE

var themes_folder = "res://ui/themes"
var theme_list := []

func _ready():
	for i in DirAccess.get_files_at(themes_folder):
		if i.get_extension() in ["tres","res"]:
			theme_list.append(themes_folder+"/"+i)
	print(theme_list)

func highlight_on_hover():
	pass
