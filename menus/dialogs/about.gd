extends Window

func _ready() -> void:
	Signals.show_about.connect(popup_centered)
