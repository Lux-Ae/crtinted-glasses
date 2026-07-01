@tool
extends ResourceValue
class_name ResourceHotkey
	
@export var action : InputEventAction

func _validate_property(_property: Dictionary) -> void:
	#Autorename from filename for saving in config file
	if name.is_empty() and not resource_path.is_empty():
		var filename = resource_path.get_file().get_basename()
		name = filename.to_snake_case()
		notify_property_list_changed()
		
func link(target_node: Object, property_path: NodePath) -> void:
	target_node.set_indexed(property_path, value) #Sets value immediately
	changed.connect(func(new_value): #Autoconnect signal to a property
		if is_instance_valid(target_node):
			target_node.set_indexed(property_path, new_value)
	)

func action_pressed():
	#Do stuff like toggles or signal on single press
	print(value)
