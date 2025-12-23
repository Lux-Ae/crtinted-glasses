extends Node

var engine_cli_arguments := []
var cli_arguments := []

var user_cache_dir = OS.get_cache_dir()
var user_data_dir = ProjectSettings.globalize_path("user://")

#var user_data_dir = OS.get_user_data_dir()
var shader_list = []
var gradient_list = []
var root_window

const PLACEHOLDER = preload("res://placeholders/ti-99-4a.png")


#Image handling
var valid_formats =["png","jpeg","jpg","jfif","webp","svg","gif","bmp","tga"]

#Screen capture
var capture_desktop := false
var capture_screen_selection = 0
var available_capture_screens

func _ready() -> void:
	PLACEHOLDER.set_meta("path","Error: Could not load image")
	get_cli_arguments()
	root_window_resize_workaround()
	list_shaders()
	list_gradients()
	var dir = DirAccess.open(user_data_dir)
	dir.make_dir("screenshots")
	screen_capture_setup()

func get_cli_arguments():
	engine_cli_arguments = OS.get_cmdline_args()
	cli_arguments= OS.get_cmdline_user_args()
	#if engine_cli_arguments.has("--fullscreen"):
		#get_window().mode = Window.MODE_FULLSCREEN
		#
	#if cli_arguments.has("--input"):
		#print(cli_arguments)
	#

func root_window_resize_workaround(): 
	$"/root".set_script(load("res://system/root_window_workaround.gd"))
	root_window = get_window()

func list_shaders():
	var default_shader = "res://resources/shaders/cc0_crt_luminance_custom.gdshader"
	shader_list.append(default_shader)
	var dir = DirAccess.open(user_data_dir)
	dir.make_dir("shaders")
	var shader_dir_list = list_dir_contents("res://resources/shaders")
	var external_shaders = list_dir_contents(user_data_dir+"/"+"shaders")
	shader_dir_list.append_array(external_shaders)
	for i in shader_dir_list:
		if i.get_extension() == "gdshader":
			shader_list.append(i)

func list_gradients():
	var default_gradient = "res://resources/gradients/warm.tres"
	gradient_list.append(default_gradient)
	var dir = DirAccess.open(user_data_dir)
	dir.make_dir("gradients")
	var built_in_gradients = ResourceLoader.list_directory("res://resources/gradients")
	var external_gradients = list_dir_contents(user_data_dir+"/"+"gradients")
	built_in_gradients.append_array(external_gradients)
	for i in built_in_gradients:
		#if i.get_extension() == "tres":
			gradient_list.append("res://resources/gradients/"+i)
	printt("Available color mappings:",gradient_list)
	
func open_file(file):
	var license = Engine.get_copyright_info()
	var output = FileAccess.open("user://GodotEngineComponents.txt", FileAccess.WRITE)
	output.store_string(str(license))

#Timestamped with miliseconds
func generic_filename(extension : String ="dat"):
	var date = Time.get_datetime_string_from_system().validate_filename()
	var miliseconds = Time.get_ticks_msec()
	var prefix = "crtinted_glasses"
	extension = extension
	return "%s_%s_%s.%s" % [date,miliseconds,prefix,extension]

func save_text(content, path : String):
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(content)

func load_text(path):
	var file = FileAccess.open(path, FileAccess.READ)
	var content = file.get_as_text()
	return content

#func is_dir(path): #Redundant
	#var dir :DirAccess
	#return dir.dir_exists_absolute(path)

func list_dir_contents(path):
	var dir = DirAccess.open(path)
	var dir_contents = []
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				print("Found directory: " + file_name)
			else:
				print("Found file: " + file_name)
				dir_contents.append(path+"/"+file_name)
				print(path+"/"+file_name)
			file_name = dir.get_next()
		return dir_contents
	else:
		print("An error occurred when trying to access the path.")

func list_dir_images(path):
	var dir = DirAccess.open(path)
	var dir_contents = []
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if dir.current_is_dir():
				#print("Found directory: " + file_name)
				#if recursive: list_dir_images(path) #TODO
				pass
			else:
				#print("Found file: " + file_name)
				if file_name.get_extension().to_lower() in valid_formats:
					dir_contents.append(path+"/"+file_name)
					#print(path+"/"+file_name)
			file_name = dir.get_next()
		return dir_contents
	else:
		print("An error occurred when trying to access the path.")


func load_image(filepath : String):
	var extension = filepath.get_extension().to_lower()
	if extension in valid_formats:
		var image = Image.load_from_file(filepath)
		return image
	else:
		return FAILED

func image_to_texture(filepath :String):
	var extension = filepath.get_extension().to_lower()
	if extension in valid_formats:
		match extension:
			"gif":
				var texture = GifManager.animated_texture_from_file(filepath)
				print("Finished gif conversion")
				if texture:
					texture.set_meta("path",filepath)
					return texture
				else:
					return PLACEHOLDER
			"svg":
				var image = Image.load_from_file(filepath)
				if image:
					image.resize_to_po2()
					var texture = ImageTexture.create_from_image(image)
					if texture:
						texture.set_meta("path",filepath)
						return texture
				else:
					return PLACEHOLDER
			_:
				var image = Image.load_from_file(filepath)
				if image:
					var texture = ImageTexture.create_from_image(image)
					if texture:
						texture.set_meta("path",filepath)
						return texture
				#else:
					#var texture = load_image_incorrect_extension_fallback(filepath)


