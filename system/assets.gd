extends Node


var shader_list = []
var material_list = []
var gradient_list = []


func _ready():
	list_shaders()
	list_gradients()
	list_textures()

func list_shaders():
	var default_shader = "res://resources/shaders/cc0_crt_luminance_custom.gdshader"
	shader_list.append(default_shader)
	var dir = DirAccess.open(System.user_data_dir)
	dir.make_dir("shaders")
	#var shader_dir_list = System.list_dir_contents("res://resources/shaders")
	#Includes built-in tres and visual shaders, requires to append resource folder path res://resource/thisfolder/
	var built_in_shaders = ResourceLoader.list_directory("res://resources/shaders") 
	var external_shaders = System.list_dir_contents(System.user_data_dir+"/"+"shaders")
	#shader_dir_list.append_array(external_shaders)
	for i in built_in_shaders:
		#if i.get_extension() in ["gdshader","tres"]:
			shader_list.append("res://resources/shaders/"+i)
	for i in external_shaders:
		shader_list.append(i)
	printt("Available shaders:",shader_list)
	
func list_materials(): #HACK Good for packing defaults Might overcomplicate all or just need to rebuild shader params taking shaders and materials with shaders
	var default_material = "res://resources/materials/default_crt.tres"
	material_list.append(default_material)
	#var dir = DirAccess.open(System.user_data_dir) #Do not use external materials ever
	#dir.make_dir("shaders")
	var built_in_materials = ResourceLoader.list_directory("res://resources/materials")
	var external_materials = System.list_dir_contents(System.user_data_dir+"/"+"materials")
	for i in built_in_materials:
		material_list.append("res://resources/materials/"+i)
	for i in external_materials:
		material_list.append(i)
	printt("Available shaders:",material_list)



func list_gradients():
	var default_gradient = "res://resources/gradients/warm_soft.tres"
	gradient_list.append(default_gradient)
	var dir = DirAccess.open(System.user_data_dir)
	dir.make_dir("gradients")
	var built_in_gradients = ResourceLoader.list_directory("res://resources/gradients")
	var built_in_luts = ResourceLoader.list_directory("res://resources/luts")
	#var built_in_palettes = ResourceLoader.list_directory("res://resources/palettes")
	var external_gradients = System.list_dir_contents(System.user_data_dir+"/"+"gradients")
	#built_in_gradients.append_array(external_gradients)
	for i in built_in_gradients:
		#if i.get_extension() == "tres":
			gradient_list.append("res://resources/gradients/"+i)
		#if i.get_extension() == "tres":
	for i in built_in_luts:
			gradient_list.append("res://resources/luts/"+i)
	#for i in built_in_palettes: #Palettes may look like gradients, but they are not usable with ColorCorrection
			#gradient_list.append("res://resources/palettes/"+i)
	for i in external_gradients:
		gradient_list.append(i)
	printt("Available color correction presets:",gradient_list)
	#External luts require additional parameters for Texture3D conversion, namely grid x and y lenght
	
func list_luts():
	pass
	
func list_textures():
	pass
