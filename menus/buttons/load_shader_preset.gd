extends Button

@export var open_shader_preset: FileDialog

func _ready() -> void:
	open_shader_preset.file_selected.connect(Signals.load_shader_preset.emit)
	open_shader_preset.confirmed.connect(Signals.load_shader_preset.emit)

func _process(delta: float) -> void:
	pass

func _pressed() -> void:
	open_shader_preset.popup_centered()
