extends FlowContainer

var thumbnail_size = Vector2.ONE * 512
var scroll_bar_width = 32
var images_per_row = 3

var visibility_timer #TODO dont remove images immediately but also don't keep them always

var animate : Tween

var thread : Thread
#var cursor_highlight = ReferenceRect.new()
#var cursor_position = Rect2()

func _ready() -> void:
	thumbnail_size = (get_viewport().size / images_per_row ) - Vector2i(scroll_bar_width * 4,0)
	Signals.connect("open_request",_populate_grid)
	#get_parent().gui_input.connect(func(event):if event.is_action_pressed("ui_cancel"):get_parent().hide())
	#create_cursor_highlight() #FIXME Can't get parent onready yet, cursor anim dizziness, leave it to highlight each node

func _gui_input(event):
	if Input.is_action_just_pressed("increase_thumbnail_size"):
		images_per_row -= 1
		images_per_row = max(1,images_per_row)
		update_thumbnails()
	if Input.is_action_just_pressed("decrease_thumbnail_size"):
		images_per_row += 1
		images_per_row = min(32,images_per_row)
		update_thumbnails()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		get_parent().hide()

func update_thumbnails():
	thumbnail_size = (get_viewport().size / images_per_row ) - Vector2i(scroll_bar_width * 4,0)
	#animate_zoom()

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

func _clear():
	if get_child_count():
		for i in get_children():
			i.queue_free()

func _populate_grid(images):
	
	print("Populating Thumbnail Grid")
	_clear()
	#columns = floor(images.size() / thumbnail_size.x)
	#columns = min (6,images.size())
	thumbnail_size = (get_viewport().size / images_per_row ) - Vector2i(scroll_bar_width * 4,0)
	for i in images:
		var visibility_detector = VisibleOnScreenNotifier2D.new()
		visibility_detector.rect = Rect2(Vector2.ZERO,thumbnail_size * 3)
		var image = TextureButton.new()
		image.custom_minimum_size = thumbnail_size
		image.ignore_texture_size = true
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		#image.texture = System.image_to_texture(i)
		image.texture_normal = System.PLACEHOLDER
		image.pivot_offset = image.texture_normal.get_size() * 0.5

		#image.hide()
		
		
		#visibility_detector.screen_entered.connect(func():image.visible = true)
		#visibility_detector.screen_exited.connect(func():image.visible = false; print("/h/idden"))
		visibility_detector.screen_entered.connect(load_thumbnail.bind(image,i))
		visibility_detector.screen_exited.connect(func():image.texture_normal = System.PLACEHOLDER)
		#visibility_detector.screen_entered.connect(func():image.texture_normal = System.generate_thumbnail(System.load_image(i)))
		#
		image.add_child(visibility_detector)
		add_child(image)
		image.pressed.connect(image_selected.bind(image.get_index()))
		#image.mouse_entered.connect(update_cursor_highlight.bind(image))
		
func load_thumbnail(button,path):
	#System.wait_frame()
	thread = Thread.new()
	thread.start(_thread_function.bind(button,path))
	#button.texture_normal = System.image_to_texture(path)
	thread.wait_to_finish()
	

func image_selected(index):
	Signals.index_changed.emit(index)
	get_parent().visible = not get_parent().visible

#func create_cursor_highlight():
	#cursor_highlight.border_color = Color(0.969, 0.745, 0.0)
	#cursor_highlight.border_width = 8
	#cursor_highlight.editor_only = false
	#get_parent().get_parent().add_child(cursor_highlight)
	##cursor_highlight.set_as_top_level(true)
#
#func update_cursor_highlight(image):
	#cursor_highlight.size = image.get_size()
	#var tween = create_tween()
	#tween.set_ease(Tween.EASE_IN_OUT)
	#tween.set_trans(Tween.TRANS_QUINT)
	#tween.tween_property(cursor_highlight,"position",image.get_position(),0.1)
	##cursor_highlight.position = image_position
	##cursor_position = Rect2(image_size,image_position)
	##cursor_position = Rect2(get_global_mouse_position(),Vector2(128,128))
	#
#func _draw() -> void:
	#draw_rect(cursor_position,Color.ORANGE,false,8)


func _thread_function(button,path):
	var loaded_texture = System.image_to_texture(path)
	#Nodes in tree might need call deferred when threaded
	button.call_deferred("set_texture_normal",loaded_texture)
	
