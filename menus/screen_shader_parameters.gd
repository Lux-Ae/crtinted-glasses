extends FoldableContainer

@onready var parameters_container: VBoxContainer = %ParametersContainer
@export var can_be_removed :bool = true

#var shader : Shader
var current_shader = preload("uid://dtncbsdu5efct")
var parameters := []
enum PARAMETER_TYPE {BOOL = 1, ENUM = 2, SLIDER = 3,VECTOR2 = 5, VECTOR3 = 9, COLOR = 20,TEXTURE = 24}

const RESET_SLIDER = preload("uid://by4ynt4pvs21k")

var vector_data = Vector3(0,0,0)
@onready var remove_layer_button: Button = $VBoxContainer/ShadersMenu/RemoveShader

func _ready() -> void:
	#Signals.connect("screen_shader_changed",setup_shader)
	#Signals.connect("screen_shader_removed",queue_free)
	if not can_be_removed:
		remove_layer_button.queue_free()
