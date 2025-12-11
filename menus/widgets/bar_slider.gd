extends ProgressBar

signal drag_started
signal drag_ongoing
signal drag_ended

@onready var property_label: Label = $HBoxContainer/Property
@onready var value_label: Label = $HBoxContainer/Value

var pressed = false

#FIXME Sensibility should be percentage of total bar regardles of range?
var drag_sensibility = 8
var drag_sensibility_modifier = 4
var scroll_sensibility = 128
var mouse_hover := false

func _ready():
	value_label.text = str(value)
	mouse_entered.connect(func():mouse_hover=true)
	mouse_exited.connect(func():mouse_hover=false)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and mouse_hover:
		if event.double_click:
			var input := LineEdit.new()
			add_child(input)
			input.size = size
			#input.position.y += size.y
			#show_percentage = false
			input.alignment = HORIZONTAL_ALIGNMENT_CENTER
			input.grab_focus()
			#input.custom_minimum_size.y =20
			input.caret_blink = true
			input.alignment = HORIZONTAL_ALIGNMENT_CENTER
			#input.placeholder_text = str(value)
			input.text_submitted.connect(input_value.bind(input))


	if Input.is_action_pressed("left_click") and mouse_hover:
		pressed = true
	if Input.is_action_just_released("left_click"):# and not mouse_hover:
		pressed = false
	#if pressed:
		#wrap_mouse_borders(event)
	if pressed:#mouse_hover:# and pressed:
		if event is InputEventScreenDrag:
			drag_started.emit()
			if Input.is_key_pressed(KEY_SHIFT):
				value += step * event.relative.x * drag_sensibility_modifier
				value_label.text = str(value)
				#value += step * event.relative.x * drag_sensibility_modifier
			else:
				value += step * event.relative.x * drag_sensibility
				value_label.text = str(value)
				#value += step * event.relative.x * drag_sensibility
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_WHEEL_UP):
			value += step * scroll_sensibility
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_WHEEL_DOWN):
			value -= step * scroll_sensibility

func wrap_mouse_borders(event):
	for axis in 2:
		var wrap_position :Vector2 = event.position
		if event.position[axis] < 0:
			wrap_position[axis] = size[axis]
			warp_mouse(wrap_position)
		elif event.position[axis] > size[axis]:
			wrap_position[axis] = 0
			warp_mouse(wrap_position)

func input_value(new_value :String, line_edit:LineEdit):
	if new_value.is_valid_float():
		value = float(new_value)
		value_label.text = new_value
		#line_edit.hide()
		#print("ok")
		line_edit.queue_free()
		#show_percentage = true
		#return OK
	else:
		#line_edit.clear()
		line_edit.queue_free()
		print("not ok")
		#return FAILED
