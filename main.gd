extends Control
class_name ImageViewer

@onready var shaded_image: TextureRect = %ShadedImage
@onready var original_image: TextureRect = %OriginalImage
@onready var overlay_image: = %OverlayImage

@onready var grid: ScrollContainer = %Grid
@onready var parallax: Node2D = %Parallax
@onready var ghosting_container: SubViewportContainer = %GhostingContainer

@onready var camera_2d: Camera2D = $Camera2D


@onready var file_reload_timer: Timer = %FileReloadTimer
@onready var clipboard_monitor_timer: Timer = %ClipboardMonitorTimer

var images = []
var image_cache = []
var index = 0

var original_image_data : Image

enum filters {
	CRT,GB,DOT,BLOOM,
	ADJUSTMENTS,
	PARALLAX,
	GHOSTING
	}

enum FIT_WINDOW_TOGGLE {X,Y,RESET}
var fit_window_current = FIT_WINDOW_TOGGLE.X


var drag_sensibility = 1

var jump_size = 10

var shader
var shader_stack = []
@onready var overlay_stack: Control = %OverlayStack #HACK Do it right


@onready var vfx: WorldEnvironment = %WorldEnvironment

func _ready() -> void:
	Signals.paste.connect(paste)
	Signals.camera_feed_enabled.connect(setup_image)
	pivot_offset = get_window().size * 0.5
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
		
	if Input.is_action_just_pressed("hide_image"):
		original_image.visible = not original_image.visible
		shaded_image.visible = not shaded_image.visible
		if original_image.visible:
			Signals.new_notification.emit("Showing Original Image")
		if shaded_image.visible:
			Signals.new_notification.emit("Showing CRT Image")
		Signals.switch_toggle.emit(shaded_image.visible,ImageViewer.filters.CRT) #HACK All this signal will hurt later if adding more filters
		
	if Input.is_action_just_pressed("fullscreen_toggle"):
		resize_window()
	
	#var jump_direction = Input.get_axis("next_image","prev_image")
	if Input.is_action_just_pressed("prev_image"):
		if Input.is_key_pressed(KEY_SHIFT):
			navigate_image_index(-jump_size)
		else:
			navigate_image_index(-1)
		
	if Input.is_action_just_pressed("next_image"):
		if Input.is_key_pressed(KEY_SHIFT):
			navigate_image_index(jump_size)
		else:
			navigate_image_index(1)
		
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
		Signals.switch_toggle.emit(overlay_image.visible,ImageViewer.filters.GB)
		
	#if overlay_image.visible:
		#if event is InputEventMouseMotion:
			#overlay_image.position = get_global_mouse_position() - get_viewport().size *0.5 *32
	
	if Input.is_action_just_pressed("dot_matrix_toggle"):
		original_image.use_parent_material = not original_image.use_parent_material
		if original_image.use_parent_material:
			Signals.new_notification.emit("DOT Matrix filter on original image")
		else:
			Signals.new_notification.emit("DOT Matrix disabled")
		Signals.switch_toggle.emit(original_image.use_parent_material,ImageViewer.filters.DOT)
		
	if Input.is_action_just_pressed("thumbnail_grid"):
		grid.visible = not grid.visible
		Signals.new_notification.emit("Hide Thumbnail grid")
		
	if Input.is_action_just_pressed("parallax_toggle"):
		parallax.visible = not parallax.visible
		if parallax.visible:
			Signals.new_notification.emit("Showing images as Parallax layers")
		else:
			Signals.new_notification.emit("Parallax OFF")
		Signals.switch_toggle.emit(parallax.visible,ImageViewer.filters.PARALLAX)
		

	
	if Input.is_action_just_pressed("fit_image_toggle"):
		fit_window_current = posmod(fit_window_current + 1, FIT_WINDOW_TOGGLE.size())
		Signals.fit_image_to_window.emit(original_image.texture.get_size(),fit_window_current)
		Signals.new_notification.emit("Fit image %s" % FIT_WINDOW_TOGGLE.keys()[fit_window_current])


	if Input.is_action_pressed("left_click"):
		if event is InputEventMouseMotion:
			position.y += event.relative.y * drag_sensibility
			position.x += event.relative.x * drag_sensibility
			
	if Input.is_action_just_pressed("center_camera"):
		position = Vector2.ZERO
	if Input.is_action_pressed("position_reset"):
		position = Vector2.ZERO
	if Input.is_action_pressed("scale_reset"):
		scale = Vector2.ONE
		
	if Input.is_key_pressed(KEY_F5):
		position = Vector2.ZERO
		scale = Vector2.ONE
		
		
	if Input.is_action_just_pressed("clipboard_get_image"):
		paste()
	
	if ghosting_container.visible:
		if Input.is_action_just_pressed("scale_up"):
			scale += Vector2(0.1,0.1) 
		if Input.is_action_just_pressed("scale_down"):
			scale -= Vector2(0.1,0.1) 
	

		#Signals.switch_toggle.emit(parallax.visible,ImageViewer.filters.PARALLAX) #TODO capture screen indicator
		
	#TODO Ugly workaround, needs a proper way for many overlay stacks that use SCREEN_TEXTURE
	if Input.is_physical_key_pressed(KEY_KP_1):
		overlay_stack.visible = not overlay_stack.visible
	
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
	#if load_on_demand:
		images = files_dropped #/this is all reusable
		Signals.open_request.emit(images) #TODO
		#image_cache.clear()
		#image_cache.resize(images.size())
		load_first_available_image()