func load_image_incorrect_extension_fallback(filepath): #TODO Brute forced, check first bytes to determine format instead
	var image_data = FileAccess.open(filepath,FileAccess.READ)
	var buffer = image_data.get_buffer(image_data.get_length())
	printt("image_data",image_data.get_length())
	var image = Image.new()
	var texture
	print("Trying to open as jpg")
	image.load_jpg_from_buffer(buffer)
	texture = ImageTexture.create_from_image(image)
	if texture:
		texture.set_meta("path",filepath)
		return texture
	#if not texture:
		#printt(filepath.get_file(),"Image can't be opened as jpeg")
	print("Trying to open as png")
	image.load_png_from_buffer(buffer)
	texture = ImageTexture.create_from_image(image)
	if texture:
		texture.set_meta("path",filepath)
		return texture
	#if not texture:
		#printt(filepath.get_file(),"Image can't be opened as png")
	print("Trying to open as webp")
	image.load_webp_from_buffer(buffer)
	texture = ImageTexture.create_from_image(image)
	#if not texture:
		#printt(filepath.get_file(),"Image can't be opened as png")
	if texture:
		texture.set_meta("path",filepath)
		return texture


	#var status = FAILED
	#while status != OK:
		#status = image.load_jpg_from_buffer(buffer)
		#status = image.load_png_from_buffer(buffer)
		#status = image.load_webp_from_buffer(buffer)
		#status = image.load_bmp_from_buffer(buffer)
		#status = image.load_tga_from_buffer(buffer)
		#status = image.load_svg_from_buffer(buffer)
		#status = image.load_ktx_from_buffer(buffer)
		#return FAILED


func get_image_pixels(image :Image):
	var pixels : = []
	var skip_step = 1 % 1
	var start = Time.get_ticks_msec()
	for x in image.get_size().x:
		for y in image.get_size().y:
			image.get_pixel(x,y)
	var end = Time.get_ticks_msec()
	prints(end - start, "msec to read all pixels")
	return pixels

func get_texture_pixels(texture:Texture):
	var pixels : = []
	var image = texture.get_image()
	for x in image.get_size().x:
		for y in image.get_size().y:
			image.get_pixel(x,y)
	return pixels
	

func resize_keep_aspect_ratio(img_size :Vector2, max_size:Vector2 = Vector2(96,96)):
	var ratio = min(max_size.x / img_size.x, max_size.y / img_size.y)
	return Vector2(img_size.x*ratio, img_size.y*ratio)
	
func generate_thumbnail(image :Image):
	#var thumbnail_size = Vector2(64,64)
	var resize_dimensions = resize_keep_aspect_ratio(image.get_size())
	image.resize(resize_dimensions.x,resize_dimensions.y,Image.INTERPOLATE_LANCZOS)
	var thumbnail :ImageTexture= ImageTexture.create_from_image(image)
	return thumbnail
	
#func on_files_dropped(files :PackedStringArray):
	#print(str(files.size()))
	#if files.size() > 1:
		#for i in range(files.size()):
			#var new_img = Sprite2D.new()
			#var image = Image.load_from_file(files[0])
			#var texture = ImageTexture.create_from_image(image)
			##texture.create_from_image(load())
			#new_img.texture = texture
			#add_child(new_img)
			#new_img.centered = true
			#new_img.position = get_local_mouse_position()
	#if files.size() == 1:
		#var new_img = Sprite2D.new()
		#var image = Image.load_from_file(files[0])
		#var texture = ImageTexture.create_from_image(image)
		##texture.create_from_image(load())
		#new_img.texture = texture
		#add_child(new_img)
		#new_img.centered = true
		#new_img.position = get_local_mouse_position()
	#pass


func get_clipboard_contents():
	var clipboard_contents = DisplayServer.clipboard_get()
	if DisplayServer.clipboard_has_image():
		var clipboard = DisplayServer.clipboard_get_image()
		var texture = ImageTexture.create_from_image(clipboard)
		return texture
	elif str(clipboard_contents).is_absolute_path():
		print(clipboard_contents)
		var texture = image_to_texture(clipboard_contents)
		return texture
	else:
		return clipboard_contents
		
func copy_to_clipboard(content_path):
	DisplayServer.clipboard_set(content_path)

func wait_frame():
		await RenderingServer.frame_post_draw
		#await get_tree().process_frame #GODOT3

func wait(time :float = 1.0):
	await get_tree().create_timer(time).timeout

func sample_mouse_color():
	return DisplayServer.screen_get_pixel(DisplayServer.mouse_get_position())


func load_font(font_resource :SystemFont,font_family):
	font_resource.font_names = [font_family]


func cache_texture(texture,texture_name):
	var cache_filename = Time.get_date_string_from_system()+Time.get_time_string_from_system()
	cache_filename = name.validate_filename()
	ResourceSaver.save(texture,user_cache_dir+"/"+cache_filename+".texturecache",0)

func print_working_directory():
	var output = []
	if OS.has_feature("windows"):
		OS.execute("CMD.exe", ["/C", "echo %cd%"], output)
		return output[0].strip_escapes()
	elif OS.has_feature("linux"):
		var exit_code = OS.execute("realpath", ["."], output)
		return output[0].strip_escapes()

func get_absolute_path(path :String):  #TODO open forlder cli
	var output = []
	#if path.is_relative_path() or path.is_absolute_path():
	if OS.has_feature("linux"):
		var exit_code = OS.execute("realpath", [str(path)], output)
		return output[0].strip_escapes()
	else:
		return FAILED
		
	
func screen_capture_setup():
	available_capture_screens = DisplayServer.get_screen_count()
	printt("Available screens", available_capture_screens)
	#for i in available_capture_screens:
	printt("Current Screen ID: ", DisplayServer.window_get_current_screen())
		
