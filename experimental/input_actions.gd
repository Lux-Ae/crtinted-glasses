extends Node

@export var debug = false

func _ready() -> void:
	#if OS.has_feature("editor"): #Generate custom actions
		#build_actions_list()
	pass
	
func build_actions_list():
	var actions = InputMap.get_actions()
	#System.save_text(actions,"res://input_actions.txt")
	var action_list : String = ""
	var blacklist = []
	var filter = ["ui_"] #TODO
	for i in actions:
		if i in blacklist:
			pass#
		if i.begins_with("ui_") :
			pass#
		else:
			action_list += "	if Input.is_action_just_pressed(&\"%s\", true):" % i
			action_list += "\n"
			action_list += "		pass"
			action_list += "\n"
	System.save_text(action_list,"res://input_actions.txt")

func debug_input(event : InputEvent):
	if debug:
	#if OS.has_feature("editor") : #Generate
		Signals.new_notification.emit("Pressed %s" % event)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_type():
		debug_input(event)
		
	if Input.is_action_just_pressed(&"center_camera",true):
		pass
	if Input.is_action_just_pressed(&"zoom_in",true):
		pass
	if Input.is_action_just_pressed(&"zoom_out",true):
		pass
	if Input.is_action_just_pressed(&"zoom_reset",true):
		pass
	if Input.is_action_just_pressed(&"pan_camera",true):
		pass
	if Input.is_action_just_pressed(&"middle_click",true):
		pass
	if Input.is_action_just_pressed(&"quit",true):
		pass
	if Input.is_action_just_pressed(&"fullscreen_toggle",true):
		pass
	if Input.is_action_just_pressed(&"main_shader_toggle",true):
		pass
	if Input.is_action_just_pressed(&"hide_interface",true):
		pass
	if Input.is_action_just_pressed(&"rotation_reset",true):
		pass
	if Input.is_action_just_pressed(&"next_image",true):
		pass
	if Input.is_action_just_pressed(&"prev_image",true):
		pass
	if Input.is_action_just_pressed(&"left_click",true):
		pass
	if Input.is_action_just_pressed(&"zoom_minus",true):
		pass
	if Input.is_action_just_pressed(&"zoom_plus",true):
		pass
	if Input.is_action_just_pressed(&"screenshot",true):
		pass
	if Input.is_action_just_pressed(&"overlay_toggle",true):
		pass
	if Input.is_action_just_pressed(&"dot_matrix_toggle",true):
		pass
	if Input.is_action_just_pressed(&"bloom_toogle",true):
		pass
	if Input.is_action_just_pressed(&"adjustments_toggle",true):
		pass
	if Input.is_action_just_pressed(&"open_file",true):
		pass
	if Input.is_action_just_pressed(&"open_folder",true):
		pass
	if Input.is_action_just_pressed(&"gallery_view",true):
		pass
	if Input.is_action_just_pressed(&"increase_thumbnail_size",true):
		pass
	if Input.is_action_just_pressed(&"decrease_thumbnail_size",true):
		pass
	if Input.is_action_just_pressed(&"fit_image_toggle",true):
		pass
	if Input.is_action_just_pressed(&"flip_h",true):
		pass
	if Input.is_action_just_pressed(&"flip_v",true):
		pass
	if Input.is_action_just_pressed(&"rotate",true):
		pass
	if Input.is_action_just_pressed(&"parallax_toggle",true):
		pass
	if Input.is_action_just_pressed(&"position_reset",true):
		pass
	if Input.is_action_just_pressed(&"ghosting_toggle",true):
		pass
	if Input.is_action_just_pressed(&"scale_reset",true):
		pass
	if Input.is_action_just_pressed(&"scale_up",true):
		pass
	if Input.is_action_just_pressed(&"scale_down",true):
		pass
	if Input.is_action_just_pressed(&"capture_desktop_toggle",true):
		pass
	if Input.is_action_just_pressed(&"clipboard_paste",true):
		pass
	if Input.is_action_just_pressed(&"clipboard_copy",true):
		pass
	if Input.is_action_just_pressed(&"mouse_passthrough_toggle",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_1",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_2",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_3",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_4",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_5",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_6",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_7",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_8",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_9",true):
		pass
	if Input.is_action_just_pressed(&"shader_layer_hide_all",true):
		pass
	if Input.is_action_just_pressed(&"bezel_toggle",true):
		pass
	if Input.is_action_just_pressed(&"reset_slider",true):
		pass
	if Input.is_action_just_pressed(&"transparent_background_toggle",true):
		pass
	if Input.is_action_just_pressed(&"next_image_jump",true):
		pass
	if Input.is_action_just_pressed(&"prev_image_jump",true):
		pass
	if Input.is_action_just_pressed(&"settings_menu",true):
		pass
	if Input.is_action_just_pressed(&"always_on_top",true):
		pass
	if Input.is_action_just_pressed(&"pixel_downscale_viewport",true):
		pass
	if Input.is_action_just_pressed(&"next_shader",true):
		pass
	if Input.is_action_just_pressed(&"previous_shader",true):
		pass
	if Input.is_action_just_pressed(&"random_shader",true):
		pass
	if Input.is_action_just_pressed(&"obs_virtual_camera_toggle",true):
		pass
