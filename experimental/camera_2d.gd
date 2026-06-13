extends Camera2D

var canvas_size :Vector2
#@export var viewport :SubViewport
var drag_start_position :Vector2 = Vector2.ZERO
var drag_end_position :Vector2 = Vector2.ZERO
var center_position :Vector2
var zoom_multiplier = 2.0
var zoom_step = 0.25
var zoom_scroll_step = 0.1
var zoom_sensibility = 200
var rotation_sensibility = 200

var follow_window_toggle = false #Kinda nice for glass mode, but movement is choppy and camera focused is not where it should

func _ready() -> void:
	position += get_viewport().size*0.5
	Signals.connect("window_resized",center_camera)
	Signals.connect("reset_zoom",reset_zoom)
	Signals.fit_image_to_window.connect(fit_image)
	Signals.zoom_changed.connect(zoom_changed)
	#print(get_window().get_viewport().get_size().y)
	#print(get_viewport().get_size().y)

func _process(delta: float) -> void:
	if follow_window_toggle:
		follow_window()
		

	#print(1/zoom_multiplier)
	pass

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("zoom_reset",true):
		reset_zoom()
		
	if Input.is_action_just_pressed("center_camera",true):
		center_camera()
	
	if Input.is_action_just_pressed("position_reset",true):
		center_camera()
		
#func _input(event: InputEvent) -> void:

	#if event is InputEventScreenDrag and event.pressed:# and event.is_action_pressed("middleClick"):
		##position = event.position
		#Input.set_default_cursor_shape(Input.CURSOR_DRAG)
	#else:
		#Input.set_default_cursor_shape(Input.CURSOR_DRAG)
	
	if Input.is_key_pressed(KEY_F5):
		reset_zoom()
		reset_rotation()
		center_camera()
		
	
	if not Input.is_key_pressed(KEY_ALT):

		if Input.is_action_just_pressed("pan_camera",true):
			drag_start_position = get_global_mouse_position()
		if Input.is_action_pressed("pan_camera",true):
			var drag_end_position = drag_start_position - get_global_mouse_position()
			position += drag_end_position
			reset_smoothing()
	if event is InputEventPanGesture:
		position += event.delta
		
	if Input.is_key_pressed(KEY_ALT):
		if event is InputEventMouseMotion and Input.is_action_pressed("left_click"):
			rotation -= event.relative.y / rotation_sensibility
			
	if Input.is_action_just_pressed("rotate",true):
		rotation -= PI/4
		
	if Input.is_action_just_pressed("rotation_reset",true):
		reset_rotation()
			
	if event is InputEventMagnifyGesture:
		zoom = Vector2.ONE * event.factor *4
		
	if Input.is_action_just_pressed("zoom_in",true) and not Input.is_key_pressed(KEY_CTRL):
		#var t = create_tween()
		#t.set_trans(Tween.TRANS_EXPO)
		#t.tween_property(self,"zoom",zoom + Vector2.ONE * 0.5,.2)
		#zoom = clamp(zoom,Vector2(0.1,0.1),Vector2(36,36))
		#zoom += .1
		zoom_changed(zoom_multiplier + zoom_scroll_step)
		#Signals.emit_signal("zoom_changed",zoom_multiplier)
		#position = position.move_toward(get_global_mouse_position(),4) #/Zoom toward this position but its janky
		#position -= (get_global_mouse_position() - position)*0.01 #/Zoom toward this position but its janky
		
	if Input.is_action_just_pressed("zoom_out",true) and not Input.is_key_pressed(KEY_CTRL):
		#var t = create_tween()
		#t.set_trans(Tween.TRANS_EXPO)l
		#t.tween_property(self,"zoom",zoom - Vector2.ONE * 0.5,.2)
		#zoom = clamp(zoom,Vector2(0.1,0.1),Vector2(36,36))
		zoom_changed(zoom_multiplier - zoom_scroll_step)
		#position = position.move_toward(get_global_mouse_position(),4) #/Zoom toward this position but its janky
		
	
	
	if Input.is_action_just_pressed("zoom_minus",true):
		zoom_changed(zoom_multiplier - zoom_step)
	if Input.is_action_just_pressed("zoom_plus",true):
		zoom_changed(zoom_multiplier + zoom_step)

	#if event is InputEventMouseMotion and Input.is_action_pressed("pan_camera"):
		#wrap_mouse_borders(event) #FIXME Move mouse while grabing, but drag object still follows the warp
	
		
func zoom_changed(value: float) -> void:
	zoom_multiplier = value
	zoom_multiplier = clamp(zoom_multiplier,0.1,40)
	zoom = Vector2.ONE * zoom_multiplier
	Signals.update_zoom_display.emit(zoom_multiplier)
	

func center_camera():
	position = get_viewport().size * 0.5
	
func reset_zoom():
	zoom_multiplier = 1.0
	zoom = Vector2.ONE * zoom_multiplier
	Signals.update_zoom_display.emit(zoom_multiplier)

func fit_image(image_size,axis):
	match axis:
		0,1:
	#if axis <= 1:
			var ratio =  float(get_window().get_viewport().get_size()[axis]) /float(image_size[axis])
			zoom_changed(ratio)
		2:
			reset_zoom()
		3:
			pass
	#TODO Fit mode keep current

	
func reset_rotation():
	rotation = 0

#func _notification(what: int) -> void: #FIXME DOES NOTHING https://github.com/godotengine/godot/issues/79336#issuecomment-1631627181
	#if what == NOTIFICATION_WM_SIZE_CHANGED:
		#print("Window size changed")
		#position = get_viewport().size * 0.5


func canvas_resized(new_canvas_size :Vector2):
	canvas_size = new_canvas_size
	position =  canvas_size * 0.5

	
func wrap_mouse_borders(event):
	var window_size = get_window().size
	for axis in [0,1]:
		var wrap_position :Vector2 = event.position
		if event.position[axis] < 0:
			wrap_position[axis] = window_size[axis]
			DisplayServer.warp_mouse(wrap_position)
		elif event.position[axis] > window_size[axis]:
			wrap_position[axis] = 0
			DisplayServer.warp_mouse(wrap_position)
	
func follow_window():
	#position = get_window().position
	if get_window().mode == Window.MODE_WINDOWED:
		position = lerp(position,Vector2(get_window().position),0.8)
		#position -= get_window().size *0.5
