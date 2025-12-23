extends Label

func _ready() -> void:
	print(ProjectSettings.get_setting("application/config/name"))
	printt("Version", ProjectSettings.get_setting("application/config/version"))
	tooltip_text = str(ProjectSettings.get_setting("application/config/version"))
