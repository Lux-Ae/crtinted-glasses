extends Camera2D

var canvas_size :Vector2
#@export var viewport :SubViewport
var drag_start_position :Vector2 = Vector2.ZERO
var drag_end_position :Vector2 = Vector2.ZERO
var center_position :Vector2
var zoom_multiplier = 2.0
var zoom_sensibility = 200
var rotation_sensibility = 200



func _ready() -> void:
	position += get_viewport().size*0.5
	Signals.connect("window_resized",center_camera)
	Signals.connect("zoom_changed",_on_zoom_slider_value_changed)
	Signals.fit_vertically.connect(fit_image_vertically)
	#print(get_window().get_viewport().get_size().y)
	#print(get_viewport().get_size().y)

func _process(delta: float) -> void:
	#print(1/zoom_multiplier)
	pass

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("zoom_reset"):
		reset_zoom()
		
	if Input.is_action_just_pressed("center_camera"):
		center_camera()

#func _input(event: InputEvent) -> void:

	#if event is InputEventScreenDrag and event.pressed:# and event.is_action_pressed("middleClick"):
		##position = event.position
		#Input.set_default_cursor_shape(Input.CURSOR_DRAG)
	#else:
		#Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		
		
	if not Input.is_key_pressed(KEY_ALT):
		if Input.is_action_just_pressed("pan_camera"):
			drag_start_position = get_global_mouse_position()
		if Input.is_action_pressed("pan_camera"):
			var drag_end_position = drag_start_position - get_global_mouse_position()
			position += drag_end_position
			reset_smoothing()
	if event is InputEventPanGesture:
		position += event.delta
		
		
	#if Input.is_action_just_pressed("middleClick"):
		#start_drag_position = get_position() - 
	if Input.is_key_pressed(KEY_ALT):
		if event is InputEventMouseMotion and Input.is_action_pressed("left_click"):
			rotation -= event.relative.y / rotation_sensibility
			
	if Input.is_action_just_pressed("rotation_reset"):
		reset_rotation()
			
	if event is InputEventMagnifyGesture:
		zoom = Vector2.ONE * event.factor *4
		
	if Input.is_action_just_pressed("zoom_in"):
		#var t = create_tween()
		#t.set_trans(Tween.TRANS_EXPO)
		#t.tween_property(self,"zoom",zoom + Vector2.ONE * 0.5,.2)
		#zoom = clamp(zoom,Vector2(0.1,0.1),Vector2(36,36))
		#zoom += .1
		zoom_multiplier += 0.1
		zoom_multiplier = clamp(zoom_multiplier,0.1,36)
		zoom = Vector2.ONE * 1/zoom_multiplier
		Signals.emit_signal("zoom_changed",zoom_multiplier)
		#position = position.move_toward(get_global_mouse_position(),4) #/Zoom toward this position but its janky
		#position -= (get_global_mouse_position() - position)*0.01 #/Zoom toward this position but its janky
		
	if Input.is_action_just_pressed("zoom_out"):
		#var t = create_tween()
		#t.set_trans(Tween.TRANS_EXPO)l
		#t.tween_property(self,"zoom",zoom - Vector2.ONE * 0.5,.2)
		#zoom = clamp(zoom,Vector2(0.1,0.1),Vector2(36,36))
		zoom_multiplier -= 0.1
		zoom_multiplier = clamp(zoom_multiplier,0.1,36)
		zoom = Vector2.ONE * 1/zoom_multiplier
		Signals.emit_signal("zoom_changed",zoom_multiplier)
		#position = position.move_toward(get_global_mouse_position(),4) #/Zoom toward this position but its janky
		
	
	if Input.is_action_just_pressed("kp_minus"):
		zoom_multiplier -= 0.25
		zoom_multiplier = clamp(zoom_multiplier,0.1,36)
		zoom = Vector2.ONE * 1/zoom_multiplier
		Signals.emit_signal("zoom_changed",zoom_multiplier)
	if Input.is_action_just_pressed("kp_plus"):
		zoom_multiplier += 0.25
		zoom_multiplier = clamp(zoom_multiplier,0.1,36)
		zoom = Vector2.ONE * 1/zoom_multiplier
		Signals.emit_signal("zoom_changed",zoom_multiplier)
	
		
func _on_zoom_slider_value_changed(value: float) -> void:
	zoom_multiplier = value
	zoom = Vector2.ONE * 1/zoom_multiplier

func center_camera():
	position = get_viewport().size * 0.5
	
func reset_zoom():
	zoom_multiplier = 1.0
	zoom = Vector2(1,1)

func fit_image_vertically(image_height):
	var ratio = float(image_height) / float(get_window().get_viewport().get_size().y)
	zoom_multiplier = ratio
	zoom_multiplier = clamp(zoom_multiplier,0.1,36)
	zoom = Vector2.ONE * 1/zoom_multiplier
	
	
func reset_rotation():
	rotation = 0

#func _notification(what: int) -> void: #FIXME DOES NOTHING https://github.com/godotengine/godot/issues/79336#issuecomment-1631627181
	#if what == NOTIFICATION_WM_SIZE_CHANGED:
		#print("Window size changed")
		#position = get_viewport().size * 0.5


func canvas_resized(new_canvas_size :Vector2):
	canvas_size = new_canvas_size
	position =  canvas_size * 0.5
