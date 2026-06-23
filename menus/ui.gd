extends CanvasLayer

#TODO Style guide, separators in or out of subsection or none at all
#TODO Nodes named as XXsection or remove suffix

@onready var about: AcceptDialog = %About

@onready var shaded_image: TextureRect = %ShadedImage
@onready var original_image: TextureRect = %OriginalImage



@onready var vfx: WorldEnvironment = %WorldEnvironment


@onready var help: Container = %Help
@onready var menu_side_panel: PanelContainer = %MainSidePanel
@onready var right_panel: PanelContainer = %RightPanel

@onready var filename_display: Label = %Filename
@onready var notifications: Label = %Notifications
@onready var switch_status: HBoxContainer = %SwitchStatus
@onready var parallax_settings: Container = %ParallaxSettings
@onready var ghosting_container: SubViewportContainer = %GhostingContainer
@onready var bezel_container: Control = %BezelContainer
@onready var navigation_panel: PanelContainer = %NavigationPanel


@onready var bottom_status_bar: HBoxContainer = %BottomStatusBar


@onready var open_files: FileDialog = %OpenFiles
@onready var open_folder: FileDialog = %OpenFolder
const OPEN_IMAGE = preload("uid://d2v1lk88msv5")


@onready var ghosting_toggle_button: CheckButton = %GhostingToggleButton

@onready var bloom_button: CheckButton = %BloomCheckButton
@onready var adjustments_button: CheckButton = %ColorCorrectionCheckButton
@onready var texture_filter_option_button: OptionButton = %TextureFilterOptionButton
@onready var mirroring_check_button: CheckButton = %MirroringCheckButton
@onready var color_correction_preview: TextureRect = %ColorCorrectionPreview


@onready var camera: Camera2D = %Camera2D

#--Theme--
@onready var theme_button: OptionButton = %ThemeButton
@onready var bg_color_button: ColorPickerButton = %BGColorPickerButton

#Minimap
@onready var minimap: SubViewportContainer = %Minimap
@onready var minimap_camera_border: ReferenceRect = %MinimapCameraBorder
@onready var minimap_preview: TextureRect = %Preview
#@onready var zoom_control:= %CurrentZoom


@onready var gallery_mode: CanvasLayer = %GalleryMode
@onready var gallery_bg: PanelContainer = %GalleryBG


@onready var file_reload_timer: Timer = %FileReloadTimer
@onready var clipboard_monitor_timer: Timer = %ClipboardMonitorTimer

@onready var theme_group = [menu_side_panel,right_panel,help,parallax_settings, gallery_bg,navigation_panel] #about dialog should be always readable
#@onready var hide_group = [settings,help,bottom_status_bar,notifications,switch_status,minimap] #parallax_settings not ready yet, right_panel
@onready var hide_group = [menu_side_panel,help,bottom_status_bar,switch_status,minimap,navigation_panel]  #parallax_settings not ready yet, right_panel skip notifications , gallery_mode,

#Subsections
@onready var desktop_capture: FoldableContainer = %DesktopCapture

@onready var mouse_passthrough_button: CheckButton = %MousePassthroughButton


func _ready() -> void:
	set_filetype_filters()
	#set_theme()
	Signals.shader_parameter_changed.connect(_on_shader_parameter_changed)
	hide_unsupported_features()
	

func set_filetype_filters():
	var filters = []
	for i in System.valid_formats:
		filters.append("*.%s" % i)
		open_files.filters = filters
		
func set_theme():
	_on_bg_color_picker_button_color_changed(Settings.bg_color)
	for i in theme_group:
		i.theme = load(Settings.theme_list[Settings.current_theme])
	Settings.save_settings() #FIXME Saves immediately after loading, should be only on changes


func hide_unsupported_features():
	if DisplayServer.get_name() == "Wayland":
		desktop_capture.hide()

