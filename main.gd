extends Control
class_name ImageViewer

@export var current_image: ResourceTexture
@export var image_list: ResourceValue
@export var index: ResourceValue
var last_index = 0
var images = []

@export var jump_size: ResourceValue


@onready var image_container: Control = %ImageContainer
@onready var shaded_image: TextureRect = %ShadedImage
@onready var original_image: TextureRect = %OriginalImage
@onready var shader_stack_container: Control = %ShaderStack
@onready var base_layer: ColorRect = %BaseLayer

@onready var image_displays: = [shaded_image,original_image]

@onready var pixel_viewport_container: SubViewportContainer = %PixelViewportContainer
@onready var pixel_viewport: SubViewport = %PixelViewport

@onready var gallery_mode: PanelContainer = %GalleryMode
@onready var parallax: Node2D = %Parallax
@onready var ghosting_container: SubViewportContainer = %GhostingContainer



@onready var camera_2d: Camera2D = %Camera2D


@onready var file_reload_timer: Timer = %FileReloadTimer
@onready var clipboard_monitor_timer: Timer = %ClipboardMonitorTimer
@onready var slideshow_timer: Timer = %SlideshowTimer


var image_cache = []


var original_image_data : Image
var downscale = false

var shader
var shader_stack = []

enum filters {
	CRT,SCREEN_SHADER,DOT,BLOOM,
	ADJUSTMENTS,
	PARALLAX,
	GHOSTING
	}

enum FIT_WINDOW_TOGGLE {WIDTH,HEIGHT,FULL_SIZE,KEEP_ZOOM}
#enum FIT_WINDOW_TOGGLE {WIDTH,HEIGHT,RESET,KEEP_CURRENT}
var fit_window_current = FIT_WINDOW_TOGGLE.HEIGHT


var drag_sensibility = 1


@onready var layer_stack: Control = %LayerStack #HACK Do it right

@onready var vfx: WorldEnvironment = %WorldEnvironment
#
#var thread : Thread

func _ready() -> void:
	#thread = Thread.new()
	#thread.start(_threaded_desktop_capture)
	index.changed.connect(index_changed)
	image_list.changed.connect(image_list_changed)
	
	get_viewport().disable_3d = true
	Signals.paste.connect(paste)
	Signals.camera_feed_enabled.connect(setup_image)
	Signals.screen_shader_added.connect(add_shader_layer)
	
	pivot_offset_ratio = Vector2(0.5,0.5)
	
	images.append(shaded_image.texture)
	get_window().files_dropped.connect(on_files_dropped)
	#get_viewport().render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER #FIXME The root viewport hack breaks this
	parse_cli_arguments()
	

	#apply_settings()
	#print(InputMap.get_actions())
	
func apply_settings():
	pass


		
