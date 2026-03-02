extends Control


@onready var bezel_bg: TextureRect = %BezelBG
@onready var bezel_reflection_mask: TextureRect = %BezelReflectionMask

@onready var reflection_viewport: SubViewport = %ReflectionViewport
@onready var reflection_image: TextureRect = %ReflectionImage

#var reflection_visibility : bool = true : set = set_reflection_visibility

var reflection_visible: bool = true: set = set_reflection_visibility

const STRECH_MODE = [
	TextureRect.StretchMode.STRETCH_SCALE, 
	TextureRect.StretchMode.STRETCH_KEEP_ASPECT_COVERED,
	]

var stretch = STRECH_MODE[0] : set = set_bezel_stretch

var vfx 

func _ready() -> void:
	Signals.window_resized.connect(center_image)
	Signals.bezel_image_selected.connect(setup_bezel)
	vfx = reflection_viewport.world_3d.environment
	reflection_image.pivot_offset = get_viewport().size * 0.5

	
func setup_bezel(texture):
	bezel_bg.texture = texture
	bezel_reflection_mask.texture = texture
	
func set_bezel_stretch(mode):
	stretch = STRECH_MODE[mode]
	bezel_bg.stretch_mode = stretch
	bezel_reflection_mask.stretch_mode = stretch

func set_reflection_visibility(toggle: bool) -> void:
	reflection_visible = toggle
	bezel_reflection_mask.visible = reflection_visible

func _physics_process(_delta: float) -> void:
	if visible:
		reflection_image.texture = get_viewport().get_texture()

func center_image():
	reflection_image.pivot_offset = get_viewport().size * 0.5

#func advanced_adjustments():
	#vfx.glow.normalized = false
