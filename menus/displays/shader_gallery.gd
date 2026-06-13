extends Control

@export var thumbnail_size = 256
@onready var grid: Container = %Grid

const LABEL_BG = preload("uid://f80tjqnqxmus")


func _ready() -> void:
	pass
	
func popoulate_shader_list():
	for i in Assets.shader_list:
		var button = TextureButton.new()
		button.texture_normal = System.PLACEHOLDER
		Signals.displaying_new_image.connect(func(tex):button.texture_normal=tex)
		grid.add_child(button)
		button.ignore_texture_size = true
		button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		button.custom_minimum_size = Vector2.ONE * thumbnail_size
		button.material = ShaderMaterial.new()
		button.material.shader = load(i)
		
		var shader_name = Label.new()
		shader_name.text = i.get_file().get_basename()
		shader_name.add_theme_stylebox_override("normal",LABEL_BG)
		button.add_child(shader_name)
		
		button.pressed.connect(shader_selected.bind(button.material.shader))
	
func shader_selected(shader):
	Signals.shader_changed.emit(shader)
	