func hide_ui():
	for i in hide_group:
		i.visible = not i.visible
	#menu_side_panel.theme = menu_side_panel.theme #HACK For bad resizing on hide show but didn't work


func apply_settings():
	pass

func _process(delta: float) -> void:
	if System.view_fps:
		get_window().title = "CRTinted Glasses " + "(%s FPS)" % Engine.get_frames_per_second()#,Engine.max_fps]
	minimap_camera_border.position = ( camera.position / 12.8 )#FIXME Needs to be dynamic, not random number
	minimap_camera_border.position -= ( get_window().size /12.8 ) *0.5
	minimap_preview.position = get_parent().position /12.8
	

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_F1):
		about.visible = true
	
	if Input.is_action_just_pressed("open_file",true):
		open_files.popup_centered()
		
	if Input.is_action_just_pressed("open_folder",true):
		open_folder.popup_centered()
		
	#if Input.is_key_pressed(KEY_TAB):
	if Input.is_action_just_pressed("hide_interface",true):
		hide_ui()

	if Input.is_action_just_pressed("bloom_toogle",true):
		bloom_button.button_pressed = not bloom_button.button_pressed
		if bloom_button.button_pressed:
			Signals.new_notification.emit("Bloom ON")
		else:
			Signals.new_notification.emit("Bloom OFF")
		Signals.switch_toggle.emit(bloom_button.button_pressed,ImageViewer.filters.BLOOM) #HACK
		
	if Input.is_action_just_pressed("adjustments_toggle",true):
		adjustments_button.button_pressed = not adjustments_button.button_pressed
		if adjustments_button.button_pressed:
			Signals.new_notification.emit("Color Correction and Adjustments ON")
		else:
			Signals.new_notification.emit("Color Correction and Adjustments OFF")
		Signals.switch_toggle.emit(adjustments_button.button_pressed,ImageViewer.filters.ADJUSTMENTS)

	if Input.is_action_just_pressed("ghosting_toggle",true):
		ghosting_container.visible = not ghosting_container.visible
		ghosting_setup()
	
	if Input.is_action_just_pressed("capture_desktop_toggle",true):
		System.capture_desktop = not System.capture_desktop
		mirroring_check_button.button_pressed = System.capture_desktop

		if System.capture_desktop:
			Signals.new_notification.emit("Mirroring Desktop %s" % System.capture_screen_id)
		else:
			Signals.new_notification.emit("Desktop Mirroring OFF")
	
	if Input.is_action_just_pressed("mouse_passthrough_toggle",true):
		System.allow_mouse_passthrough = not System.allow_mouse_passthrough
		mouse_passthrough_button.set_pressed_no_signal(System.allow_mouse_passthrough)
		if System.allow_mouse_passthrough:
			Signals.new_notification.emit("Mouse Passthrough Enabled")
		else:
			Signals.new_notification.emit("Mouse Passthrough Disabled")
	
	if Input.is_action_just_pressed("settings_menu",true):
		Signals.show_settings.emit()
	
	if Input.is_action_just_pressed("always_on_top",true):
		get_window().always_on_top = not get_window().always_on_top
		if get_window().always_on_top:
			Signals.new_notification.emit("Window Always on Top")
		else:
			Signals.new_notification.emit("Always on Top Disabled")
		
		
func ghosting_setup():
		ghosting_toggle_button.button_pressed = ghosting_container.visible
		if ghosting_container.visible:
			#camera.reset_zoom() #FIXME Might not be needed if scale is adjusted while ghosting is on, but using scale still is not optimal
			Signals.new_notification.emit("Ghosting/Burn-in ON")
		else:
			Signals.new_notification.emit("Ghosting/Burn-in OFF")
		Signals.switch_toggle.emit(ghosting_container.visible,ImageViewer.filters.GHOSTING)
		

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
	var shader
	if "res://" in Assets.shader_list[index]:
		shader = ResourceLoader.load(Assets.shader_list[index])
	else:
		shader = load(Assets.shader_list[index])
	if shader:
		shaded_image.get_material().set_shader(shader)
		Signals.shader_changed.emit(shader)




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





