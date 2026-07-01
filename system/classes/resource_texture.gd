@tool
extends ResourceValue
class_name ResourceTexture

@export var texture : Texture :
	set(new_texture):
		if texture != new_texture:
			texture = new_texture
			#print("Texture emited")
			changed.emit(texture)

	get():
		return texture

func link_texture(target_node: Object, property_path: NodePath) -> void:
	target_node.set_indexed(property_path, texture) #Sets value immediately
	changed.connect(func(new_texture): #Autoconnect signal to a property
		if is_instance_valid(target_node):
			target_node.set_indexed(property_path, new_texture)
			)

func _validate_property(_property: Dictionary) -> void:
	#Autorename from filename for saving in config file
	if name.is_empty() and not resource_path.is_empty():
		var filename = resource_path.get_file().get_basename()
		name = filename.to_snake_case()
		notify_property_list_changed()
