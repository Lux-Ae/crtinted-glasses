extends SubViewportContainer

@export var color_correction_toggle: ResourceValue
@export var color_correction_texture: ResourceTexture

var color_correction_data : String : set = set_environment_texture
var color_correction_name = ""
var color_correction_preview_texture :Texture
@export var thumbnail_size = 256 : set = set_img_size

@onready var sub_viewport: SubViewport = $SubViewport
@onready var image: Button = $SubViewport/PreviewContainer/Image
@onready var gradient: TextureRect = $SubViewport/PreviewContainer/Gradient
@onready var environment_name: Label = $SubViewport/PreviewContainer/Name
@onready var preview_container: Control = $SubViewport/PreviewContainer

const default_environment = preload("uid://p4f0yjqhxeni")

var index = 0

@onready var vfx = World3D.new()

func _ready() -> void:
	setup_vfx()
	Signals.displaying_new_image.connect(func(tex):image.icon=tex)
	image.pressed.connect(Signals.color_correction_texture_selected.emit.bind(index))
	image.pressed.connect(func():color_correction_toggle.value=true)
	image.pressed.connect(func():color_correction_texture.texture=color_correction_preview_texture)


func setup_vfx():
	#var vfx = World3D.new()
	vfx.environment = default_environment.duplicate()
	vfx.environment.background_mode = Environment.BG_CANVAS
	#vfx.environment.glow_enabled = true ##
	vfx.environment.adjustment_enabled = true
	vfx.environment.adjustment_color_correction = color_correction_preview_texture
	sub_viewport.world_3d = vfx

func set_img_size(new_size):
	thumbnail_size = new_size
	sub_viewport.custom_minimum_size = Vector2.ONE * thumbnail_size

func set_environment_texture(new_texture_path):
	var thread_task = WorkerThreadPool.add_task(load_environment_threaded.bind(vfx.environment,new_texture_path))
	
	#environment_name.text = new_texture_path.get_file().get_basename()
	#if "res://" in new_texture_path:
		#color_correction_preview_texture = ResourceLoader.load(new_texture_path)
	#elif "luts" in new_texture_path:
		#color_correction_preview_texture = System.import_3d_texture_from_image(new_texture_path,8,8)
	#gradient.texture = color_correction_preview_texture
	#sub_viewport.world_3d.environment.adjustment_color_correction = color_correction_preview_texture

	

func load_environment_threaded(environment,path):
	environment_name.call_deferred("set_text", path.get_file().get_basename())
	if "res://" in path:
		color_correction_preview_texture = ResourceLoader.load(path)
	elif "luts" in path:
		color_correction_preview_texture = System.import_3d_texture_from_image(path,8,8)
	gradient.call_deferred("set_texture", color_correction_preview_texture)
	environment.call_deferred("set_adjustment_color_correction",color_correction_preview_texture)


#func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	#preview_container.show()
#
#
#func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	#preview_container.hide()
