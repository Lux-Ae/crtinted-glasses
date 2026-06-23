extends TextureRect

@export var screen_reflection_opacity: ResourceValue
@export var screen_reflection_stretch_mode: ResourceValue
@export var screen_reflection_toggle: ResourceValue


func _ready() -> void:
	screen_reflection_opacity.link(self,"self_modulate:a")
	screen_reflection_toggle.link(self,"visible")
	screen_reflection_stretch_mode.link(self,"stretch_mode")

#func setup_screen_reflection(texture):
	#screen_reflection.texture = texture
