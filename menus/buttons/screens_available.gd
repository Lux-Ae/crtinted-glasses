extends OptionButton

func _ready() -> void:
	#max_value = System.available_capture_screens - 1
	for i in DisplayServer.get_screen_count():
		add_item("Screen %s" % i)
	tooltip_text = "Available screens: %s ID 0 is your main screen then ID 1,2,3... " % System.available_capture_screens 
