extends Node

#TODO Better image handling from loading to filtering

var engine_cli_arguments := []
var cli_arguments := []

var user_cache_dir = OS.get_cache_dir()
var user_data_dir = ProjectSettings.globalize_path("user://")

#var user_data_dir = OS.get_user_data_dir()

var root_window

const PLACEHOLDER = preload("res://resources/placeholders/ti-99-4a.png")


#Image handling
var current_image_data : Image
static var valid_formats =["png","jpeg","jpg","jfif","webp","svg","gif","bmp","tga"]

#Screen capture
var capture_desktop := false
var capture_screen_id = 0
var capture_desktop_scale = 1.0
#@onready var capture_desktop_image = Image.new()
#@onready var desktop_texture :ImageTexture = ImageTexture.new()
var capture_desktop_downscale_filtering = Image.INTERPOLATE_NEAREST
var capture_desktop_texture_filtering = Image.INTERPOLATE_NEAREST
var available_capture_screens
#var capture_thread : Thread

#Video Stream Capture
var capture_camera_feed := false

var monitor_clipboard_for_images := false
var clipboard_contents
var reload_image_enabled = false


var image_scaling_factor = 1.0
var image_interpolation = Image.INTERPOLATE_NEAREST

var allow_transparent_bg = false : set = set_transparent_background

var allow_mouse_passthrough := false: set = setup_mouse_passthrough

var view_fps = true

var prefix = "crtinted_glasses"

var average_frametime = 0

func _ready() -> void:
	#get_viewport().disable_3d = true 
	PLACEHOLDER.set_meta("path","Error: Could not load image")
	get_cli_arguments()
	root_window_resize_workaround()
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
	
	
func open_file(file):
	var license = Engine.get_copyright_info()
	var output = FileAccess.open("user://GodotEngineComponents.txt", FileAccess.WRITE)
	output.store_string(str(license))

#Timestamped with miliseconds
func generic_filename(extension : String ="dat"):
	var date = Time.get_datetime_string_from_system().validate_filename()
	var miliseconds = Time.get_ticks_msec()
	extension = extension
	return "%s_%s_%s.%s" % [date,miliseconds,prefix,extension]

func save_text(content, path : String):
	var file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(content)

func load_text(path):
	var file = FileAccess.open(path, FileAccess.READ)
	var content = file.get_as_text()
	return content

func is_dir(path:String): #HACK Simpler from is_dir from Dirclass
	if not path.get_extension():
		true
	else: false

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
				#print(path+"/"+file_name)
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
		current_image_data = Image.load_from_file(filepath)
		if current_image_data:
			return current_image_data
	else:
		return FAILED

static func image_to_texture(filepath :String):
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
					#return PLACEHOLDER
					#var texture = load_image_incorrect_extension_fallback(filepath)

#FAILED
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
	

static func resize_keep_aspect_ratio(img_size :Vector2, max_size:Vector2 = Vector2(128,128)):
	var ratio = min(max_size.x / img_size.x, max_size.y / img_size.y)
	return Vector2(img_size.x*ratio, img_size.y*ratio)
	
static func generate_thumbnail(image :Image) -> ImageTexture:#TODO Should be made before images is texture
	#var thumbnail_size = Vector2(64,64)
	var resize_dimensions = resize_keep_aspect_ratio(image.get_size())
	image.resize(resize_dimensions.x,resize_dimensions.y,Image.INTERPOLATE_LANCZOS)
	var thumbnail :ImageTexture= ImageTexture.create_from_image(image) #TODO Imagetexture already has set size override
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
	#Fails sometimes, probably data is the same size and doesn't update
	#Fails after some tries, could be better limited to has image
	#if not clipboard_contents == DisplayServer.clipboard_get():
	 
		clipboard_contents = DisplayServer.clipboard_get()
		if DisplayServer.clipboard_has_image():
			var clipboard = DisplayServer.clipboard_get_image()
			#clipboard.resize(clipboard.get_width()*0.5,clipboard.get_height()*0.5)
			var texture = ImageTexture.create_from_image(clipboard)
			return texture
		elif str(clipboard_contents).is_absolute_path():
			#print(clipboard_contents)
			var texture = image_to_texture(clipboard_contents)
			if texture:
				return texture
		#else:
			#return clipboard_contents
		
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
	#desktop_texture = ImageTexture.create_from_image(DisplayServer.screen_get_image(System.capture_screen_id))
	#capture_thread = Thread.new()
	#capture_thread.start(desktop_as_texture)

func desktop_as_texture() -> ImageTexture:
	var start_time = Time.get_ticks_msec()
	#var desktop_texture = ImageTexture.create_from_image(DisplayServer.screen_get_image(System.capture_screen_id))
	
	var desktop_capture : Image = DisplayServer.screen_get_image(System.capture_screen_id)
	current_image_data = desktop_capture
	
	#print(desktop_capture.get_format())
	var start_texture_time = Time.get_ticks_msec()
	
#prints("capture_time:",start_texture_time - start_time)
	desktop_capture.resize(desktop_capture.get_width() * capture_desktop_scale,desktop_capture.get_height()* capture_desktop_scale, capture_desktop_downscale_filtering)
	var desktop_texture := ImageTexture.create_from_image(desktop_capture)
	#desktop_texture.update(desktop_capture)
	
	var end_time = Time.get_ticks_msec()
	#prints("capture_to_texture:",end_time - start_texture_time)
	#prints("total_texture_time:",end_time - start_time)
	average_frametime = (average_frametime + (end_time - start_time) )/2
	
