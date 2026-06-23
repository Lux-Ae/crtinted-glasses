extends TextureRect

#@export var listening_to_signal :String = ""


@export var parameter : ImageViewer.filters = ImageViewer.filters.CRT

const SWITCH_OFF = preload("res://resources/textures/switch_off.tres")
const SWITCH_ON = preload("res://resources/textures/switch_on.tres")

var status = [SWITCH_OFF,SWITCH_ON]


func _ready() -> void:
	Signals.switch_toggle.connect(flip_switch)

func flip_switch(toggle,signal_parameter):
	if parameter == signal_parameter:
		texture=status[int(toggle)]
