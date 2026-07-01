@tool
extends ResourceValue
class_name ResourceEnum

@export var list : PackedStringArray :
	set(new_value):
		if list != new_value:
			list = new_value
			changed.emit(list)
	get():
		return list

func _validate_property(_property: Dictionary) -> void:
	#Autorename from filename for saving in config file
	if name.is_empty() and not resource_path.is_empty():
		var filename = resource_path.get_file().get_basename()
		name = filename.to_snake_case()
		notify_property_list_changed()
