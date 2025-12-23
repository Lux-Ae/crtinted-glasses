extends SpinBox

func _ready() -> void:
	max_value = System.available_capture_screens - 1
	tooltip_text = "Available screens: %s ID 0 is your main screen then ID 1,2,3... " % System.available_capture_screens 
