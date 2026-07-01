extends Control

@export var thumbnail_size :Vector2 = Vector2(256,256)
@onready var grid: Container = %Grid
@export var target_material: ShaderMaterial

const LABEL_BG = preload("uid://f80tjqnqxmus")


func _ready() -> void:
	#pass
	#shader_list.resize(Assets.shader_list.size())
	#call_deferred("populate_shader_list")
	populate_shader_list()
	
	#call_deferred("populate_shader_list_threaded")
	#populate_shader_list_threaded()

#FIXME
func prepare_threaded_task():
	
	#var task_id = WorkerThreadPool.add_group_task(load_shaders_threaded, Assets.shader_list.size())
	var task_id = WorkerThreadPool.add_group_task(load_shaders_threaded, Assets.shader_list.size())
	WorkerThreadPool.wait_for_group_task_completion(task_id) #Blocks game loop until completed, but safer
	#print(shader_list)
#FIXME

func load_shaders_threaded(index):
	var button = Button.new()
	button.icon = System.PLACEHOLDER
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.expand_icon = true
	
	grid.add_child.call_deferred(button)
	Signals.displaying_new_image.connect(func(tex):button.call_deferred("set_button_icon",tex),1)

	
	button.custom_minimum_size = thumbnail_size
	button.material = ShaderMaterial.new()
	button.material.shader = load(Assets.shader_list[index])
	button.theme_type_variation = "Card"
	
	var shader_name = Label.new()
	shader_name.text = Assets.shader_list[index].get_file().get_basename()
	shader_name.add_theme_stylebox_override("normal",LABEL_BG)
	button.add_child.call_deferred(shader_name)
	


func populate_shader_list():
	#var start = Time.get_ticks_msec()
	
	for i in Assets.shader_list:
		#var button = TextureButton.new()
		#button.texture_normal = System.PLACEHOLDER
		#Signals.displaying_new_image.connect(func(tex):button.texture_normal=tex)
		#button.ignore_texture_size = true
		#button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		
		var button = Button.new()
		button.icon = System.PLACEHOLDER
		Signals.displaying_new_image.connect(func(tex):button.icon=tex)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.expand_icon = true
		
		grid.add_child(button)
		button.custom_minimum_size = thumbnail_size
		button.theme_type_variation = "Card"
		
	#var end = Time.get_ticks_msec()
	#prints("Shader_gallery_populated:", end - start)
	
	load_shaders()

	
func load_shaders():
	#var start = Time.get_ticks_msec()
	for i in Assets.shader_list.size():
		var button = grid.get_child(i - 1)
		button.material = ShaderMaterial.new()
		
		var shader_name = Label.new()
		shader_name.text = Assets.shader_list[i].get_file().get_basename()
		shader_name.add_theme_stylebox_override("normal",LABEL_BG)
		button.add_child(shader_name)
		

		
		#var shader_loaded = ResourceLoader.load_threaded_request(Assets.shader_list[i],"Shader")
		var task = WorkerThreadPool.add_task(load_shader.bind(button.material,Assets.shader_list[i]))
		#button.pressed.connect(func():target_material.shader = button.material.shader)
		button.pressed.connect(shader_selected.bind(button.material))
		
		#button.material.shader = load(Assets.shader_list[i])
		
	#load_shaders_threaded_alt(Assets.gradient_list.size())
	#prepare_threaded_task()
	
	#var end = Time.get_ticks_msec()
	#prints("Shader_gallery_loaded:", end - start)
	
func load_shader(button_material,path):
	var loaded_shader = load(path)
	if loaded_shader:
		button_material.call_deferred("set_shader",loaded_shader)
	

func shader_selected(button_material):
	var shader = button_material.get_shader()
	Signals.shader_changed.emit(shader)
	
