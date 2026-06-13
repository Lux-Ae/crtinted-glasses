extends TextureRect

var crop = false
var texture_position = Vector2(-64,-64)
var crop_position = Vector2(264,64)
var texture_size = Vector2(64,64)
var crop_size = Vector2(64,64)


func _ready() -> void:
	Signals.shader_changed.connect(set_shader)

#func _unhandled_input(event: InputEvent) -> void:
	#if Input.is_action_just_pressed("hide_image"):
		#material = null

func set_shader(new_shader):
	material.shader = new_shader

func _draw() -> void:
	if crop:
	#For croping
		draw_texture_rect_region(texture,Rect2(texture_position,texture_size),Rect2(crop_position,crop_size))
	
	
	
func _unhandled_input(event: InputEvent) -> void:
	pass
	
