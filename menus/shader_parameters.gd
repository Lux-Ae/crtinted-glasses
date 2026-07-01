extends FoldableContainer

#TODO Most probably needs resourcevalue.linked for each new control generated then it can modify UI and values across instances or something simpler is getting too complex

@export var target_material: ShaderMaterial
#static var preview_shader_material = ShaderMaterial.new()

@onready var parameters_container: VBoxContainer = %ParametersContainer

enum PARAMETER_TYPE {BOOL = 1, ENUM = 2, SLIDER = 3,VECTOR2 = 5, MAT2= 6,  VECTOR3 = 9, COLOR = 20,TEXTURE = 24} 

const RESET_SLIDER = preload("uid://by4ynt4pvs21k")
const IMPORT_TEXTURE_BUTTON = preload("uid://bwckx3fofvcqa")


var vector_data = Vector3(0,0,0)

#var current_shader = preload("uid://drg5vjtuoktn8")
@export var current_shader: Shader
@export var current_image: ResourceTexture

var parameters := []
var loaded_shader_parameters := {}
var current_shader_parameters := {}


func _ready() -> void:
	Signals.shader_changed.connect(setup_shader)
	Signals.save_shader_preset.connect(save_shader_preset)
	Signals.load_shader_preset.connect(load_shader_preset)
	
	#target_material.changed.connect(update_controls)
	list_shader_parameters() #For the default material

func setup_shader(new_shader):
	current_shader = new_shader
	target_material.shader = current_shader
	#prints("Path:",current_shader.resource_path)
	update_controls()

func update_controls():
	clear_parameter_controls()
	list_shader_parameters()
	#create_shader_preview()
	populate_shader_parameter_controls()
	#print(current_shader_parameters)

	
func list_shader_parameters():
	parameters = current_shader.get_shader_uniform_list()
	
	#for i in parameters:
		##prints("ParameterDataDict:", i)
		#printt("Parameter Name:",i.name)
		##printt("hint:",i.hint)
		##printt("hint_string:",i.hint_string)
		##parameters_container.material.get_shader_parameter(i.name)

func create_shader_preview():
	var shader_preview = ColorRect.new()
	#shader_preview.text = "Preview"
	shader_preview.custom_minimum_size.x = 32
	shader_preview.custom_minimum_size.y = 32
	
	target_material.set_shader(current_shader)
	shader_preview.material = target_material
	parameters_container.add_child(shader_preview) #TODO Maybe not needed here
	#print(shader_preview.material)
	#print(shader_preview.material.get_shader_parameter("size")) #???
	#prints("Shader name:",shader_preview.material.shader.resource_name)

func populate_shader_parameter_controls():
	if parameters.is_empty():
		var label = Label.new()
		label.text = "No Parameters can be adjusted"
		#label.mouse_filter = Control.MOUSE_FILTER_PASS
		parameters_container.add_child(label)
		return
		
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
				#button.button_pressed = false
				label_section.add_child(button)
				button.toggled.connect(parameter_changed.bind([i.name]))
				
				var default = RenderingServer.shader_get_parameter_default(current_shader.get_rid(), i.name)
				button.button_pressed = default
				
				var resource_value = ResourceValue.new()
				resource_value.value = default
				resource_value.link(button, "button_pressed")
				current_shader_parameters.get_or_add(i.name,resource_value)
				
				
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
					
				var default = RenderingServer.shader_get_parameter_default(current_shader.get_rid(), i.name)
				button.selected = default
				button.item_selected.connect(parameter_changed.bind([i.name]))
				
				var resource_value = ResourceValue.new()
				resource_value.value = default
				resource_value.changed.connect(button.select) #Does it work ok for enum?
				resource_value.link(button, "selected")
				current_shader_parameters.get_or_add(i.name,resource_value)
		
			PARAMETER_TYPE.SLIDER:
				#var separator = HSeparator.new()
				#separator.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				#label_section.add_child(separator)
				create_slider_parameter(i,parameter_section)

			PARAMETER_TYPE.VECTOR2:
				var container = HBoxContainer.new()
				parameter_section.add_child(container)
				
				create_vector_input_buttons(i,container,2)

			PARAMETER_TYPE.VECTOR3:
				var container = HBoxContainer.new()
				parameter_section.add_child(container)
				create_vector_input_buttons(i,container,3)
				
				
			PARAMETER_TYPE.COLOR:
				var button = ColorPickerButton.new()
				button.custom_minimum_size = Vector2.ONE * 32
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				button.focus_mode = Control.FOCUS_NONE
				#Set default value if found
				#button.color = Color.WHITE #Force this default
				#button.color = parameters_container.get_material().get_shader_parameter(str(i.name)) #Didn't work
				var default = RenderingServer.shader_get_parameter_default(current_shader.get_rid(), i.name)
				button.color = default
				
				var resource_value = ResourceValue.new()
				resource_value.value = default
				resource_value.link(button, "color")
				current_shader_parameters.get_or_add(i.name,resource_value)
				
				
				#parameter_section.add_child(button)
				label_section.add_child(button)
				button.color_changed.connect(parameter_changed.bind([i.name]))
				
			PARAMETER_TYPE.TEXTURE:
				#var button = OptionButton.new()
				#button.focus_mode = Control.FOCUS_NONE
				#button.add_item("Current Image")
				#button.add_item("Custom")
				#parameter_section.add_child(button)
				import_texture_button(i,parameter_section)
			
			PARAMETER_TYPE.MAT2:
				printt("type:",i.type,"Not implemented")
			_:
				printt("type:",i.type,"Not implemented")


