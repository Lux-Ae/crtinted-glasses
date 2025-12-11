extends Control

@onready var shaded_image: TextureRect = %ShadedImage
@onready var original_image: TextureRect = %OriginalImage
@onready var overlay_image: TextureRect = %OverlayImage

const PLACEHOLDER = preload("res://placeholders/ti-99-4a.png")
@onready var camera_2d: Camera2D = $Camera2D

var images = []
var image_cache = []
var index = 0

func _ready() -> void:
	images.append(shaded_image.texture)
	get_window().files_dropped.connect(on_files_dropped)
	#get_viewport().render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER #FIXME The root viewport hack breaks this



func _unhandled_input(event: InputEvent) -> void:
	#if Input.is_key_pressed(KEY_F5):
		#get_tree().reload_current_scene()
		
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
		
	if Input.is_action_just_pressed("hide_image"):
		original_image.visible = not original_image.visible
		shaded_image.visible = not shaded_image.visible
		if original_image.visible:
			Signals.new_notification.emit("Showing Original Image")
		if shaded_image.visible:
			Signals.new_notification.emit("Showing CRT Image")
	
	if Input.is_action_just_pressed("fullscreen_toggle"):
		resize_window()
	
	if Input.is_action_just_pressed("prev_image"):
		index -= 1
		index = wrap(index,0,images.size())
		while change_image(images[index],index):
			index -= 1
			index = wrap(index,0,images.size())
			change_image(images[index],index)
		#Signals.emit_signal("file_opened",images[index])
		
	if Input.is_action_just_pressed("next_image"):
		index += 1
		index = wrap(index,0,images.size())
		while change_image(images[index],index):
			index += 1
			index = wrap(index,0,images.size())
			change_image(images[index],index)
		#Signals.emit_signal("file_opened",images[index].name)
		
	if event is InputEventMouseButton and event.button_index == 1 and event.double_click:
		resize_window()
		
	if Input.is_action_just_pressed("screenshot"):
		save_screenshot()
		
	if Input.is_action_just_pressed("overlay_toggle"):
		overlay_image.visible = not overlay_image.visible
		if overlay_image.visible:
			Signals.new_notification.emit("GB Green Overlay ON")
		else:
			Signals.new_notification.emit("GB Green Overlay OFF")
	if overlay_image.visible:
		if event is InputEventMouseMotion:
			overlay_image.position = get_global_mouse_position() - get_viewport().size *0.5 *32
	
	if Input.is_action_just_pressed("dot_matrix_toggle"):
		original_image.use_parent_material = not original_image.use_parent_material
		if original_image.use_parent_material:
			Signals.new_notification.emit("DOT Matrix filter on original image")
		else:
			Signals.new_notification.emit("DOT Matrix disabled")
		

	
func save_screenshot():
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(System.user_data_dir+"/screenshots/"+System.generic_filename("png"))
	Signals.new_notification.emit("Screenshot Saved "+System.generic_filename("png"))
	
func resize_window():
		if get_window().mode == Window.MODE_FULLSCREEN:
			get_window().mode = Window.MODE_WINDOWED
		else:
			get_window().mode = Window.MODE_FULLSCREEN
			
func on_files_dropped(files_dropped: PackedStringArray):
	#print("/f/iles dropped")
	#if load_all_at_once:
		#images = []
		#load_all_images_at_once(files_dropped)
	#if load_on_demand:
		images = files_dropped
		index = 0
		#image_cache.clear()
		#image_cache.resize(images.size())
		if images.size() == 1:
			if change_image(images[0],0):
				use_placeholder_image()
				Signals.new_notification.emit("Could not open image" + str(images[0]))
			
		elif images.size() > 1:
			if change_image(images[index],index):
				use_placeholder_image()
				index += 1
			while change_image(images[index],index) and index < (images.size() -1):
				index += 1
				use_placeholder_image()
				change_image(images[index],index)
		
		else: #FIXME Never reaches condition
			use_placeholder_image()
			Signals.new_notification.emit("Could not find images")

func use_placeholder_image():
	original_image.texture = PLACEHOLDER
	shaded_image.texture = PLACEHOLDER
	shaded_image.pivot_offset = PLACEHOLDER.get_size() * 0.5
	original_image.pivot_offset = PLACEHOLDER.get_size() * 0.5
	shaded_image.get_material().set_shader_parameter("tex",PLACEHOLDER)

func load_all_images_at_once(path_array):
	for i in path_array:
		var load_img = System.image_to_texture(i)
		if load_img:
			images.append(load_img)
	if not images.is_empty():
		change_image(images[0],0)

func load_image_on_demand(path,index):
	var image = System.image_to_texture(path)
	if image:
		return image

	
func change_image(new_image,index):
	
	if new_image is Texture2D:
		Signals.emit_signal("file_opened",new_image.get_meta("path",""))
		shaded_image.texture = new_image
		if shaded_image.get_material().get_shader_parameter("tex"):
			shaded_image.get_material().set_shader_parameter("tex",new_image)
		original_image.texture = new_image

	if new_image is String:
		if images[index] == "":
			return FAILED
		#var image = search_image_cache(index)
		#if image:
			#return image
		#else:
		var image = load_image_on_demand(new_image,index)
		#assert(image, "Could not load file %s" % new_image)
		if image:
			var file_number = str(image.get_meta("path","").get_file() + " ( %s / %s )" % [index+1, images.size()])
			#image_cache.set(index,new_image)
			Signals.emit_signal("file_opened",file_number)
			shaded_image.texture = image
			if image is Texture2D:
				shaded_image.pivot_offset = image.get_size() * 0.5
				original_image.pivot_offset = image.get_size() * 0.5
			if shaded_image.get_material().get_shader_parameter("tex"):
				shaded_image.get_material().set_shader_parameter("tex",image)
			original_image.texture = image
		else:
			Signals.new_notification.emit("Could not load file %s" % new_image)
			images.set(index,"")
			return FAILED

func search_image_cache(index : int): #TODO
	if image_cache[index] != null:
		print("Texture cache found")
		return image_cache.get(index)
	else:
		print("No Texture cache")
