extends Node
#TODO rework to avoid recursive folder issues and less repeats

var shader_list = []
var shader_presets = []
var screen_shader_presets = []
var screen_shader_list = []
var shader_material_list = []
var screen_shader_material_list = []
var gradient_list = []
var lut_list = []
var palette_list = []
var bezel_list = []
var screen_reflection_list = []

var asset_types := {
	"shaders": {
		"default": "res://resources/shaders/cc0_crt_luminance_custom.gdshader",
		"allow_external_assets":true,
		"load_built_in": true,
		"filter": ["gdshader"],
		"list" : [],
	},
	"screen_shaders": {
		"default": "res://resources/screen_shaders/mit-acerola_ascii_no_edge_detect-by-dan-custom.gdshader",
		"allow_external_assets":true,
		"load_built_in": true,
		"filter": ["gdshader"],
		"list" : [],
	},
	"gradients": {
		"default": "",
		"allow_external_assets":false,
		"load_built_in": true,
		"list" : [],
	},
	"luts": {
		"default": "",
		"allow_external_assets":true,
		"load_built_in": true,
		"list" : [],
	},
	"textures": {
		"default": "",
		"allow_external_assets":true,
		"load_built_in": true,
		"list" : [],
	},
	"palettes": {
		"default": "",
		"allow_external_assets":true,
		"load_built_in": true,
		"list" : [],
	},
	"bezels": {
		"default": "",
		"allow_external_assets":true,
		"load_built_in": true,
		"user_folders":"",
		"list" : [],
	},
	"screen_reflections": {
		"default": "",
		"allow_external_assets":true,
		"load_built_in": true,
		"user_folders":"",
		"list" : [],
	},
	"shader_presets":{
		"allow_external_assets":true,
	},
	
	}

func _ready():
	create_default_assets_folder()
	list_all_assets()

func create_default_assets_folder():
	for i in asset_types:
		var dir = DirAccess.open(System.user_data_dir)
		if not dir.dir_exists(i) and asset_types[i].allow_external_assets == true:
			dir.make_dir(i)

#func list_built_in_assets():
	##for i in asset_types:
	#var built_in = ResourceLoader.list_directory("res://resources/CUSTOM") 
	#for i in built_in:
		#asset_list.append("res://resources/bezels/%s"+"/"+i % asset_type)
	#pass

func list_external_assets():
	pass
	

func list_all_assets():
	list_shaders()
	list_screen_shaders()
	list_gradients()
	list_textures()
	list_bezels()
	list_screen_reflections()
	list_shader_presets()

func list_bezels():
	var built_in = ResourceLoader.list_directory("res://resources/bezels/frame") 
	var external = System.list_dir_contents(System.user_data_dir+"/"+"bezels")
	for i in built_in:
		#if i.get_extension() in System.valid_formats:
			bezel_list.append("res://resources/bezels/frame"+"/"+i)
	#for i in user_folders("bezel"):
	for i in external:
		if i.get_extension() in System.valid_formats:
			bezel_list.append(i)
			
func list_screen_reflections():
	var built_in = ResourceLoader.list_directory("res://resources/bezels/screen_reflection") 
	var external = System.list_dir_contents(System.user_data_dir+"/"+"screen_reflections")
	for i in built_in:
		if i.get_extension() in System.valid_formats:
			screen_reflection_list.append("res://resources/bezels/screen_reflection"+"/"+i)
			
	#for i in user_folders("bezel"):
	for i in external:
		if i.get_extension() in System.valid_formats:
			screen_reflection_list.append(i)
	
func list_resources_in_dir(resource_type_dir : Array):
	var paths = []
	for i in resource_type_dir:
		if i.ends_with("/"):
			list_resources_in_dir(i)
		else: #Might need to filter accepted types
			paths.append("res://resources/shaders/"+i)
	return paths
		

func list_shaders():
	var default_shader = "res://resources/shaders/cc0_crt_luminance_custom.gdshader"
	shader_list.append(default_shader)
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
			
	#for i in external_gradients:
		#gradient_list.append(i)
	for i in external_luts:
		gradient_list.append(i)

	#printt("Available color correction presets:",gradient_list)
	#External luts require additional parameters for Texture3D conversion, namely grid x and y lenght
	


func list_luts():
	pass
	
func list_textures():
	pass
	
func reload():
	pass

func list_shader_presets():
	var external_presets = System.list_dir_contents(System.user_data_dir+"shader_presets")
	for i in external_presets:
		if i.get_extension() == "preset":
			shader_presets.append(i)
	pass