func create_slider_parameter(i,parameter_section):
	#prints("slider info:", i, parameter_section)
	#var slider = HSlider.new()
	var slider = RESET_SLIDER.instantiate()
	#slider.focus_mode = Control.FOCUS_NONE
	#slider.mouse_filter = Control.MOUSE_FILTER_STOP
	if i.hint_string == "":
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.1
		slider.allow_lesser = true
		slider.allow_greater = true
	if not i.hint_string == "":
		var hint_values = i.hint_string.split_floats(",",false)
		slider.min_value = float(hint_values[0])
		slider.max_value = float(hint_values[1])
		if hint_values.size() > 2:
			slider.step = float(i.hint_string.split_floats(",",false)[2])
			
		else:
			slider.step = 1.0
			
	#printt("Parameter Slider: ",i.name)
	var default = RenderingServer.shader_get_parameter_default(current_shader.get_rid(), i.name)
	slider.value = default
	parameter_section.add_child(slider)
	
	#current_shader_parameters.get_or_add(slider, slider.value)
	var resource_value = ResourceValue.new()
	resource_value.value = default
	resource_value.link(slider, "value")
	current_shader_parameters.get_or_add(i.name,resource_value)

	
	var horizontal_labels = HBoxContainer.new()
	var min_label = Label.new()
	var max_label = Label.new()
	min_label.text = str(slider.min_value)
	max_label.text = str(slider.max_value)
	min_label.size_flags_horizontal =Control.SIZE_EXPAND_FILL
	max_label.size_flags_horizontal =Control.SIZE_EXPAND_FILL
	max_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	parameter_section.add_child(horizontal_labels)
	horizontal_labels.add_child(min_label)
	horizontal_labels.add_child(max_label)
	
	#For big spaced separation between sliders, maybe too much, moved separator to top section
	#Didn't look good back here
	var separator = HSeparator.new()
	parameter_section.add_child(separator)
	
	#slider.value_changed.connect(parameter_changed.bind([i.name,slider.value]))
	slider.value_changed.connect(parameter_changed.bind([i.name]))

func create_vector_input_buttons(i,container, axis_number):
	var default = RenderingServer.shader_get_parameter_default(current_shader.get_rid(), i.name)
	var resource_value = ResourceValue.new()
	if axis_number == 2:
		resource_value.value = Vector2(default)
	elif axis_number == 3:
		resource_value.value = Vector3(default)
	current_shader_parameters.get_or_add(i.name,resource_value)
	
	#prints("Current vector =",resource_value.value)
	for a in axis_number:
		var axis = SpinBox.new() #WARNING Doesn't allow removing focus easily
		axis.suffix = "pixels"
		axis.focus_mode = Control.FOCUS_NONE
		axis.select_all_on_focus = true
		#axis.get_line_edit().focus_mode =Control.FOCUS_NONE
		axis.allow_greater = true
		axis.size_flags_horizontal =Control.SIZE_EXPAND_FILL
	
		axis.step = 0.1
		
		#if i.hint_string == "":
			#axis.min_value = 0.0
			#axis.max_value = 1.0
			#axis.step = 0.1
			#axis.allow_lesser = true
			#axis.allow_greater = true
		#if not i.hint_string == "":
			#var hint_values = i.hint_string.split_floats(",",false)
			#axis.min_value = float(hint_values[0])
			#axis.max_value = float(hint_values[1])
			#if hint_values.size() > 2:
				#axis.step = float(i.hint_string.split_floats(",",false)[2])
			#else:
				#axis.step = 1.0
		#
		axis.value = default[a]

		
		resource_value.changed.connect(
			func(new_vector):
				axis.value = new_vector[a])

		container.add_child(axis)
		axis.value_changed.connect(vector_parameter_changed.bind(i.name,a))
		#DONE Focus removed after input in this func Spinxbox Issues reference, probably still missing edge case
		axis.get_line_edit().text_submitted.connect(func(_text_submit):axis.get_line_edit().release_focus())
	

