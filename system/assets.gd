extends Node


var shader_list = []
var gradient_list = []


func _ready():
	list_shaders()
	list_gradients()
	list_luts()
	list_textures()

func list_shaders():
	var default_shader = "res://resources/shaders/cc0_crt_luminance_custom.gdshader"
	shader_list.append(default_shader)
	var dir = DirAccess.open(System.user_data_dir)
	dir.make_dir("shaders")
	#var shader_dir_list = System.list_dir_contents("res://resources/shaders")
	var shader_dir_list = ResourceLoader.list_directory("res://resources/shaders") #Includes built-in tres and visual shaders, requires to append resource folder path res://resource/thisfolder/
	var external_shaders = System.list_dir_contents(System.user_data_dir+"/"+"shaders")
	shader_dir_list.append_array(external_shaders)
	for i in shader_dir_list:
		#if i.get_extension() in ["gdshader","tres"]:
			shader_list.append("res://resources/shaders/"+i)
	printt("Available shaders:",shader_list)
	
func list_gradients():
	var default_gradient = "res://resources/gradients/warm_soft.tres"
	gradient_list.append(default_gradient)
	var dir = DirAccess.open(System.user_data_dir)
	dir.make_dir("gradients")
	var built_in_gradients = ResourceLoader.list_directory("res://resources/gradients")
	var external_gradients = System.list_dir_contents(System.user_data_dir+"/"+"gradients")
	built_in_gradients.append_array(external_gradients)
	for i in built_in_gradients:
		#if i.get_extension() == "tres":
			gradient_list.append("res://resources/gradients/"+i)
	printt("Available color correction presets:",gradient_list)

func list_luts():
	pass
	
func list_textures():
	pass
