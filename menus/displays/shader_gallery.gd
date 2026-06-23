extends Control

@export var thumbnail_size :Vector2 = Vector2(256,256)
@onready var grid: Container = %Grid

const LABEL_BG = preload("uid://f80tjqnqxmus")


func _ready() -> void:
	#pass
	call_deferred("populate_shader_list")
	
	#populate_shader_list()
	#call_deferred(&"populate_shader_list_threaded")

#FIXME
func populate_shader_list_threaded():
	var task_id = WorkerThreadPool.add_group_task(load_shader_threaded, Assets.shader_list.size())
	WorkerThreadPool.wait_for_group_task_completion(task_id) #Blocks game loop until completed, but safer
#FIXME
func load_shader_threaded(index):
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
	
	button.pressed.connect(shader_selected.bind(button.material.shader))

func populate_shader_list():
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
		button.material = ShaderMaterial.new()
		button.material.shader = load(i)
		button.theme_type_variation = "Card"
		
		var shader_name = Label.new()
		shader_name.text = i.get_file().get_basename()
		shader_name.add_theme_stylebox_override("normal",LABEL_BG)
		button.add_child(shader_name)
		
		button.pressed.connect(shader_selected.bind(button.material.shader))
	
func shader_selected(shader):
	Signals.shader_changed.emit(shader)
	