func _unhandled_input(event: InputEvent) -> void:
	#if Input.is_key_pressed(KEY_F5):
		#get_tree().reload_current_scene()
	if Input.is_action_just_pressed("pixel_downscale_toggle",true):
		downscale = not downscale
		if downscale:
			image_container.reparent(pixel_viewport)
			pixel_viewport.visible = true
		else:
			image_container.reparent(self)
			self.move_child(image_container,1)
			pixel_viewport.visible = false
		
	if Input.is_action_just_pressed("main_shader_toggle",true):
		original_image.visible = not original_image.visible
		shaded_image.visible = not shaded_image.visible
		if original_image.visible:
			shader_stack_container.reparent(original_image)
			#shaded_image.self_modulate.a = 0
			Signals.new_notification.emit("Main Shader OFF")
			Signals.crt_notification.emit("SHADER")
		if shaded_image.visible:
			shader_stack_container.reparent(shaded_image)
			#shaded_image.self_modulate.a = 1.0
			Signals.new_notification.emit("Main Shader ON")
		Signals.switch_toggle.emit(shaded_image.visible,ImageViewer.filters.CRT) #HACK All this signal will hurt later if adding more filters
		
	if Input.is_action_just_pressed("fullscreen_toggle",true):
		resize_window()
	
	
	#var jump_direction = Input.get_axis("next_image","prev_image")
	if Input.is_action_just_pressed("prev_image",true):
		index.value -=1
	if Input.is_action_just_pressed("prev_image_jump",true):
		index.value -= jump_size.value
	if Input.is_action_just_pressed("next_image",true):
		index.value += 1
	if Input.is_action_just_pressed("next_image_jump",true):
		index.value +=jump_size.value
		
		
	if event is InputEventMouseButton and event.button_index == 1 and event.double_click:
		resize_window()
		
	if Input.is_action_just_pressed("screenshot",true):
		save_screenshot()
		
	if Input.is_action_just_pressed("overlay_toggle",true):
		base_layer.visible = not base_layer.visible
		if base_layer.visible:
			Signals.new_notification.emit("Shader Overlay ON")
			Signals.crt_notification.emit("SHDROVER")
		else:
			Signals.new_notification.emit("Shader Overlay OFF")
		Signals.switch_toggle.emit(base_layer.visible,ImageViewer.filters.SCREEN_SHADER)
		
	#if base_layer.visible:
		#if event is InputEventMouseMotion:
			#base_layer.position = get_global_mouse_position() - get_viewport().size *0.5 *32
	
	if Input.is_action_just_pressed("dot_matrix_toggle",true):
		original_image.use_parent_material = not original_image.use_parent_material
		shaded_image.use_parent_material = not shaded_image.use_parent_material
		if original_image.use_parent_material:
		#if shaded_image.use_parent_material:
			Signals.new_notification.emit("DOT Matrix filter ON")
			Signals.crt_notification.emit("DOTMATRX")
		else:
			Signals.new_notification.emit("DOT Matrix disabled")
		Signals.switch_toggle.emit(original_image.use_parent_material,ImageViewer.filters.DOT)
		
	if Input.is_action_just_pressed("gallery_view",true):
		gallery_mode.visible = not gallery_mode.visible
		if gallery_mode.visible:
			Signals.new_notification.emit("Show Gallery View")
			#Signals.crt_notification.emit("GALLERY")
		else:
			Signals.new_notification.emit("Hide Gallery View")
	if Input.is_action_just_pressed("parallax_toggle",true):
		parallax.visible = not parallax.visible
		if parallax.visible:
			Signals.new_notification.emit("Showing images as Parallax layers")
			Signals.crt_notification.emit("PARALLAX")
		else:
			Signals.new_notification.emit("Parallax OFF")
		Signals.switch_toggle.emit(parallax.visible,ImageViewer.filters.PARALLAX)

			
	if Input.is_action_just_pressed("fit_image_toggle",true):
		fit_window_current = posmod(fit_window_current + 1, FIT_WINDOW_TOGGLE.size())
		Signals.fit_image_to_window.emit(original_image.texture.get_size(),fit_window_current)
		Signals.new_notification.emit("Fit image %s" % FIT_WINDOW_TOGGLE.keys()[fit_window_current])
		Signals.crt_notification.emit("%s" % FIT_WINDOW_TOGGLE.keys()[fit_window_current])


	if Input.is_action_pressed("left_click",true):
		if event is InputEventMouseMotion:
			position.y += event.relative.y * drag_sensibility
			position.x += event.relative.x * drag_sensibility

	if Input.is_action_just_pressed("flip_h",true):
		for i in image_displays:
			i.flip_h = not i.flip_h
	if Input.is_action_just_pressed("flip_v",true):
		for i in image_displays:
			i.flip_v = not i.flip_v
			
	if Input.is_action_just_pressed("center_camera",true):
		position = Vector2.ZERO
	if Input.is_action_just_pressed("position_reset",true):
		position = Vector2.ZERO
	if Input.is_action_just_pressed("scale_reset",true):
		scale = Vector2.ONE
		
	if Input.is_key_pressed(KEY_F5):
		position = Vector2.ZERO
		scale = Vector2.ONE
		
		
	if Input.is_action_just_pressed("clipboard_paste",true):
		paste()
	
	if ghosting_container.visible:
		if Input.is_action_just_pressed("scale_up",true):
			scale += Vector2(0.1,0.1) 
		if Input.is_action_just_pressed("scale_down",true):
			scale -= Vector2(0.1,0.1) 
	
	
		#Signals.switch_toggle.emit(parallax.visible,ImageViewer.filters.PARALLAX) #TODO capture screen indicator
		

	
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
	System.capture_desktop = false
	#print("/f/iles dropped")
	#if load_all_at_once:
		#images = []
		#load_all_images_at_once(files_dropped)
	
	if files_dropped.size() == 1:
		if not str(files_dropped[0]).get_extension(): #HACK Could be better for multi dirs drag
			load_from_folder(files_dropped[0])
		else:
			if not files_dropped[0].get_extension() in System.valid_formats:
				Signals.new_notification.emit("Could not load %s" % files_dropped[0])
			else:
				image_list.value = files_dropped as Array
				load_first_available_image()
	else:
		#for i in files_dropped.size():
			##print(i)
			##if not files_dropped[i-1].get_extension() in System.valid_formats:
				##files_dropped[i -1] = ""
				##files_dropped.remove_at(i -1)
			#if not files_dropped.is_empty():
		image_list.value = files_dropped as Array
		load_first_available_image()
	#else:
		#image_list.value.append_array(Array(files_dropped)[i]) #/this is all reusable
		##Signals.open_request.emit(images) #TODO
		##image_cache.clear()
		##image_cache.resize(images.size())
		#load_first_available_image()


