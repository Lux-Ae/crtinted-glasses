extends Button

func _pressed() -> void:
	Signals.screen_shader_added.emit()
