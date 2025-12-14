extends CanvasLayer

@onready var about: AcceptDialog = %About

@onready var shaded_image: TextureRect = %ShadedImage
@onready var original_image: TextureRect = %OriginalImage



@onready var vfx: WorldEnvironment = %WorldEnvironment


@onready var help: Container = %Help
@onready var settings: Container = %Settings
@onready var filename_display: Label = %Filename
@onready var notifications: Label = %Notifications
@onready var switch_status: HBoxContainer = %SwitchStatus


@onready var open_files: FileDialog = %OpenFiles
@onready var open_folder: FileDialog = %OpenFolder



@onready var bloom_button: CheckButton = $Settings/ListAll/WorldEnvironmentSettings/Bloom/BloomCheckButton
@onready var adjustments_button: CheckButton = $Settings/ListAll/WorldEnvironmentSettings/ColorCorrection/ColorCorrectionCheckButton

func _ready() -> void:
	set_filetype_filters()
	
func set_filetype_filters():
	var filters = []
	for i in System.valid_formats:
		filters.append("*.%s" % i)
		open_files.filters = filters



		
func _unhandled_input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_F1):
		about.visible = true
	
	if Input.is_action_just_pressed("open_file"):
		open_files.popup_centered()
		
	if Input.is_action_just_pressed("open_folder"):
		open_folder.popup_centered()
		
	#if Input.is_key_pressed(KEY_TAB):
	if Input.is_action_just_pressed("hide_settings"):
		settings.visible = not settings.visible
		help.visible = not help.visible
		filename_display.visible = not filename_display.visible
		notifications.visible = not notifications.visible
		switch_status.visible = not switch_status.visible

	if Input.is_action_just_pressed("bloom_toogle"):
		bloom_button.button_pressed = not bloom_button.button_pressed
		if bloom_button.button_pressed:
			Signals.new_notification.emit("Bloom ON")
		else:
			Signals.new_notification.emit("Bloom OFF")
		Signals.switch_toggle.emit(bloom_button.button_pressed,ImageViewer.filters.BLOOM) #HACK
		
	if Input.is_action_just_pressed("adjustments_toggle"):
		adjustments_button.button_pressed = not adjustments_button.button_pressed
		if adjustments_button.button_pressed:
			Signals.new_notification.emit("Color Correction and Adjustments ON")
		else:
			Signals.new_notification.emit("Color Correction and Adjustments OFF")
		Signals.switch_toggle.emit(adjustments_button.button_pressed,ImageViewer.filters.ADJUSTMENTS)

func _on_scale_slider_value_changed(value: float) -> void:
	shaded_image.scale = Vector2.ONE * value
	original_image.scale = Vector2.ONE * value


func _on_bloom_check_button_toggled(toggled_on: bool) -> void:
	vfx.get_environment().glow_enabled = toggled_on
	disable_vfx()

func _on_color_correction_check_button_toggled(toggled_on: bool) -> void:
	vfx.get_environment().adjustment_enabled = toggled_on
	disable_vfx()

func disable_vfx():
	if vfx.get_environment().glow_enabled or vfx.get_environment().adjustment_enabled:
		vfx.get_environment().background_mode = Environment.BG_CANVAS
	else:
		vfx.get_environment().background_mode = Environment.BG_CLEAR_COLOR


func _on_shader_list_item_selected(index: int) -> void:
	#print(System.shader_list[index])
	var shader = ResourceLoader.load(System.shader_list[index])
	shaded_image.get_material().set_shader(shader)


#shaded_image.get_material().set_shader_parameter("tex",new_image)



func _on_option_item_selected(index: int) -> void:
	shaded_image.get_material().set_shader_parameter("mask_type",index)

func _on_lens_slider_value_changed(value: float) -> void:
	shaded_image.get_material().set_shader_parameter("curve",value)

func _on_sharpness_slider_value_changed(value: float) -> void:
	shaded_image.get_material().set_shader_parameter("sharpness",value)

func _on_color_offset_slider_value_changed(value: float) -> void:
	shaded_image.get_material().set_shader_parameter("color_offset",value)

func _on_shader_brightness_slider_value_changed(value: float) -> void:
	shaded_image.get_material().set_shader_parameter("brightness",value)

func _on_aspect_slider_value_changed(value: float) -> void:
	shaded_image.get_material().set_shader_parameter("aspect",value)

func _on_scanline_thickness_slider_value_changed(value: float) -> void:
	shaded_image.get_material().set_shader_parameter("min_scanline_thickness",value)


func _on_transparent_bg_toggled(toggled_on: bool) -> void:
	#ProjectSettings.set_setting("display/window/per_pixel_transparency/allowed",toggled_on)
	#ProjectSettings.set_setting("display/window/size/transparent",toggled_on)
	get_viewport().transparent_bg = toggled_on


func _on_bg_color_picker_button_color_changed(color: Color) -> void:
	#ProjectSettings.set_setting("rendering/environment/defaults/default_clear_color",color)
	RenderingServer.set_default_clear_color(color)
	#ProjectSettings.set_setting("application/boot_splash/bg_color",color)


func _on_texture_filter_option_button_item_selected(index: int) -> void:
	var filter_button: OptionButton = $Settings/ListAll/ImageProperties/HBoxContainer/TextureFilterOptionButton
	var filter = filter_button.get_item_id(index)
	original_image.texture_filter = filter
	shaded_image.texture_filter = filter


func _on_scale_x_slider_value_changed(value: float) -> void:
	shaded_image.scale.x = value
	#original_image.scale.x = value
func _on_scale_y_slider_value_changed(value: float) -> void:
	shaded_image.scale.y = value
	#original_image.scale.y = value


func _on_brightness_slider_value_changed(value: float) -> void:
	vfx.get_environment().adjustment_brightness = value
	
func _on_contrast_slider_value_changed(value: float) -> void:
	vfx.get_environment().adjustment_contrast = value

func _on_saturation_slider_value_changed(value: float) -> void:
	vfx.get_environment().adjustment_saturation = value


func _on_theme_button_item_selected(index: int) -> void:
	settings.theme = load(ThemeConfig.theme_list[index])
