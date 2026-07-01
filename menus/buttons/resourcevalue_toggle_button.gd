extends CheckButton

@export var setting_toggle : ResourceValue

func _ready() -> void:
	setting_toggle.changed.connect(set_pressed_no_signal)
	
func _toggled(toggled_on: bool) -> void:
	setting_toggle.value = toggled_on