func _on_bg_color_picker_button_color_changed(color: Color) -> void:
	#ProjectSettings.set_setting("rendering/environment/defaults/default_clear_color",color)
	RenderingServer.set_default_clear_color(color)
	#ProjectSettings.set_setting("application/boot_splash/bg_color",color)


func _on_texture_filter_option_button_item_selected(index: int) -> void:
	var filter_button: OptionButton = texture_filter_option_button
	var filter = filter_button.get_item_id(index)
	original_image.texture_filter = filter
	shaded_image.texture_filter = filter


func _on_scale_x_slider_value_changed(value: float) -> void:
	shaded_image.scale.x = value
	original_image.scale.x = value
func _on_scale_y_slider_value_changed(value: float) -> void:
	shaded_image.scale.y = value
	original_image.scale.y = value


func _on_brightness_slider_value_changed(value: float) -> void:
	vfx.get_environment().adjustment_brightness = value
	
func _on_contrast_slider_value_changed(value: float) -> void:
	vfx.get_environment().adjustment_contrast = value

func _on_saturation_slider_value_changed(value: float) -> void:
	vfx.get_environment().adjustment_saturation = value


func _on_theme_button_item_selected(index: int) -> void:
	Settings.current_theme = index
	set_theme()


func _on_ghosting_persistence_slider_value_changed(value: float) -> void:
	ghosting_container.ghosting_persistence = value


func _on_ghosting_fade_out_slider_value_changed(value: float) -> void:
	ghosting_container.fade_time = value


func _on_ghosting_toggle_button_toggled(toggled_on: bool) -> void:
	ghosting_container.visible = toggled_on
	ghosting_setup()



func _on_files_pressed() -> void:
	open_files.popup_centered()
func _on_folder_pressed() -> void:
	open_folder.popup_centered()



func _on_color_correction_option_button_item_selected(index: int) -> void:
	var path = Assets.gradient_list[index]
	var color_correction_texture : Texture
	if "luts" in path.to_lower() and not "res://" in path.to_lower():
		color_correction_texture = System.import_3d_texture_from_image(path,8,8)
	else:
		color_correction_texture = load(Assets.gradient_list[index])
	vfx.environment.adjustment_color_correction = color_correction_texture
	if not color_correction_texture is Texture3D:
		color_correction_preview.show()
		color_correction_preview.texture = vfx.environment.adjustment_color_correction
	else:
		color_correction_preview.hide()


func _on_wobble_slider_value_changed(value: float) -> void:
	shaded_image.get_material().set_shader_parameter("wobble_strength",value)


func _on_tone_mapping_option_button_item_selected(index: int) -> void:
	vfx.environment.tonemap_mode = index


func _on_bloom_intensity_slider_value_changed(value: float) -> void:
	vfx.environment.glow_intensity = value


func _on_frame_skip_slider_value_changed(value: float) -> void:
	ghosting_container.frame_skip = value


func _on_frame_delay_slider_value_changed(value: float) -> void:
	ghosting_container.frame_delay = value


func _on_mirroring_check_button_toggled(toggled_on: bool) -> void:
	System.capture_desktop = toggled_on


func _on_screen_scale_slider_value_changed(value: float) -> void:
	System.capture_desktop_scale = value


func _on_transparent_bg_button_toggled(toggled_on: bool) -> void:
	System.allow_transparent_bg = toggled_on

func _on_opacity_slider_value_changed(value: float) -> void:
	get_parent().modulate.a = value


func _on_borderless_button_toggled(toggled_on: bool) -> void:
	Settings.borderless = toggled_on
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,Settings.borderless)


func _on_remember_settings_button_toggled(toggled_on: bool) -> void:
	Settings.remember_size_position = toggled_on


func _on_resolution_slider_value_changed(value: float) -> void:
	System.image_scaling_factor = value
	
	
