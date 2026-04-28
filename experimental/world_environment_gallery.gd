extends Control

@onready var list: Container = $MarginContainer/ScrollContainer/List

var example_image :Texture = System.PLACEHOLDER
var default_environment = preload("uid://p4f0yjqhxeni")

var thumbnail_offset = 32
@export var thumbnail_size = Vector2(256,256)


func _ready() -> void:
	thumbnail_size.y += thumbnail_offset
	#Signals.displaying_new_image.connect(update_example_image)
	for i in Assets.gradient_list:
		var color_correction_texture = ResourceLoader.load(i)
		
		var button = Label.new()
		button.text = i.get_file()
		
		
		var viewport_container = SubViewportContainer.new()
		viewport_container.stretch = true
		viewport_container.custom_minimum_size = thumbnail_size
		#viewport_container.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		#var world = 
		var vfx = World3D.new()

		vfx.environment = default_environment.duplicate()
		vfx.environment.background_mode = Environment.BG_CANVAS
		#vfx.environment.glow_enabled = true ##
		vfx.environment.adjustment_enabled = true
		vfx.environment.adjustment_color_correction = color_correction_texture
		
		var viewport = SubViewport.new()
		viewport.disable_3d = true
		viewport.own_world_3d = true
		viewport.world_3d = vfx


		var image = TextureRect.new()
		image.texture = example_image
		image.expand_mode =TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode =TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = thumbnail_size
		image.position.y += thumbnail_offset
		Signals.displaying_new_image.connect(func(tex):image.texture=tex)
		
		var gradient_preview = TextureRect.new()
		gradient_preview.texture = color_correction_texture
		gradient_preview.custom_minimum_size = Vector2(128,32)
		viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		list.add_child(viewport_container)
		viewport_container.add_child(viewport)
		viewport.add_child(image)
		viewport.add_child(button)
		viewport.add_child(gradient_preview)


func update_example_image(new_image):
	example_image = new_image
