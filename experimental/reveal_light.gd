extends PointLight2D

#Requires original image material set to light only

#func _unhandled_input(event: InputEvent) -> void:
	#if event is InputEventMouseMotion:
		#position = get_global_mouse_position()
		##position -= Vector2.ONE * 16 * -texture_scale
		#position.x -= 20 * -texture_scale
		#position.y += 32 * -texture_scale
