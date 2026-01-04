extends Node2D

var drag_sensibility = 2

var images := []
var max_parallax_images = 8
var index = 0
var anchor_layer = 4
var start_scale = Vector2(0.5,0.5)
var scale_increase_relative_to_anchor = 0.2

var texture_filtering = true

const CRT_CUSTOM = preload("res://resources/shaders/cc0_crt_luminance_custom.gdshader")
var current_shader = CRT_CUSTOM
@onready var shaded_image: TextureRect = %ShadedImage



func _ready() -> void:
	center_position()
	Signals.open_request.connect(load_images)
	Signals.index_changed.connect(change_index)
	Signals.shader_changed.connect(change_shader)
	Signals.connect("window_resized",center_position)
	pass

func load_images(image_paths):
	index = 0
	images = image_paths
	setup()
	
func change_index(new_index :int):
	index = new_index
	setup()
	
func change_shader(new_shader):
	current_shader = new_shader
	for i in get_tree().get_nodes_in_group("parallax_layers"):
		var sprite = i.get_child(0)
		sprite.material = shaded_image.material.duplicate()
		if sprite.get_material().get_shader_parameter("tex"):
			sprite.get_material().set_shader_parameter("tex",sprite.texture)
		
	#node.get_material().set_shader(current_shader)
	#node.material = shaded_image.material
	#for i in shaded_image.material.params #TODO Needs to copy parameter from sliders or shader
	
	
func center_position():
	position = get_viewport().size * 0.5


func _clear():
	if get_child_count():
		for i in get_children():
			i.queue_free()
			
func setup(): #TODO it loads everything again, try to do less with the image array
	_clear()
	#var slice_start = posmod(index, images.size())
	#var slice_end = posmod(max_parallax_images + index, images.size())
	##var parallax_images = images.slice(min(slice_start,slice_end),max(slice_start,slice_end)) #This is not it i
	#var parallax_images = images.slice(slice_start,slice_end)
	var parallax_images = []
	#if slice_end < slice_start:
		#parallax_images = images.slice(slice_start,images.size())
		#parallax_images.append_array(images.slice(0,slice_end))
	#print(slice_start)
	for i in min(max_parallax_images,images.size()):
		parallax_images.append(images[(posmod(i + index, images.size()))])
	
	
	for i in parallax_images.size(): #WARNING Don't mess index and size indexes (i+1)
		var parallax_layer = Parallax2D.new()
		var sprite = Sprite2D.new()
		add_child(parallax_layer)
		parallax_layer.add_child(sprite)
		parallax_layer.add_to_group("parallax_layers")
		sprite.texture = System.image_to_texture(parallax_images[i])
	
		
		#Absolute or relative so you can keep what you want at center layer like 3rd of 5 or farthest is the anchor closest is the
		parallax_layer.scroll_scale = Vector2.ONE * remap(i,1,parallax_images.size(),0.5,2.0)# ((i/anchor_layer) * scale_relative_to_anchor)
		
		#parallax_layer.scroll_scale = Vector2.ONE * ((anchor_layer/1+i))
		
		#parallax_layer.scroll_scale = start_scale + Vector2(scale_increase_relative_to_anchor * i,scale_increase_relative_to_anchor * i) #OK for default
		#parallax_layer.scroll_scale.x = (1 + (anchor_layer/1+i)) #Works ok
		#parallax_layer.scroll_scale.y = (1 + (anchor_layer/1+i)) #Works ok
		#printt(i, parallax_layer.scroll_scale)
	
		
		#for each layer create custom sliders
		parallax_layer.repeat_times = 16
		if sprite.texture:
			parallax_layer.repeat_size.x = sprite.texture.get_size().x
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			change_shader(current_shader)
		#parallax_layer.repeat_size = sprite.texture.get_size()
		#parallax_layer.position.x += i * 10
		
#SLIDER
func change_anchor_layer(layer:int):
	#update_scroll_scale for each layer child
	pass
	
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_pressed("left_click"):
		if event is InputEventMouseMotion:
			position.y += event.relative.y * drag_sensibility
			position.x += event.relative.x * drag_sensibility
	if Input.is_action_pressed("position_reset"):
		position = Vector2.ZERO
