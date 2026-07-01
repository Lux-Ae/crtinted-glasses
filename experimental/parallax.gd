extends Node2D

@export var image_list: ResourceValue
@export var index: ResourceValue
#
#@export var parallax_anchor_layer: ResourceValue
#@export var parallax_layers: ResourceValue
#@export var parallax_tile_repeats: ResourceValue

var drag_sensibility = 2

var base_index = 0
var max_layers = 8
var parallax_tile_repeats = 16
var anchor_layer = 4

var start_scale = Vector2(0.5,0.5)
var scale_increase_relative_to_anchor = 0.2

var texture_filtering = true

const CRT_CUSTOM = preload("res://resources/shaders/cc0_crt_luminance_custom.gdshader")
var current_shader = CRT_CUSTOM
@onready var shaded_image: TextureRect = %ShadedImage



func _ready() -> void:
	center_position()
	Signals.connect("window_resized",center_position)
	visibility_changed.connect(index_changed.bind(index.value))
	#image_list.changed.connect(setup_parallax)
	index.changed.connect(index_changed)



func index_changed(new_index):
	if image_list.value.size() < max_layers:
		if visible:
			Signals.new_notification.emit("Not enough images to display parallax layers")
	if visible:
		base_index = new_index
		setup_parallax(image_list.value)

func setup_parallax(image_paths):
	#index.value = 0
	var parallax_images = []
	for i in max_layers:
		var image_index = base_index + i
		image_index = wrap(image_index,0,image_paths.size() - 1)
		#if max_layers > image_paths.size(): #TODO Stop when not enough images to avoid repats
		parallax_images.append(image_paths[image_index])

	populate_parallax_layers(parallax_images)


func shader_changed(new_shader,target_sprite):
	current_shader = new_shader
	target_sprite.material = shaded_image.material.duplicate()
	if target_sprite.get_material().get_shader_parameter("tex"):
		target_sprite.get_material().set_shader_parameter("tex",target_sprite.texture)
		
	#node.get_material().set_shader(current_shader)
	#node.material = shaded_image.material


func center_position():
	position = get_viewport().size * 0.5

func clear():
	if get_child_count():
		for i in get_children():
			i.queue_free()

func populate_parallax_layers(parallax_image_paths : Array):
	clear()
	print(parallax_image_paths)
	for i in max_layers: #WARNING Don't mess index and size indexes (i+1)
		print(parallax_image_paths[i])
		var parallax_layer = Parallax2D.new()
		var sprite = Sprite2D.new()
		add_child(parallax_layer)
		parallax_layer.add_child(sprite)
		sprite.texture = System.PLACEHOLDER
		sprite.texture = System.image_to_texture(parallax_image_paths[i])
		#Signals.shader_changed.connect(shader_changed.bind(sprite))
		#Absolute or relative so you can keep what you want at center layer like 3rd of 5 or farthest is the anchor closest is the
		parallax_layer.scroll_scale = Vector2.ONE * remap(i,1,parallax_image_paths.size(),0.5,2.0)# ((i/anchor_layer) * scale_relative_to_anchor)
		
		#parallax_layer.scroll_scale = Vector2.ONE * ((anchor_layer/1+i))
		
		#parallax_layer.scroll_scale = start_scale + Vector2(scale_increase_relative_to_anchor * i,scale_increase_relative_to_anchor * i) #OK for default
		#parallax_layer.scroll_scale.x = (1 + (anchor_layer/1+i)) #Works ok
		#parallax_layer.scroll_scale.y = (1 + (anchor_layer/1+i)) #Works ok
		#printt(i, parallax_layer.scroll_scale)
	
		#for each layer create custom sliders
		parallax_layer.repeat_times = parallax_tile_repeats
		if sprite.texture:
			parallax_layer.repeat_size.x = sprite.texture.get_size().x
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	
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
