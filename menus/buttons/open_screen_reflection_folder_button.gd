extends Button


func _pressed() -> void:
	OS.shell_show_in_file_manager(System.user_data_dir+"screen_reflections")
