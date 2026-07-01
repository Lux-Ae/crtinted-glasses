extends FlowContainer

#TODO Queue free is too slow when opening a second folder with many images so counts go first foldercount+second folder mismatching indexes
#@onready var search_button: OptionButton = %SearchButton #TODO Poor performance with as little as 3000k elements

@export var current_image: ResourceTexture
@export var hover_preview_image: ResourceTexture

@export var image_list: ResourceValue
@export var index: ResourceValue
var thumbnail_size = Vector2.ONE * 512
var scroll_bar_width = 32
var images_per_row = 3

var visibility_timer #TODO dont remove images immediately but also don't keep them always, currently unload when visibility rect is out of screen

var animate : Tween
var thread : Thread

func _ready() -> void:
	image_list.changed.connect(populate_grid_threaded)
	
	#Signals.connect("open_request",_populate_grid)
	#Signals.connect("open_request",_populate_grid_threaded)
	print("Starting gallery")
	#print(image_list.value)
	#image_list.changed.connect(image_list_relay) #HACK Signal changed is not calling, maybe func it needed to accep 1 parameter to not fail
	#get_parent().gui_input.connect(func(event):if event.is_action_pressed("ui_cancel"):get_parent().hide())
	#create_cursor_highlight() #FIXME Can't get parent onready yet, cursor anim dizziness, leave it to highlight each node
	
func image_list_relay(image_list):
	print("Image_list relay")
	#populate_grid_threaded()
	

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


func animate_zoom():
	if animate:
		animate.kill()
	animate = create_tween()
	animate.set_ease(Tween.EASE_OUT)
	animate.set_trans(Tween.TRANS_BACK)
	
	animate.set_parallel(true)
	for i in get_children():
		#animate.tween_property(i,"scale",thumbnail_size,1)
		animate.tween_property(i,"custom_minimum_size",Vector2.ONE * 1/images_per_row,0.3)

func clear():
	if get_child_count():
		for i in get_children():
			i.queue_free()

func populate_grid(images):
	print("Populating Thumbnail Grid")
	clear()
	#columns = floor(images.size() / thumbnail_size.x)
	#columns = min (6,images.size())
	thumbnail_size = (get_viewport().size / images_per_row ) - Vector2i(scroll_bar_width * 4,0)
	for i in images.size():
		var visibility_detector = VisibleOnScreenNotifier2D.new()
		visibility_detector.rect = Rect2(Vector2.ZERO,thumbnail_size * 8)
		var image_button = TextureButton.new()
		image_button.custom_minimum_size = thumbnail_size
		image_button.ignore_texture_size = true
		image_button.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		#image_button.texture = System.image_to_texture(i)
		image_button.texture_normal = System.PLACEHOLDER
		image_button.pivot_offset_ratio = Vector2(0.5,0.5)
		#visibility_detector.screen_entered.connect(load_thumbnail.bind(image_button,images[i])) #Current working
		visibility_detector.screen_entered.connect(create_thread.bind(image_button,images[i])) #Current working
		visibility_detector.screen_exited.connect(func():image_button.texture_normal = System.PLACEHOLDER) #Current working
		
		#visibility_detector.screen_entered.connect(func():image.texture_normal = System.generate_thumbnail(System.load_image(i)))

		image_button.add_child(visibility_detector)
		add_child(image_button)
		image_button.pressed.connect(image_selected.bind(i))

func populate_grid_threaded(image_list):
	prints("Gallery loading: ", image_list.size())
	clear()
	#populate_search_bar() #TODO Poor performance
	#columns = floor(images.size() / thumbnail_size.x)
	#columns = min (6,images.size())
	thumbnail_size = (get_viewport().size / images_per_row ) - Vector2i(scroll_bar_width * 4,0)

	var image_task = image_list
	var task_id = WorkerThreadPool.add_group_task(load_image_threaded, image_task.size())
	WorkerThreadPool.wait_for_group_task_completion(task_id) #Blocks game loop until completed, but safer
		
	#for i in image_list.size(): #Kinda dies when scrollbar goes fast
		#load_image_threaded(i)
		
func create_thread(button,path):
	#thread = Thread.new()
	#thread.start(_thread_function.bind(button,path))
	##button.texture_normal = System.image_to_texture(path)
	#thread.wait_to_finish()
	
	var task = WorkerThreadPool.add_task(load_texture.bind(button,path))
	#WorkerThreadPool.wait_for_task_completion(task)

func image_selected(new_index):
	index.value = new_index
	#Signals.index_changed.emit(index)


func load_texture(button,path):
	var loaded_texture = System.image_to_texture(path)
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

	#var image_button = TextureButton.new()
	#image_button.ignore_texture_size = true
	#image_button.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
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
	visibility_detector.screen_entered.connect(create_thread.bind(image_button,image_list.value[index]))
	
	#visibility_detector.screen_exited.connect(func():image_button.call_deferred("set_texture_normal",null))
	visibility_detector.screen_exited.connect(func():image_button.call_deferred("set_button_icon",null))
	image_button.pressed.connect(image_selected.bind(index)) #Known working with signals
	#image_button.pressed.connect(func(new_index):prints("index_button_pressed",index);index.value=index)
	#image_button.mouse_exited.connect(animate_mouse_exit)
	call_deferred("add_child",image_button)
	#image_button.texture_normal = System.image_to_texture(image_list[index])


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

#func populate_search_bar():
	#for i in image_list:
		#search_button.add_item(i.get_file())
