extends Control

const SHADER_LAYER = preload("uid://ckt862jek23kt")

@onready var base_layer: ColorRect = %BaseLayer
@onready var layer_stack: Control = %LayerStack

func _ready() -> void:
	Signals.screen_shader_added.connect(add_layer)
	
func add_layer():
	var layer = SHADER_LAYER.instantiate()
	layer_stack.add_child(layer)

	