#prints("avg:", average_frametime)
	return desktop_texture
	
func capture_desktop_custom_command():
	var output = []
	var window_name = "root"
	if OS.has_feature("linux"):
		var exit_code = OS.execute("import", ["-window","root","-geometry","5%","PNG:-"], output)
		#var exit_code = OS.execute("import", ["-window","root","JPEG:-","|","xclip -sel clip -t image/jpeg"], output)
		#var exit_code = OS.execute("import", ["-window",window_name,"PNG:-"], output)
		#var exit_code = OS.execute("scrot", ["-u","--silent","-","|"], output)
		return output[0]
	else:
		return FAILED
		

	
func reload_image():
	pass
	
func downscale_image(image :Image, scale_factor : float):
	image.resize(image.get_width() * image_scaling_factor,image.get_height() * image_scaling_factor,image_interpolation)
	var texture = ImageTexture.create_from_image(image)
	return texture



func setup_mouse_passthrough(new_value : bool) -> void: #TEST Can't turn off once allowed
	allow_mouse_passthrough = new_value
	#print(allow_mouse_passthrough)
	get_window().set_flag(Window.FLAG_MOUSE_PASSTHROUGH, allow_mouse_passthrough)
	#print(get_window().get_flag(Window.FLAG_MOUSE_PASSTHROUGH))

		
func setup_camera_capture():
	if capture_camera_feed:
		pass
	pass

func run_custom_command(command,parameters : Array):
	command = ""
	parameters = []
	print(command,parameters)
	var output = []
	#var exit_code = OS.execute(command, parameters, output,)
	var exit_code = OS.execute_with_pipe(command, parameters, false)
	#return exit_code

func set_transparent_background(toggle):
	allow_transparent_bg = toggle
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_TRANSPARENT,allow_transparent_bg)
		#ProjectSettings.set_setting("display/window/per_pixel_transparency/allowed",toggled_on)
	ProjectSettings.set_setting("display/window/size/transparent",allow_transparent_bg)
	get_viewport().transparent_bg = allow_transparent_bg

func setup_transparent_window():
	#if System.cli_arguments and System.cli_arguments.has("--transparent"):
		#print("Transparent window enabled")
	if allow_transparent_bg:
		get_window().set_flag(Window.FLAG_TRANSPARENT,allow_transparent_bg) #FAIL Can't be set at runtime but it needs to
		#ProjectSettings.set_setting("display/window/per_pixel_transparency/allowed",true)
		ProjectSettings.set_setting("display/window/size/transparent",allow_transparent_bg)
		get_viewport().transparent_bg = allow_transparent_bg

func import_3d_texture_from_path(path,width = 33,height = 33,depth = 33):
	var import_data = load_image(path)
	var image_texture_3d = ImageTexture3D.new()
	image_texture_3d.create(Image.FORMAT_RGBA8,width,height,depth,false,import_data.data)
	return image_texture_3d
	
#func import_3d_texture_from_image(image_atlas,width = 33,height = 33,depth = 33):
func import_3d_texture_from_image(image_path : String, rows : int, columns : int):
	#print(image_path)
	var image_atlas = Image.load_from_file(image_path)
	var image_format = image_atlas.get_format()
	var image_atlas_size = image_atlas.get_size()
	var width = image_atlas_size.x / columns
	var height = image_atlas_size.y / rows

	var image_data := []
	var slice_size = Vector2i(width,height)
	var offset = Vector2i(0,0)
	for y in rows:
		for x in columns:
			offset.x = width * x
			offset.y = height * y
			var slice : Image = image_atlas.get_region(Rect2i(offset,slice_size))
			image_data.append(slice)

	var depth = image_data.size()
	var image_texture_3d = ImageTexture3D.new()
	#image_texture_3d.create(Image.FORMAT_RGBA8,width,height,depth,false,image_data)
	image_texture_3d.create(image_format,width,height,depth,false,image_data)
	#ResourceSaver.save(image_texture_3d,"res://"+generic_filename("res"),)
	return image_texture_3d

static func flatten_dictionary_values_only(dictionary):
	var values = []
	return values
static func flatten_dictionary_full_paths(dictionary):
	var paths = []
	return paths
static func get_dictionary_values_recursive(dictionary):
	for key in dictionary:
		if dictionary[key] is Dictionary:
			get_dictionary_values_recursive(dictionary[key])
		else:
			#print(dictionary[key])
			pass

#func button_drag_preview_from_icon():
	#var drag_preview = TextureRect.new()
	#drag_preview.custom_minimum_size = Vector2(64,64)
	#drag_preview.expand_mode =TextureRect.EXPAND_IGNORE_SIZE
	#drag_preview.stretch_mode =TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	#set_drag_preview(drag_preview)
	#if icon:
		#drag_preview.texture = icon
		#return icon
	#else:
		#drag_preview.texture = PLACEHOLDER
		#return PLACEHOLDER

#Converts any palette to a 1px texture strip
func palette_to_texture(palette :ColorPalette):
	var palette_strip = Image.new()
	palette_strip.create(palette.colors.size(),1,false,Image.FORMAT_RGB8)
	for i in palette.colors.size():
		palette_strip.set_pixel(i, 1,palette.colors[i])
	var texture = ImageTexture.create_from_image(palette_strip)
	return texture
