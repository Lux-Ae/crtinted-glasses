extends Button

func _pressed() -> void:
	Signals.paste.emit()

#func paste():
	#var clipboard = System.get_clipboard_contents()
	#if clipboard is Texture2D:
			#setup_image(clipboard)