func parse_cli_arguments():
	if System.cli_arguments and System.cli_arguments.has("--input"):
		image_list.value.clear()
		image_list.value = System.cli_arguments
		image_list.value.erase("--input")
		
		if image_list.value.size() == 1:
			#if images[0] == "-":
				#images = OS.read_string_from_stdin()
			if image_list.value[0] == ".":
				var path = System.print_working_directory()
				load_from_folder(path)
			elif image_list.value[0].get_extension():
				load_first_available_image()
			elif System.get_absolute_path(image_list.value[0]):
				var path = System.get_absolute_path(image_list.value[0])
				load_from_folder(path)
		else:
			image_list.value = image_list.value.map(System.get_absolute_path)
			load_first_available_image()
				
func load_from_folder(path):
	var dir_contents = System.list_dir_images(path)
	image_list.value = dir_contents
	Signals.open_request.emit(images)
	load_first_available_image()


func load_first_available_image():
	index.value = 0
	if image_list.value.is_empty():
		use_placeholder_image()
		Signals.new_notification.emit("Could not find supported images")
		Signals.crt_notification.emit("NO INPUT")
		return
	
	if image_list.value.size() == 1:
		index.value = 0
		change_image(index.value)
		
	elif image_list.value.size() > 1:
		if change_image(index.value):
			use_placeholder_image()
			index.value += 1
		while change_image(index.value) and index.value < (image_list.value.size() -1):
			Signals.new_notification.emit("Could not find supported image files" + str(image_list.value[0]))
			Signals.crt_notification.emit("NO INPUT")
			index.value += 1
			use_placeholder_image()
			change_image(index.value)
		#else: #FIXME Never reaches condition
			#use_placeholder_image()
			#Signals.new_notification.emit("Could not find images")

func use_placeholder_image():
	original_image.texture = System.PLACEHOLDER
	shaded_image.texture = System.PLACEHOLDER
	shaded_image.pivot_offset_ratio = Vector2(0.5,0.5)
	original_image.pivot_offset_ratio = Vector2(0.5,0.5)
	shaded_image.get_material().set_shader_parameter("tex",System.PLACEHOLDER)

func load_all_images_at_once(path_array): #Danger crash eats all RAM if many images
	for i in path_array:
		var load_img = System.image_to_texture(i)
		if load_img:
			images.append(load_img)
	if not images.is_empty():
		change_image(0)
	
func change_image(new_index):
	var navigation_direction = sign(index.value - last_index)
	var image_path = image_list.value[index.value]
	if not image_path.get_extension() in System.valid_formats:
		index.value += navigation_direction
		return FAILED
	
	#if System.is_dir(image_path):
		#if navigation_direction == 0:
			#index_changed(index.value + 1)
		#else:
			#index_changed(index.value + navigation_direction)
	if image_path == "":
		index.value += navigation_direction
		return FAILED

	var image = System.image_to_texture(image_path) #Known working
	#printt("Opening",image_path,index.value,image_list.value.size())
	
	if image:
		var file_data = str(image.get_meta("path","").get_file())
		Signals.emit_signal("file_opened",file_data)
		setup_image(image)
		Signals.fit_image_to_window.emit(original_image.texture.get_size(),fit_window_current)
		last_index = index.value
	else:
		Signals.new_notification.emit("Could not load file %s" % image_path)
		image_list.value.set(index.value,"")
		index.value += navigation_direction
		return FAILED
		
	

func search_image_cache(index): #TODO
	if image_cache[index.value]:
		print("Texture cache found")
		return image_cache.get(index)
	else:
		print("No Texture cache")

