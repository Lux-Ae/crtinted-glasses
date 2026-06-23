extends TextureRect

#FIXME Does not work mouse position when bezel overlay ON

@export var exit_tween_duration: float = 0.3

var mouse_hover : bool
var exit_tween : Tween

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	Signals.displaying_new_image.connect(func(new_texture):texture=new_texture)
	set_process_input(true)

#func _process(delta: float) -> void:
	#texture = get_viewport().get_texture()
	
func _input(event):
	if event is InputEventMouseMotion and mouse_hover:
		var mouse_position = event.position
		var relative_mouse_position = mouse_position - global_position
		
		#divide by scale to make indepenfdant of scale
		#subtract by size/2.0 to center the mouse pos
		var centred_mouse_postion = relative_mouse_position/scale - size/2.0
		
		material.set_shader_parameter("_mousePos", centred_mouse_postion)

func _on_mouse_entered():
	print("mouse enter")
	mouse_hover = true

func _on_mouse_exited():
	print("mouse exit")
	mouse_hover = false
	reset_perspective()
	
#go back to original state with ease out
func reset_perspective():
	if exit_tween and exit_tween.is_valid():
		exit_tween.kill()
	exit_tween = get_tree().create_tween()
	exit_tween.tween_property(material, "shader_parameter/_mousePos", Vector2.ZERO, exit_tween_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
