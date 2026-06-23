extends HSlider

@export var display_value := true
@export var default_value := 1.0
@export var setting_value : ResourceValue

var mouse_hover = false


func _ready() -> void:
	#HACK Testing resource based values instead of signals as glue
	if setting_value:
		setting_value.changed.connect(func(value):set_value_no_signal(value))
		value_changed.connect(func(new_value):setting_value.value=new_value)

	#self.mouse_entered.connect(func():mouse_hover = true) #Error on instances
	self.mouse_entered.connect(mouse_hover_enter)
	#self.drag_ended.connect(resize_range)
	#self.mouse_exited.connect(func():mouse_hover = false) #Error on instances
	self.mouse_exited.connect(mouse_hover_exit)
	#mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = "Right click to reset to default value"
	default_value = value
	
	
#func _gui_input(event: InputEvent) -> void:
	#if event is InputEventMouseButton:
		#if event.button_index in [4,5]:
			#accept_event()
			#

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and mouse_hover:
		#if InputEventMouseButton.button_index == 2:
		if Input.is_action_just_pressed("reset_slider"):
			value = default_value
			value_changed.emit(value)
			if setting_value:
				setting_value.value = value
		
		if event.double_click:
			var input := LineEdit.new()
			add_child(input)
			#input.size.x = size.x * 0.2
			input.size.y = size.y
			#input.position.x = size.x + 8
			#input.position.y = global_position.y - 12
			input.size.x = size.x * 0.3
			input.position.x = size.x
			input.position.y = global_position.y  -4
			input.alignment = HORIZONTAL_ALIGNMENT_CENTER
			input.grab_focus()
			input.set_as_top_level(true)
			input.caret_blink = true
			input.alignment = HORIZONTAL_ALIGNMENT_CENTER
			input.text_submitted.connect(input_value.bind(input))
			input.focus_exited.connect(clear_input_field.bind(input))
			input.gui_input.connect(func(event):if event.is_action_pressed("ui_cancel"):input.queue_free())

		
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_F5):
		value = default_value
		value_changed.emit(value)

func _draw() -> void:
	if display_value:
		draw_string(get_theme_default_font(),Vector2(get_size().x - 40,-8),str(value),HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color(1,1,1,0.4),)
	#draw_string(get_theme_default_font(),Vector2(get_size().x - 40,-8),str(value),HORIZONTAL_ALIGNMENT_LEFT,-1,16,get_theme_color("font_color"),)

func mouse_hover_enter():
	mouse_hover = true
	
func mouse_hover_exit():
	mouse_hover = false


func input_value(new_value :String, line_edit:LineEdit):
	if new_value.is_valid_float():
		value = float(new_value)
		line_edit.queue_free()
	else:
		line_edit.queue_free()

func clear_input_field(line_edit:LineEdit):
	if not line_edit.has_focus():
		line_edit.queue_free()

#func resize_range(_value_changed):
	#if value == max_value:
		#max_value += step * 10
