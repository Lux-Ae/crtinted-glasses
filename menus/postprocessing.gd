extends WorldEnvironment

@export var postprocessing_bg_mode: ResourceValue
@export var color_correction_toggle: ResourceValue
@export var tonemap_mode: ResourceEnum
@export var bloom_toggle: ResourceValue
@export var bloom_intensity: ResourceValue
@export var color_correction_texture: ResourceTexture
@export var canvas_max_layer: ResourceValue #0 only images 1 affects overlays

@export var default_environment: Environment

func _ready() -> void:
	postprocessing_bg_mode.changed.connect(postprocessing_toggle)
	tonemap_mode.link(default_environment,"tonemap_mode")
	bloom_toggle.link(default_environment,"glow_enabled")
	bloom_toggle.changed.connect(postprocessing_toggle)
	
	color_correction_toggle.link(default_environment,"adjustment_enabled")
	color_correction_toggle.changed.connect(postprocessing_toggle)
	color_correction_texture.link_texture(default_environment,"adjustment_color_correction")
	bloom_intensity.link(default_environment,"glow_intensity")
	
	canvas_max_layer.changed.connect(update_affected_layers)

func postprocessing_toggle(toggle:bool):
	if bloom_toggle.value or color_correction_toggle.value:
		default_environment.background_mode = Environment.BG_CANVAS
		update_affected_layers(canvas_max_layer.value)
	else:
		default_environment.background_mode = Environment.BG_CLEAR_COLOR

func update_affected_layers(max_layer):
	if default_environment.background_mode == Environment.BG_CANVAS:
		default_environment.background_canvas_max_layer = max_layer
