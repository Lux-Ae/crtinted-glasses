extends SubViewportContainer

var color_correction_data : String : set = set_environment_texture
var color_correction_name = ""
var color_correction_texture :Texture
@export var thumbnail_size = 256 : set = set_img_size

@onready var sub_viewport: SubViewport = $SubViewport
@onready var image: TextureButton = $SubViewport/PreviewContainer/Image
@onready var gradient: TextureRect = $SubViewport/PreviewContainer/Gradient
@onready var environment_name: Label = $SubViewport/PreviewContainer/Name
@onready var preview_container: Control = $SubViewport/PreviewContainer

const default_environment = preload("uid://p4f0yjqhxeni")

func _ready() -> void:
	setup_vfx()
	Signals.displaying_new_image.connect(func(tex):image.texture_normal=tex)
	pass # Replace with function body.

func setup_vfx():
	var vfx = World3D.new()
	vfx.environment = default_environment.duplicate()
	vfx.environment.background_mode = Environment.BG_CANVAS
	#vfx.environment.glow_enabled = true ##
	vfx.environment.adjustment_enabled = true
	vfx.environment.adjustment_color_correction = color_correction_texture
	sub_viewport.world_3d = vfx

func set_img_size(new_size):
	thumbnail_size = new_size
	sub_viewport.custom_minimum_size = Vector2.ONE * thumbnail_size

func set_environment_texture(new_texture_path):
	environment_name.text = new_texture_path.get_file().get_basename()
	color_correction_texture = ResourceLoader.load(new_texture_path)
	gradient.texture = color_correction_texture
	sub_viewport.world_3d.environment.adjustment_color_correction = color_correction_texture

func _process(delta: float) -> void:
	pass


#func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	#preview_container.show()
#
#
#func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	#preview_container.hide()
