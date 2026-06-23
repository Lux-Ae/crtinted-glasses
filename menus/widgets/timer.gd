extends Control

var timer
var time_scale = 1.0
var noise
var noise_toggle =false
var sine_wave = false

func _ready() -> void:
	noise = FastNoiseLite.new()
	timer = Timer.new()
	
func update_timer():
	if sine_wave:
		timer.time_left = sin(1.0 * time_scale)
	if noise_toggle:
		timer.time_left = 1.0 * time_scale * noise


func _process(delta: float) -> void:
	pass