func setup_image(image):
	#Signals.emit_signal("file_opened",image.get_meta("path",""))
	
	
	#shaded_image.texture = current_image.texture
	
	shaded_image.texture = image #Known working
	original_image.texture = image
	current_image.texture = image
	#vfx.environment.glow_map = image #Didn't work as intended  #TODO now with resourcevalues

	if shaded_image.get_material().get_shader_parameter("tex"):
		shaded_image.get_material().set_shader_parameter("tex",image)

	Signals.displaying_new_image.emit(shaded_image.texture)


func hover_preview(new_image):
	#Here the images get replaced temporaly
	pass
	

func _on_open_files_files_selected(paths: PackedStringArray) -> void:
	image_list.value = paths as Array
	load_first_available_image()
	#Signals.open_request.emit(images)


func _on_open_folder_dir_selected(dir: String) -> void:
	var dir_contents = System.list_dir_images(dir)
	image_list.value = dir_contents
	load_first_available_image()
	#Signals.open_request.emit(image_list)


func _on_open_folder_confirmed() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	if ghosting_container.visible:
		ghosting_container.update_ghosting()

	if System.capture_desktop:
		
		#external_capture_workaround()
		#images.clear()
		#var desktop_texture = System.call_deferred("desktop_as_texture")
		
		#Known working
		var desktop_texture = System.desktop_as_texture()
		setup_image(desktop_texture)
		
		#ThreadPool
		#WorkerThreadPool.add_task(_threaded_desktop_capture,true)
		
		
		#var desktop_texture = System.desktop_as_texture()
		#setup_image.call_deferred(desktop_texture)
		
		#New thread each time
		#thread = Thread.new()
		#thread.start(_threaded_desktop_capture)
		#thread.wait_to_finish()
		
	
func _threaded_desktop_capture():
	#if System.capture_desktop:
		#var desktop_texture = System.desktop_as_texture()
		#call_deferred("setup_image",desktop_texture)
		
	var desktop_texture = System.desktop_as_texture()
	call_deferred("setup_image",desktop_texture)


func paste(): #Works, slow, can break if clipboard data is invalid
	var clipboard = System.get_clipboard_contents()
	if clipboard is Texture2D:
			setup_image(clipboard)

#func external_capture_workaround(): #Didn't work
	#var image_data = System.capture_desktop_custom_command()
	#var image_resource = Image.new().load_png_from_buffer(image_data)
	#var texture = System.image_to_texture(image_data)
	#if texture is Texture2D:
		#setup_image(texture)

func reload_image():
	var filepath = shaded_image.texture.get_meta("path","")
	if filepath:
		setup_image(System.image_to_texture(filepath))
		
func downscale_image(scale_factor):
	var image_data = System.current_image_data as Image
	var new_size = System.resize_keep_aspect_ratio(image_data.get_size(),image_data.get_size() * scale_factor)
	image_data.resize(new_size.x,new_size.y,System.capture_desktop_downscale_filtering)
	var texture = ImageTexture.create_from_image(image_data)
	setup_image(texture)
	
func _on_clipboard_monitor_timer_timeout() -> void:
	if System.monitor_clipboard_for_images:
		paste()

func _on_file_reload_timer_timeout() -> void:
	if System.reload_image_enabled:
		reload_image()


func add_shader_layer(shader):
	shader_stack.append(shader)

func remove_shader_layer(index):
	shader_stack.remove_at(index)
	Signals.screen_shader_removed.emit()

func _on_mouse_entered():
	print("mouse enter")
#
#func _exit_tree() -> void:
	#thread.wait_to_finish()



func slideshow_mode(time := 1.0):
	if image_list.value.size() > 1:
		slideshow_timer.start(time)
		change_image(index)
		index.value += 1
		
func _on_slideshow_timer_timeout() -> void:
	if image_list.value.size() > 1:
	#change_image(images[index.value],index)
	#index.value += 1
		var random_pick = image_list.value.pick_random()
		setup_image(System.load_image(random_pick))

func index_changed(new_index):
	if not image_list.value.is_empty():
		index.value = wrap(new_index,0,image_list.value.size())
		change_image(index.value)

func image_list_changed(new_list):
	index.value = 0
	image_list.value = new_list

func set_jump_size(new_jump_size):
	jump_size.value = new_jump_size
