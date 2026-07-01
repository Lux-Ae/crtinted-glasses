extends Button

@export var save_shader_preset: FileDialog

func _ready() -> void:
	save_shader_preset.file_selected.connect(Signals.save_shader_preset.emit)
	save_shader_preset.confirmed.connect(Signals.save_shader_preset.emit)

func _pressed() -> void:
	save_shader_preset.popup_centered()
