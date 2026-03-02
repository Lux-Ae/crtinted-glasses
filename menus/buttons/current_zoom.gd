extends Button

var mouse_hover = false
@onready var zoom_slider: VSlider = $ZoomSlider

func _ready() -> void:
	Signals.update_zoom_display.connect(update_zoom_display)
	self.mouse_entered.connect(mouse_hover_enter)
	self.mouse_exited.connect(mouse_hover_exit)

func update_zoom_display(zoom):
	zoom = str(zoom * 100).split(".")[0]
	text = zoom + "%"

func _pressed() -> void:
	Signals.reset_zoom.emit()



func mouse_hover_enter():
	mouse_hover = true
	zoom_slider.show()
	
func mouse_hover_exit():
	mouse_hover = false
