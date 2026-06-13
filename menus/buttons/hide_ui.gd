extends Button

func _ready() -> void:
	mouse_entered.connect(fade_out)

func _pressed() -> void:
	fade_out()

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("hide_interface"):
		fade_out()

func fade_out():
	var t = create_tween()
	t.set_trans(Tween.TRANS_EXPO)
	t.tween_property(self,"modulate:a",0.0,2).from(1.0)
