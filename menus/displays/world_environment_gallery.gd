extends Control

@onready var list: Container = $MarginContainer/ScrollContainer/List

var current_image :Texture = System.PLACEHOLDER
var default_environment = preload("uid://p4f0yjqhxeni")

var thumbnail_offset = 32
@export var thumbnail_size = Vector2(256,256)

@export var preview_container_scene : PackedScene

func _ready() -> void:
	#return
	#populate_gallery()
	call_deferred("populate_gallery")
	#thumbnail_size.y += thumbnail_offset
	#Signals.displaying_new_image.connect(update_example_image)

func populate_gallery_manually():
	for i in Assets.gradient_list:
		var color_correction_texture = ResourceLoader.load(i)
		
		var label = Label.new()
		label.text = i.get_file().get_basename()
		
		
		var viewport_container = SubViewportContainer.new()
		viewport_container.stretch = true
		viewport_container.pivot_offset_ratio = Vector2(0.5,0.5)
		viewport_container.set_anchors_preset(PRESET_CENTER)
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
		#viewport.own_world_3d = true
		viewport.world_3d = vfx
		#viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		
		var preview_container = Control.new()
		preview_container.set_anchors_preset(Control.PRESET_FULL_RECT)
		
		preview_container.size_flags_horizontal =Control.SIZE_EXPAND_FILL
		preview_container.size_flags_vertical =Control.SIZE_EXPAND_FILL
		#preview_container.size_flags_vertical =Control.SIZE_SHRINK_CENTER
		
		var image = TextureRect.new()
		image.texture = current_image
		image.pivot_offset_ratio = Vector2(0.5,0.5)
		#image.set_anchors_preset(PRESET_CENTER)
		image.expand_mode =TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode =TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size = thumbnail_size
		image.position.y += thumbnail_offset
		Signals.displaying_new_image.connect(func(tex):image.texture=tex)
		
		var gradient_preview = TextureRect.new()
		gradient_preview.texture = color_correction_texture
		#gradient_preview.custom_minimum_size = Vector2(128,32)
		gradient_preview.custom_minimum_size.y = 32
		viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		#viewport_container.size_flags_horizontal = Control.SIZE_SHRINK_END
		#viewport_container.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		viewport_container.set_anchors_preset(Control.PRESET_TOP_WIDE)
		
		list.add_child(viewport_container)
		viewport_container.add_child(viewport)
		viewport.add_child(preview_container)
		#viewport.add_child(image)
		preview_container.add_child(image)
		viewport_container.add_child(label)
		#viewport.add_child(gradient_preview)
		preview_container.add_child(gradient_preview)

func populate_gallery():
	#var start_populate = Time.get_ticks_msec()
	
	var color_correction_presets := Assets.gradient_list.size()
	for i in color_correction_presets:
		var instance = preview_container_scene.instantiate()
		list.add_child(instance)
		#instance.color_correction_data = i #known working
	#Populate first then set correction data ??
	
	#var start_set_environment = Time.get_ticks_msec()
	#print(start_set_environment - start_populate)
	
	for i in color_correction_presets:
		list.get_child(i - 1).color_correction_data = Assets.gradient_list[i -1]
	var end_load = Time.get_ticks_msec()
	
	#print(end_load - start_set_environment)


func update_example_image(new_image):
	current_image = new_image


func _on_thumbnail_size_value_changed(value: float) -> void:
	thumbnail_size = value
	update_thumbnails()

func update_thumbnails():
	for i in list.get_children():
		i.custom_minimum_size = Vector2.ONE * thumbnail_size
		#i.get_child(0).get_child(0).get_child(0).custom_minimum_size = Vector2.ONE * thumbnail_size
