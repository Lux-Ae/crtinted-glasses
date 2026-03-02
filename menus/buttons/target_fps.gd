extends VBoxContainer

@onready var target_fps_slider: HSlider = $TargetFPSSlider

var refresh_rate = DisplayServer.screen_get_refresh_rate()

func _ready() -> void:
	target_fps_slider.max_value = refresh_rate
	target_fps_slider.value = refresh_rate
	target_fps_slider.default_value = refresh_rate
