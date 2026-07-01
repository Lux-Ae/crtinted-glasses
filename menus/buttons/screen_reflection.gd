extends TextureRect

@export var screen_reflection_opacity: ResourceValue
@export var screen_reflection_stretch_mode: ResourceValue
@export var screen_reflection_toggle: ResourceValue
@export var screen_reflection_texture: ResourceTexture


func _ready() -> void:
	screen_reflection_opacity.link(self,"self_modulate:a")
	screen_reflection_toggle.link(self,"visible")
	screen_reflection_stretch_mode.link(self,"stretch_mode")
	screen_reflection_texture.link_texture(self,"texture")
#func setup_screen_reflection(texture):
	#screen_reflection.texture = texture
