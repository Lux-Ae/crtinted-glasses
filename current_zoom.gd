extends Label


func update_zoom_display(zoom):
	zoom = str(zoom * 100).split(".")[0]
	text = zoom + "%"