func _on_exposure_slider_value_changed(value: float) -> void:
	vfx.environment.tonemap_exposure = value

#func _on_shader_parameter_changed(value,parameter):
func _on_shader_parameter_changed(data):
	shaded_image.get_material().set_shader_parameter(data[0],data[1])

func _on_desktop_downscale_filter_option_button_item_selected(index: int) -> void:
	System.capture_desktop_downscale_filtering = index

func _on_clipboard_monitor_button_toggled(toggled_on: bool) -> void:
	System.monitor_clipboard_for_images = toggled_on

func _on_file_monitor_button_toggled(toggled_on: bool) -> void:
	System.reload_image_enabled = toggled_on


func _on_clipboard_refresh_slider_value_changed(value: float) -> void:
	clipboard_monitor_timer.wait_time = value


func _on_file_reload_slider_value_changed(value: float) -> void:
	file_reload_timer.wait_time = value


func _on_mouse_passthrough_button_toggled(toggled_on: bool) -> void:
	System.allow_mouse_passthrough = toggled_on


func _on_video_stream_check_button_toggled(toggled_on: bool) -> void:
	System.capture_camera_feed = toggled_on


func _on_glass_mode_button_toggled(toggled_on: bool) -> void:
	#if OS.has_feature("windows") or OS.has_feature("macos"):
	get_window().set_flag(Window.FLAG_EXCLUDE_FROM_CAPTURE, toggled_on)


func _on_always_on_top_button_toggled(toggled_on: bool) -> void:
	get_window().set_flag(Window.FLAG_ALWAYS_ON_TOP, toggled_on)


func _on_fullscreen_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		get_window().set_mode(Window.MODE_FULLSCREEN)
	else:
		get_window().set_mode(Window.MODE_WINDOWED)


func _on_target_fps_slider_value_changed(value: float) -> void:
	Engine.max_fps = value


func _on_hide_ui_pressed() -> void:
	hide_ui()


func _on_screens_available_item_selected(index: int) -> void:
	System.capture_screen_id = index


func _on_engine_speed_slider_value_changed(value: float) -> void:
	Engine.time_scale = value


func _on_ui_scale_slider_value_changed(value: float) -> void:
	ProjectSettings.set_setting("display/window/stretch/scale",value)
	menu_side_panel.scale = Vector2.ONE * value
	


func _on_vsync_button_item_selected(index: int) -> void:
	DisplayServer.window_set_vsync_mode(index)


func _on_bezel_toggle_button_toggled(toggled_on: bool) -> void:
	bezel_container.visible = toggled_on


func _on_bezel_reflection_button_toggled(toggled_on: bool) -> void:
	bezel_container.reflection_visible = toggled_on

func _on_bezel_texture_button_pressed() -> void:
	#var dialog = OPEN_IMAGE.instantiate()
	#add_child(dialog)
	#dialog.popup_centered()
	#dialog.file_selected.connect()
	pass


func _on_screenshot_prefix_text_submitted(new_text: String) -> void:
	if new_text == "":
		System.prefix = "crtinted_glasses"
	else:
		System.prefix = new_text

func _on_hdr_check_button_toggled(toggled_on: bool) -> void:
	get_viewport().use_hdr_2d = toggled_on
	get_window().hdr_output_requested = toggled_on


func _on_help_button_pressed() -> void:
	about.popup_centered()


func _on_run_command_button_pressed() -> void:
	System.run_custom_command("flatpak",["run","com.obsproject.Studio"])
	print("Opening OBS")

func _on_white_reference_slider_value_changed(value: float) -> void:
	vfx.get_environment().tonemap_white = value
	vfx.get_environment().tonemap_agx_white = value


func _on_agx_contrast_slider_value_changed(value: float) -> void:
	vfx.get_environment().tonemap_agx_contrast = value


func _on_settings_button_pressed() -> void:
	Signals.show_settings.emit()
