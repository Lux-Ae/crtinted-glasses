extends Control

@export var bezel_toggle: ResourceValue
@export var bezel_stretch_mode: ResourceValue
@export var bezel_reflection_toggle: ResourceValue


@onready var bezel_bg: TextureRect = %BezelBG
@onready var bezel_reflection_mask: TextureRect = %BezelReflectionMask

@onready var reflection_viewport: SubViewport = %ReflectionViewport
@onready var reflection_image: TextureRect = %ReflectionImage


@onready var reflection_u: TextureRect = %ReflectionU
@onready var reflection_d: TextureRect = %ReflectionD
@onready var reflection_l: TextureRect = %ReflectionL
@onready var reflection_r: TextureRect = %ReflectionR

@onready var reflections = [reflection_u,reflection_d,reflection_l,reflection_r]
#var reflection_visibility : bool = true : set = set_reflection_visibility

@onready var screen_reflection: TextureRect = %ScreenReflection


var reflection_visible: bool = true: set = set_reflection_visibility

var screen_rect_start = Vector2.ZERO
var screen_rect_end = Vector2.ZERO + Vector2(512,512)

const STRECH_MODE = [
	TextureRect.StretchMode.STRETCH_SCALE, 
	TextureRect.StretchMode.STRETCH_KEEP_ASPECT_COVERED,
	]
	

var vfx 

func _ready() -> void:
	setup_signals()
	
	vfx = reflection_viewport.world_3d.environment
	reflection_image.pivot_offset = get_viewport().size * 0.5
	
func setup_signals():
	Signals.window_resized.connect(center_image)
	Signals.bezel_image_selected.connect(setup_bezel)
	
	bezel_stretch_mode.link(bezel_bg, "stretch_mode") #New
	bezel_stretch_mode.link(bezel_reflection_mask,"stretch_mode")
	
	#HACK Testing resource based connections instead of editor signals for UI and value glue
	#Signals.screen_reflection_opacity_changed.connect(set_screen_reflection_opacity)
	#if screen_reflection_opacity: #HACK
	#if not filled  print("Setting resource not defined in editor export")

	
	
	
func setup_bezel(texture):
	bezel_bg.texture = texture
	bezel_reflection_mask.texture = texture


func set_reflection_visibility(toggle: bool) -> void:
	reflection_visible = toggle
	bezel_reflection_mask.visible = reflection_visible

func _physics_process(_delta: float) -> void:
	if visible:
		var screen_texture = get_viewport().get_texture()
		reflection_image.texture = screen_texture
		#Alt reflection method
		for i in reflections:
			i.texture = screen_texture

func center_image():
	reflection_image.pivot_offset = get_viewport().size * 0.5

#func advanced_adjustments():
	#vfx.glow.normalized = false
	

	
