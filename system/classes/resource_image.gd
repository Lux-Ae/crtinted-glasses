extends Resource
class_name ResourceImage

@export var image : Image :
	set(new_image):
		if image != new_image:
			image = new_image
			changed.emit(image)

	get():
		return image

func link(target_node: Object, property_path: NodePath) -> void:
	target_node.set_indexed(property_path, image) #Sets value immediately
	changed.connect(func(new_image): #Autoconnect signal to a property
		if is_instance_valid(target_node):
			target_node.set_indexed(property_path, new_image)
			)
