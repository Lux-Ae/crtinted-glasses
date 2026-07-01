extends Button

func _pressed() -> void:
	DisplayServer.clipboard_set("https://luxae.itch.io/lux-crtinted-glasses/purchase")
	Signals.new_notification.emit("Link copied to clipboard")
