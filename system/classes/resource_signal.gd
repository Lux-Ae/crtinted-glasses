@tool
extends Resource
class_name ResourceSignal

#For events that require no data
signal triggered

@export var name = ""
@export_tool_button("Emit signal","Signals") var button = emit


func _validate_property(_property: Dictionary) -> void:
	#Autorename from filename for saving in config file
	if name.is_empty() and not resource_path.is_empty():
		var filename = resource_path.get_file().get_basename()
		name = filename.to_snake_case()
		notify_property_list_changed()
		
#func link(target_node: Object, method: Callable, flags :ConnectFlags) -> void:
func link(method: Callable, flags :ConnectFlags) -> void:
	#if is_instance_valid(target_node):
		triggered.connect(method,flags)
	
func emit():
	prints(name,"signal emited")
	triggered.emit()
