extends HSlider

@export var default_value := 1.0

var mouse_hover = false

func _ready() -> void:
	self.mouse_entered.connect(func():mouse_hover = true)
	self.mouse_exited.connect(func():mouse_hover = false)
	tooltip_text = "Right click to reset to default value"

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and mouse_hover:
		value = default_value
		value_changed.emit(value)

		
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_F5):
		value = default_value
		value_changed.emit(value)

func _draw() -> void:
	draw_string(get_theme_default_font(),Vector2(get_size().x - 40,-8),str(value),HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color(1,1,1,0.4),)
