extends Control

var galleries_loaded = false
#@onready var gallery_mode: CanvasLayer = %GalleryMode

#@onready var images: Control = $TabContainer/Images

const IMAGE_GALLERY = "uid://b0v7tlixpdo6b"
const SHADER_GALLERY = "uid://c7b6yu51ukd5m"
const WORLD_ENVIRONMENT_GALLERY = "uid://vs7dony83y4k"

#var image_gallery: Control
#var shader_gallery: Control
#var color_correction_gallery: Control

#var placeholders = [
	#image_gallery,
	#shader_gallery,
	#color_correction_gallery
#]


@onready var tab_container: TabContainer = $TabContainer

@onready var galleries = [
	#IMAGE_GALLERY,
	SHADER_GALLERY,
	WORLD_ENVIRONMENT_GALLERY,
]

func _ready() -> void:
	load_galleries()
	#visibility_changed.connect(load_galleries)
	#gallery_mode.visibility_changed.connect(load_galleries.call_deferred)
	#images.visibility_changed.connect(load_galleries)
	#visibility_changed.connect(create_threads)
	


func _process(delta: float) -> void:
	pass


func load_galleries():
	###A
	#await get_tree().create_timer(0.016).timeout
	await RenderingServer.frame_post_draw #HACK Hardcoded wait for faster initial load
	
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
		
	
