extends Control

var galleries_loaded = false
#@onready var gallery_mode: CanvasLayer = %GalleryMode

#@onready var images: Control = $TabContainer/Images
@onready var dock: Button = $MarginContainer/Buttons/Down
@onready var fullscreen: Button = $MarginContainer/Buttons/Full
@onready var close: Button = $MarginContainer/Buttons/Close

const IMAGE_GALLERY = "uid://b0v7tlixpdo6b"
const SHADER_GALLERY = "uid://c7b6yu51ukd5m"
const WORLD_ENVIRONMENT_GALLERY = "uid://vs7dony83y4k"
const BEZEL_GALLERY = "uid://csql8skrd22jb"
const SCREEN_REFLECTION_GALLERY = "uid://dn86vftroyhyv"

#var image_gallery: Control
#var shader_gallery: Control
#var color_correction_gallery: Control

#var placeholders = [
	#image_gallery,
	#shader_gallery,
	#color_correction_gallery
#]
@export var animated = false

@onready var tab_container: TabContainer = $TabContainer

@onready var galleries = [
	#IMAGE_GALLERY,
	SHADER_GALLERY,
	WORLD_ENVIRONMENT_GALLERY,
	BEZEL_GALLERY,
	SCREEN_REFLECTION_GALLERY,
]

func _ready() -> void:
	if animated:
		modulate.a = 0.0
	
	#load_galleries()
	
	#gallery_mode.visibility_changed.connect(load_galleries.call_deferred)
	#images.visibility_changed.connect(load_galleries)
	#visibility_changed.connect(create_threads)
	fullscreen.pressed.connect(func():anchors_preset=PRESET_FULL_RECT)
	dock.pressed.connect(func():anchors_preset=PRESET_BOTTOM_WIDE)
	close.pressed.connect(hide)
	
	visibility_changed.connect(load_galleries)
	visibility_changed.connect(animate_window)
	
	Signals.gallery_toggle.connect(func():visible = not visible)




func load_galleries():
	if galleries_loaded:
		return
	###A
	#await get_tree().create_timer(0.016).timeout
	#await RenderingServer.frame_post_draw #HACK Hardcoded wait for faster initial load
	
	if not galleries_loaded and visible:
		for i in galleries:
			ResourceLoader.load_threaded_request(i)
			var packed_scene =  ResourceLoader.load_threaded_get(i)
			var instance = packed_scene.instantiate()
			tab_container.add_child(instance)
			await RenderingServer.frame_post_draw #HACK Hardcoded wait for faster initial load
			
		galleries_loaded = true
	
	#B Scene placeholders
	#if not galleries_loaded and visible:
		##image_gallery = $TabContainer/Images.create_instance(true)
		##image_gallery.name = "Images"
		#await get_tree().create_timer(0.16).timeout
		#shader_gallery = $TabContainer/ShaderGallery.create_instance(true)
		#shader_gallery.name = "Shaders"
		#await get_tree().create_timer(0.16).timeout
		#color_correction_gallery = $TabContainer/ColorCorrectionGallery.create_instance(true)
		#color_correction_gallery.name = "ColorCorrection"
	#galleries_loaded = true
	

	
	
#func create_threads():
	#var tasks = WorkerThreadPool.add_group_task(load_galleries_threaded,galleries.size())
	#WorkerThreadPool.wait_for_group_task_completion(tasks)
	#galleries_loaded = true
	#
#func load_galleries_threaded(index):
	#if not galleries_loaded:
		#await ResourceLoader.load_threaded_request(galleries[index])
		#var packed_scene =  ResourceLoader.load_threaded_get(galleries[index])
		#var instance = packed_scene.instantiate()
		#tab_container.add_child.call_deferred(instance)
		
func animate_window():
	if animated:
		if visible:
			animate_fade_in()
		else:
			modulate.a = 0.0
			#offset_transform_scale = Vector2.ZERO
			#anim
		
func animate_fade_in():
	var t = create_tween()
	t.set_ease(Tween.EASE_OUT)
	#t.set_trans(Tween.TRANS_EXPO)
	t.set_trans(Tween.TRANS_CUBIC)
	t.set_parallel(true)
	t.tween_property(self,"modulate:a",1.0,0.2).from(0)
	#t.tween_property(self,"offset_transform_scale",Vector2.ONE,0.66)#.from(Vector2.ZERO)
	

#func animate_mouse_hover(image_node: Control):
	#var t = create_tween()
	#t.set_ease(Tween.EASE_OUT)
	#t.set_trans(Tween.TRANS_EXPO)
	#t.tween_property(image_node,"offset_transform_scale",Vector2(1.05,1.05),0.25).from_current()
#
#func animate_mouse_exit(image_node: Control):
	#var t = create_tween()
	#t.set_ease(Tween.EASE_OUT)
	#t.set_trans(Tween.TRANS_EXPO)
	#t.tween_property(image_node,"offset_transform_scale",Vector2(0.98,0.98),0.25).from_current()
