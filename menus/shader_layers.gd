extends FoldableContainer


const SHADER_PARAMETERS = preload("uid://cawhtmlk7ho08")

@onready var shader_layers: VBoxContainer = %ShaderLayers

func _ready() -> void:
	Signals.screen_shader_added.connect(add_shader_layer)
	
func add_shader_layer():
	var layer = SHADER_PARAMETERS.instantiate()
	shader_layers.add_child(layer)
