extends Node
#TODO rework to avoid recursive folder issues and less repeats

var shader_list = []
var screen_shader_list = []
var shader_material_list = []
var screen_shader_material_list = []
var gradient_list = []

var assets = {
	"shaders": {
		"default": "res://resources/shaders/cc0_crt_luminance_custom.gdshader",
		"allow_external_assets":true,
		"filter": ["gdshader"]
	},
	"screen_shaders": {
		"default": "res://resources/screen_shaders/mit-acerola_ascii_no_edge_detect-by-dan-custom.gdshader",
		"allow_external_assets":true,
	},
	"gradients": {
		"default": "",
		"allow_external_assets":true,
	},
	"luts": {
		"default": "",
		"allow_external_assets":true,
	},
	"textures": {
		"default": "",
		"allow_external_assets":true,
	},
	"palettes": {
		"default": "",
		"allow_external_assets":true,
	},
	"bezels": {
		"default": "",
		"allow_external_assets":true,
		"user_folders":"",
	},
}

func _ready():
	list_shaders()
	list_screen_shaders()
	list_gradients()
	list_textures()
	
func list_resources_in_dir(resource_type_dir : Array):
	var paths = []
	for i in resource_type_dir:
		if i.ends_with("/"):
			list_resources_in_dir(i)
		else: #Might need to filter accepted types
			paths.append("res://resources/shaders/"+i)
	return paths
		
func create_external_resources_dir(resource_type : String):
	var dir = DirAccess.open(System.user_data_dir)
	dir.make_dir(resource_type)
	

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
		if i.get_extension() in ["gdshader"]:
			shader_list.append(i)
			
	#printt("Available shaders:",shader_list)

func list_screen_shaders():
	var default_shader = "res://resources/screen_shaders/mit-acerola_ascii_no_edge_detect-by-dan-custom.gdshader"
	screen_shader_list.append(default_shader)
	var dir = DirAccess.open(System.user_data_dir)
	dir.make_dir("screen_shaders")
	#var shader_dir_list = System.list_dir_contents("res://resources/shaders")
	#Includes built-in tres and visual shaders, requires to append resource folder path res://resource/thisfolder/
	var built_in_shaders = ResourceLoader.list_directory("res://resources/screen_shaders") 
	var external_shaders = System.list_dir_contents(System.user_data_dir+"/"+"screen_shaders")
	#shader_dir_list.append_array(external_shaders)
	for i in built_in_shaders:
		#if i.get_extension() in ["gdshader","tres"]:
			screen_shader_list.append("res://resources/screen_shaders/"+i)
	for i in external_shaders:
		screen_shader_list.append(i)
		
	#printt("Available screen_shaders:",screen_shader_list)
	
func list_materials(): #HACK Good for packing defaults Might overcomplicate all or just need to rebuild shader params taking shaders and materials with shaders
	var default_material = "res://resources/materials/default_crt.tres"
	shader_material_list.append(default_material)
	#var dir = DirAccess.open(System.user_data_dir) #Do not use external materials ever
	#dir.make_dir("shaders")
	var built_in_materials = ResourceLoader.list_directory("res://resources/materials")
	var external_materials = System.list_dir_contents(System.user_data_dir+"/"+"materials")
	for i in built_in_materials:
		shader_material_list.append("res://resources/materials/"+i)
	for i in external_materials:
		shader_material_list.append(i)
		
	#printt("Available shaders:",shader_material_list)



func list_gradients():
	var default_gradient = "res://resources/gradients/warm_soft.tres"
	gradient_list.append(default_gradient)
	var dir = DirAccess.open(System.user_data_dir)
	dir.make_dir("gradients")
	var built_in_gradients = ResourceLoader.list_directory("res://resources/gradients")
	var built_in_luts = ResourceLoader.list_directory("res://resources/luts")
	#var built_in_palettes = ResourceLoader.list_directory("res://resources/palettes")
	var external_gradients = System.list_dir_contents(System.user_data_dir+"/"+"gradients")
	var external_luts = System.list_dir_contents(System.user_data_dir+"luts")
	#built_in_gradients.append_array(external_gradients)
	for i in built_in_gradients:
		#if i.get_extension() == "tres":
			gradient_list.append("res://resources/gradients/"+i)
		#if i.get_extension() == "tres":
	for i in built_in_luts:
		if i.ends_with("/"):
			#print(i)
			var sub_dir = ResourceLoader.list_directory("res://resources/luts/"+i)
			for s in sub_dir:
				gradient_list.append("res://resources/luts/"+i+s)
		else:
			gradient_list.append("res://resources/luts/"+i)
	#for i in built_in_palettes: #Palettes may look like gradients, but they are not usable with ColorCorrection
			#gradient_list.append("res://resources/palettes/"+i)
	for i in external_gradients:
		gradient_list.append(i)
	for i in external_luts:
		gradient_list.append(i)

	#printt("Available color correction presets:",gradient_list)
	#External luts require additional parameters for Texture3D conversion, namely grid x and y lenght
	


func list_luts():
	pass
	
func list_textures():
	pass
	

#func import_luts_to_texture3d():
	#var texture = Texture3D.new()
	#texture.
	
func reload():
	pass
