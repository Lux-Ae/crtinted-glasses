extends FoldableContainer

@onready var parameters_container: VBoxContainer = %ParametersContainer
@export var can_be_removed :bool = true

#var shader : Shader
var current_shader = preload("uid://dtncbsdu5efct")
var parameters := []
enum PARAMETER_TYPE {BOOL = 1, ENUM = 2, SLIDER = 3,VECTOR2 = 5, VECTOR3 = 9, COLOR = 20,TEXTURE = 24}

const RESET_SLIDER = preload("uid://by4ynt4pvs21k")

var vector_data = Vector3(0,0,0)
@onready var remove_layer_button: Button = $VBoxContainer/ShadersMenu/RemoveShader

func _ready() -> void:
	Signals.connect("screen_shader_changed",setup_shader)
	Signals.connect("screen_shader_removed",queue_free)
	if not can_be_removed:
		remove_layer_button.queue_free()
		

func setup_shader(new_shader):
	if new_shader:
		current_shader = new_shader
		list_shader_parameters()
		populate_parameters_list()
	
func list_shader_parameters():
	parameters = current_shader.get_shader_uniform_list()
	#print(parameters)
	for i in parameters:
		print(i)
		printt(i.name)
		#printt("hint:",i.hint)
		#printt("hint_string:",i.hint_string)
		parameters_container.material.get_shader_parameter(i.name)

func populate_parameters_list():
	clear_list()
	var shader_sample = ColorRect.new()
	shader_sample.custom_minimum_size.x = 16
	shader_sample.custom_minimum_size.y = 24
	var shader_material = ShaderMaterial.new()
	shader_material.set_shader(current_shader)
	shader_sample.material = shader_material
	parameters_container.add_child(shader_sample)
	print(shader_sample.material)
	print(shader_sample.material.get_shader_parameter("size"))
	prints("Shader name:",shader_sample.material.shader.resource_name)
	
	if parameters.is_empty():
		var label = Label.new()
		label.text = "No Parameters can be adjusted"
		#label.mouse_filter = Control.MOUSE_FILTER_PASS
		parameters_container.add_child(label)
		return
	#Everything starts at min value or disabled
	for i in parameters:
		var parameter_section = VBoxContainer.new()
		var label_section = HBoxContainer.new()
		var label = Label.new()
		label.text = i.name.to_pascal_case()
		label.size_flags_horizontal =Control.SIZE_EXPAND_FILL
		parameters_container.add_child(parameter_section)
		parameter_section.add_child(label_section)
		label_section.add_child(label)
		match i.type:
			PARAMETER_TYPE.BOOL:
				var button = CheckButton.new()
				button.focus_mode = Control.FOCUS_NONE
				button.button_pressed = false
				label_section.add_child(button)
				button.toggled.connect(parameter_changed.bind([i.name]))
				
			PARAMETER_TYPE.ENUM:
				var button = OptionButton.new()
				button.focus_mode = Control.FOCUS_NONE
				var hint_parameters = i.hint_string.split(",",false)
				#prints("hint parameters",hint_parameters)
				if hint_parameters[0].is_valid_float() or hint_parameters[0].is_valid_int():
					create_slider_parameter(i,parameter_section)
				else:
					for p in hint_parameters:
						if ":" in p:
							printt(p,int(p.split(":",false)[1]))
							button.add_item(p,int(p.split(":",false)[1]))
						else:
							print(p)
							button.add_item(p)
					parameter_section.add_child(button)
				button.item_selected.connect(parameter_changed.bind([i.name]))
		
			PARAMETER_TYPE.SLIDER:
				create_slider_parameter(i,parameter_section)

			PARAMETER_TYPE.VECTOR2:
				var container = HBoxContainer.new()
				parameter_section.add_child(container)
				for axis in 2:
					create_vector_input_buttons(i,container,axis)

			PARAMETER_TYPE.VECTOR3:
				var container = HBoxContainer.new()
				parameter_section.add_child(container)
				for axis in 3:
					create_vector_input_buttons(i,container,axis)
				
				
			PARAMETER_TYPE.COLOR:
				var button = ColorPickerButton.new()
				button.focus_mode = Control.FOCUS_NONE
				button.custom_minimum_size = Vector2.ONE * 24
				button.focus_mode = Control.FOCUS_NONE
				#Set default value if found
				#button.color = Color.WHITE #Force this default
				if parameters_container.material.get_shader_parameter(str(i.name)):
					button.color = parameters_container.get_material().get_shader_parameter(str(i.name))
					
				parameter_section.add_child(button)
				button.color_changed.connect(parameter_changed.bind([i.name]))
				
			PARAMETER_TYPE.TEXTURE:
				var button = OptionButton.new()
				button.focus_mode = Control.FOCUS_NONE
				button.add_item("Current Image",0)
				button.add_item("Custom Image",1)
				parameter_section.add_child(button)
				button.item_selected.connect(open_image_dialog)
				#var button = Button.new()
				#button.focus_mode = Control.FOCUS_NONE
				#parameter_section.add_child(button)
				#button.pressed.connect(open_image_dialog)
				
			_:
				printt("type:",i.type,"Not implemented")



