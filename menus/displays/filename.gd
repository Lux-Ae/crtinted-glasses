extends Label

func _ready() -> void:
	Signals.file_opened.connect(file_opened)
	
func file_opened(path):
	text = path
