extends OptionButton

@export var tonemap_modes: ResourceEnum

@onready var white: Label = $"../White"
@onready var contrast: Label = $"../Contrast"

@onready var white_reference_slider: HSlider = $"../WhiteReferenceSlider"
@onready var agx_contrast_slider: HSlider = $"../AgxContrastSlider"


func _ready() -> void:
	tonemap_modes.link(self,"selected")
	item_selected.connect(hide_unavailable)
	item_selected.connect(func(new_value):tonemap_modes.value=new_value)

func populate_options():
	for i in tonemap_modes.list:
		add_item(i)


func hide_unavailable(item_selected):
	match item_selected:
		0:
			white_reference_slider.hide()
			white.hide()
			agx_contrast_slider.hide()
			contrast.hide()
		1,2,3:
			white.show()
			white_reference_slider.show()
			agx_contrast_slider.hide()
		4:
			contrast.show()
			agx_contrast_slider.show()
			
