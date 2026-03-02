extends Button

func _pressed() -> void:
	#await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(System.user_data_dir+"/screenshots/"+System.generic_filename("png"))
	Signals.new_notification.emit("Screenshot Saved "+System.generic_filename("png"))
