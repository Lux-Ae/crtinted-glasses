extends Node
#class_name ThemeConfig

#@export var highlight_color :Color = Color.ORANGE
const highlight_color :Color = Color.ORANGE
#var highlight_color :Color = Color.ORANGE

var themes_folder = "res://ui/themes"
var theme_list := []

var current_theme = 0
var bg_color = Color.BLACK

func _ready():
	#for i in DirAccess.get_files_at(themes_folder):
	for i in ResourceLoader.list_directory(themes_folder):
		#if i.get_extension() in ["tres","res"]:
			theme_list.append(themes_folder+"/"+i)
	printt("Available themes:",theme_list)
	load_settings()
	
func highlight_on_hover():
	pass

func change_theme(new_theme_id):
	current_theme = theme_list[new_theme_id]
	Signals.theme_changed.emit()
	
func change_background_color(new_color):
	bg_color = new_color
	
func save_theme_settings():
	var config = ConfigFile.new()
	print("Saving configuration")
	config.set_value("theme", "theme", current_theme)
	config.set_value("theme", "bg_color", bg_color)
	config.save("user://settings.cfg")
	
func load_settings():
	var config = ConfigFile.new()
	if not config.load("user://settings.cfg") == OK:
		print("No config data found")
		return

	current_theme = config.get_value("theme", "theme")
	bg_color = config.get_value("theme", "bg_color")
