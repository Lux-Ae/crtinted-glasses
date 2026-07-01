extends Node

#Window
signal window_resized

#File
signal open_request(paths)
signal new_file
signal file_opened(path)
signal file_saved
signal displaying_new_image(texture)
signal paste
signal copy


#Navigation
signal index_changed(index)

#Shaders
signal shader_changed(shader)
signal shader_parameter_changed(parameter,value)
signal material_changed(material)
signal save_shader_preset(path)
signal load_shader_preset(path)
signal screen_shader_added()
signal screen_shader_removed()
signal screen_shader_changed(shader)

#Overlays
signal grid_size_changed(grid_size)
signal grid_view_toggle(toggle)
signal snap_to_grid_toggle(toggle)


#Colors
signal active_color_changed(color)
signal active_gradient_changed(gradient)
signal active_gradientmap_changed(gradient)

#Image handling
signal image_scale_changed(scaling_factor)
signal texture_selected(image)
signal color_correction_texture_selected(texture)

#Bezel options
signal bezel_image_selected(texture)
signal bezel_screen_area_changed(position,width,height)


#Other sources
signal camera_feed_enabled(camera_Texture)


#Camera
signal reset_zoom
signal zoom_changed(zoom_multiplier)
signal update_zoom_display(zoom_multiplier)
signal fit_image_to_window(image_size)
signal focus_camera(focus_position)

#Dialogs
signal show_about
signal show_settings
signal gallery_toggle

#History undo redo
signal commit_history_action(action)

#Theme
signal theme_changed(theme)
signal bg_color_changed(color)

#Notifications
signal help_notification(notification)
signal new_notification(notification)
signal switch_toggle(toggle,parameter)

signal crt_notification(notification) #MAX 8 Characters
