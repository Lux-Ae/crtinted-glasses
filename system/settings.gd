extends Node

#TODO Make input handling functions to settings its own autoload? Remove from UI Node anyways somwhow

#@export var highlight_color :Color = Color.ORANGE
const highlight_color :Color = Color.ORANGE
#var highlight_color :Color = Color.ORANGE

var themes_folder = "res://ui/themes"
var theme_list := []


#DEFAULTS
var current_theme = 0
var bg_color = Color.BLACK

var remember_size_position = false
var window_size = DisplayServer.window_get_position()
var window_position = DisplayServer.window_get_size()
var fullscreen = false
var borderless = false


var shader_presets = []

#All the settings #HACK TODO Use sections built in each setting value, then act on sections instead
@export var bezel_reflection_stretch :ResourceValue =ResourceValue.new()
@export var bezel_reflection_opacity :ResourceValue =ResourceValue.new()


func _ready():
	#for i in DirAccess.get_files_at(themes_folder):
	for i in ResourceLoader.list_directory(themes_folder):
		if i.get_extension() in ["tres","res"]:
			theme_list.append(themes_folder+"/"+i)
	printt("Available themes:",theme_list)
	load_settings()
	apply_settings()
	
func highlight_on_hover():
	pass

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_settings()
		get_tree().quit()
		
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("quit"):
		save_settings()
		get_tree().quit()

func change_theme(new_theme_id):
	current_theme = theme_list[new_theme_id]
	Signals.theme_changed.emit()
	
func change_background_color(new_color):
	bg_color = new_color



func save_settings():
	var config = ConfigFile.new()
	print("Saving configuration")
	config.set_value("theme", "theme", current_theme)
	config.set_value("theme", "bg_color", bg_color)

	config.set_value("window", "remember_size_position", remember_size_position)
	config.set_value("window", "position", DisplayServer.window_get_position())
	config.set_value("window", "size", DisplayServer.window_get_size())
	config.set_value("window", "fullscreen", DisplayServer.window_get_mode(0))
	config.set_value("window", "borderless", borderless)
	
	config.save("user://settings.cfg")
	
func load_settings():
	var config = ConfigFile.new()
	if not config.load("user://settings.cfg") == OK:
		print("No saved settings found, using default config")
		return

	current_theme = config.get_value("theme", "theme","res://ui/themes/default.tres")
	bg_color = config.get_value("theme", "bg_color")
	
	remember_size_position = config.get_value("window", "remember_size_position", false)
	window_position = config.get_value("window", "position", Vector2(0,0))
	window_size = config.get_value("window", "size", Vector2(1280,960))
	fullscreen = config.get_value("window", "fullscreen",true)
	borderless = config.get_value("window", "borderless",false)

func apply_settings(): #Not everything can applied at this phase
	if remember_size_position:
		ProjectSettings.set_setting("display/window/size/borderless",borderless)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		get_tree().get_root().position = Settings.window_position
		get_window().size = Settings.window_size
	
func reset_to_default():
	pass



func save_profile(): #Full fat application settings for a dedicated app or emulator Include window position size and postprocessing and possibly shader preset
	pass
func load_profile():
	pass

func load_shader_presets(): #Test using built in resources, but it really really needs to be text based, or dictionary of values even cfg file, but textures need paths instead of texture
	shader_presets.clear()
	var default_preset = "res://resources/materials/default_crt.tres"
	shader_presets.append(default_preset)
	var dir = DirAccess.open(System.user_data_dir) #Do not use external materials ever, only user made
	dir.make_dir("shader_presets")
	var built_in_materials = ResourceLoader.list_directory("res://resources/materials")
	var external_materials = System.list_dir_contents(System.user_data_dir+"/"+"shader_presets")
	for i in built_in_materials:
		shader_presets.append("res://resources/materials/"+i)
	for i in external_materials:
		shader_presets.append(i)

func save_shader_preset(material): #Shader name and parameters only, window settings may be part of an app preset that includes shaders preset
	var shader_preset_name #Filename
	var shader_preset_file = ConfigFile.new()
	var shader_path
	var uniforms
	for i in uniforms:
		var uniform_name
		var uniform_value
	
	shader_preset_file.save("user://scores.cfg")

func load_shader_preset(): #Maybe apply here too
	var preset_data = ConfigFile.new()
	var load_preset = preset_data.load("user://scores.cfg")
	if load_preset != OK:
		return
	#Validate that external shader exists and validate parameters too
	var load_shader_preset_file
	var load_shader #Shader material
	var uniforms #If shader loaded apply values directly
	for i in uniforms:
		var uniform #= set value
	#Example
	#for player in config.get_sections():	# Fetch the data for each section.	var player_name = config.get_value(player, "player_name")	var player_score = config.get_value(player, "best_score")	score_data[player_name] = player_score