func create_slider_parameter(i,parameter_section):
	#var slider = HSlider.new()
	var slider = RESET_SLIDER.instantiate()
	slider.focus_mode = Control.FOCUS_NONE
	slider.min_value = float(i.hint_string.split_floats(",",false)[0])
	slider.max_value = float(i.hint_string.split_floats(",",false)[1])
	slider.step = float(i.hint_string.split_floats(",",false)[2])
	#Set default value if found
	#slider.value = float(i.hint_string.split_floats(",",false)[0]) #HACK Min value for everything to be safe, assuming high values can flash
	#slider.value = lerp(float(i.hint_string.split_floats(",",false)[0]) , float(i.hint_string.split_floats(",",false)[1]),0.5)
	printt(i.name)
	print(parameters_container.get_material().get_shader_parameter(i.name))
	if parameters_container.get_material().get_shader_parameter(i.name):
		printt("Default value:", parameters_container.get_material().get_shader_parameter(i.name))
		slider.value = parameters_container.get_material().get_shader_parameter(i.name)
	parameter_section.add_child(slider)

	
	var horizontal_labels = HBoxContainer.new()
	var min_label = Label.new()
	var max_label = Label.new()
	var separator = HSeparator.new()
	min_label.text = str(slider.min_value)
	max_label.text = str(slider.max_value)
	min_label.size_flags_horizontal =Control.SIZE_EXPAND_FILL
	max_label.size_flags_horizontal =Control.SIZE_EXPAND_FILL
	max_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	parameter_section.add_child(horizontal_labels)
	horizontal_labels.add_child(min_label)
	horizontal_labels.add_child(max_label)
	parameter_section.add_child(separator)
	#slider.value_changed.connect(parameter_changed.bind([i.name,slider.value]))
	slider.value_changed.connect(parameter_changed.bind([i.name]))

func create_vector_input_buttons(i,container, axis_number):
	var axis = SpinBox.new() #WARNING Doesn't allow removing focus
	axis.allow_greater = true
	axis.size_flags_horizontal =Control.SIZE_EXPAND_FILL
	axis.focus_mode = Control.FOCUS_NONE
	axis.set_suffix("pixels")
	container.add_child(axis)
	axis.value_changed.connect(vector_parameter_changed.bind([i.name,axis_number]))

func parameter_changed(value,parameter):
	#Signals.emit_signal("shader_parameter_changed",[data[0],data[1]])
	Signals.emit_signal("shader_parameter_changed",[parameter[0],value])

	
func vector_parameter_changed(value, parameter_data):
	prints(parameter_data)
	match parameter_data[1]:
		0:
			vector_data.x = value
		1:
			vector_data.y = value
		2:
			vector_data.z = value
	Signals.emit_signal("shader_parameter_changed",[parameter_data[0],vector_data])


func open_image_dialog(button_index):
	print(button_index)
	if button_index == 1:
		var popup = FileDialog.new()
		popup.popup_centered()
	

