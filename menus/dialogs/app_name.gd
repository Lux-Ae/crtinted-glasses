extends Label

func _ready() -> void:
	text += ProjectSettings.get_setting("application/config/name")
	text += " "
	text += "v"
	text += str(ProjectSettings.get_setting("application/config/version"))
