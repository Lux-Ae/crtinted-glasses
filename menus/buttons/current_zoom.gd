extends Button


func update_zoom_display(zoom):
	zoom = str(zoom * 100).split(".")[0]
	text = zoom + "%"

func _pressed() -> void:
	Signals.reset_zoom.emit()
