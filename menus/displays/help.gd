extends VBoxContainer

#TODO Might need status bar for quick help on each tool hover

var time = 6
func _ready() -> void:
	visibility_changed.connect(hide_again)
	hide_timed()

func hide_timed():
	await(get_tree().create_timer(time)).timeout
	var t = create_tween()
	t.tween_property(self,"modulate:a",0,2)
	
func hide_again():
	if visible:
		hide_timed()
