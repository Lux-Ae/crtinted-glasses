extends Button

func _pressed():
	OS.shell_show_in_file_manager(System.user_data_dir+"/"+"screenshots")
