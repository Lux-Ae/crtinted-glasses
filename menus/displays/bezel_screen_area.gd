extends ColorRect

var fade_time = 2.0

var t = Tween

func _ready() -> void:
	Signals.bezel_screen_area_changed.connect(update_area)
	pivot_offset_ratio = Vector2(0.5,0.5)
	position = get_viewport().size * 0.5

func update_area(new_position,new_width,new_height):
	visible = true
	modulate.a = 1.0
	position = new_position
	size = Vector2(new_width,new_height)
	#fade_out()
	await get_tree().create_timer(0.8).timeout
	visible = true
#
#func fade_out():
	##await get_tree().create_timer(0.8).timeout
	##if not t:
		##t.kill()
	#t = create_tween()
	#t.set_ease(Tween.EASE_OUT)
	#t.tween_property(self,"modulate:a",0.0,1.5)
	#await t.finished
	#visible = false
