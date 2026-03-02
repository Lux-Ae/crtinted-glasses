extends BackBufferCopy

var notification_toggle = ["Disabled", "Enabled"]

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("shader_layer_hide_all"):
		hide()
		
	if Input.is_action_just_pressed("shader_layer_%s" % (get_index()+1)):
		visible = not visible
		Signals.new_notification.emit("Shader Overlay %s %s" % [(get_index()+1), notification_toggle[int(visible)]] )
	
	if Input.is_key_pressed(KEY_F5):
		hide()