func save_preset():
	pass
	
func load_preset():
	pass



func clear_list():
	for i in parameters_container.get_children():
		i.queue_free()


	#
#func save_uniform_cache(path):
	#var uniform_cache = ConfigFile.new()
	#current_shader.set_value("shader", "shader", current_shader.resource_path)
	#for i in shader_editor.uniform_cache:
		#uniform_cache.set_value("uniforms", i, color_rect.material.get_shader_parameter(i))
		#print("Saving uniform: " + i)
	#uniform_cache.save(path)
#
#func load_uniform_cache(path):
	#var uniform_cache = ConfigFile.new()
	#if not uniform_cache.load(path) == OK:
		#print("Invaild cache file")
		#return
##
	#color_rect.material.shader.resource_path = uniform_cache.get_value("shader", "shader")
#
	#for i in uniform_cache.get_section_keys("uniforms"):
		#shader_editor.uniform_cache[i] = uniform_cache.get_value("uniforms", i)
#
	#for i in shader_editor.uniform_cache:
		#shader_editor.load_uniform(i)
#
#extends Panel
#
#@onready var color_rect = get_node("%ColorRect")
#@onready var vbox_container = $ScrollContainer/MarginContainer/VBoxContainer
#
#@export var property_silder : PackedScene
#@export var property_vector2 : PackedScene
#
#@onready var save_button = $ScrollContainer/MarginContainer/VBoxContainer/HBoxContainer/SavePreset
#@onready var load_button = $ScrollContainer/MarginContainer/VBoxContainer/HBoxContainer/LoadPreset
#@onready var save_preset_dialogue = get_node("%SavePreset")
#@onready var load_preset_dialogue = get_node("%LoadPreset")
#@onready var load_user_shader_folder = get_node("%LoadUserShaderFolder")
#
#@onready var shader_selector = get_node("%ShaderSelector")
#
#var uniform_cache = {}
#
#var shader_cache = {}
#
#
#func _ready():
	#list_shader_properties()
#
	#save_button.connect("pressed", Callable(self, "_save_preset_dialogue"))
	#load_button.connect("pressed", Callable(self, "_load_preset_dialogue"))
	#save_preset_dialogue.connect("file_selected", Callable(self, "_on_file_selected"))
	#load_preset_dialogue.connect("file_selected", Callable(self, "_load_preset"))
#
	#load_user_shader_folder.connect("pressed", Callable(self, "_load_user_shader_folder_in_file_manager"))
#
	#shader_selector.connect("item_selected", Callable(self, "load_new_shader"))
#
#func list_shader_properties():
	#print(color_rect.material.shader.get_shader_uniform_list())
	#for i in color_rect.material.shader.get_shader_uniform_list():
		##print(string_splitter(i.hint_string))
		#if i.type == 5:
			#var vector2 = property_vector2.instantiate()
			#vector2.get_node("HBoxContainer/Label").text = prettyify_names(i.name)
			#vector2.property = i.name
			#vector2.get_node("HBoxContainer/X").value = color_rect.material.get_shader_parameter(i.name)[0]
			#vector2.get_node("HBoxContainer/Y").value = color_rect.material.get_shader_parameter(i.name)[1]
#
			##vector2.get_node("HBoxContainer/HSlider").value = color_rect.material.get_shader_parameter(i.name)
			#vbox_container.add_child(vector2)
		#if i.type == 3:
			#var silder = property_silder.instantiate()
			#silder.get_node("HBoxContainer/Label").text = prettyify_names(i.name)
#
			#print(color_rect.material.get_shader_parameter(i.name))
			#if color_rect.material.get_shader_parameter(i.name) != null:
				#silder.get_node("HBoxContainer/HSlider").value = color_rect.material.get_shader_parameter(i.name)
			#else:
				#print("It's null, setting to 1")
				#silder.get_node("HBoxContainer/HSlider").value = 1
			#silder.get_node("HBoxContainer/HSlider").min_value = float(string_splitter(i.hint_string)[0])
			#silder.get_node("HBoxContainer/HSlider").max_value = float(string_splitter(i.hint_string)[1])
			#silder.property = i.name
			#vbox_container.add_child(silder)
