extends PanelContainer

@export var image_list: ResourceValue

func _ready() -> void:
	#image_list.changed.connect(auto_hide)
	#visibility_changed.connect(auto_hide.bind(image_list.value))
	pass

func auto_hide(array):
	#if visible:
		if array.size() > 1:
			visible = true
		else:
			visible = false
