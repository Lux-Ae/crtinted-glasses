extends Control

@export var dir_path : String = "" #TODO

@export var thumbnail_grid: FlowContainer
@export var screen_reflection_toggle: ResourceValue
@export var screen_reflection_texture: ResourceTexture
@export var bezel_toggle: ResourceValue


var thumbnail_size = Vector2.ONE * 512
var scroll_bar_width = 32
var images_per_row = 3

var visibility_timer #TODO dont remove images immediately but also don't keep them always, currently unload when visibility rect is out of screen

var animate : Tween

var image_list = []

func _ready() -> void:
	#image_list = Assets.bezel_list
	
	#Signals.connect("open_request",_populate_grid)
	#Signals.connect("open_request",_populate_grid_threaded)
	
	call_deferred("populate_grid_threaded",Assets.screen_reflection_list)

func window_size_changed():
	thumbnail_size = (get_viewport().size / images_per_row ) - Vector2i(scroll_bar_width * 4,0)

func _gui_input(event):
	if Input.is_action_just_pressed("increase_thumbnail_size"):
		images_per_row -= 1
		images_per_row = max(1,images_per_row)
		update_thumbnails()
	if Input.is_action_just_pressed("decrease_thumbnail_size"):
		images_per_row += 1
		images_per_row = min(32,images_per_row)
		update_thumbnails()

func update_thumbnails():
	thumbnail_size = (get_viewport().size / images_per_row ) - Vector2i(scroll_bar_width * 4,0)
	#animate_zoom()

func clear():
	if thumbnail_grid.get_child_count():
		for i in thumbnail_grid.get_children():
			i.queue_free()

func populate_grid_threaded(images):
	clear()
	image_list = images
	#columns = floor(images.size() / thumbnail_size.x)
	#columns = min (6,images.size())
	
	thumbnail_size = (get_viewport().size / images_per_row ) - Vector2i(scroll_bar_width * 4,0)

	var task_id = WorkerThreadPool.add_group_task(load_image_threaded, image_list.size())
	WorkerThreadPool.wait_for_group_task_completion(task_id) #Blocks game loop until completed, but safer

func create_thread(button,path):
	var task = WorkerThreadPool.add_task(load_texture.bind(button,path))
	#WorkerThreadPool.wait_for_task_completion(task)

func image_selected(button):
	var texture = button.get_button_icon()
	#print(texture.get_meta("path"))
	screen_reflection_texture.texture = texture
	bezel_toggle.value = true
	Signals.gallery_toggle.emit()

func image_hover(button):
	var texture = button.get_button_icon()
	if texture: # HACK In case it hovers over empty button and crashes, also kinda awkward when you open the menu again since hover does the thing
		screen_reflection_toggle.value = true
		bezel_toggle.value = true
		#print(texture.get_meta("path"))
		screen_reflection_texture.texture = texture

func load_texture(button,path):
	var loaded_texture
	if "res://" in path:
		loaded_texture = ResourceLoader.load(path)
	else:
		loaded_texture = System.image_to_texture(path)
	#var thumbnail = System.generate_thumbnail(loaded_texture.get_image())
	
	if loaded_texture:
		#button.call_deferred("set_texture_normal",loaded_texture)
		button.call_deferred("set_button_icon",loaded_texture)
		#button.call_deferred("set_text",path.get_file().get_basename())
		
		#call_deferred("animate_fade_in",button)
		
		#button.offset_transform_enabled = true
		#button.call_deferred("set_texture_normal",thumbnail)
	else:#Nodes in tree might need call deferred when threaded
		button.hide.call_deferred()


func load_image_threaded(index):
	var visibility_detector = VisibleOnScreenNotifier2D.new()
	visibility_detector.rect = Rect2(Vector2.ZERO,thumbnail_size * 8)

	var image_button = Button.new()
	image_button.custom_minimum_size = thumbnail_size
	image_button.expand_icon = true
	image_button.icon_alignment =HORIZONTAL_ALIGNMENT_CENTER
	image_button.theme_type_variation = "Card"
	#image_button.add_theme_constant_override("icon_max_width", thumbnail_size.x - 8)
	
	#Animation stuff
	image_button.offset_transform_enabled = true
	#image_button.modulate.a = 0.1 #Animate fade in
	image_button.offset_transform_scale = Vector2(0.98,0.98)
	image_button.mouse_entered.connect(animate_mouse_hover.bind(image_button))
	image_button.mouse_exited.connect(animate_mouse_exit.bind(image_button))
	
	image_button.pivot_offset_ratio = Vector2(0.5,0.5)
	image_button.call_deferred("add_child",visibility_detector)
	visibility_detector.screen_entered.connect(create_thread.bind(image_button,image_list[index]))
	
	visibility_detector.screen_exited.connect(func():image_button.call_deferred("set_button_icon",null))
	image_button.pressed.connect(image_selected.bind(image_button))
	image_button.mouse_entered.connect(image_hover.bind(image_button))
	thumbnail_grid.call_deferred("add_child",image_button)
	
	#print("loaded %s" % image_list[index])

func animate_fade_in(image_node: Control):
	var t = create_tween()
	t.set_ease(Tween.EASE_OUT)
	t.set_trans(Tween.TRANS_EXPO)
	t.tween_property(image_node,"modulate:a",1.0,0.33).from_current()

func animate_mouse_hover(image_node: Control):
	var t = create_tween()
	t.set_ease(Tween.EASE_OUT)
	t.set_trans(Tween.TRANS_EXPO)
	t.tween_property(image_node,"offset_transform_scale",Vector2(1.05,1.05),0.25).from_current()

func animate_mouse_exit(image_node: Control):
	var t = create_tween()
	t.set_ease(Tween.EASE_OUT)
	t.set_trans(Tween.TRANS_EXPO)
	t.tween_property(image_node,"offset_transform_scale",Vector2(0.98,0.98),0.25).from_current()

#func animate_button_press(image_node: Control):
	#var t = create_tween()
	#t.set_ease(Tween.EASE_OUT)
	#t.set_trans(Tween.TRANS_EXPO)
	#t.tween_property(image_node,"offset_transform_scale",Vector2(0.95,0.95),0.25).from_current()