func parse_cli_arguments():
	if System.cli_arguments and System.cli_arguments.has("--input"):
		images.clear()
		images = System.cli_arguments
		images.erase("--input")
		
		if images.size() == 1:
			#if images[0] == "-":
				#images = OS.read_string_from_stdin()
			if images[0] == ".":
				var path = System.print_working_directory()
				load_from_folder(path)
			elif images[0].get_extension():
				load_first_available_image()
			elif System.get_absolute_path(images[0]):
				var path = System.get_absolute_path(images[0])
				load_from_folder(path)
		else:
			images = images.map(System.get_absolute_path)
			load_first_available_image()
				
func load_from_folder(path):
	var dir_contents = System.list_dir_images(path)
	images = dir_contents
	Signals.open_request.emit(images)
	load_first_available_image()
	#

func load_first_available_image():
	index = 0
	if images.is_empty():
		use_placeholder_image()
		Signals.new_notification.emit("Could not find supported images")
		return
	
	if images.size() == 1:
		if change_image(images[0],0):
			use_placeholder_image()
			Signals.new_notification.emit("Could not open image" + str(images[0]))
		
	elif images.size() > 1:
		if change_image(images[index],index):
			use_placeholder_image()
			index += 1
		while change_image(images[index],index) and index < (images.size() -1):
			Signals.new_notification.emit("Could not find supported image files" + str(images[0]))
			index += 1
			use_placeholder_image()
			change_image(images[index],index)
		#else: #FIXME Never reaches condition
			#use_placeholder_image()
			#Signals.new_notification.emit("Could not find images")

func use_placeholder_image():
	original_image.texture = System.PLACEHOLDER
	shaded_image.texture = System.PLACEHOLDER
	shaded_image.pivot_offset = System.PLACEHOLDER.get_size() * 0.5
	original_image.pivot_offset = System.PLACEHOLDER.get_size() * 0.5
	shaded_image.get_material().set_shader_parameter("tex",System.PLACEHOLDER)

func load_all_images_at_once(path_array):
	for i in path_array:
		var load_img = System.image_to_texture(i)
		if load_img:
			images.append(load_img)
	if not images.is_empty():
		change_image(images[0],0)

func load_image_on_demand(path,index):
	var image = System.image_to_texture(path)
	printt("Opening",path,index,images.size())
	if image:
		return image

	
func change_image(new_image,index):
	
	if new_image is Texture2D:
		setup_image(new_image)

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
			#image_cache.set(index,new_image)
			var file_number = str(image.get_meta("path","").get_file() + " ( %s / %s )" % [index+1, images.size()])
			Signals.emit_signal("file_opened",file_number)
			setup_image(image)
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

func setup_image(image):
	#Signals.emit_signal("file_opened",image.get_meta("path",""))
	shaded_image.texture = image
	original_image.texture = image
	#vfx.environment.glow_map = image #Didn't work as intended 
	if image is Texture2D:
		shaded_image.pivot_offset = image.get_size() * 0.5
		original_image.pivot_offset = image.get_size() * 0.5
		
	if shaded_image.get_material().get_shader_parameter("tex"):
		shaded_image.get_material().set_shader_parameter("tex",image)
	Signals.displaying_new_image.emit(shaded_image.texture)


func _on_open_files_files_selected(paths: PackedStringArray) -> void:
	images = paths
	load_first_available_image()
	Signals.open_request.emit(images)


func _on_open_folder_dir_selected(dir: String) -> void:
	var dir_contents = System.list_dir_images(dir)
	images = dir_contents
	load_first_available_image()
	Signals.open_request.emit(images)


func _on_open_folder_confirmed() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	if ghosting_container.visible:
		ghosting_container.update_ghosting()

	if System.capture_desktop:
		#external_capture_workaround()
		#images.clear()
		var desktop_texture = System.desktop_as_texture()
		setup_image(desktop_texture)
		
	

func navigate_image_index(jump_to = 1):
	if images:
		index = index + jump_to
		index = wrap(index,0,images.size())
		Signals.index_changed.emit(index)
		while change_image(images[index],index):
			index = index + (1 * sign(jump_to))
			index = wrap(index,0,images.size())
			change_image(images[index],index)
		#Signals.emit_signal("file_opened",images[index].name)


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
		
func downscale_image():
	var filepath = shaded_image.texture.get_meta("path","")
	if filepath:
		original_image_data = Image.load_from_file("path") #HACK Should capture image on original load and work from there, avoid reload file
		
	
func _on_clipboard_monitor_timer_timeout() -> void:
	if System.monitor_clipboard_for_images:
		paste()

func _on_file_reload_timer_timeout() -> void:
	if System.reload_image_enabled:
		reload_image()
