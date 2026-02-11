extends SubViewportContainer

@onready var h_box_container: HBoxContainer = $SubViewport/HBoxContainer
@onready var v_box_container: VBoxContainer = $SubViewport/VBoxContainer


@onready var reflection_l: TextureRect = %ReflectionL
@onready var reflection_r: TextureRect = %ReflectionR
@onready var reflection_u: TextureRect = %ReflectionU
@onready var reflection_d: TextureRect = %ReflectionD

@onready var bezel_reflections = [reflection_l,reflection_r,reflection_u,reflection_d]

var bezel_offset_x = 128
var bezel_offset_y = 96



func _ready() -> void:
	Signals.displaying_new_image.connect(setup_bezel)

func setup_bezel(new_texture):
	for i in bezel_reflections:
		i.texture = new_texture
	h_box_container.set("theme_override_constants/separation",new_texture.get_width() - bezel_offset_x)
	v_box_container.set("theme_override_constants/separation",new_texture.get_height() - bezel_offset_y)