func parameter_changed(value,parameter):
	#Signals.emit_signal("shader_parameter_changed",[data[0],data[1]])
	if parameter is String and parameter == "tex":
		target_material.set_shader_parameter("tex",current_image.texture)
		return
	if value is Texture2D:
		Signals.emit_signal("shader_parameter_changed",[parameter,value])
	elif value is String and not parameter == "tex":
		#if value == "":
			#Signals.emit_signal("shader_parameter_changed",[parameter, current_image.texture])
		#else:
		var load_from_string = System.image_to_texture(value) #TODO Something is reverting changes in saved presets
		Signals.emit_signal("shader_parameter_changed",[parameter,load_from_string])
	else:
		Signals.emit_signal("shader_parameter_changed",[parameter[0],value])
	
	#for i in parameters:
		#prints("Parameter:", i.name, "Value:", value)
		#prints("Parameters", i, "Value:", preview_shader_material.material.get_shader_parameter(i))
	
	
func vector_parameter_changed(value, parameter_name, changed_axis):
	match changed_axis:
		0:
			vector_data.x = value
		1:
			vector_data.y = value
		2:
			vector_data.z = value
	Signals.emit_signal("shader_parameter_changed",[parameter_name,vector_data])

func import_texture_button(parameter_data,parameter_section):
	var container = HBoxContainer.new()
	var label = Label.new()
	label.text = str("Import Image")
	label.size_flags_horizontal =Control.SIZE_EXPAND_FILL
	var button = IMPORT_TEXTURE_BUTTON.instantiate()
	#button.focus_mode = Control.FOCUS_NONE
	parameter_section.add_child(container)
	container.add_child(label)
	container.add_child(button)
	button.texture_imported.connect(parameter_changed.bind(parameter_data.name))
	
	#Needs Image path
	var resource_value = ResourceValue.new()
	resource_value.changed.connect(button.setup_texture)
	current_shader_parameters.get_or_add(parameter_data.name,resource_value)

func clear_parameter_controls():
	current_shader_parameters.clear()
	for i in parameters_container.get_children():
		i.queue_free()
	current_shader_parameters.clear()

func save_shader_preset(path):
	var save_preset_file = ConfigFile.new()
	save_preset_file.set_value("Shader", "shader_file", current_shader.resource_path)
	for i in parameters:
		if target_material.get_shader_parameter(i.name) is Texture:
			#save_preset_file.set_value("Parameters", i.name, target_material.get_shader_parameter(i.name).resource_path)
			save_preset_file.set_value("Parameters", i.name, target_material.get_shader_parameter(i.name).get_meta("path"))
			prints("Saved texture:", target_material.get_shader_parameter(i.name).resource_path)
			prints("Saved texture path:", target_material.get_shader_parameter(i.name).get_meta("path"))
		else:
			save_preset_file.set_value("Parameters", i.name, target_material.get_shader_parameter(i.name))
		#print("Parameter dict: " + i)
		print("Saving parameter: " + i.name)
	save_preset_file.save(path)

func load_shader_preset(path):
	var load_preset_file = ConfigFile.new()
	if not load_preset_file.load(path) == OK:
		Signals.new_notification.emit("Invalid preset file")
		return
	#target_material.material.shader.resource_path = load_preset.get_value("Shader", "shader_file")
	var shader_file_path = load_preset_file.get_value("Shader", "shader_file")
	var shader_file
	if "res://" in shader_file_path:
		shader_file = ResourceLoader.load(shader_file_path)
	else:
		shader_file = load(shader_file_path)
		
	Signals.shader_changed.emit(shader_file)
	
	
	for section in load_preset_file.get_section_keys("Parameters"):
		var parameter_value = load_preset_file.get_value("Parameters",section)
		printt("Set parameter:", section, parameter_value)
		if section in current_shader_parameters:
			if current_shader_parameters[section] is ResourceValue:
				current_shader_parameters[section].value = parameter_value
			#elif current_shader_parameters[section] is ResourceTexture:
				#current_shader_parameters[section].texture = parameter_value
		parameter_changed(parameter_value,section) #inverted and parameter name for some reason needed
		#OVERRIDE CURRENT PARAMETERS ON LOAD
	
		
	#prints("Parameter:", i.name, "Value:", value)
	#target_material.shader = shader_file
	#target_material.changed.emit()
		#shader_editor.uniform_cache[i] = uniform_cache.get_value("uniforms", i)
#
	#for i in shader_editor.uniform_cache:
		#shader_editor.load_uniform(i)
	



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

#func reconstruct_uniform_cache(path) -> void:
	#var config_file = ConfigFile.new()
	#config_file.load(path)
#
	#for i in config_file.get_section_keys("uniforms"):
		#uniform_cache[i] = config_file.get_value("uniforms", i)

#HACK Workaround https://github.com/godotengine/godot/issues/44454
static func get_shader_material_default_value(current_material: ShaderMaterial, param_name: StringName):
	var parameter_default = current_material.get_shader_parameter(param_name)
	if parameter_default == null:
		var shader : Shader = current_material.shader
		if shader != null:
			parameter_default = RenderingServer.shader_get_parameter_default(shader.get_rid(), param_name)
	return parameter_default