#
			#uniform_cache[i.name] = i
		#else:
			#print("Ignoring.")
#
	##print("Cached:" + str(uniform_cache))
#
#func deload_shader_properties():
	#for i in vbox_container.get_children():
		#if i is PropertyEdit:
			#vbox_container.remove_child(i)
		#if i is PropertyVector2:
			#vbox_container.remove_child(i)
#
#func load_new_shader(index : int) -> void:
	#deload_shader_properties()
	#uniform_cache = {}
	#color_rect.material.shader = shader_cache[shader_selector.get_item_text(index)]
	#list_shader_properties()
#
#func load_new_shader_from_path(path : String) -> void:
	#deload_shader_properties()
	#uniform_cache = {}
	#color_rect.material.shader = load(path)
#
#func _load_user_shader_folder_in_file_manager() -> void:
	#OS.shell_open(ProjectSettings.globalize_path("user://shaders/"))
	#
#
#func load_uniform(key):
	#color_rect.material.set_shader_parameter(key, uniform_cache[key])
	#for i in vbox_container.get_children():
		#if i is PropertyEdit:
			#if i.property == key:
				#i.get_node("HBoxContainer/HSlider").value = uniform_cache[key]
		#if i is PropertyVector2:
			#if i.property == key:
				#i.get_node("HBoxContainer/X").value = uniform_cache[key][0]
				#i.get_node("HBoxContainer/Y").value = uniform_cache[key][1]
#
#func string_splitter(string : String):
	#return string.split(",", false)
#
#func prettyify_names(string : String):
	#var temp : String = string
	#temp = temp.replace("_", " ")
	#return temp[0].to_upper() + temp.substr(1)
#
#func _save_preset_dialogue():
	#save_preset_dialogue.popup_centered()
#
#func _load_preset_dialogue():
	#load_preset_dialogue.popup_centered()
#
#func _on_file_selected(path : String) -> void:
	#get_owner().save_uniform_cache(path)
#
#func _load_preset(path : String) -> void:
	#deload_shader_properties()
	#var config_file = ConfigFile.new()
	#var id_to_load = 0
	#config_file.load(path)
#
	#for i in shader_cache:
		#if shader_cache[i].resource_path == config_file.get_value("shader", "shader"):
			#print("Found shader: " + i)
			#id_to_load = shader_selector.get_item_index(id_to_load)
			#break
		#id_to_load += 1
#
	#color_rect.material.shader = shader_cache[shader_selector.get_item_text(id_to_load)]
#
	#list_shader_properties()
	#
	#for i in config_file.get_section_keys("uniforms"):
		#reconstruct_uniform_cache(path)
		#load_uniform(i)

##func _notification(what: int) -> void:
	##print("unused.")
	##if what == NOTIFICATION_WM_CLOSE_REQUEST:
		##print("Saving uniform cache...")
		##get_owner().save_uniform_cache()
#
#func reconstruct_uniform_cache(path) -> void:
#
	#var config_file = ConfigFile.new()
	#config_file.load(path)
#
	#for i in config_file.get_section_keys("uniforms"):
		#uniform_cache[i] = config_file.get_value("uniforms", i)
#
#func scan_for_shaders():
	#var bulit_in_shader_folder = "res://src/main/shaders/bulitin"
	#var custom_shaders_folder = "user://shaders"
	#var shader_id = 0
#
	#for i in DirAccess.get_files_at(bulit_in_shader_folder):
		#print(i)
		#shader_selector.add_item(i)
		#shader_cache[i] = load(bulit_in_shader_folder + "/" + i)
#
#
	#for i in DirAccess.get_files_at(custom_shaders_folder):
		#print(i)
		#shader_selector.add_item(i)
		#shader_cache[i] = load(custom_shaders_folder + "/" + i)
#
	#print("Loaded " + str(shader_id) + " Shaders.")
#
	#print(shader_cache)
